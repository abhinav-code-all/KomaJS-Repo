import Foundation
import UIKit
import CryptoKit
import ImageIO

/// Memory + disk image cache with per-source Referer/Origin/User-Agent headers and cookie support.
@MainActor
public final class PageImageCache {
    public static let shared = PageImageCache()

    nonisolated private static let maxDiskCacheBytes = 300 * 1024 * 1024
    nonisolated private static let maxDecodedDimension: Double = 65_535
    nonisolated private static let maxDecodedPixels: Double = 16_000_000

    private let memoryCache = NSCache<NSString, UIImage>()
    private var memoryVariants: [String: Set<String>] = [:]
    private let diskQueue = DispatchQueue(label: "com.komareader.page-image-disk", qos: .utility)
    private var inFlight: [String: Task<UIImage?, Never>] = [:]
    private var prefetchTasks: [Task<Void, Never>] = []
    private let diskDir: URL
    private let session: URLSession

    private init() {
        memoryCache.countLimit = 60
        memoryCache.totalCostLimit = 120 * 1024 * 1024 // ~120 MB decoded budget (iPhone 11)

        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        self.diskDir = caches.appendingPathComponent("KomaImages", isDirectory: true)
        try? FileManager.default.createDirectory(at: diskDir, withIntermediateDirectories: true)

        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = .shared
        config.timeoutIntervalForRequest = 25
        self.session = URLSession(configuration: config)
        let initialDiskDir = self.diskDir
        diskQueue.async {
            Self.trimDiskCache(at: initialDiskDir, maxBytes: Self.maxDiskCacheBytes)
        }
    }

    /// Removes a specific cached image from both memory and disk (used when cover artwork updates).
    public func invalidate(urlString: String?, sourceId: String? = nil) {
        guard let urlString, !urlString.isEmpty else { return }
        let baseKey = "\(sourceId ?? "any")::\(urlString)"
        let currentKey = makeCacheKey(urlString: urlString, sourceId: sourceId, headers: nil)
        var memoryKeys = Set([baseKey, currentKey])
        for key in [baseKey, currentKey] {
            if let variants = memoryVariants.removeValue(forKey: key) {
                memoryKeys.formUnion(variants)
            }
        }
        for cacheKey in memoryKeys {
            memoryCache.removeObject(forKey: cacheKey as NSString)
        }
        for cacheKey in Set([baseKey, currentKey]) {
            let diskFile = diskURL(for: cacheKey)
            diskQueue.async {
                try? FileManager.default.removeItem(at: diskFile)
            }
        }
    }

    /// Loads a cover or general remote image with automatic source headers (`Referer`, `Origin`, `User-Agent`, Suwayomi auth).
    /// - Parameter maxPixelSize: Optional longest-edge pixel cap used for eager ImageIO downsampling (covers).
    public func loadImage(
        urlString: String?,
        sourceId: String? = nil,
        headers: [String: String]? = nil,
        maxPixelSize: Int? = nil,
        maxPixelWidth: Int? = nil
    ) async -> UIImage? {
        guard let urlString, !urlString.isEmpty, !Task.isCancelled else { return nil }
        let baseKey = makeCacheKey(urlString: urlString, sourceId: sourceId, headers: headers)
        let variantSuffix = Self.variantSuffix(maxPixelSize: maxPixelSize, maxPixelWidth: maxPixelWidth)
        let memoryKey = variantSuffix.isEmpty ? baseKey : "\(baseKey)::\(variantSuffix)"
        let resolvedURLString: String
        if sourceId == LocalArchiveService.localSourceId {
            guard let resolved = LocalArchiveService.resolveStoredPath(urlString) else { return nil }
            resolvedURLString = resolved.absoluteString
        } else {
            let parsed = URL(string: urlString)
                ?? urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed).flatMap { URL(string: $0) }
            guard let parsed, NetworkSecurity.hasWebScheme(parsed) else { return nil }
            resolvedURLString = urlString
        }

