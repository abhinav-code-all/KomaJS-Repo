import Foundation
import Compression

/// Pure-Swift `.cbz` / `.zip` archive extractor using Apple's `Compression` framework.
/// Allows importing local manga/manhwa files from the iOS Files app with zero external dependencies.
public enum LocalArchiveService {
    public static let localSourceId = "local.archive"

    public static func importCBZ(from fileURL: URL) throws -> (manga: Manga, chapter: Chapter, pages: [MangaPage]) {
        let data = try Data(contentsOf: fileURL)
        let title = fileURL.deletingPathExtension().lastPathComponent
        let mangaId = UUID().uuidString
        let chapterId = "\(mangaId)-ch1"

        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destDir = docs
            .appendingPathComponent("KomaReader/LocalArchives", isDirectory: true)
            .appendingPathComponent(mangaId, isDirectory: true)
        try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)

        let entries = try extractImages(from: data)
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }

        var pages: [MangaPage] = []
        var coverPath: String?

        for (idx, entry) in entries.enumerated() {
            let outURL = destDir.appendingPathComponent(String(format: "%04d.img", idx))
            try entry.data.write(to: outURL, options: .atomic)
            if idx == 0 {
                coverPath = outURL.absoluteString
            }
            pages.append(MangaPage(index: idx, imageURL: outURL.absoluteString, headers: nil))
        }

        let pagesJSON = destDir.appendingPathComponent("pages.json")
        if let encoded = try? JSONEncoder().encode(pages) {
            try? encoded.write(to: pagesJSON, options: .atomic)
        }

        let manga = Manga(
            id: mangaId,
            sourceId: localSourceId,
            title: title,
            coverURL: coverPath,
            status: "completed",
            summary: "Imported local CBZ/ZIP archive (\(pages.count) pages).",
            inLibrary: true,
            dateAdded: Date()
        )
        let chapter = Chapter(
            id: chapterId,
            mangaId: mangaId,
            sourceId: localSourceId,
            title: "Local Archive (\(pages.count) pages)",
            chapterNumber: 1,
            scanlator: "Local File"
        )
        return (manga, chapter, pages)
    }

    public static func loadLocalPages(mangaId: String) -> [MangaPage]? {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let pagesJSON = docs
            .appendingPathComponent("KomaReader/LocalArchives", isDirectory: true)
            .appendingPathComponent(mangaId, isDirectory: true)
            .appendingPathComponent("pages.json")
        guard let data = try? Data(contentsOf: pagesJSON) else { return nil }
        return try? JSONDecoder().decode([MangaPage].self, from: data)
    }

    // MARK: - Minimal ZIP Local-Header Reader

    private struct ZipEntry {
        let name: String
        let data: Data
    }

    private static func extractImages(from zipData: Data) throws -> [ZipEntry] {
        var offset = 0
        var results: [ZipEntry] = []
        let imageExts = Set(["jpg", "jpeg", "png", "webp", "gif", "bmp", "heic"])

        while offset + 30 <= zipData.count {
            let sig = readUInt32(zipData, at: offset)
            guard sig == 0x04034B50 else { break } // Local file header signature PK\x03\x04

            let method = readUInt16(zipData, at: offset + 8)
            let compSize = Int(readUInt32(zipData, at: offset + 18))
            let uncompSize = Int(readUInt32(zipData, at: offset + 22))
            let nameLen = Int(readUInt16(zipData, at: offset + 26))
            let extraLen = Int(readUInt16(zipData, at: offset + 28))

            let nameStart = offset + 30
            let dataStart = nameStart + nameLen + extraLen
            guard dataStart + compSize <= zipData.count else { break }

            let nameData = zipData.subdata(in: nameStart..<(nameStart + nameLen))
            let fileName = String(data: nameData, encoding: .utf8) ?? ""
            let ext = (fileName as NSString).pathExtension.lowercased()

            if !fileName.hasSuffix("/") && !fileName.contains("__MACOSX") && imageExts.contains(ext) && compSize > 0 {
                let compressed = zipData.subdata(in: dataStart..<(dataStart + compSize))
                if method == 0 {
                    results.append(ZipEntry(name: fileName, data: compressed))
                } else if method == 8, let inflated = inflateRaw(compressed, expectedSize: max(uncompSize, compSize * 4)) {
                    results.append(ZipEntry(name: fileName, data: inflated))
                }
            }

            offset = dataStart + compSize
        }

        if results.isEmpty {
            throw NSError(domain: "LocalArchiveService", code: 1, userInfo: [NSLocalizedDescriptionKey: "No readable image pages found in archive."])
        }
        return results
    }

    private static func inflateRaw(_ data: Data, expectedSize: Int) -> Data? {
        let dstCapacity = max(expectedSize, 65536)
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
