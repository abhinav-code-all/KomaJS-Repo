import Foundation
import UIKit
import CryptoKit

/// Memory + disk image cache with per-source Referer/Origin/User-Agent headers and cookie support.
@MainActor
public final class PageImageCache {
    public static let shared = PageImageCache()

    private let memoryCache = NSCache<NSString, UIImage>()
    private let diskQueue = DispatchQueue(label: "com.komareader.page-image-disk", qos: .utility)
    private var inFlight: [String: Task<UIImage?, Never>] = [:]
    private let diskDir: URL
    private let session: URLSession

    private init() {
        memoryCache.countLimit = 80
        memoryCache.totalCostLimit = 180 * 1024 * 1024 // ~180 MB

        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        self.diskDir = caches.appendingPathComponent("KomaImages", isDirectory: true)
        try? FileManager.default.createDirectory(at: diskDir, withIntermediateDirectories: true)

        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = .shared
        config.timeoutIntervalForRequest = 25
        self.session = URLSession(configuration: config)
    }

    /// Removes a specific cached image from both memory and disk (used when cover artwork updates).
    public func invalidate(urlString: String?, sourceId: String? = nil) {
        guard let urlString, !urlString.isEmpty else { return }
        let cacheKey = "\(sourceId ?? "any")::\(urlString)"
        memoryCache.removeObject(forKey: cacheKey as NSString)
        let diskFile = diskURL(for: cacheKey)
        diskQueue.async {
            try? FileManager.default.removeItem(at: diskFile)
        }
    }

    /// Loads a cover or general remote image with automatic source headers (`Referer`, `Origin`, `User-Agent`, Suwayomi auth).
    public func loadImage(urlString: String?, sourceId: String? = nil, headers: [String: String]? = nil) async -> UIImage? {
        guard let urlString, !urlString.isEmpty else { return nil }
        let cacheKey = "\(sourceId ?? "any")::\(urlString)"

        if let mem = memoryCache.object(forKey: cacheKey as NSString) {
            return mem
        }

        if urlString.hasPrefix("file://"), let fileURL = URL(string: urlString),
           let img = UIImage(contentsOfFile: fileURL.path) {
            memoryCache.setObject(img, forKey: cacheKey as NSString)
            return img
        }

        let diskFile = diskURL(for: cacheKey)
        if let decoded = await Task.detached(priority: .utility, operation: { () -> UIImage? in
            guard let data = try? Data(contentsOf: diskFile) else { return nil }
            return UIImage(data: data)
        }).value {
            let cost = Self.decodedCost(of: decoded)
            memoryCache.setObject(decoded, forKey: cacheKey as NSString, cost: cost)
            return decoded
        }

        if let existing = inFlight[cacheKey] {
            return await existing.value
        }

        let task = Task<UIImage?, Never> {
            let encoded = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
            guard let url = URL(string: urlString) ?? encoded.flatMap({ URL(string: $0) }) else { return nil }
            var fetchedData: Data?
            let candidateURLs: [URL] = {
                var list: [URL] = [url]
                if url.host == "uploads.mangadex.org" && url.path.hasSuffix(".512.jpg") {
                    let alt256 = url.absoluteString.replacingOccurrences(of: ".512.jpg", with: ".256.jpg")
                    if let u = URL(string: alt256) { list.append(u) }
                    let orig = url.absoluteString.replacingOccurrences(of: ".512.jpg", with: "")
                    if let u = URL(string: orig) { list.append(u) }
                }
                return list
            }()

            for candidate in candidateURLs {
                var req = URLRequest(url: candidate)
                if candidate.host?.contains("mangadex.org") == true {
                    req.setValue("KomaReader/1.3 (iOS; SwiftPM)", forHTTPHeaderField: "User-Agent")
                } else {
                    req.setValue(WebViewSolver.defaultUserAgent, forHTTPHeaderField: "User-Agent")
                }
                req.setValue("image/jpeg,image/png,image/webp,image/*,*/*;q=0.8", forHTTPHeaderField: "Accept")
                for (k, v) in Self.defaultHeaders(for: sourceId, imageURL: candidate) {
                    req.setValue(v, forHTTPHeaderField: k)
                }
                headers?.forEach { req.setValue($1, forHTTPHeaderField: $0) }
                // Never forward Authorization to MangaDex image hosts
                if candidate.host == "uploads.mangadex.org" {
                    req.setValue(nil, forHTTPHeaderField: "Authorization")
                }

                if let (data, response) = try? await session.data(for: req),
                   let http = response as? HTTPURLResponse {
                    if http.statusCode < 400 && !data.isEmpty {
                        fetchedData = data
                        break
                    } else if http.statusCode == 403 || http.statusCode == 401 || http.statusCode == 429 {
                        var fallbackReq = URLRequest(url: candidate)
                        fallbackReq.setValue("KomaReader/1.3 (iOS)", forHTTPHeaderField: "User-Agent")
                        fallbackReq.setValue("image/*", forHTTPHeaderField: "Accept")
                        if candidate.host?.contains("mangadex.org") == true {
                            fallbackReq.setValue("https://mangadex.org/", forHTTPHeaderField: "Referer")
                        }
                        if let (retryData, retryResp) = try? await session.data(for: fallbackReq),
                           let retryHTTP = retryResp as? HTTPURLResponse,
                           retryHTTP.statusCode < 400 && !retryData.isEmpty {
                            fetchedData = retryData
                            break
                        }
                    }
                }
            }
            guard let data = fetchedData, let img = UIImage(data: data) else { return nil }
            memoryCache.setObject(img, forKey: cacheKey as NSString, cost: Self.decodedCost(of: img))
            let diskURL = diskFile
            diskQueue.async {
                try? data.write(to: diskURL, options: .atomic)
            }
            return img
        }

        inFlight[cacheKey] = task
        let result = await task.value
        inFlight.removeValue(forKey: cacheKey)
        return result
    }

