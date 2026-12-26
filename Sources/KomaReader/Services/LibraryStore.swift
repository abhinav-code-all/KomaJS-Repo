import Foundation
import Observation

@MainActor
@Observable
public final class LibraryStore {
    public static let shared = LibraryStore()

    public var library: [Manga] = []
    public var sources: [ExtensionSource] = []
    public var repoURLs: [String] = []
    public var categories: [LibraryCategory] = [
        LibraryCategory(id: "cat.reading", name: "Reading", order: 0),
        LibraryCategory(id: "cat.plan", name: "Plan to Read", order: 1),
        LibraryCategory(id: "cat.completed", name: "Completed", order: 2)
    ]
    public var defaultReadingMode: ReadingMode = .rtl
    public var librarySortOrder: LibrarySortOrder = .lastRead
    public var chapterProgress: [String: Int] = [:]
    public var readChapters: Set<String> = []
    public var bookmarkedChapters: Set<String> = []
    public var history: [HistoryEntry] = []
    public var updates: [UpdateEntry] = []
    public var knownChapterKeys: Set<String> = []
    /// Transient result of the most recent `refreshLibraryUpdates()` call (not persisted).
    public private(set) var lastRefreshFailedCount: Int = 0
    public private(set) var lastRefreshError: String?

    public var autoBackupEnabled: Bool = true
    public var lastAutoBackupAt: Date?
    public var suwayomiServerURL: String = ""
    public var incognitoMode: Bool = false
    public var unreadCounts: [String: Int] = [:]
    public var totalPagesRead: Int = 0
    public var pinnedSourceIds: Set<String> = [BuiltInExtensions.mangaDex.id, BuiltInExtensions.asuraScans.id]
    public var showNSFW: Bool = false
    public var autoUpdateCovers: Bool = true
    /// Passively harvested tags/genres/themes/artists/groups persisted per sourceId.
    public var learnedFilters: [String: LearnedFilterSet] = [:]
    /// Tracks last opened/read chapter ID per `manga.compositeKey` even if not yet in Library.
    public var lastReadChapterMap: [String: String] = [:]
    public var savedRepos: [SavedRepo] = []

    private let stateFileURL: URL
    private let backupsDirURL: URL
    private let extensionsDirURL: URL
    private let scriptsDirURL: URL
    private let reposFileURL: URL
    private let learnedFiltersDirURL: URL
    private let legacyLearnedFiltersFileURL: URL
    private let saveQueue = DispatchQueue(label: "com.komareader.librarystore.save", qos: .utility)
    private var pendingSaveTask: Task<Void, Never>?
    private var learnedFilterSaveTasks: [String: Task<Void, Never>] = [:]

    public struct LearnedFilterSet: Codable, Sendable {
        public var tags: Set<String> = []
        public var genres: Set<String> = []
        public var themes: Set<String> = []
        public var artists: Set<String> = []
        public var groups: Set<String> = []
        public var parodies: Set<String> = []
        public var lastDirectorySyncAt: Date?

        public init() {}

        enum CodingKeys: String, CodingKey {
            case tags, genres, themes, artists, groups, parodies, lastDirectorySyncAt
        }

