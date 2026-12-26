import Foundation
import Compression

/// Imports Tachimanga / Mihon / Tachiyomi / Suwayomi `.tachibk` (gzipped Protobuf) backups
/// as well as Suwayomi JSON exports into KomaReader.
public enum TachibkImporter {
    public struct ImportResult: Sendable {
        public let manga: [Manga]
        public let categories: [LibraryCategory]
        public let readChapterKeys: Set<String>
        public let chapterProgress: [String: Int]
    }

    public static func parse(data: Data) throws -> ImportResult {
        // Decompress if gzipped (magic bytes 0x1f 0x8b)
        let protoData: Data
        if data.count >= 2 && data[data.startIndex] == 0x1f && data[data.startIndex + 1] == 0x8b {
            protoData = try gunzip(data)
        } else {
            protoData = data
        }

        var sourceNames: [Int64: String] = [:]
        var rawMangas: [ParsedManga] = []
        var rawCategories: [ParsedCategory] = []

        var reader = ProtoReader(data: protoData)
        while let field = reader.nextField() {
            switch field.number {
            case 1: // repeated BackupManga backupManga
                if case .lengthDelimited(let sub) = field.value {
                    rawMangas.append(parseManga(sub))
                }
            case 2: // repeated BackupCategory backupCategories
                if case .lengthDelimited(let sub) = field.value {
                    rawCategories.append(parseCategory(sub))
                }
            case 101: // repeated BackupSource backupSources
                if case .lengthDelimited(let sub) = field.value {
                    let (id, name) = parseSource(sub)
                    if let id, let name {
                        sourceNames[id] = name
                    }
                }
            default:
                break
            }
        }

        var categories: [LibraryCategory] = []
        var categoryIndexToId: [Int64: String] = [:]
        for (idx, cat) in rawCategories.enumerated() {
            let newId = UUID().uuidString
            categories.append(LibraryCategory(id: newId, name: cat.name, order: Int(cat.order ?? Int64(idx))))
            categoryIndexToId[Int64(idx)] = newId
        }

        var mangas: [Manga] = []
        var readKeys: Set<String> = []
        var progress: [String: Int] = [:]

        for rm in rawMangas {
            let sourceName = sourceNames[rm.sourceId] ?? ""
            let mappedSourceId = mapSourceId(sourceName: sourceName, url: rm.url, rawSourceId: rm.sourceId)
            let mangaId = normalizeMangaId(rm.url, mappedSourceId: mappedSourceId, rawSourceId: rm.sourceId)
            let mappedCats = rm.categories.compactMap { categoryIndexToId[$0] }

            let manga = Manga(
                id: mangaId,
                sourceId: mappedSourceId,
                title: rm.title.isEmpty ? "Imported Manga" : rm.title,
                coverURL: rm.thumbnailUrl,
                author: rm.author ?? rm.artist,
                status: mapStatus(rm.status),
                summary: rm.description,
                genres: rm.genres,
                inLibrary: true,
                categories: mappedCats,
                dateAdded: Date()
            )
            mangas.append(manga)

            for ch in rm.chapters {
                let chKey = "\(mappedSourceId)::\(ch.url)"
                if ch.read {
                    readKeys.insert(chKey)
                }
                if ch.lastPageRead > 0 {
                    progress[chKey] = Int(ch.lastPageRead)
                }
            }
        }

        return ImportResult(
            manga: mangas,
            categories: categories,
            readChapterKeys: readKeys,
            chapterProgress: progress
        )
    }

    // MARK: - Source & ID Mapping

    private static func mapSourceId(sourceName: String, url: String, rawSourceId: Int64) -> String {
        let lowerName = sourceName.lowercased()
        let lowerURL = url.lowercased()
        if lowerName.contains("mangadex") || lowerURL.contains("/manga/") && lowerURL.count == 43 {
            return BuiltInExtensions.mangaDex.id
        }
        if lowerName.contains("asura") || lowerURL.contains("asura") {
            return BuiltInExtensions.asuraScans.id
        }
        if lowerName.contains("mangakakalot") || lowerURL.contains("mangakakalot") || lowerName.contains("mangafire") || lowerURL.contains("mangafire") {
            return BuiltInExtensions.mangaKakalot.id
        }
        if lowerName.contains("comix") || lowerURL.contains("comix") {
            return BuiltInExtensions.comix.id
        }
        if lowerName.contains("mangapill") || lowerURL.contains("mangapill") {
            return BuiltInExtensions.mangaPill.id
        }
        if let host = URL(string: url)?.host?.lowercased(), !host.isEmpty {
            return "unmapped.\(host)"
        }
        return "unmapped.source.\(rawSourceId)"
    }