    /// Loads a reader page (checking offline downloads and local archives first).
    public func image(for page: MangaPage, chapter: Chapter) async -> UIImage? {
        if let localURL = DownloadManager.shared.localPageURL(
            sourceId: chapter.sourceId,
            mangaId: chapter.mangaId,
            chapterId: chapter.id,
            index: page.index
        ), let img = UIImage(contentsOfFile: localURL.path) {
            return img
        }
        return await loadImage(urlString: page.imageURL, sourceId: chapter.sourceId, headers: page.headers)
    }

    public func prefetch(pages: [MangaPage], startingAt index: Int, chapter: Chapter, count: Int = 4) {
        let upper = min(pages.count, index + count + 1)
        guard index + 1 < upper else { return }
        for i in (index + 1)..<upper {
            let page = pages[i]
            Task { [weak self] in
                _ = await self?.image(for: page, chapter: chapter)
            }
        }
    }

    public func clearDiskCache() {
        memoryCache.removeAllObjects()
        try? FileManager.default.removeItem(at: diskDir)
        try? FileManager.default.createDirectory(at: diskDir, withIntermediateDirectories: true)
    }

    private static func decodedCost(of image: UIImage) -> Int {
        if let cg = image.cgImage {
            return cg.bytesPerRow * cg.height
        }
        return Int(image.size.width * image.size.height * image.scale * image.scale * 4)
    }

    private func diskURL(for key: String) -> URL {
        let digest = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return diskDir.appendingPathComponent(digest)
    }

    private static func defaultHeaders(for sourceId: String?, imageURL: URL) -> [String: String] {
        guard let sourceId else { return [:] }
        if sourceId.hasPrefix(SuwayomiClient.sourcePrefix) {
            return SuwayomiClient.shared.authHeaders()
        }
        switch sourceId {
        case "org.mangapill.en":
            return ["Referer": "https://mangapill.com/", "Origin": "https://mangapill.com"]
        case "org.asurascans.en":
            return ["Referer": "https://asurascans.com/", "Origin": "https://asurascans.com"]
        case "org.mangakakalot.en":
            return ["Referer": "https://www.mangakakalot.gg/", "Origin": "https://www.mangakakalot.gg"]
        case "org.comix.en":
            return ["Referer": "https://comix.li/", "Origin": "https://comix.li"]
        case "org.mangakatana.en":
            return ["Referer": "https://mangakatana.com/", "Origin": "https://mangakatana.com"]
        case "org.nhentai.en":
            return ["Referer": "https://nhentai.net/", "Origin": "https://nhentai.net"]
        case "org.hentai2read.en":
            return ["Referer": "https://hentai2read.com/", "Origin": "https://hentai2read.com"]
        case "org.hentairead.en":
            return ["Referer": "https://hentairead.com/", "Origin": "https://hentairead.com"]
        case "org.threehentai.en":
            return ["Referer": "https://3hentai.net/", "Origin": "https://3hentai.net"]
        case "org.nhentaixxx.en":
            return ["Referer": "https://nhentai.xxx/", "Origin": "https://nhentai.xxx"]
        case "org.mangabuddy.en":
            return ["Referer": "https://mangabuddy.com/", "Origin": "https://mangabuddy.com"]
        case "org.weebcentral.en":
            return ["Referer": "https://weebcentral.com/", "Origin": "https://weebcentral.com"]
        case "org.mangadex.en":
            return ["Referer": "https://mangadex.org/"]
        case "org.hitomi.en":
            return ["Referer": "https://hitomi.la/", "Origin": "https://hitomi.la"]
        default:
            if let base = LibraryStore.shared.sources.first(where: { $0.id == sourceId })?.baseURL,
               let baseURL = URL(string: base),
               let scheme = baseURL.scheme, let host = baseURL.host {
                return ["Referer": "\(scheme)://\(host)/", "Origin": "\(scheme)://\(host)"]
            }
            if let scheme = imageURL.scheme, let host = imageURL.host {
                return ["Referer": "\(scheme)://\(host)/"]
            }
            return [:]
        }
    }
}