        if let mem = memoryCache.object(forKey: memoryKey as NSString) {
            return mem
        }

        if resolvedURLString.hasPrefix("file://"), let fileURL = URL(string: resolvedURLString) {
            let decoded = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let data = try? Data(contentsOf: fileURL) else { return nil }
                return Self.decodedImage(from: data, maxPixelSize: maxPixelSize, maxPixelWidth: maxPixelWidth)
            }.value
            if let decoded {
                storeInMemory(decoded, baseKey: baseKey, memoryKey: memoryKey)
                return decoded
            }
        }

        let diskFile = diskURL(for: baseKey)
        if let decoded = await Task.detached(priority: .utility, operation: { () -> UIImage? in
            guard let data = try? Data(contentsOf: diskFile) else { return nil }
            return Self.decodedImage(from: data, maxPixelSize: maxPixelSize, maxPixelWidth: maxPixelWidth)
        }).value {
            guard !Task.isCancelled else { return nil }
            storeInMemory(decoded, baseKey: baseKey, memoryKey: memoryKey)
            return decoded
        }

        if let existing = inFlight[memoryKey] {
            return await existing.value
        }

        let diskDirURL = diskDir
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
                guard !Task.isCancelled else { return nil }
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
            guard let data = fetchedData else { return nil }
            let decoded = await Task.detached(priority: .userInitiated) {
                Self.decodedImage(from: data, maxPixelSize: maxPixelSize, maxPixelWidth: maxPixelWidth)
            }.value
            guard let img = decoded else { return nil }
            storeInMemory(img, baseKey: baseKey, memoryKey: memoryKey)
            let diskURL = diskFile
            diskQueue.async {
                guard data.count <= Self.maxDiskCacheBytes else { return }
                try? data.write(to: diskURL, options: .atomic)
                Self.trimDiskCache(at: diskDirURL, maxBytes: Self.maxDiskCacheBytes)
            }
            return img
        }

        inFlight[memoryKey] = task
        let result = await task.value
        inFlight.removeValue(forKey: memoryKey)
        return result
    }

    /// Loads a reader page (checking offline downloads and local archives first).
    public func image(for page: MangaPage, chapter: Chapter, maxPixelWidth: Int? = nil) async -> UIImage? {
        guard !Task.isCancelled else { return nil }
        if let localURL = DownloadManager.shared.localPageURL(
            sourceId: chapter.sourceId,
            mangaId: chapter.mangaId,
            chapterId: chapter.id,
            index: page.index
        ) {
            let decoded = await Task.detached(priority: .userInitiated) { () -> UIImage? in
                guard let data = try? Data(contentsOf: localURL) else { return nil }
                return Self.decodedImage(from: data, maxPixelWidth: maxPixelWidth)
            }.value
            if let decoded { return decoded }
        }
        return await loadImage(
            urlString: page.imageURL,
            sourceId: chapter.sourceId,
            headers: page.headers,
            maxPixelWidth: maxPixelWidth
        )
    }

    public func prefetch(pages: [MangaPage], startingAt index: Int, chapter: Chapter, count: Int = 4) {
        prefetchTasks.forEach { $0.cancel() }
        prefetchTasks.removeAll()
        let upper = min(pages.count, index + count + 1)
        guard index + 1 < upper else { return }
        for i in (index + 1)..<upper {
            let page = pages[i]
            let task = Task { [weak self] in
                guard !Task.isCancelled else { return }
                _ = await self?.image(for: page, chapter: chapter)
            }
            prefetchTasks.append(task)
        }
    }

    public func clearDiskCache() {
        prefetchTasks.forEach { $0.cancel() }
        prefetchTasks.removeAll()
        memoryCache.removeAllObjects()
        memoryVariants.removeAll()
        try? FileManager.default.removeItem(at: diskDir)
        try? FileManager.default.createDirectory(at: diskDir, withIntermediateDirectories: true)
    }

    private func storeInMemory(_ image: UIImage, baseKey: String, memoryKey: String) {
        memoryCache.setObject(image, forKey: memoryKey as NSString, cost: Self.decodedCost(of: image))
        if memoryKey != baseKey {
            memoryVariants[baseKey, default: []].insert(memoryKey)
        }
    }

    nonisolated private static func variantSuffix(maxPixelSize: Int?, maxPixelWidth: Int?) -> String {
        var parts: [String] = []
        if let maxPixelSize, maxPixelSize > 0 { parts.append("px:\(maxPixelSize)") }
        if let maxPixelWidth, maxPixelWidth > 0 { parts.append("pw:\(maxPixelWidth)") }
        return parts.joined(separator: "|")
    }

    private func makeCacheKey(urlString: String, sourceId: String?, headers: [String: String]?) -> String {
        var key = "\(sourceId ?? "any")::\(urlString)"
        if let headers, !headers.isEmpty {
            let normalizedHeaders = headers
                .map { "\($0.key.lowercased())=\($0.value)" }
                .sorted()
                .joined(separator: "&")
            key += "::h:\(normalizedHeaders)"
        }
        let parsedURL = URL(string: urlString)
            ?? urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed).flatMap { URL(string: $0) }
        if let parsedURL, parsedURL.scheme != nil,
           let cookies = HTTPCookieStorage.shared.cookies(for: parsedURL), !cookies.isEmpty {
            let cookieKey = cookies
                .map { "\($0.name)=\($0.value)" }
                .sorted()
                .joined(separator: ";")
            key += "::c:\(cookieKey)"
        }
        return key
    }

    nonisolated private static func decodedImage(from data: Data, maxPixelSize: Int? = nil, maxPixelWidth: Int? = nil) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = (properties[kCGImagePropertyPixelWidth] as? NSNumber)?.doubleValue,
              let height = (properties[kCGImagePropertyPixelHeight] as? NSNumber)?.doubleValue,
              width > 0, height > 0 else {
            return UIImage(data: data)
        }
        let maxDimension = max(width, height)
        var scale = max(1.0,
                        maxDimension / maxDecodedDimension,
                        sqrt((width * height) / maxDecodedPixels))
        if let maxPixelSize, maxPixelSize > 0 {
            scale = max(scale, maxDimension / Double(maxPixelSize))
        }
        if let maxPixelWidth, maxPixelWidth > 0 {
            scale = max(scale, width / Double(maxPixelWidth))
        }
        let targetMaxPixelSize = max(1, Int((maxDimension / scale).rounded()))
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: targetMaxPixelSize
        ]
        if let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) {
            return UIImage(cgImage: cgImage)
        }
        return UIImage(data: data)
    }

    nonisolated private static func trimDiskCache(at dir: URL, maxBytes: Int) {
        let resourceKeys: Set<URLResourceKey> = [.contentModificationDateKey, .fileSizeKey]
        guard let files = try? FileManager.default.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: Array(resourceKeys),
            options: [.skipsHiddenFiles]
        ) else { return }
        var entries: [(url: URL, size: Int, date: Date)] = files.compactMap { url in
            guard let values = try? url.resourceValues(forKeys: resourceKeys),
                  let size = values.fileSize else { return nil }
            return (url, size, values.contentModificationDate ?? .distantPast)
        }
        var totalBytes = entries.reduce(0) { $0 + $1.size }
        guard totalBytes > maxBytes else { return }
        entries.sort { $0.date < $1.date }
        for entry in entries {
            if totalBytes <= maxBytes { break }
            try? FileManager.default.removeItem(at: entry.url)
            totalBytes -= entry.size
        }
    }

    nonisolated private static func decodedCost(of image: UIImage) -> Int {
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
            let serverHost = URL(string: SuwayomiClient.shared.normalizedBaseURL)?.host?.lowercased()
            if let serverHost, imageURL.host?.lowercased() == serverHost {
                return SuwayomiClient.shared.authHeaders()
            }
            return [:]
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
