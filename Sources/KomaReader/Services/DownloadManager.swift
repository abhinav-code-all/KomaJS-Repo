import Foundation
import Observation

@MainActor
@Observable
public final class DownloadManager {
    public static let shared = DownloadManager()

    public var activeDownloads: [DownloadItem] = []

    private let downloadsRoot: URL
    private var tasks: [String: Task<Void, Never>] = [:]

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        self.downloadsRoot = docs.appendingPathComponent("KomaReader/Downloads", isDirectory: true)
        try? FileManager.default.createDirectory(at: downloadsRoot, withIntermediateDirectories: true)
    }

    public func chapterDirectory(sourceId: String, mangaId: String, chapterId: String) -> URL {
        downloadsRoot
            .appendingPathComponent(sanitize(sourceId), isDirectory: true)
            .appendingPathComponent(sanitize(mangaId), isDirectory: true)
            .appendingPathComponent(sanitize(chapterId), isDirectory: true)
    }

    public func isChapterDownloaded(sourceId: String, mangaId: String, chapterId: String) -> Bool {
        let dir = chapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        let manifest = dir.appendingPathComponent("pages.json")
        return FileManager.default.fileExists(atPath: manifest.path)
    }

    public func localPageURL(sourceId: String, mangaId: String, chapterId: String, index: Int) -> URL? {
        let dir = chapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        let file = dir.appendingPathComponent("\(index).img")
        return FileManager.default.fileExists(atPath: file.path) ? file : nil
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

            tasks[key] = Task { [weak self] in
                await self?.downloadChapter(key: key, chapter: chapter)
            }
        }
    }

    public func cancelDownload(id: String) {
        tasks[id]?.cancel()
        tasks.removeValue(forKey: id)
        activeDownloads.removeAll(where: { $0.id == id })
    }

    public func deleteDownloadedChapter(sourceId: String, mangaId: String, chapterId: String) {
        let key = "\(sourceId)::\(chapterId)"
        cancelDownload(id: key)
        let dir = chapterDirectory(sourceId: sourceId, mangaId: mangaId, chapterId: chapterId)
        try? FileManager.default.removeItem(at: dir)
    }

    public func hasAnyDownloadedChapter(sourceId: String, mangaId: String) -> Bool {
        let mangaDir = downloadsRoot
            .appendingPathComponent(sanitize(sourceId), isDirectory: true)
            .appendingPathComponent(sanitize(mangaId), isDirectory: true)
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

            for (idx, page) in pages.enumerated() {
                if Task.isCancelled { return }
                guard let url = URL(string: page.imageURL) else { continue }
                var req = URLRequest(url: url)
                req.setValue(WebViewSolver.defaultUserAgent, forHTTPHeaderField: "User-Agent")
                page.headers?.forEach { req.setValue($1, forHTTPHeaderField: $0) }

                let (data, _) = try await URLSession.shared.data(for: req)
                let dest = dir.appendingPathComponent("\(page.index).img")
                try data.write(to: dest, options: .atomic)
                updateCounts(id: key, downloaded: idx + 1, total: pages.count)
            }

            let manifestData = try JSONEncoder().encode(pages)
            try manifestData.write(to: dir.appendingPathComponent("pages.json"), options: .atomic)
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
        value.replacingOccurrences(of: "[^a-zA-Z0-9._-]", with: "_", options: .regularExpression)
    }
}
