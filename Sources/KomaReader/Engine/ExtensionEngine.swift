import Foundation
import JavaScriptCore
import SwiftSoup

public enum ExtensionError: LocalizedError {
    case sourceNotFound(String)
    case invalidScript(String)
    case jsException(String)
    case invalidResponse(String)
    case networkFailure(String)
    case timeout(String)

    public var errorDescription: String? {
        switch self {
        case .sourceNotFound(let id):
            return "Extension '\(id)' not found."
        case .invalidScript(let msg):
            return "Invalid extension script: \(msg)"
        case .jsException(let msg):
            return "Extension JS error: \(msg)"
        case .invalidResponse(let msg):
            return "Invalid extension output: \(msg)"
        case .networkFailure(let msg):
            return msg
        case .timeout(let msg):
            return "Extension timed out: \(msg)"
        }
    }
}

public enum RepoInstallOutcome: Sendable {
    case installedJS(repoName: String, count: Int)
    case tachiyomiRepo(repoURL: String, entries: [TachiyomiRepoExtension], matchedBuiltIns: [ExtensionSource])
}

private final class ContextState: @unchecked Sendable {
    let context: JSContext
    /// Serializes access to the non-thread-safe JSContext.
    let executionQueue: DispatchQueue
    /// Guards only short-lived shared fields such as `lastError`; never held across blocking I/O.
    let lock = NSLock()
    var lastError: String?

    init(context: JSContext, sourceId: String) {
        self.context = context
        self.executionQueue = DispatchQueue(label: "com.komareader.jscontext.\(sourceId)")
    }

    func setLastError(_ message: String?) {
        lock.lock()
        lastError = message
        lock.unlock()
    }

    func currentLastError() -> String? {
        lock.lock()
        defer { lock.unlock() }
        return lastError
    }
}

private final class ResumeBox: @unchecked Sendable {
    private let lock = NSLock()
    private var resumed = false
    private let continuation: CheckedContinuation<String, any Error>

    init(_ continuation: CheckedContinuation<String, any Error>) {
        self.continuation = continuation
    }

    func resume(_ result: Result<String, any Error>) {
        lock.lock()
        if resumed {
            lock.unlock()
            return
        }
        resumed = true
        lock.unlock()
        continuation.resume(with: result)
    }
}

/// Sendable values accepted by JavaScriptCore. Convert to `Any` only on the locked JS queue.
private enum JSArgument: Sendable {
    case string(String)
    case integer(Int)

    var foundationValue: Any {
        switch self {
        case .string(let value): return value
        case .integer(let value): return value
        }
    }
}