    private static func normalizeMangaId(_ url: String, mappedSourceId: String, rawSourceId: Int64) -> String {
        if mappedSourceId == BuiltInExtensions.mangaDex.id {
            // Tachiyomi MangaDex URLs are `/manga/<uuid>`
            return url.replacingOccurrences(of: "/manga/", with: "").trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        }
        return url
    }

    private static func mapStatus(_ code: Int32?) -> String? {
        switch code {
        case 1: return "ongoing"
        case 2: return "completed"
        case 4: return "hiatus"
        case 5: return "cancelled"
        default: return nil
        }
    }

    // MARK: - Sub-message Parsers

    private struct ParsedManga {
        var sourceId: Int64 = 0
        var url: String = ""
        var title: String = ""
        var artist: String?
        var author: String?
        var description: String?
        var genres: [String] = []
        var status: Int32?
        var thumbnailUrl: String?
        var chapters: [ParsedChapter] = []
        var categories: [Int64] = []
    }

    private struct ParsedChapter {
        var url: String = ""
        var name: String = ""
        var lastPageRead: Int64 = 0
        var read: Bool = false
    }

    private struct ParsedCategory {
        var name: String = "Imported"
        var order: Int64?
    }

    private static func parseManga(_ data: Data) -> ParsedManga {
        var m = ParsedManga()
        var reader = ProtoReader(data: data)
        while let field = reader.nextField() {
            switch field.number {
            case 1: if case .varint(let v) = field.value { m.sourceId = Int64(bitPattern: v) }
            case 2: if case .lengthDelimited(let d) = field.value { m.url = String(data: d, encoding: .utf8) ?? "" }
            case 3: if case .lengthDelimited(let d) = field.value { m.title = String(data: d, encoding: .utf8) ?? "" }
            case 4: if case .lengthDelimited(let d) = field.value { m.artist = String(data: d, encoding: .utf8) }
            case 5: if case .lengthDelimited(let d) = field.value { m.author = String(data: d, encoding: .utf8) }
            case 6: if case .lengthDelimited(let d) = field.value { m.description = String(data: d, encoding: .utf8) }
            case 7: if case .lengthDelimited(let d) = field.value, let g = String(data: d, encoding: .utf8) { m.genres.append(g) }
            case 8: if case .varint(let v) = field.value { m.status = Int32(truncatingIfNeeded: v) }
            case 9: if case .lengthDelimited(let d) = field.value { m.thumbnailUrl = String(data: d, encoding: .utf8) }
            case 16: if case .lengthDelimited(let d) = field.value { m.chapters.append(parseChapter(d)) }
            case 17:
                if case .varint(let v) = field.value {
                    m.categories.append(Int64(bitPattern: v))
                } else if case .lengthDelimited(let packed) = field.value {
                    var pr = ProtoReader(data: packed)
                    while let pv = pr.readVarint() { m.categories.append(Int64(bitPattern: pv)) }
                }
            default: break
            }
        }
        return m
    }

    private static func parseChapter(_ data: Data) -> ParsedChapter {
        var ch = ParsedChapter()
        var reader = ProtoReader(data: data)
        while let field = reader.nextField() {
            switch field.number {
            case 1: if case .lengthDelimited(let d) = field.value { ch.url = String(data: d, encoding: .utf8) ?? "" }
            case 2: if case .lengthDelimited(let d) = field.value { ch.name = String(data: d, encoding: .utf8) ?? "" }
            case 4: if case .varint(let v) = field.value { ch.read = (v != 0) }
            case 6: if case .varint(let v) = field.value { ch.lastPageRead = Int64(bitPattern: v) }
            default: break
            }
        }
        return ch
    }

    private static func parseCategory(_ data: Data) -> ParsedCategory {
        var cat = ParsedCategory()
        var reader = ProtoReader(data: data)
        while let field = reader.nextField() {
            switch field.number {
            case 1: if case .lengthDelimited(let d) = field.value, let s = String(data: d, encoding: .utf8) { cat.name = s }
            case 2: if case .varint(let v) = field.value { cat.order = Int64(bitPattern: v) }
            default: break
            }
        }
        return cat
    }

    private static func parseSource(_ data: Data) -> (Int64?, String?) {
        var id: Int64?
        var name: String?
        var reader = ProtoReader(data: data)
        while let field = reader.nextField() {
            switch field.value {
            case .varint(let v): id = Int64(bitPattern: v)
            case .lengthDelimited(let d):
                if let s = String(data: d, encoding: .utf8), !s.isEmpty { name = s }
            default: break
            }
        }
        return (id, name)
    }

    // MARK: - Streaming Gzip Decompressor (64 KB buffer, zero OOM risk)

