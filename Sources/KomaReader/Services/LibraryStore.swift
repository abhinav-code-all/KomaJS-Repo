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
    private let learnedFiltersFileURL: URL

    public struct LearnedFilterSet: Codable, Sendable {
        public var tags: Set<String> = []
        public var genres: Set<String> = []
        public var themes: Set<String> = []
        public var artists: Set<String> = []
        public var groups: Set<String> = []

        public init() {}
    }

    private struct PersistedState: Codable {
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
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: backups, withIntermediateDirectories: true)
        try? FileManager.default.createDirectory(at: scriptsDir, withIntermediateDirectories: true)
        self.stateFileURL = dir.appendingPathComponent("state.json")
        self.backupsDirURL = backups
        self.extensionsDirURL = extDir
        self.scriptsDirURL = scriptsDir
        self.reposFileURL = extDir.appendingPathComponent("repos.json")
        self.learnedFiltersFileURL = extDir.appendingPathComponent("learned_filters.json")
        load()
        loadSavedRepos()
        loadLearnedFilters()
    }

    public func bootstrapExtensions() async {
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

    public func recordLearnedFilters(
        sourceId: String,
        tags: [String] = [],
        genres: [String] = [],
        themes: [String] = [],
        artists: [String] = [],
        groups: [String] = []
    ) {
        var set = learnedFilters[sourceId] ?? LearnedFilterSet()
        let clean: ([String]) -> [String] = { list in
            list.map {
                $0.replacingOccurrences(of: #"\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]?)\s*$"#, with: "", options: .regularExpression)
                  .trimmingCharacters(in: .whitespacesAndNewlines)
            }.filter { $0.count > 1 && $0.count < 48 }
        }
        let prevCount = set.tags.count + set.genres.count + set.themes.count + set.artists.count + set.groups.count
        set.tags.formUnion(clean(tags))
        set.genres.formUnion(clean(genres))
        set.themes.formUnion(clean(themes))
        set.artists.formUnion(clean(artists))
        set.groups.formUnion(clean(groups))
        let newCount = set.tags.count + set.genres.count + set.themes.count + set.artists.count + set.groups.count
        if newCount > prevCount {
            learnedFilters[sourceId] = set
            saveLearnedFilters()
        }
    }

    public func mergedSchema(_ base: ExtensionFilterSchema, sourceId: String) -> ExtensionFilterSchema {
        guard let learned = learnedFilters[sourceId] else { return base }
        var out = base
        if !learned.tags.isEmpty {
            out.tags = Array(Set((out.tags ?? []) + Array(learned.tags))).sorted()
        }
        if !out.isDoujinshiSource {
            if !learned.genres.isEmpty {
                out.genres = Array(Set((out.genres ?? []) + Array(learned.genres))).sorted()
            }
            if !learned.themes.isEmpty {
                out.themes = Array(Set((out.themes ?? []) + Array(learned.themes))).sorted()
            }
        }
        if !learned.artists.isEmpty {
            out.artists = Array(Set((out.artists ?? []) + Array(learned.artists))).sorted()
        }
        if !learned.groups.isEmpty {
            out.groups = Array(Set((out.groups ?? []) + Array(learned.groups))).sorted()
        }
        return out
    }

    private func saveLearnedFilters() {
        if let data = try? JSONEncoder().encode(learnedFilters) {
            try? data.write(to: learnedFiltersFileURL, options: .atomic)
        }
    }

    private func loadLearnedFilters() {
        guard let data = try? Data(contentsOf: learnedFiltersFileURL),
              let decoded = try? JSONDecoder().decode([String: LearnedFilterSet].self, from: data) else {
            return
        }
        self.learnedFilters = decoded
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
            library[idx].lastReadChapterId = chapter.id
            library[idx].lastReadAt = Date()
        }
        lastReadChapterMap[manga.compositeKey] = chapter.id
        if !incognitoMode {
            recordHistory(manga: manga, chapter: chapter)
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
        for manga in library {
            guard let chapters = try? await ExtensionEngine.shared.getChapters(sourceId: manga.sourceId, mangaId: manga.id) else {
                continue
            }
            for ch in chapters.prefix(5) {
                let key = "\(ch.sourceId)::\(ch.id)"
                if !knownChapterKeys.contains(key) {
                    knownChapterKeys.insert(key)
                    if !isChapterRead(ch) {
                        updates.insert(UpdateEntry(manga: manga, chapter: ch, discoveredAt: Date()), at: 0)
                        newCount += 1
                    }
                }
            }
        }
        if updates.count > 200 {
            updates = Array(updates.prefix(200))
        }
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
        let fileURL = scriptsDirURL.appendingPathComponent("\(source.id).js")
        try? FileManager.default.removeItem(at: fileURL)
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

    public func refreshAllRepos() async {
        for repo in savedRepos {
            if let url = URL(string: repo.url) {
                _ = try? await addOrRefreshRepo(url: url)
            }
        }
    }

    public func installOrUpdate(entry: RepoSourceEntry) async throws {
        let source = try await ExtensionEngine.shared.installSource(from: entry)
        try await addOrUpdateSource(source)
    }

    private func persistScript(_ source: ExtensionSource) {
        let fileURL = scriptsDirURL.appendingPathComponent("\(source.id).js")
        try? Data(source.script.utf8).write(to: fileURL, options: .atomic)
    }

    private func saveReposToDisk() {
        if let data = try? JSONEncoder().encode(savedRepos) {
            try? data.write(to: reposFileURL, options: .atomic)
        }
    }

    private func loadSavedRepos() {
        guard let data = try? Data(contentsOf: reposFileURL),
              let decoded = try? JSONDecoder().decode([SavedRepo].self, from: data) else {
            return
        }
        self.savedRepos = decoded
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
            self.sources = decoded.sources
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
        guard autoBackupEnabled || force else { return }
        if !force, let last = lastAutoBackupAt, Date().timeIntervalSince(last) < 60 * 60 * 12 {
            return
        }
        guard !library.isEmpty || force else { return }
        guard let data = try? exportBackupData() else { return }

        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withFullDate, .withTime]
        let stamp = formatter.string(from: Date()).replacingOccurrences(of: ":", with: "-")
        let fileURL = backupsDirURL.appendingPathComponent("AutoBackup-\(stamp).json")
        try? data.write(to: fileURL, options: .atomic)
        lastAutoBackupAt = Date()

        // Keep only the 5 most recent auto-backups
        let existing = listAutoBackups()
        if existing.count > 5 {
            for oldURL in existing.dropFirst(5) {
                try? FileManager.default.removeItem(at: oldURL)
            }
        }
        save()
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

    private func makePersistedState() -> PersistedState {
        PersistedState(
            library: library,
            sources: sources,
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
        let state = makePersistedState()
        if let data = try? JSONEncoder().encode(state) {
            try? data.write(to: stateFileURL, options: .atomic)
        }
    }

    private func load() {
        guard let data = try? Data(contentsOf: stateFileURL),
              let decoded = try? JSONDecoder().decode(PersistedState.self, from: data) else {
            return
        }
        self.library = decoded.library
        self.sources = decoded.sources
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
