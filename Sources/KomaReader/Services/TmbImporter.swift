import Foundation
import Compression
import SQLite3

/// Imports Tachimanga `.tmb` backups (ZIP archive containing an SQLite database, or raw SQLite).
public enum TmbImporter {
    public static func parse(data: Data) throws -> TachibkImporter.ImportResult {
        let sqliteData: Data
        if data.count >= 4 && data[data.startIndex] == 0x50 && data[data.startIndex + 1] == 0x4B {
            sqliteData = try extractSQLiteFromZip(data)
        } else if data.count >= 16,
                  String(data: data.prefix(15), encoding: .utf8) == "SQLite format 3" {
            sqliteData = data
        } else {
            throw NSError(domain: "TmbImporter", code: 1, userInfo: [
                NSLocalizedDescriptionKey: "Unsupported .tmb file format (expected ZIP or SQLite)."
            ])
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("koma-tmb-\(UUID().uuidString).sqlite")
        try sqliteData.write(to: tempURL, options: .atomic)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        var db: OpaquePointer?
        guard sqlite3_open_v2(tempURL.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK, let db else {
            throw NSError(domain: "TmbImporter", code: 2, userInfo: [
                NSLocalizedDescriptionKey: "Unable to open Tachimanga SQLite database."
            ])
        }
        defer { sqlite3_close(db) }

        let tables = fetchTableNames(db: db)

        // 1. Categories
        var categories: [LibraryCategory] = []
        var catIdMap: [Int64: String] = [:]
        if let catTable = tables.first(where: { $0.lowercased() == "category" || $0.lowercased() == "categories" }) {
            let rows = queryRows(db: db, sql: "SELECT * FROM \"\(catTable)\"")
            for (idx, row) in rows.enumerated() {
                let name = (row["name"] as? String) ?? (row["title"] as? String) ?? "Category \(idx + 1)"
                let rawId = (row["id"] as? Int64) ?? Int64(idx)
                let order = Int((row["order"] as? Int64) ?? Int64(idx))
                let newId = UUID().uuidString
                categories.append(LibraryCategory(id: newId, name: name, order: order))
                catIdMap[rawId] = newId
            }
        }

        // 2. Category <-> Manga mapping
        var mangaToCategories: [Int64: [String]] = [:]
        if let linkTable = tables.first(where: {
            let l = $0.lowercased()
            return l == "categorymanga" || l == "manga_category" || l == "mangacategory"
        }) {
            let rows = queryRows(db: db, sql: "SELECT * FROM \"\(linkTable)\"")
            for row in rows {
                if let mId = (row["manga"] as? Int64) ?? (row["manga_id"] as? Int64) ?? (row["mangaId"] as? Int64),
                   let cId = (row["category"] as? Int64) ?? (row["category_id"] as? Int64) ?? (row["categoryId"] as? Int64),
                   let mappedCat = catIdMap[cId] {
                    mangaToCategories[mId, default: []].append(mappedCat)
                }
            }
        }

        // 3. Manga
        var mangas: [Manga] = []
        var mangaIdToComposite: [Int64: (sourceId: String, mangaId: String)] = [:]
        if let mangaTable = tables.first(where: { $0.lowercased() == "manga" || $0.lowercased() == "mangas" }) {
            let rows = queryRows(db: db, sql: "SELECT * FROM \"\(mangaTable)\"")
            for row in rows {
                let inLibVal = (row["in_library"] as? Int64) ?? (row["inLibrary"] as? Int64) ?? 1
                if inLibVal == 0 { continue }

                let dbId = (row["id"] as? Int64) ?? 0
                let title = (row["title"] as? String) ?? "Imported Manga"
                let url = (row["url"] as? String) ?? title
                let cover = (row["thumbnail_url"] as? String) ?? (row["thumbnailUrl"] as? String)
                let author = row["author"] as? String
                let desc = row["description"] as? String
                let sourceId = mapSource(url: url)
                let normalizedId = sourceId == BuiltInExtensions.mangaDex.id
                    ? url.replacingOccurrences(of: "/manga/", with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                    : url

                let manga = Manga(
                    id: normalizedId,
                    sourceId: sourceId,
                    title: title,
                    coverURL: cover,
                    author: author,
                    summary: desc,
                    inLibrary: true,
                    categories: mangaToCategories[dbId] ?? [],
                    dateAdded: Date()
                )
                mangas.append(manga)
                mangaIdToComposite[dbId] = (sourceId, normalizedId)
            }
        }

        // 4. Chapters & Read Progress
        var readKeys: Set<String> = []
        var progress: [String: Int] = [:]
        if let chTable = tables.first(where: { $0.lowercased() == "chapter" || $0.lowercased() == "chapters" }) {
            let rows = queryRows(db: db, sql: "SELECT * FROM \"\(chTable)\"")
            for row in rows {
                let mDbId = (row["manga"] as? Int64) ?? (row["manga_id"] as? Int64) ?? (row["mangaId"] as? Int64) ?? -1
                guard let sourceId = mangaIdToComposite[mDbId]?.sourceId else { continue }
                let chURL = (row["url"] as? String) ?? ""
                guard !chURL.isEmpty else { continue }
                let chKey = "\(sourceId)::\(chURL)"
                let isRead = ((row["is_read"] as? Int64) ?? (row["read"] as? Int64) ?? 0) != 0
                let lastPage = (row["last_page_read"] as? Int64) ?? (row["lastPageRead"] as? Int64) ?? 0
                if isRead { readKeys.insert(chKey) }
                if lastPage > 0 { progress[chKey] = Int(lastPage) }
            }
        }

        return TachibkImporter.ImportResult(
            manga: mangas,
            categories: categories,
            readChapterKeys: readKeys,
            chapterProgress: progress
        )
    }

    private static func mapSource(url: String) -> String {
        let lower = url.lowercased()
        if lower.contains("asura") { return BuiltInExtensions.asuraScans.id }
        if lower.contains("mangapill") { return BuiltInExtensions.mangaPill.id }
        if lower.contains("weebcentral") { return BuiltInExtensions.weebCentral.id }
        if lower.contains("mangakakalot") || lower.contains("mangafire") { return BuiltInExtensions.mangaKakalot.id }
        if lower.contains("comix") { return BuiltInExtensions.comix.id }
        if lower.contains("katana") { return BuiltInExtensions.mangaKatana.id }
        if lower.contains("mangabuddy") { return BuiltInExtensions.mangaBuddy.id }
        if let host = URL(string: url)?.host?.lowercased(), !host.isEmpty {
            return "unmapped.\(host)"
        }
        return "unmapped.source"
    }

    // MARK: - SQLite Helpers

    private static func fetchTableNames(db: OpaquePointer) -> [String] {
        var names: [String] = []
        var stmt: OpaquePointer?
        if sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='table'", -1, &stmt, nil) == SQLITE_OK {
            while sqlite3_step(stmt) == SQLITE_ROW {
                if let cStr = sqlite3_column_text(stmt, 0) {
                    names.append(String(cString: cStr))
                }
            }
        }
        sqlite3_finalize(stmt)
        return names
    }

    private static func queryRows(db: OpaquePointer, sql: String) -> [[String: Any]] {
        var rows: [[String: Any]] = []
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK, let stmt else {
            return rows
        }
        defer { sqlite3_finalize(stmt) }

        let colCount = sqlite3_column_count(stmt)
        while sqlite3_step(stmt) == SQLITE_ROW {
            var dict: [String: Any] = [:]
            for i in 0..<colCount {
                let name = String(cString: sqlite3_column_name(stmt, i))
                switch sqlite3_column_type(stmt, i) {
                case SQLITE_INTEGER:
                    dict[name] = sqlite3_column_int64(stmt, i)
                case SQLITE_FLOAT:
                    dict[name] = sqlite3_column_double(stmt, i)
                case SQLITE_TEXT:
                    if let cStr = sqlite3_column_text(stmt, i) {
                        dict[name] = String(cString: cStr)
                    }
                default:
                    break
                }
            }
            rows.append(dict)
        }
        return rows
    }

    // MARK: - ZIP SQLite Extractor

    private static func extractSQLiteFromZip(_ zipData: Data) throws -> Data {
        var offset = 0
        while offset + 30 <= zipData.count {
            let sig = readUInt32(zipData, at: offset)
            guard sig == 0x04034B50 else { break }

            let method = readUInt16(zipData, at: offset + 8)
            let compSize = Int(readUInt32(zipData, at: offset + 18))
            let uncompSize = Int(readUInt32(zipData, at: offset + 22))
            let nameLen = Int(readUInt16(zipData, at: offset + 26))
            let extraLen = Int(readUInt16(zipData, at: offset + 28))

            let nameStart = offset + 30
            let dataStart = nameStart + nameLen + extraLen
            guard dataStart + compSize <= zipData.count else { break }

            let nameData = zipData.subdata(in: nameStart..<(nameStart + nameLen))
            let fileName = (String(data: nameData, encoding: .utf8) ?? "").lowercased()

            if (fileName.hasSuffix(".sqlite") || fileName.hasSuffix(".sqlite3") || fileName.hasSuffix(".db") || fileName.contains("tachimanga")) && compSize > 0 {
                let compressed = zipData.subdata(in: dataStart..<(dataStart + compSize))
                if method == 0 {
                    return compressed
                } else if method == 8, let inflated = inflateRaw(compressed, expectedSize: max(uncompSize, compSize * 4)) {
                    return inflated
                }
            }
            offset = dataStart + compSize
        }
        throw NSError(domain: "TmbImporter", code: 3, userInfo: [
            NSLocalizedDescriptionKey: "No SQLite database found inside .tmb archive."
        ])
    }

    private static func inflateRaw(_ data: Data, expectedSize: Int) -> Data? {
        let dstCapacity = max(expectedSize, 131_072)
        var dst = Data(count: dstCapacity)
        let decoded = data.withUnsafeBytes { srcPtr in
            dst.withUnsafeMutableBytes { dstPtr in
                compression_decode_buffer(
                    dstPtr.bindMemory(to: UInt8.self).baseAddress!,
                    dstCapacity,
                    srcPtr.bindMemory(to: UInt8.self).baseAddress!,
                    data.count,
                    nil,
                    COMPRESSION_ZLIB
                )
            }
        }
        guard decoded > 0 else { return nil }
        dst.count = decoded
        return dst
    }

    private static func readUInt16(_ data: Data, at offset: Int) -> UInt16 {
        UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    private static func readUInt32(_ data: Data, at offset: Int) -> UInt32 {
        UInt32(data[offset])
            | (UInt32(data[offset + 1]) << 8)
            | (UInt32(data[offset + 2]) << 16)
            | (UInt32(data[offset + 3]) << 24)
    }
}