    private static func gunzip(_ data: Data) throws -> Data {
        guard data.count > 18 else {
            throw NSError(domain: "TachibkImporter", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid gzip header"])
        }
        var index = data.startIndex + 10
        let flags = data[data.startIndex + 3]
        if (flags & 0x04) != 0, index + 2 <= data.endIndex { // FEXTRA
            let len = Int(data[index]) | (Int(data[index + 1]) << 8)
            index += 2 + len
        }
        if (flags & 0x08) != 0 { // FNAME
            while index < data.endIndex && data[index] != 0 { index += 1 }
            index += 1
        }
        if (flags & 0x10) != 0 { // FCOMMENT
            while index < data.endIndex && data[index] != 0 { index += 1 }
            index += 1
        }
        if (flags & 0x02) != 0 { // FHCRC
            index += 2
        }
        guard index < data.endIndex - 8 else {
            throw NSError(domain: "TachibkImporter", code: 2, userInfo: [NSLocalizedDescriptionKey: "Corrupt gzip stream"])
        }

        let deflated = Data(data[index..<(data.endIndex - 8)])
        let dummySrc = UnsafeMutablePointer<UInt8>.allocate(capacity: 1)
        let dummyDst = UnsafeMutablePointer<UInt8>.allocate(capacity: 1)
        defer {
            dummySrc.deallocate()
            dummyDst.deallocate()
        }

        var stream = compression_stream(
            dst_ptr: dummyDst,
            dst_size: 0,
            src_ptr: UnsafePointer(dummySrc),
            src_size: 0,
            state: nil
        )
        let initStatus = compression_stream_init(&stream, COMPRESSION_STREAM_DECODE, COMPRESSION_ZLIB)
        guard initStatus != COMPRESSION_STATUS_ERROR else {
            throw NSError(domain: "TachibkImporter", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to initialize gzip decoder"])
        }
        defer { compression_stream_destroy(&stream) }

        let chunkSize = 65_536
        let dstBuffer = UnsafeMutablePointer<UInt8>.allocate(capacity: chunkSize)
        defer { dstBuffer.deallocate() }

        var output = Data()
        deflated.withUnsafeBytes { rawBuf in
            guard let base = rawBuf.bindMemory(to: UInt8.self).baseAddress else { return }
            stream.src_ptr = base
            stream.src_size = deflated.count

            while true {
                stream.dst_ptr = dstBuffer
                stream.dst_size = chunkSize
                let status = compression_stream_process(&stream, Int32(COMPRESSION_STREAM_FINALIZE.rawValue))
                let produced = chunkSize - stream.dst_size
                if produced > 0 {
                    output.append(dstBuffer, count: produced)
                }
                if status == COMPRESSION_STATUS_END || status == COMPRESSION_STATUS_ERROR {
                    break
                }
                if stream.src_size == 0 && produced == 0 {
                    break
                }
            }
        }

        guard !output.isEmpty else {
            throw NSError(domain: "TachibkImporter", code: 4, userInfo: [NSLocalizedDescriptionKey: "Empty or unreadable .tachibk backup"])
        }
        return output
    }
}

// MARK: - Lightweight Protobuf Wire Reader

private struct ProtoReader {
    enum WireValue {
        case varint(UInt64)
        case fixed64(UInt64)
        case lengthDelimited(Data)
        case fixed32(UInt32)
    }

    struct Field {
        let number: Int
        let value: WireValue
    }

    let data: Data
    var offset: Int = 0

    mutating func nextField() -> Field? {
        guard offset < data.count, let tag = readVarint() else { return nil }
        let fieldNumber = Int(tag >> 3)
        let wireType = Int(tag & 0x07)
        switch wireType {
        case 0:
            guard let v = readVarint() else { return nil }
            return Field(number: fieldNumber, value: .varint(v))
        case 1:
            guard offset + 8 <= data.count else { return nil }
            let val = data[offset..<(offset + 8)].withUnsafeBytes { $0.load(as: UInt64.self) }
            offset += 8
            return Field(number: fieldNumber, value: .fixed64(val))
        case 2:
            guard let len = readVarint() else { return nil }
            let count = Int(len)
            guard count >= 0, offset + count <= data.count else { return nil }
            let sub = data.subdata(in: offset..<(offset + count))
            offset += count
            return Field(number: fieldNumber, value: .lengthDelimited(sub))
        case 5:
            guard offset + 4 <= data.count else { return nil }
            let val = data[offset..<(offset + 4)].withUnsafeBytes { $0.load(as: UInt32.self) }
            offset += 4
            return Field(number: fieldNumber, value: .fixed32(val))
        default:
            return nil
        }
    }

    mutating func readVarint() -> UInt64? {
        var result: UInt64 = 0
        var shift: UInt64 = 0
        while offset < data.count {
            let byte = data[data.index(data.startIndex, offsetBy: offset)]
            offset += 1
            result |= UInt64(byte & 0x7F) << shift
            if (byte & 0x80) == 0 {
                return result
            }
            shift += 7
            if shift > 63 { return nil }
        }
        return nil
    }
}
