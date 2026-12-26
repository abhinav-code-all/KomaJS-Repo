import Foundation
import Compression
import ImageIO

/// Pure-Swift `.cbz` / `.zip` archive extractor using Apple's `Compression` framework.
/// Reads the central directory so data-descriptor entries and Zip64 archives work.
public enum LocalArchiveService {
    public static let localSourceId = "local.archive"

    private static let localFileHeaderSignature: UInt32 = 0x04034B50
    private static let centralDirectorySignature: UInt32 = 0x02014B50
    private static let endOfCentralDirectorySignature: UInt32 = 0x06054B50
    private static let zip64EndOfCentralDirectoryLocatorSignature: UInt32 = 0x07064B50
    private static let zip64EndOfCentralDirectorySignature: UInt32 = 0x06064B50
    private static let zip64ExtraFieldID: UInt16 = 0x0001
    private static let maxImageSize = 256 * 1024 * 1024
    private static let maxTotalUncompressedSize: UInt64 = 512 * 1024 * 1024
    private static let maxPageCount = 5_000
    private static let maxImageDimension: Double = 65_535
    private static let maxImagePixels: Double = 100_000_000

    public static func importCBZ(from fileURL: URL) throws -> (manga: Manga, chapter: Chapter, pages: [MangaPage]) {
        let data = try Data(contentsOf: fileURL)
        let title = fileURL.deletingPathExtension().lastPathComponent
        let mangaId = UUID().uuidString
        let chapterId = "\(mangaId)-ch1"

        let destDir = localArchivesRoot().appendingPathComponent(mangaId, isDirectory: true)
        try FileManager.default.createDirectory(at: destDir, withIntermediateDirectories: true)

        let entries = try extractImages(from: data)
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }

        var pages: [MangaPage] = []
        var coverPath: String?

        for (idx, entry) in entries.enumerated() {
            let fileName = String(format: "%04d.img", idx)
            let outURL = destDir.appendingPathComponent(fileName)
            try entry.data.write(to: outURL, options: .atomic)
            let relativePath = "KomaReader/LocalArchives/\(mangaId)/\(fileName)"
            if idx == 0 {
                coverPath = relativePath
            }
            pages.append(MangaPage(index: idx, imageURL: relativePath, headers: nil))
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
        guard !mangaId.isEmpty,
              mangaId != ".",
              mangaId != "..",
              !mangaId.contains("/"),
              !mangaId.contains("\\") else { return nil }
        let pagesJSON = localArchivesRoot()
            .appendingPathComponent(mangaId, isDirectory: true)
            .appendingPathComponent("pages.json")
        guard let data = try? Data(contentsOf: pagesJSON) else { return nil }
        return try? JSONDecoder().decode([MangaPage].self, from: data)
    }

    /// Resolves relative stored paths and legacy absolute `file://` URLs against the current sandbox.
    public static func resolveStoredPath(_ storedPath: String) -> URL? {
        guard !storedPath.isEmpty else { return nil }
        let fm = FileManager.default
        let archivesRoot = localArchivesRoot()
        var rootPath = archivesRoot.standardizedFileURL.path
        if !rootPath.hasSuffix("/") { rootPath += "/" }

        if storedPath.hasPrefix("file://") {
            let legacyURL = URL(string: storedPath)
            let legacyPath = legacyURL?.path ?? storedPath.removingPercentEncoding ?? storedPath
            let marker = "/KomaReader/LocalArchives/"
            guard let range = legacyPath.range(of: marker) else { return nil }
            let suffix = String(legacyPath[range.upperBound...])
            let rebuilt = URL(fileURLWithPath: rootPath + suffix).standardizedFileURL
            guard rebuilt.path.hasPrefix(rootPath), fm.fileExists(atPath: rebuilt.path) else { return nil }
            return rebuilt
        }

        let relative = storedPath.hasPrefix("/") ? String(storedPath.dropFirst()) : storedPath
        let docs = documentsDirectory()
        let candidate = URL(fileURLWithPath: docs.path + "/" + relative).standardizedFileURL
        guard candidate.path.hasPrefix(rootPath), fm.fileExists(atPath: candidate.path) else { return nil }
        return candidate
    }