        public init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            self.tags = try c.decodeIfPresent(Set<String>.self, forKey: .tags) ?? []
            self.genres = try c.decodeIfPresent(Set<String>.self, forKey: .genres) ?? []
            self.themes = try c.decodeIfPresent(Set<String>.self, forKey: .themes) ?? []
            self.artists = try c.decodeIfPresent(Set<String>.self, forKey: .artists) ?? []
            self.groups = try c.decodeIfPresent(Set<String>.self, forKey: .groups) ?? []
            self.parodies = try c.decodeIfPresent(Set<String>.self, forKey: .parodies) ?? []
            self.lastDirectorySyncAt = try c.decodeIfPresent(Date.self, forKey: .lastDirectorySyncAt)
        }
    }

    private struct PersistedState: Codable, Sendable {
        var library: [Manga]
        var sources: [ExtensionSource]
        var repoURLs: [String]
        var categories: [LibraryCategory]?
        var defaultReadingMode: ReadingMode
        var librarySortOrder: LibrarySortOrder?
        var chapterProgress: [String: Int]
        var readChapters: Set<String>
        var bookmarkedChapters: Set<String>?
        var history: [HistoryEntry]?
        var updates: [UpdateEntry]?
        var knownChapterKeys: Set<String>?
        var autoBackupEnabled: Bool?
        var lastAutoBackupAt: Date?
        var suwayomiServerURL: String?
        var incognitoMode: Bool?
        var unreadCounts: [String: Int]?
        var totalPagesRead: Int?
        var pinnedSourceIds: Set<String>?
        var showNSFW: Bool?
        var autoUpdateCovers: Bool?
        var lastReadChapterMap: [String: String]?
    }

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let dir = docs.appendingPathComponent("KomaReader", isDirectory: true)
        let backups = dir.appendingPathComponent("Backups", isDirectory: true)
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? docs
        let extDir = appSupport.appendingPathComponent("KomaExtensions", isDirectory: true)
        let scriptsDir = extDir.appendingPathComponent("scripts", isDirectory: true)
        let learnedDir = appSupport.appendingPathComponent("KomaReader/LearnedFilters", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: backups, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: scriptsDir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: learnedDir, withIntermediateDirectories: true)
        self.stateFileURL = dir.appendingPathComponent("state.json")
        self.backupsDirURL = backups
        self.extensionsDirURL = extDir
        self.scriptsDirURL = scriptsDir
        self.reposFileURL = extDir.appendingPathComponent("repos.json")
        self.learnedFiltersDirURL = learnedDir
        self.legacyLearnedFiltersFileURL = extDir.appendingPathComponent("learned_filters.json")
    }

    private var didHydratePersistedState = false

    private struct BootData: Sendable {
        var state: PersistedState?
        var savedRepos: [SavedRepo]
        var learnedFilters: [String: LearnedFilterSet]
        var migratedLearnedFilterSourceIds: [String]
    }

    /// Reads and decodes persisted state, repos, and learned filters off the main actor.
    private func hydrateIfNeeded() async {
        guard !didHydratePersistedState else { return }
        let stateFileURL = self.stateFileURL
        let reposFileURL = self.reposFileURL
        let learnedDirURL = self.learnedFiltersDirURL
        let legacyURL = self.legacyLearnedFiltersFileURL
        let scriptsDirURL = self.scriptsDirURL
        let builtIns = BuiltInExtensions.all
        let boot = await Task.detached(priority: .userInitiated) {
            Self.loadBootData(
                stateFileURL: stateFileURL,
                reposFileURL: reposFileURL,
                learnedDirURL: learnedDirURL,
                legacyURL: legacyURL,
                scriptsDirURL: scriptsDirURL,
                builtIns: builtIns
            )
        }.value
        if let decoded = boot.state {
            applyPersistedState(decoded)
        }
        self.savedRepos = boot.savedRepos
        self.learnedFilters = boot.learnedFilters
        didHydratePersistedState = true
        for sourceId in boot.migratedLearnedFilterSourceIds {
            scheduleSaveLearnedFilters(sourceId: sourceId)
        }
    }

    private nonisolated static func loadBootData(
        stateFileURL: URL,
        reposFileURL: URL,
        learnedDirURL: URL,
        legacyURL: URL,
        scriptsDirURL: URL,
        builtIns: [ExtensionSource]
    ) -> BootData {
        var state: PersistedState?
        if let data = try? Data(contentsOf: stateFileURL),
           var decoded = try? JSONDecoder().decode(PersistedState.self, from: data) {
            decoded.sources = decoded.sources.map { source in
                if !source.script.isEmpty { return source }
                var hydrated = source
                if source.isBuiltIn {
                    hydrated.script = builtIns.first(where: { $0.id == source.id })?.script ?? ""
                } else if ExtensionEngine.isValidSourceId(source.id) {
                    let fileURL = scriptsDirURL.appendingPathComponent("\(source.id).js")
                    if let scriptData = try? Data(contentsOf: fileURL),
                       let text = String(data: scriptData, encoding: .utf8) {
                        hydrated.script = text
                    }
                }
                return hydrated
            }
            state = decoded
        }
        var repos: [SavedRepo] = []
        if let data = try? Data(contentsOf: reposFileURL),
           let decoded = try? JSONDecoder().decode([SavedRepo].self, from: data) {
            repos = decoded
        }
        var learned: [String: LearnedFilterSet] = [:]
        if let urls = try? FileManager.default.contentsOfDirectory(
            at: learnedDirURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) {
            for url in urls where url.pathExtension.lowercased() == "json" {
                let sourceId = url.deletingPathExtension().lastPathComponent
                guard ExtensionEngine.isValidSourceId(sourceId),
                      let data = try? Data(contentsOf: url),
                      let decoded = try? JSONDecoder().decode(LearnedFilterSet.self, from: data) else {
                    continue
                }
                learned[sourceId] = decoded
            }
        }
        var migrated: [String] = []
        if let data = try? Data(contentsOf: legacyURL),
           let legacy = try? JSONDecoder().decode([String: LearnedFilterSet].self, from: data) {
            for (sourceId, set) in legacy where learned[sourceId] == nil {
                guard ExtensionEngine.isValidSourceId(sourceId) else { continue }
                learned[sourceId] = set
                migrated.append(sourceId)
            }
            if !migrated.isEmpty {
                try? FileManager.default.removeItem(at: legacyURL)
            }
        }
        return BootData(
            state: state,
            savedRepos: repos,
            learnedFilters: learned,
            migratedLearnedFilterSourceIds: migrated
        )
    }

    public func bootstrapExtensions() async {
        await hydrateIfNeeded()
        // Ensure all built-in extensions are present; never overwrite a newer repo-installed override!
        for builtIn in BuiltInExtensions.all {
            if let idx = sources.firstIndex(where: { $0.id == builtIn.id }) {
                let existing = sources[idx]
                if !existing.isBuiltIn && (ExtensionVersion.isNewer(existing.version, than: builtIn.version) || existing.version == builtIn.version) {
                    continue
                }
                let wasEnabled = existing.isEnabled
                sources[idx] = builtIn
                sources[idx].isEnabled = wasEnabled
            } else {
                sources.append(builtIn)
            }
        }
        save()

        for source in sources where source.isEnabled {
            try? await ExtensionEngine.shared.register(source: source)
        }
        // Automatically seed KomaJS Community Repo so all 30 extensions appear in Browse -> Extensions
        let defaultRepo = "https://raw.githubusercontent.com/abhinav-code-all/KomaJS-Repo/main/repo.json"
        if !repoURLs.contains(defaultRepo), let url = URL(string: defaultRepo) {
            repoURLs.append(defaultRepo)
            save()
            Task { _ = try? await self.addOrRefreshRepo(url: url) }
        }
        performAutoBackupIfNeeded()
    }

    // MARK: - Library & Categories

    /// Updates cover artwork for a manga in Library and invalidates the stale image cache entry.
    @MainActor
    public func updateCoverURL(for manga: Manga, newCoverURL: String) {
        let trimmed = newCoverURL.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        if let old = manga.coverURL, old != trimmed {
            PageImageCache.shared.invalidate(urlString: old, sourceId: manga.sourceId)
        }
        if let idx = library.firstIndex(where: { $0.compositeKey == manga.compositeKey }) {
            library[idx].coverURL = trimmed
            save()
        }
    }

    /// Minimum popularity count for a counted directory entry to be learned.
    public nonisolated static let minTagCount = 10

    /// Caps uncounted harvested tags/artists/groups per source to keep JSON files small.
    public nonisolated static let maxUncountedFilterEntries = 2000

    /// Legacy entries without counts are kept; counted entries must exceed `minTagCount`.
    public nonisolated static func shouldLearnFilter(count: Int?) -> Bool {
        guard let count else { return true }
        return count > minTagCount
    }

    /// Cleans a harvested label without touching titles ending in a single digit
    /// such as "Persona 5", "ToHeart2", or "Street Fighter 6".
    public nonisolated static func cleanedFilterName(_ raw: String) -> String {
        raw.replacingOccurrences(
            of: #"\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]|\d[\d,.]*\d)\s*$"#,
            with: "",
            options: .regularExpression
        ).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Merges two filter lists case-insensitively, preserving the first spelling seen.
    public nonisolated static func mergedCaseInsensitive(_ base: [String], _ additions: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for raw in base + additions {
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !value.isEmpty else { continue }
            if seen.insert(value.lowercased()).inserted {
                result.append(value)
            }
        }
        return result
    }

    private nonisolated static func mergeLearnedFilters(
        existing: Set<String>,
        incoming: [String],
        counts: [String: Int],
        uncountedCap: Int?
    ) -> Set<String> {
        var result = Set<String>()
        var seen = Set<String>()
        for raw in existing.sorted() {
            let value = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            guard value.count > 1, value.count < 48 else { continue }
            if seen.insert(value.lowercased()).inserted {
                result.insert(value)
            }
        }
        var uncountedTotal = result.count
        for raw in incoming {
            let value = cleanedFilterName(raw)
            guard value.count > 1, value.count < 48 else { continue }
            let key = value.lowercased()
            if let count = counts[key] ?? counts[raw.lowercased()] {
                guard shouldLearnFilter(count: count) else { continue }
                if seen.insert(key).inserted {
                    result.insert(value)
                }
            } else {
                guard !seen.contains(key) else { continue }
                if let uncountedCap, uncountedTotal >= uncountedCap { continue }
                if seen.insert(key).inserted {
                    result.insert(value)
                    uncountedTotal += 1
                }
            }
        }
        return result
    }

    public func recordLearnedFilters(
        sourceId: String,
        tags: [String] = [],
        genres: [String] = [],
        themes: [String] = [],
        artists: [String] = [],
        groups: [String] = [],
        parodies: [String] = [],
        counts: [String: Int] = [:]
    ) {
        guard ExtensionEngine.isValidSourceId(sourceId) else { return }
        var set = learnedFilters[sourceId] ?? LearnedFilterSet()
        let normalizedCounts = Dictionary(
            counts.map { ($0.key.lowercased(), $0.value) },
            uniquingKeysWith: { _, last in last }
        )
        let prevCount = set.tags.count + set.genres.count + set.themes.count + set.artists.count + set.groups.count + set.parodies.count
        let cap = Self.maxUncountedFilterEntries
        set.tags = Self.mergeLearnedFilters(existing: set.tags, incoming: tags, counts: normalizedCounts, uncountedCap: cap)
        set.genres = Self.mergeLearnedFilters(existing: set.genres, incoming: genres, counts: normalizedCounts, uncountedCap: nil)
        set.themes = Self.mergeLearnedFilters(existing: set.themes, incoming: themes, counts: normalizedCounts, uncountedCap: nil)
        set.artists = Self.mergeLearnedFilters(existing: set.artists, incoming: artists, counts: normalizedCounts, uncountedCap: cap)
        set.groups = Self.mergeLearnedFilters(existing: set.groups, incoming: groups, counts: normalizedCounts, uncountedCap: cap)
        set.parodies = Self.mergeLearnedFilters(existing: set.parodies, incoming: parodies, counts: normalizedCounts, uncountedCap: nil)
        let newCount = set.tags.count + set.genres.count + set.themes.count + set.artists.count + set.groups.count + set.parodies.count
        if newCount > prevCount {
            learnedFilters[sourceId] = set
            scheduleSaveLearnedFilters(sourceId: sourceId)
        }
    }

    public func directorySyncDate(for sourceId: String) -> Date? {
        learnedFilters[sourceId]?.lastDirectorySyncAt
    }

    public func markDirectorySynced(sourceId: String) {
        guard ExtensionEngine.isValidSourceId(sourceId) else { return }
        var set = learnedFilters[sourceId] ?? LearnedFilterSet()
        set.lastDirectorySyncAt = Date()
        learnedFilters[sourceId] = set
        scheduleSaveLearnedFilters(sourceId: sourceId)
    }

    public func learnedTags(for sourceId: String) -> [String] {
        Array(learnedFilters[sourceId]?.tags ?? []).sorted()
    }

    public func mergedSchema(_ base: ExtensionFilterSchema, sourceId: String) -> ExtensionFilterSchema {
        guard let learned = learnedFilters[sourceId] else { return base }
        var out = base
        // Custom-site schemas may start with [] (wired but not yet harvested);
        // nil on built-ins means the bucket is genuinely unsupported and stays hidden.
        let isCustomSource = sourceId.hasPrefix("custom.")
        let merge: ([String]?, Set<String>) -> [String]? = { current, additions in
            guard !additions.isEmpty else { return current }
            return Self.mergedCaseInsensitive(current ?? [], Array(additions).sorted()).sorted()
        }
        if out.tags != nil || isCustomSource {
            out.tags = merge(out.tags, learned.tags)
        }
        if out.artists != nil || out.supportsArtistAutocomplete {
            out.artists = merge(out.artists, learned.artists)
        }
        if out.groups != nil || out.supportsGroupAutocomplete {
            out.groups = merge(out.groups, learned.groups)
        }
        if out.parodies != nil || out.supportsParodyAutocomplete {
            out.parodies = merge(out.parodies, learned.parodies)
        }
        if !out.isDoujinshiSource {
            if out.genres != nil || isCustomSource {
                out.genres = merge(out.genres, learned.genres)
            }
            if out.themes != nil || isCustomSource {
                out.themes = merge(out.themes, learned.themes)
            }
        }
        return out
    }

    /// Debounced per-source persistence under `Application Support/KomaReader/LearnedFilters/<sourceId>.json`.
    private func scheduleSaveLearnedFilters(sourceId: String) {
        guard ExtensionEngine.isValidSourceId(sourceId), let snapshot = learnedFilters[sourceId] else { return }
        learnedFilterSaveTasks[sourceId]?.cancel()
        let dir = learnedFiltersDirURL
        let queue = saveQueue
        learnedFilterSaveTasks[sourceId] = Task {
            do {
                try await Task.sleep(for: .milliseconds(350))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            let url = dir.appendingPathComponent("\(sourceId).json")
            queue.async {
                if let data = try? JSONEncoder().encode(snapshot) {
                    try? data.write(to: url, options: .atomic)
                }
            }
        }
    }

    public func isInLibrary(_ manga: Manga) -> Bool {
        library.contains(where: { $0.compositeKey == manga.compositeKey })
    }

    public func toggleLibrary(_ manga: Manga) {
        if let idx = library.firstIndex(where: { $0.compositeKey == manga.compositeKey }) {
            library.remove(at: idx)
        } else {
            var copy = manga
            copy.inLibrary = true
            copy.dateAdded = Date()
            if copy.categories.isEmpty, let first = categories.first {
                copy.categories = [first.id]
            }
            library.insert(copy, at: 0)
        }
        save()
    }

    public func setCategories(_ categoryIds: [String], for manga: Manga) {
        guard let idx = library.firstIndex(where: { $0.compositeKey == manga.compositeKey }) else { return }
        library[idx].categories = categoryIds
        save()
    }

    public func addCategory(name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        categories.append(LibraryCategory(name: trimmed, order: categories.count))
        save()
    }

    public func removeCategory(id: String) {
        categories.removeAll(where: { $0.id == id })
        for i in library.indices {
            library[i].categories.removeAll(where: { $0 == id })
        }
        save()
    }

    public func renameCategory(id: String, name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let idx = categories.firstIndex(where: { $0.id == id }) else { return }
        categories[idx].name = trimmed
        save()
    }

    public func moveCategories(from source: IndexSet, to destination: Int) {
        categories.move(fromOffsets: source, toOffset: destination)
        for i in categories.indices {
            categories[i].order = i
        }
        save()
    }

    // MARK: - Reading Progress, History & Trackers

    public func updateProgress(manga: Manga, chapter: Chapter, pageIndex: Int, totalPages: Int) {
        let key = "\(chapter.sourceId)::\(chapter.id)"
        let prev = chapterProgress[key] ?? 0
        if pageIndex > prev {
            totalPagesRead += (pageIndex - prev)
        }
        chapterProgress[key] = pageIndex
        let finished = totalPages > 0 && pageIndex >= totalPages - 1
        if finished {
            readChapters.insert(key)
            if !incognitoMode {
                syncTrackersIfLinked(manga: manga, chapterNumber: Int(chapter.chapterNumber))
            }
        }
        if let idx = library.firstIndex(where: { $0.compositeKey == manga.compositeKey }) {
            let needsLibraryTouch = library[idx].lastReadChapterId != chapter.id
                || Date().timeIntervalSince(library[idx].lastReadAt ?? .distantPast) > 5
            if needsLibraryTouch {
                library[idx].lastReadChapterId = chapter.id
                library[idx].lastReadAt = Date()
            }
        }
        lastReadChapterMap[manga.compositeKey] = chapter.id
        if !incognitoMode {
            let firstHistory = history.first
            let needsHistoryUpdate = firstHistory?.manga.compositeKey != manga.compositeKey
                || firstHistory?.chapter.id != chapter.id
                || Date().timeIntervalSince(firstHistory?.readAt ?? .distantPast) > 30
            if needsHistoryUpdate {
                recordHistory(manga: manga, chapter: chapter)
            }
        }
        save()
    }

    public func lastReadChapterId(for manga: Manga) -> String? {
        if let mapped = lastReadChapterMap[manga.compositeKey] {
            return mapped
        }
        return library.first(where: { $0.compositeKey == manga.compositeKey })?.lastReadChapterId
    }

    public func updateUnreadCount(for manga: Manga, chapters: [Chapter]) {
        let unread = chapters.filter { !isChapterRead($0) }.count
        unreadCounts[manga.compositeKey] = unread
        save()
    }

    public func importLocalCBZ(from url: URL) throws -> Manga {
        let imported = try LocalArchiveService.importCBZ(from: url)
        var manga = imported.manga
        if let firstCat = categories.first {
            manga.categories = [firstCat.id]
        }
        library.insert(manga, at: 0)
        unreadCounts[manga.compositeKey] = 1
        save()
        return manga
    }

    private func recordHistory(manga: Manga, chapter: Chapter) {
        history.removeAll(where: { $0.manga.compositeKey == manga.compositeKey && $0.chapter.id == chapter.id })
        history.insert(HistoryEntry(manga: manga, chapter: chapter, readAt: Date()), at: 0)
        if history.count > 100 {
            history = Array(history.prefix(100))
        }
    }

    public func clearHistory() {
        history.removeAll()
        save()
    }

    public func markChapterRead(_ chapter: Chapter, isRead: Bool) {
        let key = "\(chapter.sourceId)::\(chapter.id)"
        if isRead {
            readChapters.insert(key)
        } else {
            readChapters.remove(key)
        }
        save()
    }

    public func isChapterRead(_ chapter: Chapter) -> Bool {
        readChapters.contains("\(chapter.sourceId)::\(chapter.id)")
    }

    public func toggleBookmark(_ chapter: Chapter) {
        let key = "\(chapter.sourceId)::\(chapter.id)"
        if bookmarkedChapters.contains(key) {
            bookmarkedChapters.remove(key)
        } else {
            bookmarkedChapters.insert(key)
        }
        save()
    }

    public func isChapterBookmarked(_ chapter: Chapter) -> Bool {
        bookmarkedChapters.contains("\(chapter.sourceId)::\(chapter.id)")
    }

    public func savedPageIndex(for chapter: Chapter) -> Int {
        chapterProgress["\(chapter.sourceId)::\(chapter.id)"] ?? 0
    }

    public func linkAniList(manga: Manga, mediaId: Int) {
        guard let idx = library.firstIndex(where: { $0.compositeKey == manga.compositeKey }) else { return }
        library[idx].aniListId = mediaId
        save()
    }

    public func linkMAL(manga: Manga, malId: Int) {
        guard let idx = library.firstIndex(where: { $0.compositeKey == manga.compositeKey }) else { return }
        library[idx].malId = malId
        save()
    }

    private func syncTrackersIfLinked(manga: Manga, chapterNumber: Int) {
        guard chapterNumber > 0 else { return }
        let stored = library.first(where: { $0.compositeKey == manga.compositeKey }) ?? manga
        if let aniId = stored.aniListId {
            Task { try? await TrackerService.shared.updateAniListProgress(mediaId: aniId, chapterNumber: chapterNumber) }
        }
        if let malId = stored.malId {
            Task { try? await TrackerService.shared.updateMALProgress(mangaId: malId, chapterNumber: chapterNumber) }
        }
    }

    // MARK: - Updates Feed

    public func refreshLibraryUpdates() async -> Int {
        var newCount = 0
        var failedCount = 0
        var firstError: String?
        for manga in library {
            let chapters: [Chapter]
            do {
                chapters = try await ExtensionEngine.shared.getChapters(sourceId: manga.sourceId, mangaId: manga.id)
            } catch {
                failedCount += 1
                if firstError == nil { firstError = error.localizedDescription }
                continue
            }
            guard !chapters.isEmpty else { continue }
            // Process the full newest-first chapter list (not just the latest 5) so a
            // >5 chapter batch upload is never silently dropped.
            let sortedChapters = chapters.sortedForReading()
            let allKeys = sortedChapters.map { "\($0.sourceId)::\($0.id)" }
            let isFirstSnapshot = !allKeys.contains { knownChapterKeys.contains($0) }
            for (ch, key) in zip(sortedChapters, allKeys) where !knownChapterKeys.contains(key) {
                knownChapterKeys.insert(key)
                if isFirstSnapshot { continue }
                if !isChapterRead(ch) {
                    updates.insert(UpdateEntry(manga: manga, chapter: ch, discoveredAt: Date()), at: 0)
                    newCount += 1
                }
            }
        }
        updates.sort { $0.discoveredAt > $1.discoveredAt }
        if updates.count > 200 {
            updates = Array(updates.prefix(200))
        }
        lastRefreshFailedCount = failedCount
        lastRefreshError = failedCount > 0 ? (firstError ?? "Could not check \(failedCount) source(s).") : nil
        save()
        return newCount
    }

    // MARK: - Sources & Persistent KomaJS Repositories

    public func addOrUpdateSource(_ source: ExtensionSource) async throws {
        try await ExtensionEngine.shared.register(source: source)
        if !source.isBuiltIn {
            persistScript(source)
        }
        if let idx = sources.firstIndex(where: { $0.id == source.id }) {
            sources[idx] = source
        } else {
            sources.append(source)
        }
        save()
    }

    public func removeSource(_ source: ExtensionSource) async {
        await ExtensionEngine.shared.unregister(sourceId: source.id)
        if let fileURL = scriptFileURL(for: source.id) {
            try? FileManager.default.removeItem(at: fileURL)
        }
        sources.removeAll(where: { $0.id == source.id })
        save()
    }

    public var allAvailableRepoSources: [RepoSourceEntry] {
        var positions: [String: Int] = [:]
        var result: [RepoSourceEntry] = []
        for repo in savedRepos {
            for entry in repo.sources {
                if let index = positions[entry.id] {
                    if ExtensionVersion.isNewer(entry.version, than: result[index].version) {
                        result[index] = entry
                    }
                } else {
                    positions[entry.id] = result.count
                    result.append(entry)
                }
            }
        }
        return result
    }

    public func availableUpdate(for source: ExtensionSource) -> RepoSourceEntry? {
        allAvailableRepoSources.first { entry in
            entry.id == source.id && ExtensionVersion.isNewer(entry.version, than: source.version)
        }
    }

    public func addOrRefreshRepo(url rawURL: URL) async throws -> SavedRepo {
        let repo = try await ExtensionEngine.shared.fetchSavedRepo(from: rawURL)
        if let idx = savedRepos.firstIndex(where: { $0.url == repo.url }) {
            savedRepos[idx] = repo
        } else {
            savedRepos.append(repo)
        }
        if !repoURLs.contains(repo.url) {
            repoURLs.append(repo.url)
        }
        saveReposToDisk()
        save()
        return repo
    }

    public func removeRepo(url: String) {
        savedRepos.removeAll(where: { $0.url == url })
        repoURLs.removeAll(where: { $0 == url })
        saveReposToDisk()
        save()
    }

    @discardableResult
    public func refreshAllRepos() async -> String? {
        var failures: [String] = []
        for repo in savedRepos {
            guard let url = URL(string: repo.url) else { continue }
            do {
                _ = try await addOrRefreshRepo(url: url)
            } catch {
                failures.append("\(repo.name): \(error.localizedDescription)")
            }
        }
        return failures.isEmpty ? nil : failures.joined(separator: "\n")
    }

    public func installOrUpdate(entry: RepoSourceEntry) async throws {
        let source = try await ExtensionEngine.shared.installSource(from: entry)
        try await addOrUpdateSource(source)
    }

    private func scriptFileURL(for sourceId: String) -> URL? {
        guard ExtensionEngine.isValidSourceId(sourceId) else { return nil }
        return scriptsDirURL.appendingPathComponent("\(sourceId).js")
    }

    private func persistScript(_ source: ExtensionSource) {
        guard let fileURL = scriptFileURL(for: source.id) else { return }
        try? Data(source.script.utf8).write(to: fileURL, options: .atomic)
    }

    private func saveReposToDisk() {
        if let data = try? JSONEncoder().encode(savedRepos) {
            try? data.write(to: reposFileURL, options: .atomic)
        }
    }

    // MARK: - Backup, Auto-Backup & Tachimanga/Suwayomi Import

    public func exportBackupData() throws -> Data {
        let state = makePersistedState()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(state)
    }

    public func importAnyBackupData(_ data: Data) async throws -> String {
        // 1. Try KomaReader native JSON backup
        if let decoded = try? JSONDecoder().decode(PersistedState.self, from: data) {
            self.library = decoded.library
            self.sources = hydratedSources(decoded.sources)
            self.repoURLs = decoded.repoURLs
            if let cats = decoded.categories, !cats.isEmpty { self.categories = cats }
            self.defaultReadingMode = decoded.defaultReadingMode
            if let sort = decoded.librarySortOrder { self.librarySortOrder = sort }
            self.chapterProgress = decoded.chapterProgress
            self.readChapters = decoded.readChapters
            self.bookmarkedChapters = decoded.bookmarkedChapters ?? []
            self.history = decoded.history ?? []
            self.updates = decoded.updates ?? []
            self.knownChapterKeys = decoded.knownChapterKeys ?? []
            save()
            await bootstrapExtensions()
            return "Restored \(decoded.library.count) manga from KomaReader backup."
        }

        // 2. Try Tachimanga `.tmb` (ZIP / SQLite) or `.tachibk` (gzipped protobuf)
        let isZipOrSQLite = (data.count >= 4 && data[data.startIndex] == 0x50 && data[data.startIndex + 1] == 0x4B)
            || (data.count >= 16 && String(data: data.prefix(15), encoding: .utf8) == "SQLite format 3")
        let result = isZipOrSQLite ? try TmbImporter.parse(data: data) : try TachibkImporter.parse(data: data)
        var added = 0
        for cat in result.categories where !categories.contains(where: { $0.name.lowercased() == cat.name.lowercased() }) {
            categories.append(cat)
        }
        for imported in result.manga {
            if !library.contains(where: { $0.title.lowercased() == imported.title.lowercased() }) {
                library.append(imported)
                added += 1
            }
        }
        readChapters.formUnion(result.readChapterKeys)
        for (k, v) in result.chapterProgress {
            chapterProgress[k] = max(chapterProgress[k] ?? 0, v)
        }
        save()
        return "Imported \(added) manga and \(result.readChapterKeys.count) read chapters from Tachimanga/Suwayomi backup."
    }

    public func performAutoBackupIfNeeded(force: Bool = false) {
        guard didHydratePersistedState, autoBackupEnabled || force else { return }
        if !force, let last = lastAutoBackupAt, Date().timeIntervalSince(last) < 60 * 60 * 12 {
            return
        }
        guard !library.isEmpty || force else { return }
        let snapshot = makePersistedState()
        let stamp = Self.backupTimestamp()
        let fileURL = backupsDirURL.appendingPathComponent("AutoBackup-\(stamp).json")
        let backupsDir = backupsDirURL
        lastAutoBackupAt = Date()
        saveQueue.async {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            if let data = try? encoder.encode(snapshot) {
                try? data.write(to: fileURL, options: .atomic)
            }
            let urls = (try? FileManager.default.contentsOfDirectory(
                at: backupsDir,
                includingPropertiesForKeys: nil,
                options: .skipsHiddenFiles
            )) ?? []
            let existing = urls.sorted { $0.lastPathComponent > $1.lastPathComponent }
            if existing.count > 5 {
                for oldURL in existing.dropFirst(5) {
                    try? FileManager.default.removeItem(at: oldURL)
                }
            }
        }
        save()
    }

    private nonisolated static func backupTimestamp() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate, .withTime]
        return formatter.string(from: Date()).replacingOccurrences(of: ":", with: "-")
    }

    public func listAutoBackups() -> [URL] {
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: backupsDirURL,
            includingPropertiesForKeys: [.creationDateKey],
            options: .skipsHiddenFiles
        )) ?? []
        return urls.sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    // MARK: - Persistence

    public func togglePinSource(_ sourceId: String) {
        if pinnedSourceIds.contains(sourceId) {
            pinnedSourceIds.remove(sourceId)
        } else {
            pinnedSourceIds.insert(sourceId)
        }
        save()
    }

    private func makePersistedState(includeScripts: Bool = true) -> PersistedState {
        let persistedSources = includeScripts ? sources : sources.map { source in
            var stripped = source
            stripped.script = ""
            return stripped
        }
        return PersistedState(
            library: library,
            sources: persistedSources,
            repoURLs: repoURLs,
            categories: categories,
            defaultReadingMode: defaultReadingMode,
            librarySortOrder: librarySortOrder,
            chapterProgress: chapterProgress,
            readChapters: readChapters,
            bookmarkedChapters: bookmarkedChapters,
            history: history,
            updates: updates,
            knownChapterKeys: knownChapterKeys,
            autoBackupEnabled: autoBackupEnabled,
            lastAutoBackupAt: lastAutoBackupAt,
            suwayomiServerURL: suwayomiServerURL,
            incognitoMode: incognitoMode,
            unreadCounts: unreadCounts,
            totalPagesRead: totalPagesRead,
            pinnedSourceIds: pinnedSourceIds,
            showNSFW: showNSFW,
            autoUpdateCovers: autoUpdateCovers,
            lastReadChapterMap: lastReadChapterMap
        )
    }

    public func save() {
        guard didHydratePersistedState else { return }
        pendingSaveTask?.cancel()
        pendingSaveTask = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(500))
            } catch {
                return
            }
            guard !Task.isCancelled, let self else { return }
            let snapshot = self.makePersistedState(includeScripts: false)
            let url = self.stateFileURL
            self.saveQueue.async {
                if let data = try? JSONEncoder().encode(snapshot) {
                    try? data.write(to: url, options: .atomic)
                }
            }
        }
    }

    /// Flushes any debounced state and learned-filter writes immediately.
    /// Call on `scenePhase == .background` / `.inactive` so pending changes are never lost.
    public func flushPendingSaves() {
        guard didHydratePersistedState else { return }
        pendingSaveTask?.cancel()
        pendingSaveTask = nil
        let snapshot = makePersistedState(includeScripts: false)
        let stateURL = stateFileURL
        saveQueue.async {
            if let data = try? JSONEncoder().encode(snapshot) {
                try? data.write(to: stateURL, options: .atomic)
            }
        }

        let pendingIds = Set(learnedFilterSaveTasks.keys)
        for task in learnedFilterSaveTasks.values {
            task.cancel()
        }
        learnedFilterSaveTasks.removeAll()
        let dir = learnedFiltersDirURL
        let queue = saveQueue
        for sourceId in pendingIds {
            guard let snapshot = learnedFilters[sourceId] else { continue }
            let url = dir.appendingPathComponent("\(sourceId).json")
            queue.async {
                if let data = try? JSONEncoder().encode(snapshot) {
                    try? data.write(to: url, options: .atomic)
                }
            }
        }
    }

    private func hydratedSources(_ decodedSources: [ExtensionSource]) -> [ExtensionSource] {
        decodedSources.map { source in
            if !source.script.isEmpty { return source }
            var hydrated = source
            if source.isBuiltIn {
                hydrated.script = BuiltInExtensions.all.first(where: { $0.id == source.id })?.script ?? ""
            } else if let fileURL = scriptFileURL(for: source.id) {
                if let data = try? Data(contentsOf: fileURL), let text = String(data: data, encoding: .utf8) {
                    hydrated.script = text
                }
            }
            return hydrated
        }
    }

    private func applyPersistedState(_ decoded: PersistedState) {
        self.library = decoded.library
        self.sources = hydratedSources(decoded.sources)
        self.repoURLs = decoded.repoURLs
        if let cats = decoded.categories, !cats.isEmpty { self.categories = cats }
        self.defaultReadingMode = decoded.defaultReadingMode
        if let sort = decoded.librarySortOrder { self.librarySortOrder = sort }
        self.chapterProgress = decoded.chapterProgress
        self.readChapters = decoded.readChapters
        self.bookmarkedChapters = decoded.bookmarkedChapters ?? []
        self.history = decoded.history ?? []
        self.updates = decoded.updates ?? []
        self.knownChapterKeys = decoded.knownChapterKeys ?? []
        self.autoBackupEnabled = decoded.autoBackupEnabled ?? true
        self.lastAutoBackupAt = decoded.lastAutoBackupAt
        self.suwayomiServerURL = decoded.suwayomiServerURL ?? ""
        self.incognitoMode = decoded.incognitoMode ?? false
        self.unreadCounts = decoded.unreadCounts ?? [:]
        self.totalPagesRead = decoded.totalPagesRead ?? 0
        if let pinned = decoded.pinnedSourceIds { self.pinnedSourceIds = pinned }
        self.showNSFW = decoded.showNSFW ?? false
        self.autoUpdateCovers = decoded.autoUpdateCovers ?? true
        self.lastReadChapterMap = decoded.lastReadChapterMap ?? [:]
        UserDefaults.standard.set(self.showNSFW, forKey: "koma.nsfw.enabled")
    }
}