/// Executes standalone `.js` manga source extensions inside a sandboxed `JavaScriptCore` runtime
/// AND routes `suwayomi::*` sources to `SuwayomiClient`.
public actor ExtensionEngine {
    public static let shared = ExtensionEngine()

    /// Extension IDs become script filenames and storage prefixes, so keep them path-safe.
    public static func isValidSourceId(_ id: String) -> Bool {
        guard !id.isEmpty, id.count <= 128, !id.contains("..") else { return false }
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._-@")
        guard let first = id.unicodeScalars.first else { return false }
        guard first.value < 0x80, CharacterSet.alphanumerics.contains(first) else { return false }
        return id.unicodeScalars.allSatisfy { allowed.contains($0) }
    }

    private var states: [String: ContextState] = [:]
    private let session: URLSession
    private let workQueue: OperationQueue = {
        let q = OperationQueue()
        q.name = "com.komareader.jsengine"
        q.qualityOfService = .userInitiated
        q.maxConcurrentOperationCount = 6
        return q
    }()
    
    /// In-memory cache for filter suggestions to improve typing responsiveness
    /// Caches results per (sourceId, kind, query) for ~30 seconds
    private var suggestionCache: [String: (suggestions: [FilterSuggestion], timestamp: Date)] = [:]
    private let suggestionCacheTTL: TimeInterval = 30.0

    private init() {
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = .shared
        config.timeoutIntervalForRequest = 25
        config.httpAdditionalHeaders = [
            "User-Agent": WebViewSolver.defaultUserAgent,
            "Accept": "text/html,application/xhtml+xml,application/xml,application/json;q=0.9,*/*;q=0.8",
            "Accept-Language": "en-US,en;q=0.9"
        ]
        self.session = URLSession(configuration: config)
    }

    public func register(source: ExtensionSource) throws {
        guard Self.isValidSourceId(source.id) else {
            throw ExtensionError.invalidScript("Invalid extension id '\(source.id)'")
        }
        guard let ctx = JSContext() else {
            throw ExtensionError.invalidScript("Unable to allocate JSContext")
        }
        let state = ContextState(context: ctx, sourceId: source.id)

        ctx.exceptionHandler = { [weak state] context, exception in
            let msg = exception?.toString() ?? "Unknown JS error"
            let line = exception?.objectForKeyedSubscript("line")?.toString() ?? "?"
            context?.exception = exception
            state?.setLastError("JS error: \(msg) (line \(line))")
            print("[KomaJS:\(source.id)] Exception: \(msg) @ line \(line)")
        }

        injectBridges(into: state, sourceId: source.id)
        ctx.evaluateScript(Self.jsPolyfills)
        ctx.evaluateScript(source.script)

        if let exception = ctx.exception {
            throw ExtensionError.jsException(exception.toString() ?? "Unknown script load error")
        }

        states[source.id] = state
    }

    public func unregister(sourceId: String) {
        states.removeValue(forKey: sourceId)
    }

    // MARK: - Public Extension API

    public func getFilterSchema(sourceId: String) async -> ExtensionFilterSchema {
        if sourceId.hasPrefix(SuwayomiClient.sourcePrefix) {
            return ExtensionFilterSchema()
        }
        do {
            let raw = try await callJSONFunction(sourceId: sourceId, name: "getFilterSchema", args: [])
            return (try? JSONDecoder().decode(ExtensionFilterSchema.self, from: Data(raw.utf8))) ?? ExtensionFilterSchema()
        } catch {
            return ExtensionFilterSchema()
        }
    }

    public func getPopular(sourceId: String, page: Int = 1) async throws -> [Manga] {
        if let rawId = suwayomiRawId(sourceId) {
            return try await SuwayomiClient.shared.fetchSourceManga(rawSourceId: rawId, type: "POPULAR", page: page)
        }
        let raw = try await callJSONFunction(sourceId: sourceId, name: "getPopular", args: [.integer(page)])
        return try await decodeMangaList(raw, sourceId: sourceId)
    }

    public func getLatest(sourceId: String, page: Int = 1) async throws -> [Manga] {
        if let rawId = suwayomiRawId(sourceId) {
            return try await SuwayomiClient.shared.fetchSourceManga(rawSourceId: rawId, type: "LATEST", page: page)
        }
        let raw = try await callJSONFunction(sourceId: sourceId, name: "getLatest", args: [.integer(page)])
        return try await decodeMangaList(raw, sourceId: sourceId)
    }

    public func getFiltered(sourceId: String, filters: FilterSelection, page: Int = 1) async throws -> [Manga] {
        if suwayomiRawId(sourceId) != nil {
            if filters.sort == "Latest" {
                return try await getLatest(sourceId: sourceId, page: page)
            }
            return try await getPopular(sourceId: sourceId, page: page)
        }
        let filterData = try JSONEncoder().encode(filters)
        let filterJSON = String(data: filterData, encoding: .utf8) ?? "{}"
        if await hasJSFunction(sourceId: sourceId, name: "getFiltered") {
            let raw = try await callJSONFunction(sourceId: sourceId, name: "getFiltered", args: [.string(filterJSON), .integer(page)])
            return try await decodeMangaList(raw, sourceId: sourceId)
        }
        if filters.sort == "Latest" {
            return try await getLatest(sourceId: sourceId, page: page)
        }
        return try await getPopular(sourceId: sourceId, page: page)
    }

    public func search(sourceId: String, query: String, page: Int = 1, filters: FilterSelection? = nil) async throws -> [Manga] {
        if let rawId = suwayomiRawId(sourceId) {
            return try await SuwayomiClient.shared.fetchSourceManga(rawSourceId: rawId, type: "SEARCH", page: page, query: query)
        }
        var args: [JSArgument] = [.string(query), .integer(page)]
        if let filters, let data = try? JSONEncoder().encode(filters), let json = String(data: data, encoding: .utf8) {
            args.append(.string(json))
        }
        let raw = try await callJSONFunction(sourceId: sourceId, name: "search", args: args)
        return try await decodeMangaList(raw, sourceId: sourceId)
    }

    /// Get suggestions for filter options, using cache and falling back to site API
    /// Cached for suggestionCacheTTL seconds to improve typing responsiveness
    public func getSuggestions(sourceId: String, kind: String, query: String) async -> [FilterSuggestion] {
        let cacheKey = "\(sourceId)::\(kind)::\(query.lowercased())"
        
        // Check cache first
        if let cached = suggestionCache[cacheKey],
           Date().timeIntervalSince(cached.timestamp) < suggestionCacheTTL {
            return cached.suggestions
        }
        
        // Try JS-based autocomplete if available
        if await hasJSFunction(sourceId: sourceId, name: "suggestFilterOptions") {
            do {
                let raw = try await callJSONFunction(sourceId: sourceId, name: "suggestFilterOptions", args: [.string(kind), .string(query)])
                if let suggestions = try? JSONDecoder().decode([FilterSuggestion].self, from: Data(raw.utf8)) {
                    cacheSuggestions(suggestions, for: cacheKey)
                    return suggestions
                }
            } catch {
                // Fall through to local matching.
            }
        }
        
        // No suggestions available
        return []
    }

    private func cacheSuggestions(_ suggestions: [FilterSuggestion], for key: String) {
        while suggestionCache[key] == nil && suggestionCache.count >= 300 {
            guard let oldestKey = suggestionCache.min(by: { $0.value.timestamp < $1.value.timestamp })?.key else {
                break
            }
            suggestionCache.removeValue(forKey: oldestKey)
        }
        suggestionCache[key] = (suggestions, Date())
    }

    /// Suggests filter options based on live site autocomplete or local fuzzy matching
    /// Returns suggestions for tags, artists, groups, genres, or themes
    public func suggestFilterOptions(sourceId: String, kind: String, query: String) async -> [FilterSuggestion] {
        // Try to get from cache or from site
        let results = await getSuggestions(sourceId: sourceId, kind: kind, query: query)
        
        // If no suggestions from site, try local fuzzy matching
        if results.isEmpty {
            return await fuzzyMatchSuggestions(sourceId: sourceId, kind: kind, query: query)
        }
        
        // Return every live suggestion to the picker, but persist only learnable ones
        // (nil count or count > LibraryStore.minTagCount). Rare suggestions are transient.
        var tags: [String] = []
        var genres: [String] = []
        var themes: [String] = []
        var artists: [String] = []
        var groups: [String] = []
        var parodies: [String] = []
        var counts: [String: Int] = [:]
        for suggestion in results {
            let cleaned = Self.stripTrailingTagCount(suggestion.name)
            guard !cleaned.isEmpty else { continue }
            guard LibraryStore.shouldLearnFilter(count: suggestion.count) else { continue }
            let bucket = (suggestion.kind.isEmpty ? kind : suggestion.kind).lowercased()
            switch bucket {
            case "tag", "tags":
                tags.append(cleaned)
            case "genre", "genres":
                genres.append(cleaned)
            case "theme", "themes":
                themes.append(cleaned)
            case "artist", "artists":
                artists.append(cleaned)
            case "group", "groups":
                groups.append(cleaned)
            case "parody", "parodies":
                parodies.append(cleaned)
            default:
                continue
            }
            if let count = suggestion.count {
                counts[cleaned.lowercased()] = count
                counts[suggestion.name.lowercased()] = count
            }
        }
        if !tags.isEmpty || !genres.isEmpty || !themes.isEmpty || !artists.isEmpty || !groups.isEmpty || !parodies.isEmpty {
            await LibraryStore.shared.recordLearnedFilters(
                sourceId: sourceId,
                tags: LibraryStore.mergedCaseInsensitive([], tags),
                genres: LibraryStore.mergedCaseInsensitive([], genres),
                themes: LibraryStore.mergedCaseInsensitive([], themes),
                artists: LibraryStore.mergedCaseInsensitive([], artists),
                groups: LibraryStore.mergedCaseInsensitive([], groups),
                parodies: LibraryStore.mergedCaseInsensitive([], parodies),
                counts: counts
            )
        }
        return results
    }

    /// Performs fuzzy matching for filter suggestions when site doesn't provide autocomplete
    public func fuzzyMatchSuggestions(sourceId: String, kind: String, query: String) async -> [FilterSuggestion] {
        let schema = await getFilterSchema(sourceId: sourceId)
        let candidates: [String]

        switch kind {
        case "tag":
            candidates = schema.tags ?? []
        case "artist":
            candidates = schema.artists ?? []
        case "group":
            candidates = schema.groups ?? []
        case "genre":
            candidates = schema.genres ?? []
        case "theme":
            candidates = schema.themes ?? []
        case "parody", "parodies":
            candidates = schema.parodies ?? []
        case "type":
            candidates = schema.types ?? []
        default:
            return []
        }

        let normalizedQuery = Self.normalizeSuggestionText(query)
        guard !normalizedQuery.isEmpty else { return [] }
        let queryCount = normalizedQuery.count
        let maxDistance: Int
        switch queryCount {
        case 0...2: maxDistance = 0
        case 3...5: maxDistance = 1
        case 6...9: maxDistance = 2
        default: maxDistance = 3
        }

        struct ScoredMatch {
            let display: String
            let normalized: String
            let rank: Int
            let distance: Int
            let isFuzzy: Bool
        }

        var matches: [ScoredMatch] = []
        var seenNormalized = Set<String>()
        for candidate in candidates {
            let normalized = Self.normalizeSuggestionText(candidate)
            guard !normalized.isEmpty, seenNormalized.insert(normalized).inserted else { continue }

            if normalized.hasPrefix(normalizedQuery) {
                matches.append(ScoredMatch(display: candidate, normalized: normalized, rank: 0, distance: 0, isFuzzy: false))
            } else if normalized.contains(normalizedQuery) {
                matches.append(ScoredMatch(display: candidate, normalized: normalized, rank: 1, distance: 0, isFuzzy: false))
            } else if maxDistance > 0,
                      let distance = Self.boundedLevenshtein(normalizedQuery, normalized, maxDistance: maxDistance) {
                matches.append(ScoredMatch(display: candidate, normalized: normalized, rank: 2, distance: distance, isFuzzy: true))
            }
        }

        matches.sort { lhs, rhs in
            if lhs.rank != rhs.rank { return lhs.rank < rhs.rank }
            if lhs.distance != rhs.distance { return lhs.distance < rhs.distance }
            if lhs.normalized.count != rhs.normalized.count { return lhs.normalized.count < rhs.normalized.count }
            if lhs.normalized != rhs.normalized { return lhs.normalized < rhs.normalized }
            return lhs.display < rhs.display
        }

        return matches.prefix(20).map { item in
            FilterSuggestion(
                name: item.display,
                slug: item.normalized.replacingOccurrences(of: " ", with: "-"),
                kind: kind,
                count: nil,
                isFuzzyMatch: item.isFuzzy
            )
        }
    }

    private static func normalizeSuggestionText(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: .current)
        return folded
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Bounded Levenshtein distance: returns nil once the distance exceeds `maxDistance`.
    private static func boundedLevenshtein(_ lhs: String, _ rhs: String, maxDistance: Int) -> Int? {
        let a = Array(lhs)
        let b = Array(rhs)
        let n = a.count
        let m = b.count
        if abs(n - m) > maxDistance { return nil }
        if n == 0 { return m <= maxDistance ? m : nil }
        if m == 0 { return n <= maxDistance ? n : nil }

        var previous = Array(0...m)
        var current = [Int](repeating: 0, count: m + 1)
        for i in 1...n {
            current[0] = i
            var rowMinimum = i
            for j in 1...m {
                let substitutionCost = a[i - 1] == b[j - 1] ? 0 : 1
                let value = min(
                    previous[j] + 1,
                    current[j - 1] + 1,
                    previous[j - 1] + substitutionCost
                )
                current[j] = value
                if value < rowMinimum { rowMinimum = value }
            }
            if rowMinimum > maxDistance { return nil }
            swap(&previous, &current)
        }
        let distance = previous[m]
        return distance <= maxDistance ? distance : nil
    }

    /// Strips trailing tag/vote counts like "(1,234)", "12K", or "1234" while
    /// preserving trailing title digits such as "Persona 5".
    private static func stripTrailingTagCount(_ raw: String) -> String {
        raw.replacingOccurrences(
            of: #"\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]|\d[\d,.]*\d)\s*$"#,
            with: "",
            options: .regularExpression
        ).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private struct JSTagDirectoryEntry: Decodable {
        let name: String
        let count: Int?

        enum CodingKeys: String, CodingKey { case name, tag, count }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            let primaryName = try c.decodeIfPresent(String.self, forKey: .name)
            let fallbackName = try c.decodeIfPresent(String.self, forKey: .tag)
            guard let name = primaryName ?? fallbackName else {
                throw DecodingError.keyNotFound(
                    CodingKeys.name,
                    .init(codingPath: decoder.codingPath, debugDescription: "Missing tag name")
                )
            }
            self.name = name
            if let intCount = try? c.decode(Int.self, forKey: .count) {
                self.count = intCount
            } else if let doubleCount = try? c.decode(Double.self, forKey: .count) {
                self.count = Int(doubleCount)
            } else if let stringCount = try? c.decode(String.self, forKey: .count) {
                self.count = Self.parseCount(stringCount)
            } else {
                self.count = nil
            }
        }

        private static func parseCount(_ raw: String) -> Int? {
            let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: ",", with: "")
                .uppercased()
            guard !normalized.isEmpty else { return nil }
            var multiplier = 1.0
            var numberPart = normalized
            if normalized.hasSuffix("K") {
                multiplier = 1_000
                numberPart = String(normalized.dropLast())
            } else if normalized.hasSuffix("M") {
                multiplier = 1_000_000
                numberPart = String(normalized.dropLast())
            }
            guard let value = Double(numberPart) else { return nil }
            return Int(value * multiplier)
        }
    }

    public func getMangaDetails(sourceId: String, mangaId: String) async throws -> Manga {
        if let rawId = suwayomiRawId(sourceId) {
            return try await SuwayomiClient.shared.fetchMangaDetails(rawSourceId: rawId, mangaId: mangaId)
        }
        let raw = try await callJSONFunction(sourceId: sourceId, name: "getMangaDetails", args: [.string(mangaId)])
        struct JSMangaDetail: Decodable {
            let id: String
            let title: String
            let coverURL: String?
            let author: String?
            let status: String?
            let summary: String?
            let genres: [String]?
            let tags: [String]?
            let themes: [String]?
            let artists: [String]?
            let groups: [String]?
            let parodies: [String]?
        }
        let dto = try JSONDecoder().decode(JSMangaDetail.self, from: Data(raw.utf8))
        let stripCount: (String) -> String = { rawTag in
            Self.stripTrailingTagCount(rawTag)
        }
        let cleanGenres = (dto.genres ?? []).map(stripCount).filter { !$0.isEmpty }
        let cleanTags = (dto.tags ?? []).map(stripCount).filter { !$0.isEmpty }
        let cleanThemes = (dto.themes ?? []).map(stripCount).filter { !$0.isEmpty }
        let cleanArtists = ((dto.artists ?? []) + (dto.author.map { [$0] } ?? [])).map(stripCount).filter { !$0.isEmpty }
        let cleanGroups = (dto.groups ?? []).map(stripCount).filter { !$0.isEmpty }
        let cleanParodies = (dto.parodies ?? []).map(stripCount).filter { !$0.isEmpty }
        var mergedLabels: [String] = []
        var seenLabels = Set<String>()
        for label in cleanGenres + cleanTags + cleanThemes {
            let key = label.lowercased()
            if seenLabels.insert(key).inserted {
                mergedLabels.append(label)
            }
        }
        let manga = Manga(
            id: dto.id,
            sourceId: sourceId,
            title: dto.title,
            coverURL: dto.coverURL,
            author: dto.author ?? cleanArtists.first,
            status: dto.status,
            summary: dto.summary,
            genres: mergedLabels,
            themes: cleanThemes,
            tags: cleanTags,
            artists: cleanArtists,
            groups: cleanGroups,
            parodies: cleanParodies
        )
        // Passively learn tags/genres/themes/artists/groups/parodies from every opened manga
        await LibraryStore.shared.recordLearnedFilters(
            sourceId: sourceId,
            tags: cleanTags.isEmpty ? cleanGenres : cleanTags,
            genres: cleanGenres,
            themes: cleanThemes,
            artists: cleanArtists,
            groups: cleanGroups,
            parodies: cleanParodies
        )
        return manga
    }

    /// Per-source Popular directory sync TTL (7 days).
    public static let directorySyncTTL: TimeInterval = 7 * 24 * 60 * 60

    /// TTL-gated Popular directory sync entry point. Delegates to `fetchTagDirectory`.
    public func harvestFilterOptions(sourceId: String) async -> [String] {
        await fetchTagDirectory(sourceId: sourceId, page: 1)
    }

    /// Fetches a live `/tags` directory from extensions that implement `fetchTagDirectory(page)`
    /// and merges the discovered tags into the persistent learned filters store.
    /// Accepts legacy `[String]` and `{name, count}` objects; count-filtered pages paginate
    /// until an entry at or below `LibraryStore.minTagCount` is seen. Skips network work when
    /// this source was synced within the 7-day directory TTL.
    public func fetchTagDirectory(sourceId: String, page: Int = 1, maxPages: Int = 10) async -> [String] {
        guard await hasJSFunction(sourceId: sourceId, name: "fetchTagDirectory") else {
            return []
        }
        if let lastSync = await LibraryStore.shared.directorySyncDate(for: sourceId),
           Date().timeIntervalSince(lastSync) < Self.directorySyncTTL {
            return await LibraryStore.shared.learnedTags(for: sourceId)
        }
        var collected: [String] = []
        var counts: [String: Int] = [:]
        var currentPage = max(1, page)
        let pageLimit = max(1, maxPages)
        var pagesFetched = 0
        var didFetchDirectory = false
        while pagesFetched < pageLimit {
            pagesFetched += 1
            guard let raw = try? await callJSONFunction(sourceId: sourceId, name: "fetchTagDirectory", args: [.integer(currentPage)]),
                  !raw.isEmpty else {
                break
            }
            let data = Data(raw.utf8)
            let entries: [(name: String, count: Int?)]
            var isLegacy = false
            if let strings = try? JSONDecoder().decode([String].self, from: data) {
                isLegacy = true
                entries = strings.map { (name: $0, count: Optional<Int>.none) }
            } else if let objects = try? JSONDecoder().decode([JSTagDirectoryEntry].self, from: data) {
                entries = objects.map { (name: $0.name, count: $0.count) }
            } else {
                break
            }
            guard !entries.isEmpty else { break }
            didFetchDirectory = true
            var hasCounts = false
            var reachedThreshold = false
            for entry in entries {
                if let count = entry.count {
                    hasCounts = true
                    if count <= LibraryStore.minTagCount {
                        reachedThreshold = true
                        break
                    }
                }
                let cleaned = Self.stripTrailingTagCount(entry.name)
                if !cleaned.isEmpty {
                    collected.append(cleaned)
                    if let count = entry.count {
                        counts[cleaned.lowercased()] = count
                        counts[entry.name.lowercased()] = count
                    }
                }
            }
            if isLegacy || !hasCounts || reachedThreshold { break }
            currentPage += 1
        }
        guard didFetchDirectory else { return [] }
        let unique = LibraryStore.mergedCaseInsensitive([], collected)
        if !unique.isEmpty {
            await LibraryStore.shared.recordLearnedFilters(sourceId: sourceId, tags: unique, counts: counts)
        }
        await LibraryStore.shared.markDirectorySynced(sourceId: sourceId)
        return unique
    }

    public func getChapters(sourceId: String, mangaId: String) async throws -> [Chapter] {
        if let rawId = suwayomiRawId(sourceId) {
            return try await SuwayomiClient.shared.fetchChapters(rawSourceId: rawId, mangaId: mangaId).sortedForReading()
        }
        let raw = try await callJSONFunction(sourceId: sourceId, name: "getChapters", args: [.string(mangaId)])
        struct JSChapter: Decodable {
            let id: String
            let title: String
            let chapterNumber: Double
            let scanlator: String?
            let uploadedAt: String?
        }
        let items = try JSONDecoder().decode([JSChapter].self, from: Data(raw.utf8))
        let groupRegex = try? NSRegularExpression(pattern: #"(?im)^\s*Group:\s*(.+?)\s*$"#)
        let learnedGroups = items.compactMap { item -> String? in
            guard let scanlator = item.scanlator,
                  let match = groupRegex?.firstMatch(
                    in: scanlator,
                    range: NSRange(scanlator.startIndex..., in: scanlator)
                  ),
                  let range = Range(match.range(at: 1), in: scanlator) else {
                return nil
            }
            let group = scanlator[range].trimmingCharacters(in: .whitespacesAndNewlines)
            return group.isEmpty ? nil : group
        }
        await LibraryStore.shared.recordLearnedFilters(sourceId: sourceId, groups: learnedGroups)

        return items.map {
            Chapter(
                id: $0.id,
                mangaId: mangaId,
                sourceId: sourceId,
                title: $0.title,
                chapterNumber: $0.chapterNumber,
                scanlator: $0.scanlator,
                uploadedAt: $0.uploadedAt
            )
        }.sortedForReading()
    }

    public func getPages(sourceId: String, chapterId: String) async throws -> [MangaPage] {
        if suwayomiRawId(sourceId) != nil {
            return try await SuwayomiClient.shared.fetchChapterPages(chapterId: chapterId)
        }
        let raw = try await callJSONFunction(sourceId: sourceId, name: "getPages", args: [.string(chapterId)])
        struct JSPage: Decodable {
            let index: Int
            let imageURL: String
            let headers: [String: String]?
        }
        let items = try JSONDecoder().decode([JSPage].self, from: Data(raw.utf8))
        return items.map { MangaPage(index: $0.index, imageURL: $0.imageURL, headers: $0.headers) }
    }

    // MARK: - End-to-End Health Check

    public func testExtensionEndToEnd(source: ExtensionSource) async -> ExtensionHealthReport {
        let start = Date()
        var popOK = false
        var detOK = false
        var chOK = false
        var pgOK = false
        var sampleTitle: String?
        var errMsg: String?

        do {
            let items = try await getPopular(sourceId: source.id, page: 1)
            popOK = !items.isEmpty
            for candidate in items.prefix(3) {
                sampleTitle = candidate.title
                let detail = try await getMangaDetails(sourceId: source.id, mangaId: candidate.id)
                detOK = !detail.title.isEmpty
                let chs = try await getChapters(sourceId: source.id, mangaId: candidate.id)
                if !chs.isEmpty {
                    chOK = true
                    if let firstCh = chs.first {
                        let pgs = try await getPages(sourceId: source.id, chapterId: firstCh.id)
                        if !pgs.isEmpty {
                            pgOK = true
                            break
                        }
                    }
                }
            }
        } catch {
            errMsg = error.localizedDescription
        }

        let ms = Int(Date().timeIntervalSince(start) * 1000)
        return ExtensionHealthReport(
            id: source.id,
            name: source.name,
            popularOK: popOK,
            detailsOK: detOK,
            chaptersOK: chOK,
            pagesOK: pgOK,
            latencyMs: ms,
            sampleTitle: sampleTitle,
            error: errMsg
        )
    }

    // MARK: - Smart Repo Installer

    public func installFromRepoURL(_ rawURL: URL) async throws -> RepoInstallOutcome {
        let url = Self.normalizeGitHubRepoURL(rawURL)
        guard NetworkSecurity.isSecureRemoteURL(url) else {
            throw ExtensionError.invalidScript("Repository URL must use HTTPS: \(url.absoluteString)")
        }

        // 1. Direct single .js extension file (parses // @id, // @name, // @version, // @baseURL, // @nsfw, // @iconURL)
        if url.pathExtension.lowercased() == "js" {
            let (data, response) = try await session.data(from: url)
            try validateHTTP(response, url: url)
            guard let script = String(data: data, encoding: .utf8), !script.isEmpty else {
                throw ExtensionError.invalidScript("Empty or non-UTF8 .js script")
            }
            let meta = Self.parseJSMetadata(from: script)
            let fileName = url.deletingPathExtension().lastPathComponent
            let safeFileName = fileName.lowercased()
                .replacingOccurrences(of: "[^a-z0-9._-]", with: "-", options: .regularExpression)
            let fallbackId = safeFileName.isEmpty ? "custom.extension" : "custom.\(safeFileName)"
            let source = ExtensionSource(
                id: meta["id"] ?? fallbackId,
                name: meta["name"] ?? fileName,
                version: meta["version"] ?? "1.0.0",
                language: meta["language"] ?? meta["lang"] ?? "en",
                baseURL: meta["baseURL"] ?? meta["baseUrl"] ?? "\(url.scheme ?? "https")://\(url.host ?? "")",
                script: script,
                iconURL: meta["iconURL"] ?? meta["icon"],
                isEnabled: true,
                isBuiltIn: false,
                isNSFW: (meta["nsfw"] ?? "false").lowercased() == "true"
            )
            try await LibraryStore.shared.addOrUpdateSource(source)
            return .installedJS(repoName: source.name, count: 1)
        }

        let (fetchedData, fetchedResponse) = try await session.data(from: url)
        var data = fetchedData
        var response = fetchedResponse
        var resolvedURL = url

        // If index.pb returns 404, fall back to index.min.json; if index.min.json returns 404, fall back to index.pb!
        if let http = response as? HTTPURLResponse, http.statusCode == 404 {
            let lowerPath = url.path.lowercased()
            let fallbackName: String? = lowerPath.hasSuffix(".pb") ? "index.min.json" : (lowerPath.hasSuffix("index.min.json") ? "index.pb" : nil)
            if let fallbackName {
                let fallbackURL = url.deletingLastPathComponent().appendingPathComponent(fallbackName)
                let (fbData, fbResp) = try await session.data(from: fallbackURL)
                try validateHTTP(fbResp, url: fallbackURL)
                data = fbData
                response = fbResp
                resolvedURL = fallbackURL
            } else {
                try validateHTTP(response, url: url)
            }
        } else {
            try validateHTTP(response, url: url)
        }

        // 2. Standard KomaJS RepoManifest { "name": "...", "sources": [...] }
        if let manifest = try? JSONDecoder().decode(RepoManifest.self, from: data) {
            var count = 0
            for entry in manifest.sources {
                let source = try await installSource(from: entry)
                try await LibraryStore.shared.addOrUpdateSource(source)
                count += 1
            }
            return .installedJS(repoName: manifest.name, count: count)
        }

        // 3. Array of KomaJS RepoSourceEntry
        if let entries = try? JSONDecoder().decode([RepoSourceEntry].self, from: data) {
            var count = 0
            for entry in entries {
                let source = try await installSource(from: entry)
                try await LibraryStore.shared.addOrUpdateSource(source)
                count += 1
            }
            return .installedJS(repoName: url.host ?? "Custom Repo", count: count)
        }

        // 4. Tachiyomi / Keiyoushi / Yuzono .pb repo (check URL path, final URL, or gzip magic bytes 0x1f 0x8b)
        let isGzipPB = data.count >= 2 && data[data.startIndex] == 0x1f && data[data.startIndex + 1] == 0x8b
        let isPBPath = resolvedURL.path.lowercased().hasSuffix(".pb") || (response.url?.path.lowercased().hasSuffix(".pb") == true)
        if isPBPath || isGzipPB {
            // Try fetching sibling index.min.json so we can show real extension entries if available
            let siblingJSON = resolvedURL.deletingLastPathComponent().appendingPathComponent("index.min.json")
            if let (jsonData, jsonResp) = try? await session.data(from: siblingJSON),
               let http = jsonResp as? HTTPURLResponse, (200..<300).contains(http.statusCode),
               let parsed = parseTachiyomiEntries(from: jsonData, repoBaseURL: resolvedURL.deletingLastPathComponent()) {
                let matched = matchBuiltIns(for: parsed)
                await enableBuiltIns(matched)
                return .tachiyomiRepo(repoURL: resolvedURL.absoluteString, entries: parsed, matchedBuiltIns: matched)
            }
            // No sibling manifest: do not enable unrelated built-ins on a guess.
            return .tachiyomiRepo(repoURL: resolvedURL.absoluteString, entries: [], matchedBuiltIns: [])
        }

        // 5. Tachiyomi / Keiyoushi / Yuzono index.min.json (including empty [] legacy placeholders)
        if let parsed = parseTachiyomiEntries(from: data, repoBaseURL: resolvedURL.deletingLastPathComponent()) {
            let matched = matchBuiltIns(for: parsed)
            await enableBuiltIns(matched)
            return .tachiyomiRepo(repoURL: resolvedURL.absoluteString, entries: parsed, matchedBuiltIns: matched)
        }
        if resolvedURL.lastPathComponent.lowercased().contains("index.min.json") || resolvedURL.absoluteString.lowercased().contains("keiyoushi") || resolvedURL.absoluteString.lowercased().contains("yuzono") {
            await enableBuiltIns(BuiltInExtensions.all)
            return .tachiyomiRepo(repoURL: resolvedURL.absoluteString, entries: [], matchedBuiltIns: BuiltInExtensions.all)
        }

        throw ExtensionError.invalidResponse("Unrecognized repo format. Expected a KomaJS repo manifest (.json), a .js extension URL, or a Tachiyomi/Yuzono repo (index.min.json / index.pb).")
    }

    /// Fetches and normalizes a KomaJS `repo.json` (or array of entries) for the Extensions Store UI
    /// without force-installing every source immediately.
    public func fetchSavedRepo(from rawURL: URL) async throws -> SavedRepo {
        let url = Self.normalizeGitHubRepoURL(rawURL)
        guard NetworkSecurity.isSecureRemoteURL(url) else {
            throw ExtensionError.invalidScript("Repository URL must use HTTPS: \(url.absoluteString)")
        }
        let (data, response) = try await session.data(from: url)
        try validateHTTP(response, url: url)

        if let manifest = try? JSONDecoder().decode(RepoManifest.self, from: data) {
            return SavedRepo(
                url: url.absoluteString,
                name: manifest.name,
                iconURL: manifest.iconURL,
                lastSyncedAt: Date(),
                sources: manifest.sources
            )
        }
        if let entries = try? JSONDecoder().decode([RepoSourceEntry].self, from: data) {
            return SavedRepo(
                url: url.absoluteString,
                name: url.host ?? "KomaJS Repo",
                lastSyncedAt: Date(),
                sources: entries
            )
        }
        throw ExtensionError.invalidResponse("Not a valid KomaJS repo.json manifest.")
    }

    public func installSource(from entry: RepoSourceEntry) async throws -> ExtensionSource {
        guard let scriptURL = Self.makeURL(from: entry.scriptURL),
              NetworkSecurity.isSecureRemoteURL(scriptURL) else {
            throw ExtensionError.invalidScript("Bad or insecure scriptURL: \(entry.scriptURL)")
        }
        let (data, response) = try await session.data(from: scriptURL)
        try validateHTTP(response, url: scriptURL)
        guard let script = String(data: data, encoding: .utf8) else {
            throw ExtensionError.invalidScript("Non-UTF8 script body")
        }
        let source = ExtensionSource(
            id: entry.id,
            name: entry.name,
            version: entry.version,
            language: entry.language,
            baseURL: entry.baseURL,
            script: script,
            iconURL: entry.iconURL,
            isEnabled: true,
            isBuiltIn: false,
            isNSFW: entry.isNsfw
        )
        return source
    }

    // MARK: - Private Helpers

    private func suwayomiRawId(_ sourceId: String) -> String? {
        guard sourceId.hasPrefix(SuwayomiClient.sourcePrefix) else { return nil }
        return String(sourceId.dropFirst(SuwayomiClient.sourcePrefix.count))
    }

    private func validateHTTP(_ response: URLResponse, url: URL) throws {
        if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
            throw ExtensionError.networkFailure("HTTP \(http.statusCode) fetching \(url.lastPathComponent)")
        }
    }

    private func parseTachiyomiEntries(from data: Data, repoBaseURL: URL) -> [TachiyomiRepoExtension]? {
        guard let jsonObj = try? JSONSerialization.jsonObject(with: data) else { return nil }
        let rawItems: [[String: Any]]?
        if let arr = jsonObj as? [[String: Any]] {
            rawItems = arr
        } else if let dict = jsonObj as? [String: Any],
                  let arr = (dict["extensions"] as? [[String: Any]]) ?? (dict["sources"] as? [[String: Any]]) {
            rawItems = arr
        } else {
            rawItems = nil
        }

        guard let items = rawItems,
              items.contains(where: { $0["apk"] != nil || $0["pkg"] != nil || $0["sources"] != nil }) else {
            return nil
        }

        return items.compactMap { item -> TachiyomiRepoExtension? in
            let name = (item["name"] as? String) ?? "Extension"
            let lowerName = name.lowercased()
            // Skip legacy repo deprecation notice placeholders (e.g. "Outdated App", "Update to Mihon 0.20.1+")
            if lowerName.contains("outdated app") || lowerName.contains("update to mihon") {
                return nil
            }
            let pkg = (item["pkg"] as? String) ?? name
            let apk = item["apk"] as? String
            let lang = (item["lang"] as? String) ?? "en"
            let version = (item["version"] as? String) ?? "1.0"
            let nsfw = (item["nsfw"] as? Int ?? 0) != 0
            let subs = (item["sources"] as? [[String: Any]])?.compactMap { $0["name"] as? String } ?? []
            let iconURL = repoBaseURL.appendingPathComponent("icon/\(pkg).png").absoluteString
            let matchedId = findMatchedBuiltInId(name: name, subNames: subs)

            return TachiyomiRepoExtension(
                name: name.replacingOccurrences(of: "Tachiyomi: ", with: ""),
                pkg: pkg,
                apk: apk,
                lang: lang,
                version: version,
                iconURL: iconURL,
                sourceNames: subs,
                isNsfw: nsfw,
                matchedBuiltInId: matchedId
            )
        }
    }

    private func findMatchedBuiltInId(name: String, subNames: [String]) -> String? {
        let allNames = ([name] + subNames).map {
            $0.lowercased().replacingOccurrences(of: " ", with: "")
        }
        return BuiltInExtensions.all.first { builtIn in
            let needle = builtIn.name.lowercased()
                .replacingOccurrences(of: " (built-in)", with: "")
                .replacingOccurrences(of: " ", with: "")
            return allNames.contains(where: { $0.contains(needle) })
        }?.id
    }

    private func matchBuiltIns(for entries: [TachiyomiRepoExtension]) -> [ExtensionSource] {
        let matchedIds = Set(entries.compactMap(\.matchedBuiltInId))
        return BuiltInExtensions.all.filter { matchedIds.contains($0.id) }
    }

    private func enableBuiltIns(_ sources: [ExtensionSource]) async {
        for src in sources {
            try? await LibraryStore.shared.addOrUpdateSource(src)
        }
    }

    private func hasJSFunction(sourceId: String, name: String) async -> Bool {
        guard let state = states[sourceId] else { return false }
        return await withCheckedContinuation { continuation in
            workQueue.addOperation {
                let exists = state.executionQueue.sync {
                    state.context.objectForKeyedSubscript(name).map { !$0.isUndefined } ?? false
                }
                continuation.resume(returning: exists)
            }
        }
    }

    private func callJSONFunction(sourceId: String, name: String, args: [JSArgument]) async throws -> String {
        guard let state = states[sourceId] else {
            throw ExtensionError.sourceNotFound(sourceId)
        }
        return try await withCheckedThrowingContinuation { continuation in
            // Note: JSC cannot forcibly interrupt a running synchronous JS call, so the worker thread may stay occupied until JS returns.
            let resumeBox = ResumeBox(continuation)
            DispatchQueue.global().asyncAfter(deadline: .now() + 30) {
                resumeBox.resume(.failure(ExtensionError.timeout("30s")))
            }
            workQueue.addOperation {
                state.executionQueue.sync {
                    state.setLastError(nil)
                    let ctx = state.context
                    guard let fn = ctx.objectForKeyedSubscript(name), !fn.isUndefined else {
                        resumeBox.resume(.failure(ExtensionError.invalidScript("Missing function '\(name)' in \(sourceId)")))
                        return
                    }
                    ctx.exception = nil
                    let arguments = args.map(\.foundationValue)
                    let result = fn.call(withArguments: arguments)
                    if let exception = ctx.exception {
                        resumeBox.resume(.failure(ExtensionError.jsException(exception.toString() ?? "Unknown JS error")))
                        return
                    }
                    let jsonString = result?.toString() ?? ""
                    if jsonString.isEmpty || jsonString == "undefined" {
                        if let err = state.currentLastError() {
                            resumeBox.resume(.failure(ExtensionError.networkFailure(err)))
                        } else {
                            resumeBox.resume(.failure(ExtensionError.invalidResponse("Function '\(name)' returned empty or undefined")))
                        }
                        return
                    }
                    if (jsonString == "[]" || jsonString == "{}"), let err = state.currentLastError() {
                        resumeBox.resume(.failure(ExtensionError.networkFailure(err)))
                        return
                    }
                    resumeBox.resume(.success(jsonString))
                }
            }
        }
    }

    private func decodeMangaList(_ raw: String, sourceId: String) async throws -> [Manga] {
        struct JSMangaSummary: Decodable {
            let id: String
            let title: String
            let coverURL: String?
            let author: String?
            let status: String?
            let genres: [String]?
            let tags: [String]?
            let themes: [String]?
            let artists: [String]?
            let groups: [String]?
            let parodies: [String]?
        }
        let items = try JSONDecoder().decode([JSMangaSummary].self, from: Data(raw.utf8))
        let clean: ([String]) -> [String] = { values in
            values.map { Self.stripTrailingTagCount($0) }.filter { !$0.isEmpty }
        }
        let learnedTags = clean(items.flatMap { $0.tags ?? [] })
        let learnedGenres = clean(items.flatMap { $0.genres ?? [] })
        let learnedThemes = clean(items.flatMap { $0.themes ?? [] })
        let learnedArtists = clean(items.flatMap { $0.artists ?? [] } + items.compactMap(\.author))
        let learnedGroups = clean(items.flatMap { $0.groups ?? [] })
        let learnedParodies = clean(items.flatMap { $0.parodies ?? [] })
        await LibraryStore.shared.recordLearnedFilters(
            sourceId: sourceId,
            tags: learnedTags.isEmpty ? learnedGenres : learnedTags,
            genres: learnedGenres,
            themes: learnedThemes,
            artists: learnedArtists,
            groups: learnedGroups,
            parodies: learnedParodies
        )

        return items.map {
            let itemArtists = clean(($0.artists ?? []) + ($0.author.map { [$0] } ?? []))
            return Manga(
                id: $0.id,
                sourceId: sourceId,
                title: $0.title,
                coverURL: $0.coverURL,
                author: $0.author ?? itemArtists.first,
                status: $0.status,
                genres: Array(Set(clean(($0.genres ?? []) + ($0.tags ?? []) + ($0.themes ?? [])))).sorted(),
                themes: clean($0.themes ?? []),
                tags: clean($0.tags ?? []),
                artists: itemArtists,
                groups: clean($0.groups ?? []),
                parodies: clean($0.parodies ?? [])
            )
        }
    }

    private func injectBridges(into state: ContextState, sourceId: String) {
        let ctx = state.context
        let session = self.session
        let storagePrefix = "koma.ext.storage.\(sourceId)."

        let httpGetWithMeta: @convention(block) (String, String?) -> String = { [weak state] urlString, headersJSON in
            guard let url = Self.makeURL(from: urlString) else {
                let err = "Invalid URL: \(urlString)"
                state?.setLastError("Invalid URL: \(urlString)")
                return Self.encodeMetaResponse(statusCode: 0, body: "", finalURL: urlString, headers: [:], error: err)
            }
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.cachePolicy = .reloadIgnoringLocalCacheData
            Self.applyHeaders(headersJSON, to: &request)
            let (body, statusCode, finalURL, respHeaders, netErr) = Self.performSyncRequest(request, using: session)
            let needsManualVerification = statusCode == 403 || statusCode == 503
                || WebViewSolver.isVerificationPage(body)
            if needsManualVerification {
                let msg = "Manual verification required for \(url.host ?? "this site"). Tap Verify in WebView, complete the check, close the sheet, then retry."
                state?.setLastError(msg)
                return Self.encodeMetaResponse(statusCode: statusCode, body: "", finalURL: finalURL, headers: respHeaders, error: msg)
            }
            if let netErr {
                state?.setLastError(netErr)
            } else if statusCode >= 400 {
                state?.setLastError("HTTP \(statusCode) from \(url.host ?? "server")")
            }
            return Self.encodeMetaResponse(statusCode: statusCode, body: body, finalURL: finalURL, headers: respHeaders, error: netErr)
        }

        let httpGet: @convention(block) (String, String?) -> String = { [weak state] urlString, headersJSON in
            guard let url = Self.makeURL(from: urlString) else {
                state?.setLastError("Invalid URL: \(urlString)")
                return ""
            }
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            request.cachePolicy = .reloadIgnoringLocalCacheData
            Self.applyHeaders(headersJSON, to: &request)
            let (body, statusCode, _, _, netErr) = Self.performSyncRequest(request, using: session)
            let needsManualVerification = statusCode == 403 || statusCode == 503
                || WebViewSolver.isVerificationPage(body)
            if needsManualVerification {
                state?.setLastError("Manual verification required for \(url.host ?? "this site"). Tap Verify in WebView, complete the check, close the sheet, then retry.")
                return ""
            }
            if let netErr {
                state?.setLastError(netErr)
            } else if statusCode >= 400 {
                state?.setLastError("HTTP \(statusCode) from \(url.host ?? "server")")
            }
            return body
        }

        let webViewGet: @convention(block) (String, JSValue?, JSValue?) -> String = { [weak state] urlString, waitVal, selectorVal in
            guard let url = Self.makeURL(from: urlString) else { return "" }
            let waitSec: TimeInterval = (waitVal?.isNumber == true) ? max(3, min(30, waitVal!.toDouble())) : 12
            let selector: String? = (selectorVal?.isString == true) ? selectorVal?.toString() : nil
            let html = Self.performSyncWebViewFetch(url: url, waitSeconds: waitSec, selector: selector)
            if WebViewSolver.isVerificationPage(html) {
                state?.setLastError("Manual verification required for \(url.host ?? "this site"). Tap Verify in WebView, complete the check, close the sheet, then retry.")
                return ""
            }
            if html.isEmpty {
                state?.setLastError("WebView failed to load \(url.host ?? urlString)")
            }
            return html
        }

        let httpPost: @convention(block) (String, String, String?) -> String = { [weak state] urlString, body, headersJSON in
            guard let url = Self.makeURL(from: urlString) else { return "" }
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.httpBody = body.data(using: .utf8)
            Self.applyHeaders(headersJSON, to: &request)
            let (respBody, statusCode, _, _, netErr) = Self.performSyncRequest(request, using: session)
            if let netErr {
                state?.setLastError(netErr)
            } else if statusCode >= 400 {
                state?.setLastError("HTTP \(statusCode) POST error")
            }
            return respBody
        }

        let htmlSelect: @convention(block) (String, String) -> String = { html, selector in
            Self.selectElementsJSON(html: html, selector: selector, firstOnly: false)
        }

        let htmlSelectFirst: @convention(block) (String, String) -> String = { html, selector in
            Self.selectElementsJSON(html: html, selector: selector, firstOnly: true)
        }

        let logFn: @convention(block) (String) -> Void = { msg in
            print("[KomaJS:\(sourceId)] \(msg)")
        }

        let nsfwFn: @convention(block) () -> Bool = {
            UserDefaults.standard.bool(forKey: "koma.nsfw.enabled")
        }

        let getStorage: @convention(block) (String) -> String? = { key in
            UserDefaults.standard.string(forKey: storagePrefix + key)
        }

        let setStorage: @convention(block) (String, String?) -> Void = { key, value in
            if let value {
                UserDefaults.standard.set(value, forKey: storagePrefix + key)
            } else {
                UserDefaults.standard.removeObject(forKey: storagePrefix + key)
            }
        }

        let base64Encode: @convention(block) (String) -> String = { input in
            Data(input.utf8).base64EncodedString()
        }

        let base64Decode: @convention(block) (String) -> String = { input in
            guard let data = Data(base64Encoded: input) else { return "" }
            return String(data: data, encoding: .utf8) ?? ""
        }

        ctx.setObject(httpGetWithMeta, forKeyedSubscript: "httpGetWithMeta" as NSString)
        ctx.setObject(httpGet, forKeyedSubscript: "httpGet" as NSString)
        ctx.setObject(webViewGet, forKeyedSubscript: "webViewGet" as NSString)
        ctx.setObject(httpPost, forKeyedSubscript: "httpPost" as NSString)
        ctx.setObject(htmlSelect, forKeyedSubscript: "htmlSelect" as NSString)
        ctx.setObject(htmlSelectFirst, forKeyedSubscript: "htmlSelectFirst" as NSString)
        ctx.setObject(logFn, forKeyedSubscript: "nativeLog" as NSString)
        ctx.setObject(nsfwFn, forKeyedSubscript: "komaNSFWEnabled" as NSString)
        ctx.setObject(getStorage, forKeyedSubscript: "getStorage" as NSString)
        ctx.setObject(setStorage, forKeyedSubscript: "setStorage" as NSString)
        ctx.setObject(base64Encode, forKeyedSubscript: "btoa" as NSString)
        ctx.setObject(base64Decode, forKeyedSubscript: "atob" as NSString)
    }

    private static let jsPolyfills = """
    var console = {
        log: function() { nativeLog(Array.prototype.slice.call(arguments).join(" ")); },
        warn: function() { nativeLog("[WARN] " + Array.prototype.slice.call(arguments).join(" ")); },
        error: function() { nativeLog("[ERROR] " + Array.prototype.slice.call(arguments).join(" ")); }
    };
    function _komaUspDecode(value) {
        var s = String(value).replace(/\\+/g, " ");
        try {
            return decodeURIComponent(s);
        } catch (e) {
            return s;
        }
    }
    function _komaUspEncode(value) {
        return encodeURIComponent(String(value))
            .replace(/[!'()~]/g, function(c) {
                return "%" + c.charCodeAt(0).toString(16).toUpperCase();
            })
            .replace(/%20/g, "+");
    }
    function _komaUspIterator(items) {
        var index = 0;
        var iterator = {
            next: function() {
                if (index < items.length) {
                    return { value: items[index++], done: false };
                }
                return { value: undefined, done: true };
            }
        };
        if (typeof Symbol !== "undefined" && Symbol.iterator) {
            iterator[Symbol.iterator] = function() { return this; };
        }
        return iterator;
    }
    function URLSearchParams(init) {
        this._pairs = [];
        if (init === undefined || init === null) return;
        if (typeof init === "string") {
            var s = init.charAt(0) === "?" ? init.slice(1) : init;
            if (s.length > 0) {
                var parts = s.split("&");
                for (var i = 0; i < parts.length; i++) {
                    if (parts[i] === "") continue;
                    var eq = parts[i].indexOf("=");
                    var rawK = eq >= 0 ? parts[i].slice(0, eq) : parts[i];
                    var rawV = eq >= 0 ? parts[i].slice(eq + 1) : "";
                    this._pairs.push([_komaUspDecode(rawK), _komaUspDecode(rawV)]);
                }
            }
            return;
        }
        if (init instanceof URLSearchParams) {
            for (var p = 0; p < init._pairs.length; p++) {
                this._pairs.push([init._pairs[p][0], init._pairs[p][1]]);
            }
            return;
        }
        if (typeof Symbol !== "undefined" && Symbol.iterator && typeof init[Symbol.iterator] === "function") {
            var iterator = init[Symbol.iterator]();
            var step;
            while (!(step = iterator.next()).done) {
                var pair = step.value;
                if (Array.isArray(pair) && pair.length >= 2) {
                    this._pairs.push([String(pair[0]), String(pair[1])]);
                }
            }
            return;
        }
        if (Array.isArray(init)) {
            for (var a = 0; a < init.length; a++) {
                var item = init[a];
                if (Array.isArray(item) && item.length >= 2) {
                    this._pairs.push([String(item[0]), String(item[1])]);
                }
            }
            return;
        }
        if (typeof init === "object") {
            var keys = Object.keys(init);
            for (var k = 0; k < keys.length; k++) {
                this._pairs.push([String(keys[k]), String(init[keys[k]])]);
            }
        }
    }
    URLSearchParams.prototype.append = function(k, v) { this._pairs.push([String(k), String(v)]); };
    URLSearchParams.prototype.delete = function(k, v) {
        var name = String(k);
        if (arguments.length > 1) {
            var val = String(v);
            this._pairs = this._pairs.filter(function(p) { return !(p[0] === name && p[1] === val); });
        } else {
            this._pairs = this._pairs.filter(function(p) { return p[0] !== name; });
        }
    };
    URLSearchParams.prototype.set = function(k, v) {
        var name = String(k);
        var val = String(v);
        var found = false;
        var out = [];
        for (var i = 0; i < this._pairs.length; i++) {
            var p = this._pairs[i];
            if (p[0] === name) {
                if (!found) {
                    out.push([name, val]);
                    found = true;
                }
            } else {
                out.push([p[0], p[1]]);
            }
        }
        if (!found) out.push([name, val]);
        this._pairs = out;
    };
    URLSearchParams.prototype.get = function(k) {
        var name = String(k);
        for (var i = 0; i < this._pairs.length; i++) {
            if (this._pairs[i][0] === name) return this._pairs[i][1];
        }
        return null;
    };
    URLSearchParams.prototype.getAll = function(k) {
        var name = String(k);
        var out = [];
        for (var i = 0; i < this._pairs.length; i++) {
            if (this._pairs[i][0] === name) out.push(this._pairs[i][1]);
        }
        return out;
    };
    URLSearchParams.prototype.has = function(k, v) {
        var name = String(k);
        var hasValue = arguments.length > 1;
        var val = hasValue ? String(v) : null;
        for (var i = 0; i < this._pairs.length; i++) {
            if (this._pairs[i][0] === name && (!hasValue || this._pairs[i][1] === val)) return true;
        }
        return false;
    };
    URLSearchParams.prototype.sort = function() {
        var indexed = this._pairs.map(function(p, i) { return { pair: p, index: i }; });
        indexed.sort(function(a, b) {
            if (a.pair[0] < b.pair[0]) return -1;
            if (a.pair[0] > b.pair[0]) return 1;
            return a.index - b.index;
        });
        this._pairs = indexed.map(function(entry) { return entry.pair; });
    };
    URLSearchParams.prototype.forEach = function(callback, thisArg) {
        for (var i = 0; i < this._pairs.length; i++) {
            callback.call(thisArg, this._pairs[i][1], this._pairs[i][0], this);
        }
    };
    URLSearchParams.prototype.entries = function() {
        return _komaUspIterator(this._pairs.map(function(p) { return [p[0], p[1]]; }));
    };
    URLSearchParams.prototype.keys = function() {
        return _komaUspIterator(this._pairs.map(function(p) { return p[0]; }));
    };
    URLSearchParams.prototype.values = function() {
        return _komaUspIterator(this._pairs.map(function(p) { return p[1]; }));
    };
    URLSearchParams.prototype.toString = function() {
        return this._pairs.map(function(p) {
            return _komaUspEncode(p[0]) + "=" + _komaUspEncode(p[1]);
        }).join("&");
    };
    if (typeof Symbol !== "undefined" && Symbol.iterator) {
        URLSearchParams.prototype[Symbol.iterator] = URLSearchParams.prototype.entries;
    }
    """

    private static func selectElementsJSON(html: String, selector: String, firstOnly: Bool) -> String {
        do {
            let doc = try SwiftSoup.parse(html)
            if firstOnly {
                guard let el = try doc.select(selector).first() else { return "null" }
                var attrs: [String: String] = [:]
                if let attrList = el.getAttributes() {
                    for attr in attrList {
                        attrs[attr.getKey()] = attr.getValue()
                    }
                }
                let obj: [String: Any] = [
                    "text": try el.text(),
                    "html": try el.html(),
                    "attrs": attrs
                ]
                let data = try JSONSerialization.data(withJSONObject: obj)
                return String(data: data, encoding: .utf8) ?? "null"
            } else {
                let elements = try doc.select(selector)
                var output: [[String: Any]] = []
                output.reserveCapacity(elements.size())
                for el in elements.array() {
                    var attrs: [String: String] = [:]
                    if let attrList = el.getAttributes() {
                        for attr in attrList {
                            attrs[attr.getKey()] = attr.getValue()
                        }
                    }
                    output.append([
                        "text": try el.text(),
                        "html": try el.html(),
                        "attrs": attrs
                    ])
                }
                let data = try JSONSerialization.data(withJSONObject: output)
                return String(data: data, encoding: .utf8) ?? "[]"
            }
        } catch {
            return firstOnly ? "null" : "[]"
        }
    }

    public static func parseJSMetadata(from script: String) -> [String: String] {
        var meta: [String: String] = [:]
        for line in script.split(separator: "\n").prefix(40) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            guard trimmed.hasPrefix("// @") else { continue }
            let rest = trimmed.dropFirst(4)
            let parts = rest.split(maxSplits: 1, whereSeparator: { $0.isWhitespace })
            if parts.count == 2 {
                meta[String(parts[0])] = String(parts[1]).trimmingCharacters(in: .whitespaces)
            }
        }
        return meta
    }

    private static func normalizeGitHubRepoURL(_ url: URL) -> URL {
        guard url.host?.lowercased() == "github.com" else { return url }
        let parts = url.pathComponents.filter { $0 != "/" }
        // github.com/{owner}/{repo}/raw/{branch}/... or /blob/{branch}/...
        if parts.count >= 3 {
            // Handle /{owner}/{repo} format
            if parts.count == 2 {
                // Minimal owner/repo path - keep as-is
                return url
            }
            // github.com/{owner}/{repo}/raw/{branch}/... or /blob/{branch}/...
            if parts.count >= 4 && (parts[2] == "raw" || parts[2] == "blob") {
                if parts.count >= 5 {
                    let rawPath = "/" + ([parts[0], parts[1]] + Array(parts.dropFirst(3))).joined(separator: "/")
                    if let rawURL = URL(string: "https://raw.githubusercontent.com\(rawPath)") {
                        return rawURL
                    }
                }
            }
            // Handle github.com/{owner}/{repo} raw at root
            if parts.count == 2 {
                // Try to detect if this should be raw
                // e.g., github.com/owner/repo should stay as GitHub URL, not become raw
                return url
            }
        }
        return url
    }

    private static func encodeMetaResponse(statusCode: Int, body: String, finalURL: String, headers: [String: String], error: String?) -> String {
        var dict: [String: Any] = [
            "statusCode": statusCode,
            "body": body,
            "finalURL": finalURL,
            "headers": headers
        ]
        if let error { dict["error"] = error }
        guard let data = try? JSONSerialization.data(withJSONObject: dict),
              let str = String(data: data, encoding: .utf8) else {
            return "{}"
        }
        return str
    }

    private static func makeURL(from raw: String) -> URL? {
        let candidate: URL?
        if let direct = URL(string: raw) {
            candidate = direct
        } else {
            var allowed = CharacterSet.urlQueryAllowed
            allowed.remove(charactersIn: "[]")
            let parts = raw.split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
            if parts.count == 2 {
                let base = String(parts[0])
                let query = String(parts[1]).addingPercentEncoding(withAllowedCharacters: allowed) ?? String(parts[1])
                candidate = URL(string: "\(base)?\(query)")
            } else {
                candidate = raw.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed).flatMap { URL(string: $0) }
            }
        }
        guard let url = candidate, NetworkSecurity.hasWebScheme(url), let host = url.host, !host.isEmpty else {
            return nil
        }
        return url
    }

    private static func applyHeaders(_ headersJSON: String?, to request: inout URLRequest) {
        guard let headersJSON,
              let data = headersJSON.data(using: .utf8),
              let dict = try? JSONSerialization.jsonObject(with: data) as? [String: String] else {
            return
        }
        for (k, v) in dict {
            request.setValue(v, forHTTPHeaderField: k)
        }
    }

    private static func performSyncRequest(_ request: URLRequest, using session: URLSession) -> (String, Int, String, [String: String], String?) {
        let semaphore = DispatchSemaphore(value: 0)
        let lock = NSLock()
        var timedOut = false
        let initialURL = request.url?.absoluteString ?? ""
        var result: (String, Int, String, [String: String], String?) = ("", 0, initialURL, [:], nil)

        session.dataTask(with: request) { data, response, error in
            var body = ""
            var statusCode = 0
            var finalURL = initialURL
            var respHeaders: [String: String] = [:]
            var errorMessage: String?
            if let error {
                errorMessage = error.localizedDescription
            }
            if let http = response as? HTTPURLResponse {
                statusCode = http.statusCode
                if let respURL = http.url?.absoluteString {
                    finalURL = respURL
                }
                for (k, v) in http.allHeaderFields {
                    respHeaders[String(describing: k)] = String(describing: v)
                }
            }
            if let data, let text = String(data: data, encoding: .utf8) {
                body = text
            }
            lock.lock()
            let shouldCommit = !timedOut
            if shouldCommit {
                result = (body, statusCode, finalURL, respHeaders, errorMessage)
            }
            lock.unlock()
            if shouldCommit {
                semaphore.signal()
            }
        }.resume()
        let waitResult = semaphore.wait(timeout: .now() + 25)
        lock.lock()
        defer { lock.unlock() }
        if waitResult == .timedOut {
            timedOut = true
            return ("", 0, initialURL, [:], "Request timed out")
        }
        return result
    }

    private static func performSyncWebViewFetch(url: URL, waitSeconds: TimeInterval, selector: String?) -> String {
        let semaphore = DispatchSemaphore(value: 0)
        let lock = NSLock()
        var timedOut = false
        var html = ""
        Task { @MainActor in
            let value = await WebViewSolver.shared.fetchHTML(url: url, waitSeconds: waitSeconds, waitForSelector: selector)
            lock.lock()
            let shouldCommit = !timedOut
            if shouldCommit {
                html = value
            }
            lock.unlock()
            if shouldCommit {
                semaphore.signal()
            }
        }
        let waitResult = semaphore.wait(timeout: .now() + waitSeconds + 3)
        lock.lock()
        defer { lock.unlock() }
        if waitResult == .timedOut {
            timedOut = true
            return ""
        }
        return html
    }
}
