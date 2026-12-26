import Foundation
import Observation
import CryptoKit

@MainActor
@Observable
public final class DownloadManager {
    public static let shared = DownloadManager()

    public var activeDownloads: [DownloadItem] = []

    private let downloadsRoot: URL
    private var tasks: [String: Task<Void, Never>] = [:]
    private var pendingQueue: [(key: String, chapter: Chapter)] = []
    private var runningCount = 0
    private let maxConcurrentChapters = 2

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.downloadsRoot = docs.appendingPathComponent("KomaReader/Downloads", isDirectory: true)
        try? FileManager.default.createDirectory(at: downloadsRoot, withIntermediateDirectories: true)
    }

    public func chapterDirectory(sourceId: String, mangaId: String, chapterId: String) -> URL {
        let hashed = hashedChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        let legacy = legacyChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        let fm = FileManager.default
        if fm.fileExists(atPath: hashed.appendingPathComponent("pages.json").path) { return hashed }
        if fm.fileExists(atPath: legacy.appendingPathComponent("pages.json").path) { return legacy }
        if fm.fileExists(atPath: hashed.path) { return hashed }
        if fm.fileExists(atPath: legacy.path) { return legacy }
        return hashed
    }

    private func hashedChapterDirectory(sourceId: String, mangaId: String, chapterId: String) -> URL {
        downloadsRoot
            .appendingPathComponent(sanitize(sourceId), isDirectory: true)
            .appendingPathComponent(sanitize(mangaId), isDirectory: true)
            .appendingPathComponent(sanitize(chapterId), isDirectory: true)
    }

    private func legacyChapterDirectory(sourceId: String, mangaId: String, chapterId: String) -> URL {
        downloadsRoot
            .appendingPathComponent(legacySanitize(sourceId), isDirectory: true)
            .appendingPathComponent(legacySanitize(mangaId), isDirectory: true)
            .appendingPathComponent(legacySanitize(chapterId), isDirectory: true)
    }

    public func isChapterDownloaded(sourceId: String, mangaId: String, chapterId: String) -> Bool {
        let fm = FileManager.default
        let hashedManifest = hashedChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
            .appendingPathComponent("pages.json")
        if fm.fileExists(atPath: hashedManifest.path) { return true }
        let legacyManifest = legacyChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
            .appendingPathComponent("pages.json")
        return fm.fileExists(atPath: legacyManifest.path)
    }

    public func localPageURL(sourceId: String, mangaId: String, chapterId: String, index: Int) -> URL? {
        let fm = FileManager.default
        let hashedFile = hashedChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
            .appendingPathComponent("\(index).img")
        if fm.fileExists(atPath: hashedFile.path) { return hashedFile }
        let legacyFile = legacyChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
            .appendingPathComponent("\(index).img")
        return fm.fileExists(atPath: legacyFile.path) ? legacyFile : nil
    }

    public func enqueue(mangaTitle: String, chapters: [Chapter]) {
        for chapter in chapters {
            let key = "\(chapter.sourceId)::\(chapter.id)"
            if tasks[key] != nil || isChapterDownloaded(sourceId: chapter.sourceId, mangaId: chapter.mangaId, chapterId: chapter.id) {
                continue
            }

            let item = DownloadItem(
                id: key,
                mangaTitle: mangaTitle,
                chapter: chapter,
                progress: 0,
                totalPages: 0,
                downloadedPages: 0,
                status: .queued
            )
            activeDownloads.append(item)
            pendingQueue.append((key: key, chapter: chapter))
        }
        pumpQueue()
    }

    private func pumpQueue() {
        while runningCount < maxConcurrentChapters && !pendingQueue.isEmpty {
            let next = pendingQueue.removeFirst()
            guard activeDownloads.contains(where: { $0.id == next.key }) else { continue }
            runningCount += 1
            tasks[next.key] = Task { [weak self] in
                await self?.downloadChapter(key: next.key, chapter: next.chapter)
                await MainActor.run {
                    self?.runningCount = max(0, (self?.runningCount ?? 1) - 1)
                    self?.pumpQueue()
                }
            }
        }
    }

    public func cancelDownload(id: String) {
        pendingQueue.removeAll(where: { $0.key == id })
        tasks[id]?.cancel()
        tasks.removeValue(forKey: id)
        activeDownloads.removeAll(where: { $0.id == id })
    }

    public func deleteDownloadedChapter(sourceId: String, mangaId: String, chapterId: String) {
        let key = "\(sourceId)::\(chapterId)"
        cancelDownload(id: key)
        let hashed = hashedChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        let legacy = legacyChapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        try? FileManager.default.removeItem(at: hashed)
        if legacy.path != hashed.path {
            try? FileManager.default.removeItem(at: legacy)
        }
    }

    public func hasAnyDownloadedChapter(sourceId: String, mangaId: String) -> Bool {
        let hashedMangaDir = downloadsRoot
            .appendingPathComponent(sanitize(sourceId), isDirectory: true)
            .appendingPathComponent(sanitize(mangaId), isDirectory: true)
        if hasDownloadedChapter(inMangaDirectory: hashedMangaDir) { return true }
        let legacyMangaDir = downloadsRoot
            .appendingPathComponent(legacySanitize(sourceId), isDirectory: true)
            .appendingPathComponent(legacySanitize(mangaId), isDirectory: true)
        guard legacyMangaDir.path != hashedMangaDir.path else { return false }
        return hasDownloadedChapter(inMangaDirectory: legacyMangaDir)
    }

    private func hasDownloadedChapter(inMangaDirectory mangaDir: URL) -> Bool {
        guard let subdirs = try? FileManager.default.contentsOfDirectory(atPath: mangaDir.path) else {
            return false
        }
        return subdirs.contains { sub in
            FileManager.default.fileExists(atPath: mangaDir.appendingPathComponent(sub).appendingPathComponent("pages.json").path)
        }
    }

    public func activeDownloadItem(for chapter: Chapter) -> DownloadItem? {
        let key = "\(chapter.sourceId)::\(chapter.id)"
        return activeDownloads.first(where: { $0.id == key })
    }

    public func clearCompleted() {
        activeDownloads.removeAll(where: { $0.status == .completed || $0.status == .failed })
    }

    private func downloadChapter(key: String, chapter: Chapter) async {
        updateStatus(id: key, status: .downloading)
        do {
            let pages = try await ExtensionEngine.shared.getPages(sourceId: chapter.sourceId, chapterId: chapter.id)
            guard !pages.isEmpty else {
                updateStatus(id: key, status: .failed)
                tasks.removeValue(forKey: key)
                return
            }

            let dir = chapterDirectory(sourceId: chapter.sourceId, mangaId: chapter.mangaId, chapterId: chapter.id)
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)

            updateCounts(id: key, downloaded: 0, total: pages.count)
            var downloadedPages: [MangaPage] = []
            downloadedPages.reserveCapacity(pages.count)

            for page in pages {
                if Task.isCancelled { return }
                guard let url = URL(string: page.imageURL),
                      let scheme = url.scheme?.lowercased(),
                      scheme == "http" || scheme == "https" else {
                    continue
                }
                var req = URLRequest(url: url)
                req.setValue(WebViewSolver.defaultUserAgent, forHTTPHeaderField: "User-Agent")
                page.headers?.forEach { req.setValue($1, forHTTPHeaderField: $0) }

                let (data, response) = try await URLSession.shared.data(for: req)
                guard let http = response as? HTTPURLResponse,
                      (200..<300).contains(http.statusCode),
                      !data.isEmpty,
                      !(http.value(forHTTPHeaderField: "Content-Type")?.lowercased().contains("text/html") ?? false) else {
                    throw URLError(.badServerResponse)
                }
                let dest = dir.appendingPathComponent("\(page.index).img")
                try data.write(to: dest, options: .atomic)
                downloadedPages.append(page)
                updateCounts(id: key, downloaded: downloadedPages.count, total: pages.count)
            }

            guard !downloadedPages.isEmpty else {
                throw URLError(.badURL)
            }
            let manifestData = try JSONEncoder().encode(downloadedPages)
            try manifestData.write(to: dir.appendingPathComponent("pages.json"), options: .atomic)
            updateCounts(id: key, downloaded: downloadedPages.count, total: downloadedPages.count)
            updateStatus(id: key, status: .completed)
        } catch {
            updateStatus(id: key, status: .failed)
        }
        tasks.removeValue(forKey: key)
    }

    private func updateStatus(id: String, status: DownloadItem.DownloadStatus) {
        if let idx = activeDownloads.firstIndex(where: { $0.id == id }) {
            activeDownloads[idx].status = status
        }
    }

    private func updateCounts(id: String, downloaded: Int, total: Int) {
        if let idx = activeDownloads.firstIndex(where: { $0.id == id }) {
            activeDownloads[idx].downloadedPages = downloaded
            activeDownloads[idx].totalPages = total
            activeDownloads[idx].progress = total > 0 ? Double(downloaded) / Double(total) : 0
        }
    }

    private func sanitize(_ value: String) -> String {
        // Stable SHA-256 prefix avoids 255-char filename limits and URL collisions
        let digest = SHA256.hash(data: Data(value.utf8)).prefix(16).map { String(format: "%02x", $0) }.joined()
        return digest
    }

    private func legacySanitize(_ value: String) -> String {
        let cleaned = value.replacingOccurrences(of: "[^a-zA-Z0-9._-]", with: "_", options: .regularExpression)
        return (cleaned.isEmpty || cleaned == "." || cleaned == "..") ? "_" : cleaned
    }
}