    private static func documentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
    }

    private static func localArchivesRoot() -> URL {
        documentsDirectory().appendingPathComponent("KomaReader/LocalArchives", isDirectory: true)
    }

    // MARK: - ZIP Central-Directory Reader

    private struct ZipEntry {
        let name: String
        let data: Data
    }

    private struct DirectoryInfo {
        let entryCount: UInt64
        let offset: UInt64
        let size: UInt64
    }

    private static func extractImages(from zipData: Data) throws -> [ZipEntry] {
        guard let directory = centralDirectory(in: zipData),
              directory.entryCount <= 100_000,
              directory.offset <= UInt64(Int.max),
              directory.size <= UInt64(Int.max) else {
            throw archiveError("Invalid or unsupported ZIP central directory.")
        }

        let centralStart = Int(directory.offset)
        let (centralEnd, overflow) = centralStart.addingReportingOverflow(Int(directory.size))
        guard !overflow, centralEnd <= zipData.count else {
            throw archiveError("ZIP central directory exceeds the archive bounds.")
        }

        let imageExts = Set(["jpg", "jpeg", "png", "webp", "gif", "bmp", "heic"])
        var results: [ZipEntry] = []
        var cursor = centralStart
        var totalUncompressedBytes: UInt64 = 0

        for _ in 0..<Int(directory.entryCount) {
            guard results.count < maxPageCount else { break }
            guard cursor <= centralEnd - 46,
                  readUInt32(zipData, at: cursor) == centralDirectorySignature,
                  let flags = readUInt16(zipData, at: cursor + 8),
                  let method = readUInt16(zipData, at: cursor + 10),
                  let compressed32 = readUInt32(zipData, at: cursor + 20),
                  let uncompressed32 = readUInt32(zipData, at: cursor + 24),
                  let nameLength = readUInt16(zipData, at: cursor + 28),
                  let extraLength = readUInt16(zipData, at: cursor + 30),
                  let commentLength = readUInt16(zipData, at: cursor + 32),
                  let diskStart16 = readUInt16(zipData, at: cursor + 34),
                  let localOffset32 = readUInt32(zipData, at: cursor + 42) else {
                break
            }

            let variableLength = Int(nameLength) + Int(extraLength) + Int(commentLength)
            let (recordEnd, recordOverflow) = (cursor + 46).addingReportingOverflow(variableLength)
            guard !recordOverflow, recordEnd <= centralEnd else { break }

            let nameStart = cursor + 46
            let nameEnd = nameStart + Int(nameLength)
            let extraStart = nameEnd
            let extraEnd = extraStart + Int(extraLength)
            let nameData = zipData.subdata(in: nameStart..<nameEnd)
            let fileName = String(data: nameData, encoding: .utf8)
                ?? String(decoding: nameData, as: UTF8.self)

            let needsUncompressed = uncompressed32 == UInt32.max
            let needsCompressed = compressed32 == UInt32.max
            let needsLocalOffset = localOffset32 == UInt32.max
            let needsDiskStart = diskStart16 == UInt16.max

            var compressedSize = UInt64(compressed32)
            var uncompressedSize = UInt64(uncompressed32)
            var localHeaderOffset = UInt64(localOffset32)
            var diskStart = UInt32(diskStart16)

            if needsUncompressed || needsCompressed || needsLocalOffset || needsDiskStart {
                let extra = zipData.subdata(in: extraStart..<extraEnd)
                guard let zip64 = parseZip64Extra(
                    extra,
                    needsUncompressed: needsUncompressed,
                    needsCompressed: needsCompressed,
                    needsLocalOffset: needsLocalOffset,
                    needsDiskStart: needsDiskStart
                ) else {
                    cursor = recordEnd
                    continue
                }
                if let value = zip64.uncompressedSize { uncompressedSize = value }
                if let value = zip64.compressedSize { compressedSize = value }
                if let value = zip64.localHeaderOffset { localHeaderOffset = value }
                if let value = zip64.diskStart { diskStart = value }
            }

            cursor = recordEnd

            // Bit 0 means encrypted. Multi-disk entries are not supported.
            guard flags & 0x0001 == 0,
                  diskStart == 0,
                  !fileName.hasSuffix("/"),
                  !fileName.contains("__MACOSX"),
                  imageExts.contains((fileName as NSString).pathExtension.lowercased()),
                  compressedSize > 0,
                  uncompressedSize > 0,
                  uncompressedSize <= UInt64(maxImageSize),
                  localHeaderOffset <= UInt64(Int.max),
                  compressedSize <= UInt64(Int.max) else {
                continue
            }

            let localOffset = Int(localHeaderOffset)
            guard localOffset <= zipData.count - 30,
                  readUInt32(zipData, at: localOffset) == localFileHeaderSignature,
                  let localFlags = readUInt16(zipData, at: localOffset + 6),
                  let localMethod = readUInt16(zipData, at: localOffset + 8),
                  let localNameLength = readUInt16(zipData, at: localOffset + 26),
                  let localExtraLength = readUInt16(zipData, at: localOffset + 28),
                  localMethod == method,
                  localFlags & 0x0001 == 0 else {
                continue
            }

            // Central-directory sizes are authoritative. This handles general-purpose bit 3,
            // where local-header sizes are zero and the actual sizes follow the file data.
            let localVariableLength = Int(localNameLength) + Int(localExtraLength)
            let (dataStart, dataStartOverflow) = (localOffset + 30).addingReportingOverflow(localVariableLength)
            guard !dataStartOverflow,
                  dataStart <= zipData.count,
                  compressedSize <= UInt64(zipData.count - dataStart) else {
                continue
            }

            let (projectedTotal, totalOverflow) = totalUncompressedBytes.addingReportingOverflow(uncompressedSize)
            guard !totalOverflow, projectedTotal <= maxTotalUncompressedSize else {
                continue
            }
            totalUncompressedBytes = projectedTotal

            let compressedRange = dataStart..<(dataStart + Int(compressedSize))
            let compressedData = zipData.subdata(in: compressedRange)
            let pageData: Data?

            switch method {
            case 0:
                pageData = compressedSize == uncompressedSize ? compressedData : nil
            case 8:
                pageData = inflateRaw(compressedData, expectedSize: Int(uncompressedSize))
            default:
                pageData = nil
            }

            if let pageData, !pageData.isEmpty, isWithinImageBudgets(pageData) {
                results.append(ZipEntry(name: fileName, data: pageData))
            }
        }

        guard !results.isEmpty else {
            throw archiveError("No readable image pages found in archive. The ZIP may use an unsupported compression method or contain damaged entries.")
        }
        return results
    }

    private static func centralDirectory(in data: Data) -> DirectoryInfo? {
        guard data.count >= 22 else { return nil }
        let minimumOffset = max(0, data.count - 22 - 65_535)
        var endOffset = data.count - 22

        while endOffset >= minimumOffset {
            if readUInt32(data, at: endOffset) == endOfCentralDirectorySignature,
               let commentLength = readUInt16(data, at: endOffset + 20),
               endOffset + 22 + Int(commentLength) == data.count,
               let diskNumber = readUInt16(data, at: endOffset + 4),
               let centralDisk = readUInt16(data, at: endOffset + 6),
               let entriesOnDisk = readUInt16(data, at: endOffset + 8),
               let totalEntries = readUInt16(data, at: endOffset + 10),
               let centralSize32 = readUInt32(data, at: endOffset + 12),
               let centralOffset32 = readUInt32(data, at: endOffset + 16) {
                guard diskNumber == 0, centralDisk == 0,
                      entriesOnDisk == totalEntries || entriesOnDisk == UInt16.max else {
                    return nil
                }

                let requiresZip64 = totalEntries == UInt16.max
                    || centralSize32 == UInt32.max
                    || centralOffset32 == UInt32.max

                if requiresZip64 {
                    guard endOffset >= 20,
                          readUInt32(data, at: endOffset - 20) == zip64EndOfCentralDirectoryLocatorSignature,
                          let zip64Disk = readUInt32(data, at: endOffset - 16),
                          let zip64RecordOffset = readUInt64(data, at: endOffset - 12),
                          let totalDisks = readUInt32(data, at: endOffset - 4),
                          zip64Disk == 0, totalDisks == 1,
                          zip64RecordOffset <= UInt64(Int.max) else {
                        return nil
                    }

                    let recordOffset = Int(zip64RecordOffset)
                    guard recordOffset >= 0, recordOffset <= data.count - 56,
                          readUInt32(data, at: recordOffset) == zip64EndOfCentralDirectorySignature,
                          let recordSize = readUInt64(data, at: recordOffset + 4),
                          recordSize >= 44,
                          recordSize <= UInt64(data.count - recordOffset - 12),
                          let zip64DiskNumber = readUInt32(data, at: recordOffset + 16),
                          let zip64CentralDisk = readUInt32(data, at: recordOffset + 20),
                          let zip64EntriesOnDisk = readUInt64(data, at: recordOffset + 24),
                          let zip64TotalEntries = readUInt64(data, at: recordOffset + 32),
                          let zip64CentralSize = readUInt64(data, at: recordOffset + 40),
                          let zip64CentralOffset = readUInt64(data, at: recordOffset + 48),
                          zip64DiskNumber == 0, zip64CentralDisk == 0,
                          zip64EntriesOnDisk == zip64TotalEntries else {
                        return nil
                    }
                    return DirectoryInfo(
                        entryCount: zip64TotalEntries,
                        offset: zip64CentralOffset,
                        size: zip64CentralSize
                    )
                }

                return DirectoryInfo(
                    entryCount: UInt64(totalEntries),
                    offset: UInt64(centralOffset32),
                    size: UInt64(centralSize32)
                )
            }
            endOffset -= 1
        }
        return nil
    }

    private static func parseZip64Extra(
        _ extra: Data,
        needsUncompressed: Bool,
        needsCompressed: Bool,
        needsLocalOffset: Bool,
        needsDiskStart: Bool
    ) -> (uncompressedSize: UInt64?, compressedSize: UInt64?, localHeaderOffset: UInt64?, diskStart: UInt32?)? {
        var cursor = 0
        while cursor <= extra.count - 4 {
            guard let fieldID = readUInt16(extra, at: cursor),
                  let fieldLength = readUInt16(extra, at: cursor + 2) else {
                return nil
            }
            let valueStart = cursor + 4
            let valueEnd = valueStart + Int(fieldLength)
            guard valueEnd <= extra.count else { return nil }

            if fieldID == zip64ExtraFieldID {
                var valueCursor = valueStart
                var uncompressed: UInt64?
                var compressed: UInt64?
                var localOffset: UInt64?
                var disk: UInt32?

                if needsUncompressed {
                    guard let value = readUInt64(extra, at: valueCursor) else { return nil }
                    uncompressed = value
                    valueCursor += 8
                }
                if needsCompressed {
                    guard let value = readUInt64(extra, at: valueCursor) else { return nil }
                    compressed = value
                    valueCursor += 8
                }
                if needsLocalOffset {
                    guard let value = readUInt64(extra, at: valueCursor) else { return nil }
                    localOffset = value
                    valueCursor += 8
                }
                if needsDiskStart {
                    guard let value = readUInt32(extra, at: valueCursor) else { return nil }
                    disk = value
                }
                return (uncompressed, compressed, localOffset, disk)
            }
            cursor = valueEnd
        }
        return nil
    }

    private static func isWithinImageBudgets(_ data: Data) -> Bool {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.doubleValue,
              let height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.doubleValue,
              width > 0, height > 0 else {
            return false
        }
        return width <= maxImageDimension
            && height <= maxImageDimension
            && width * height <= maxImagePixels
    }

    /// ZIP method 8 stores raw RFC 1951 DEFLATE data. COMPRESSION_ZLIB expects this raw form.
    private static func inflateRaw(_ data: Data, expectedSize: Int) -> Data? {
        guard expectedSize > 0, expectedSize <= maxImageSize, !data.isEmpty else { return nil }
        var output = Data(count: expectedSize)

        let decodedCount = data.withUnsafeBytes { sourceBuffer -> Int in
            guard let source = sourceBuffer.bindMemory(to: UInt8.self).baseAddress else { return 0 }
            return output.withUnsafeMutableBytes { destinationBuffer -> Int in
                guard let destination = destinationBuffer.bindMemory(to: UInt8.self).baseAddress else { return 0 }
                return compression_decode_buffer(
                    destination,
                    expectedSize,
                    source,
                    data.count,
                    nil,
                    COMPRESSION_ZLIB
                )
            }
        }

        guard decodedCount == expectedSize else { return nil }
        output.count = decodedCount
        return output
    }

    private static func readUInt16(_ data: Data, at offset: Int) -> UInt16? {
        guard offset >= 0, offset <= data.count - 2 else { return nil }
        return UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    private static func readUInt32(_ data: Data, at offset: Int) -> UInt32? {
        guard offset >= 0, offset <= data.count - 4 else { return nil }
        return UInt32(data[offset])
            | (UInt32(data[offset + 1]) << 8)
            | (UInt32(data[offset + 2]) << 16)
            | (UInt32(data[offset + 3]) << 24)
    }

    private static func readUInt64(_ data: Data, at offset: Int) -> UInt64? {
        guard offset >= 0, offset <= data.count - 8 else { return nil }
        return UInt64(readUInt32(data, at: offset) ?? 0)
            | (UInt64(readUInt32(data, at: offset + 4) ?? 0) << 32)
    }

    private static func archiveError(_ message: String) -> NSError {
        NSError(
            domain: "LocalArchiveService",
            code: 1,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
    }
}
