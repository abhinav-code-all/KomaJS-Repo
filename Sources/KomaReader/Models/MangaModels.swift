import Foundation
import SwiftUI
import Observation

public enum ReadingMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case rtl = "Right to Left (Manga)"
    case ltr = "Left to Right (Comic)"
    case doublePage = "Double Page Spread"
    case webtoon = "Vertical Webtoon"

    public var id: String { rawValue }
}

public enum LibrarySortOrder: String, Codable, CaseIterable, Identifiable, Sendable {
    case lastRead = "Last Read"
    case titleAZ = "Title (A–Z)"
    case dateAdded = "Date Added"

    public var id: String { rawValue }
}

public struct LibraryCategory: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var order: Int

    public init(id: String = UUID().uuidString, name: String, order: Int = 0) {
        self.id = id
        self.name = name
        self.order = order
    }
}

public struct ExtensionSource: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public var name: String
    public var version: String
    public var language: String
    public var baseURL: String
    public var script: String
    public var iconURL: String?
    public var isEnabled: Bool
    public var isBuiltIn: Bool
    public var isNSFW: Bool

    public init(
        id: String,
        name: String,
        version: String,
        language: String = "en",
        baseURL: String,
        script: String,
        iconURL: String? = nil,
        isEnabled: Bool = true,
        isBuiltIn: Bool = false,
        isNSFW: Bool = false
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.language = language
        self.baseURL = baseURL
        self.script = script
        self.iconURL = iconURL
        self.isEnabled = isEnabled
        self.isBuiltIn = isBuiltIn
        self.isNSFW = isNSFW
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decode(String.self, forKey: .name)
        self.version = try c.decode(String.self, forKey: .version)
        self.language = try c.decodeIfPresent(String.self, forKey: .language) ?? "en"
        self.baseURL = try c.decode(String.self, forKey: .baseURL)
        self.script = try c.decode(String.self, forKey: .script)
        self.iconURL = try c.decodeIfPresent(String.self, forKey: .iconURL)
        self.isEnabled = try c.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.isBuiltIn = try c.decodeIfPresent(Bool.self, forKey: .isBuiltIn) ?? false
        self.isNSFW = try c.decodeIfPresent(Bool.self, forKey: .isNSFW) ?? false
    }
}

public struct RepoManifest: Codable, Sendable {
    public let name: String
    public let iconURL: String?
    public let sources: [RepoSourceEntry]

    public init(name: String, iconURL: String? = nil, sources: [RepoSourceEntry]) {
        self.name = name
        self.iconURL = iconURL
        self.sources = sources
    }

    enum CodingKeys: String, CodingKey {
        case name
        case repoName
        case repoIcon
        case iconURL
        case sources
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try c.decodeIfPresent(String.self, forKey: .repoName)
            ?? c.decodeIfPresent(String.self, forKey: .name)
            ?? "KomaJS Repo"
        self.iconURL = try c.decodeIfPresent(String.self, forKey: .repoIcon)
            ?? c.decodeIfPresent(String.self, forKey: .iconURL)
        self.sources = try c.decodeIfPresent([RepoSourceEntry].self, forKey: .sources) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .repoName)
        try c.encodeIfPresent(iconURL, forKey: .repoIcon)
        try c.encode(sources, forKey: .sources)
    }
}

public struct RepoSourceEntry: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let version: String
    public let language: String
    public let baseURL: String
    public let scriptURL: String
    public let iconURL: String?
    public let isNsfw: Bool
    public let tags: [String]
    public let description: String?

    public init(
        id: String,
        name: String,
        version: String,
        language: String = "en",
        baseURL: String,
        scriptURL: String,
        iconURL: String? = nil,
        isNsfw: Bool = false,
        tags: [String] = [],
        description: String? = nil
    ) {
        self.id = id
        self.name = name
        self.version = version
        self.language = language
        self.baseURL = baseURL
        self.scriptURL = scriptURL
        self.iconURL = iconURL
        self.isNsfw = isNsfw
        self.tags = tags
        self.description = description
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decode(String.self, forKey: .name)
        self.version = try c.decodeIfPresent(String.self, forKey: .version) ?? "1.0.0"
        self.language = try c.decodeIfPresent(String.self, forKey: .language) ?? "en"
        self.baseURL = try c.decode(String.self, forKey: .baseURL)
        self.scriptURL = try c.decode(String.self, forKey: .scriptURL)
        self.iconURL = try c.decodeIfPresent(String.self, forKey: .iconURL)
        self.isNsfw = try c.decodeIfPresent(Bool.self, forKey: .isNsfw) ?? false
        self.tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
        self.description = try c.decodeIfPresent(String.self, forKey: .description)
    }
}

public struct SavedRepo: Identifiable, Codable, Hashable, Sendable {
    public var id: String { url }
    public let url: String
    public var name: String
    public var iconURL: String?
    public var lastSyncedAt: Date
    public var sources: [RepoSourceEntry]

    public init(url: String, name: String, iconURL: String? = nil, lastSyncedAt: Date = Date(), sources: [RepoSourceEntry] = []) {
        self.url = url
        self.name = name
        self.iconURL = iconURL
        self.lastSyncedAt = lastSyncedAt
        self.sources = sources
    }
}

public enum ExtensionVersion {
    /// Returns true if `candidate` is strictly newer than `current` (e.g. "1.3.0" > "1.2.1").
    public static func isNewer(_ candidate: String, than current: String) -> Bool {
        let a = candidate.split(separator: ".").compactMap { Int($0) }
        let b = current.split(separator: ".").compactMap { Int($0) }
        let count = max(a.count, b.count)
        for i in 0..<count {
            let av = i < a.count ? a[i] : 0
            let bv = i < b.count ? b[i] : 0
            if av != bv { return av > bv }
        }
        return false
    }
}

/// Filter schema returned by extensions with full site capabilities
public struct ExtensionFilterSchema: Codable, Sendable {
    public var genres: [String]?
    public var themes: [String]?
    public var types: [String]?
    public var statuses: [String]?
    public var sorts: [String]?
    public var languages: [String]?
    public var popularWindows: [String]?
    public var tags: [String]?
    public var artists: [String]?
    public var groups: [String]?
    public var parodies: [String]?
    
    /// Whether the extension supports exclude tags/genres
    public var supportsExcludeTags: Bool = false
    /// Whether the extension supports tag autocomplete
    public var supportsTagAutocomplete: Bool = false
    /// Whether the extension supports artist autocomplete
    public var supportsArtistAutocomplete: Bool = false
    /// Whether the extension supports group autocomplete
    public var supportsGroupAutocomplete: Bool = false
    /// Whether the extension supports parody autocomplete
    public var supportsParodyAutocomplete: Bool = false
    /// Whether the extension supports min pages filter
    public var supportsMinPagesFilter: Bool = false
    /// Whether the extension supports min chapters filter
    public var supportsChaptersFilter: Bool = false
    /// Whether this is a doujinshi source (affects filter options)
    public var isDoujinshiSource: Bool = false
    
    /// Optional count limits returned by extension
    public var maxTags: Int?
    public var maxArtists: Int?
    public var maxGroups: Int?

    // MARK: - Default Values (kept for backward compatibility)
    public static let defaultGenres: [String] = [
        "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy", "Harem",
        "Historical", "Horror", "Josei", "Martial Arts", "Mature", "Mecha",
        "Mystery", "Psychological", "Romance", "Sci-Fi", "Seinen", "Shoujo",
        "Shounen", "Slice of Life", "Smut", "Sports", "Supernatural",
        "Thriller", "Tragedy", "Yuri", "Yaoi", "Doujinshi"
    ]

    public static let defaultThemes: [String] = [
        "Isekai", "Murim", "Regression", "Reincarnation", "System",
        "Tower/Dungeon", "Villainess", "School Life", "Academy", "Magic",
        "Monsters", "Demons", "Time Travel", "Office Workers", "Survival",
        "Post-Apocalyptic", "Gender Bender"
    ]

    public static let defaultTypes: [String] = [
        "All", "Manga", "Manhwa", "Manhua", "Doujinshi", "One-shot", "Webtoon"
    ]

    /// English default, Japanese second so users can scroll Japanese easily.
    public static let defaultLanguages: [String] = [
        "English", "Japanese", "Chinese", "Korean", "Translated", "All"
    ]

    public static let defaultPopularWindows: [String] = [
        "All-Time", "Today", "Week"
    ]

    public init(
        genres: [String]? = nil,
        themes: [String]? = nil,
        types: [String]? = nil,
        statuses: [String]? = nil,
        sorts: [String]? = nil,
        languages: [String]? = nil,
        popularWindows: [String]? = nil,
        tags: [String]? = nil,
        artists: [String]? = nil,
        groups: [String]? = nil,
        parodies: [String]? = nil,
        supportsExcludeTags: Bool = false,
        supportsTagAutocomplete: Bool = false,
        supportsArtistAutocomplete: Bool = false,
        supportsGroupAutocomplete: Bool = false,
        supportsParodyAutocomplete: Bool = false,
        supportsMinPagesFilter: Bool = false,
        supportsChaptersFilter: Bool = false,
        isDoujinshiSource: Bool = false,
        maxTags: Int? = nil,
        maxArtists: Int? = nil,
        maxGroups: Int? = nil
    ) {
        self.genres = genres
        self.themes = themes
        self.types = types
        self.statuses = statuses
        self.sorts = sorts
        self.languages = languages
        self.popularWindows = popularWindows
        self.tags = tags
        self.artists = artists
        self.groups = groups
        self.parodies = parodies
        self.supportsExcludeTags = supportsExcludeTags
        self.supportsTagAutocomplete = supportsTagAutocomplete
        self.supportsArtistAutocomplete = supportsArtistAutocomplete
        self.supportsGroupAutocomplete = supportsGroupAutocomplete
        self.supportsParodyAutocomplete = supportsParodyAutocomplete
        self.supportsMinPagesFilter = supportsMinPagesFilter
        self.supportsChaptersFilter = supportsChaptersFilter
        self.isDoujinshiSource = isDoujinshiSource
        self.maxTags = maxTags
        self.maxArtists = maxArtists
        self.maxGroups = maxGroups
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.genres = try c.decodeIfPresent([String].self, forKey: .genres)
        self.themes = try c.decodeIfPresent([String].self, forKey: .themes)
        self.types = try c.decodeIfPresent([String].self, forKey: .types)
        self.statuses = try c.decodeIfPresent([String].self, forKey: .statuses)
        self.sorts = try c.decodeIfPresent([String].self, forKey: .sorts)
        self.languages = try c.decodeIfPresent([String].self, forKey: .languages)
        self.popularWindows = try c.decodeIfPresent([String].self, forKey: .popularWindows)
        self.tags = try c.decodeIfPresent([String].self, forKey: .tags)
        self.artists = try c.decodeIfPresent([String].self, forKey: .artists)
        self.groups = try c.decodeIfPresent([String].self, forKey: .groups)
        self.parodies = try c.decodeIfPresent([String].self, forKey: .parodies)
        self.supportsExcludeTags = try c.decodeIfPresent(Bool.self, forKey: .supportsExcludeTags) ?? false
        self.supportsTagAutocomplete = try c.decodeIfPresent(Bool.self, forKey: .supportsTagAutocomplete) ?? false
        self.supportsArtistAutocomplete = try c.decodeIfPresent(Bool.self, forKey: .supportsArtistAutocomplete) ?? false
        self.supportsGroupAutocomplete = try c.decodeIfPresent(Bool.self, forKey: .supportsGroupAutocomplete) ?? false
        self.supportsParodyAutocomplete = try c.decodeIfPresent(Bool.self, forKey: .supportsParodyAutocomplete) ?? false
        self.supportsMinPagesFilter = try c.decodeIfPresent(Bool.self, forKey: .supportsMinPagesFilter) ?? false
        self.supportsChaptersFilter = try c.decodeIfPresent(Bool.self, forKey: .supportsChaptersFilter) ?? false
        self.isDoujinshiSource = try c.decodeIfPresent(Bool.self, forKey: .isDoujinshiSource) ?? false
        self.maxTags = try c.decodeIfPresent(Int.self, forKey: .maxTags)
        self.maxArtists = try c.decodeIfPresent(Int.self, forKey: .maxArtists)
        self.maxGroups = try c.decodeIfPresent(Int.self, forKey: .maxGroups)
    }

    enum CodingKeys: String, CodingKey {
        case genres, themes, types, statuses, sorts, languages, popularWindows
        case tags, artists, groups, parodies
        case supportsExcludeTags, supportsTagAutocomplete, supportsArtistAutocomplete
        case supportsGroupAutocomplete, supportsParodyAutocomplete, supportsMinPagesFilter, supportsChaptersFilter
        case isDoujinshiSource, maxTags, maxArtists, maxGroups
    }
}

// MARK: - Feed State Management

public final class FeedState: ObservableObject {
    @Published public private(set) var feedKey: String = ""
    @Published public private(set) var currentPage: Int = 1

    public init() {}
    
    public func setKey(_ key: String) {
        self.feedKey = key
    }
    
    public func reset() {
        feedKey = ""
        currentPage = 1
    }
    
    public func load(key: String, page: Int = 1) {
        self.feedKey = key
        self.currentPage = page
    }
}

public final class ScrollPositionTracker: ObservableObject {
    @Published public private(set) var itemId: String?
    @Published public private(set) var scrollOffset: CGFloat = 0

    public init() {}
    
    public func updatePosition(id: String?, offset: CGFloat) {
        // Only update if we have an id or if moving forward
        if let id = id {
            self.itemId = id
            self.scrollOffset = offset
        } else if offset > scrollOffset + 100 {
            self.scrollOffset = offset
        }
    }
    
    public func reset() {
        itemId = nil
        scrollOffset = 0
    }
    
    public var savedPosition: (String?, CGFloat) {
        (itemId, scrollOffset)
    }
}

// MARK: - Feed Cache

@Observable
public final class FeedCache {
    public private(set) var key: String = ""
    public private(set) var results: [Manga] = []
    public private(set) var currentPage: Int = 1
    public private(set) var hasMorePages: Bool = true
    @ObservationIgnored private var lastScrollOffset: CGFloat = 0
    @ObservationIgnored private var lastMangaId: String?

    public init() {}
    
    public static func makeKey(sourceId: String, feedMode: String, searchText: String, filterHash: Int) -> String {
        "\(sourceId)|\(feedMode)|\(searchText)|\(filterHash)"
    }
    
    public func load(key: String, results: [Manga], page: Int, hasMore: Bool) {
        if self.key != key {
            lastScrollOffset = 0
            lastMangaId = nil
        }
        self.key = key
        self.results = results
        self.currentPage = page
        self.hasMorePages = hasMore
    }
    
    public func hasCachedResults(for key: String) -> Bool {
        return self.key == key && !results.isEmpty
    }
    
    public func restoreScrollPosition(lastMangaId: String?, offset: CGFloat) {
        self.lastMangaId = lastMangaId
        self.lastScrollOffset = offset
    }
    
    public var savedScrollPosition: (mangaId: String?, offset: CGFloat) {
        (lastMangaId, lastScrollOffset)
    }
    
    public func reset() {
        key = ""
        results = []
        currentPage = 1
        hasMorePages = true
        lastScrollOffset = 0
        lastMangaId = nil
    }
}

public struct Manga: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let sourceId: String
    public var title: String
    public var coverURL: String?
    public var author: String?
    public var status: String?
    public var summary: String?
    public var genres: [String]
    public var themes: [String]
    public var tags: [String]
    public var artists: [String]
    public var groups: [String]
    public var parodies: [String]
    public var inLibrary: Bool
    public var categories: [String]
    public var preferredReadingMode: ReadingMode?
    public var lastReadChapterId: String?
    public var lastReadAt: Date?
    public var dateAdded: Date?
    public var aniListId: Int?
    public var malId: Int?

    public init(
        id: String,
        sourceId: String,
        title: String,
        coverURL: String? = nil,
        author: String? = nil,
        status: String? = nil,
        summary: String? = nil,
        genres: [String] = [],
        themes: [String] = [],
        tags: [String] = [],
        artists: [String] = [],
        groups: [String] = [],
        parodies: [String] = [],
        inLibrary: Bool = false,
        categories: [String] = [],
        preferredReadingMode: ReadingMode? = nil,
        lastReadChapterId: String? = nil,
        lastReadAt: Date? = nil,
        dateAdded: Date? = nil,
        aniListId: Int? = nil,
        malId: Int? = nil
    ) {
        self.id = id
        self.sourceId = sourceId
        self.title = title
        self.coverURL = coverURL
        self.author = author
        self.status = status
        self.summary = summary
        self.genres = genres
        self.themes = themes
        self.tags = tags
        self.artists = artists
        self.groups = groups
        self.parodies = parodies
        self.inLibrary = inLibrary
        self.categories = categories
        self.preferredReadingMode = preferredReadingMode
        self.lastReadChapterId = lastReadChapterId
        self.lastReadAt = lastReadAt
        self.dateAdded = dateAdded
        self.aniListId = aniListId
        self.malId = malId
    }

    enum CodingKeys: String, CodingKey {
        case id, sourceId, title, coverURL, author, status, summary
        case genres, themes, tags, artists, groups, parodies
        case inLibrary, categories, preferredReadingMode, lastReadChapterId, lastReadAt
        case dateAdded, aniListId, malId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.sourceId = try c.decode(String.self, forKey: .sourceId)
        self.title = try c.decode(String.self, forKey: .title)
        self.coverURL = try c.decodeIfPresent(String.self, forKey: .coverURL)
        self.author = try c.decodeIfPresent(String.self, forKey: .author)
        self.status = try c.decodeIfPresent(String.self, forKey: .status)
        self.summary = try c.decodeIfPresent(String.self, forKey: .summary)
        self.genres = try c.decodeIfPresent([String].self, forKey: .genres) ?? []
        self.themes = try c.decodeIfPresent([String].self, forKey: .themes) ?? []
        self.tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
        self.artists = try c.decodeIfPresent([String].self, forKey: .artists) ?? []
        self.groups = try c.decodeIfPresent([String].self, forKey: .groups) ?? []
        self.parodies = try c.decodeIfPresent([String].self, forKey: .parodies) ?? []
        self.inLibrary = try c.decodeIfPresent(Bool.self, forKey: .inLibrary) ?? false
        self.categories = try c.decodeIfPresent([String].self, forKey: .categories) ?? []
        self.preferredReadingMode = try c.decodeIfPresent(ReadingMode.self, forKey: .preferredReadingMode)
        self.lastReadChapterId = try c.decodeIfPresent(String.self, forKey: .lastReadChapterId)
        self.lastReadAt = try c.decodeIfPresent(Date.self, forKey: .lastReadAt)
        self.dateAdded = try c.decodeIfPresent(Date.self, forKey: .dateAdded)
        self.aniListId = try c.decodeIfPresent(Int.self, forKey: .aniListId)
        self.malId = try c.decodeIfPresent(Int.self, forKey: .malId)
    }

    /// Composite key so the same manga ID across different sources never collides.
    public var compositeKey: String {
        "\(sourceId)::\(id)"
    }
}

public struct Chapter: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let mangaId: String
    public let sourceId: String
    public var title: String
    public var chapterNumber: Double
    public var scanlator: String?
    public var uploadedAt: String?
    public var isRead: Bool
    public var isBookmarked: Bool
    public var lastPageIndex: Int

    public init(
        id: String,
        mangaId: String,
        sourceId: String,
        title: String,
        chapterNumber: Double,
        scanlator: String? = nil,
        uploadedAt: String? = nil,
        isRead: Bool = false,
        isBookmarked: Bool = false,
        lastPageIndex: Int = 0
    ) {
        self.id = id
        self.mangaId = mangaId
        self.sourceId = sourceId
        self.title = title
        self.chapterNumber = chapterNumber
        self.scanlator = scanlator
        self.uploadedAt = uploadedAt
        self.isRead = isRead
        self.isBookmarked = isBookmarked
        self.lastPageIndex = lastPageIndex
    }
}

public extension Array where Element == Chapter {
    /// Canonical newest-first chapter ordering used by detail, updates, and reader navigation.
    func sortedForReading() -> [Chapter] {
        sorted { lhs, rhs in
            if lhs.chapterNumber != rhs.chapterNumber {
                return lhs.chapterNumber > rhs.chapterNumber
            }
            let lhsUpload = lhs.uploadedAt ?? ""
            let rhsUpload = rhs.uploadedAt ?? ""
            if lhsUpload != rhsUpload {
                return lhsUpload > rhsUpload
            }
            let titleOrder = lhs.title.localizedStandardCompare(rhs.title)
            if titleOrder != .orderedSame {
                return titleOrder == .orderedAscending
            }
            return lhs.id < rhs.id
        }
    }
}

// MARK: - Filter Suggestions

/// Represents a live filter suggestion from site autocomplete or local matching
public struct FilterSuggestion: Identifiable, Codable, Hashable, Sendable {
    public let id: String  // "name::kind" or unique slug
    public let name: String  // Display name
    public let slug: String  // URL-safe identifier
    public let kind: String  // "tag", "artist", "group", "genre", "theme", "type"
    public let count: Int?  // Item count from site (e.g., number of manga)
    public let isFuzzyMatch: Bool  // True if matched via fuzzy string matching
    
    public init(
        name: String,
        slug: String? = nil,
        kind: String,
        count: Int? = nil,
        isFuzzyMatch: Bool = false
    ) {
        // Normalize slug for stability
        let normalizedSlug = slug ?? name.lowercased().replacingOccurrences(of: " ", with: "-")
        self.id = "\(normalizedSlug)::\(kind)"
        self.name = name
        self.slug = normalizedSlug
        self.kind = kind
        self.count = count
        self.isFuzzyMatch = isFuzzyMatch
    }
}

// MARK: - Updated FilterSelection

/// Represents current filter selections for manga browsing
public struct FilterSelection: Codable, Hashable, Sendable {
    // Core filter options
    public var genres: [String] = []
    public var excludedGenres: [String] = []
    public var themes: [String] = []
    public var excludedThemes: [String] = []
    public var parodies: [String] = []
    public var types: [String] = ["All"]  // Multiple types supported
    
    // Status and sorting
    public var status: String = "Any"
    public var sort: String = "Popular"
    public var popularWindow: String = "All-Time"
    public var language: String = "English"
    
    // Tag/artist/group support - string format for backward compatibility with JS
    // AND/OR logic: comma-separated for OR, space-separated for AND
    public var tags: String = ""       // e.g., "tag1, tag2 tag3"
    public var excludeTags: String = "" // Tags to exclude
    public var artist: String = ""     // Artist filter
    public var group: String = ""      // Group/Circle filter
    
    // Min filters
    public var minPages: Int = 0
    public var minChapters: Int = 0
    
    // MARK: - Computed Properties for Backward Compatibility
    
    /// Included tags as array (from tags string)
    public var includedTags: [String] {
        get { parseCSV(tags) }
        set { tags = newValue.joined(separator: ", ") }
    }
    
    /// Excluded tags as array (from excludeTags string)
    public var excludedTags: [String] {
        get { parseCSV(excludeTags) }
        set { excludeTags = newValue.joined(separator: ", ") }
    }

    /// Included artists as array (bridges the JS-compatible `artist` string).
    public var artists: [String] {
        get { parseCSV(artist) }
        set { artist = newValue.joined(separator: ", ") }
    }

    /// Included groups/circles as array (bridges the JS-compatible `group` string).
    public var groups: [String] {
        get { parseCSV(group) }
        set { group = newValue.joined(separator: ", ") }
    }
    
    // MARK: - Initialization
    
    public init(
        genres: [String] = [],
        excludedGenres: [String] = [],
        themes: [String] = [],
        excludedThemes: [String] = [],
        parodies: [String] = [],
        types: [String] = ["All"],
        status: String = "Any",
        sort: String = "Popular",
        popularWindow: String = "All-Time",
        language: String = "English",
        tags: String = "",
        excludeTags: String = "",
        artist: String = "",
        group: String = "",
        minPages: Int = 0,
        minChapters: Int = 0
    ) {
        self.genres = genres
        self.excludedGenres = excludedGenres
        self.themes = themes
        self.excludedThemes = excludedThemes
        self.parodies = parodies
        self.types = types
        self.status = status
        self.sort = sort
        self.popularWindow = popularWindow
        self.language = language
        self.tags = tags
        self.excludeTags = excludeTags
        self.artist = artist
        self.group = group
        self.minPages = minPages
        self.minChapters = minChapters
    }

    enum CodingKeys: String, CodingKey {
        case genres, excludedGenres, themes, excludedThemes, parodies, types
        case status, sort, popularWindow, language
        case tags, excludeTags, artist, group
        case minPages, minChapters
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.genres = try c.decodeIfPresent([String].self, forKey: .genres) ?? []
        self.excludedGenres = try c.decodeIfPresent([String].self, forKey: .excludedGenres) ?? []
        self.themes = try c.decodeIfPresent([String].self, forKey: .themes) ?? []
        self.excludedThemes = try c.decodeIfPresent([String].self, forKey: .excludedThemes) ?? []
        self.parodies = try c.decodeIfPresent([String].self, forKey: .parodies) ?? []
        self.types = try c.decodeIfPresent([String].self, forKey: .types) ?? ["All"]
        self.status = try c.decodeIfPresent(String.self, forKey: .status) ?? "Any"
        self.sort = try c.decodeIfPresent(String.self, forKey: .sort) ?? "Popular"
        self.popularWindow = try c.decodeIfPresent(String.self, forKey: .popularWindow) ?? "All-Time"
        self.language = try c.decodeIfPresent(String.self, forKey: .language) ?? "English"
        self.tags = try c.decodeIfPresent(String.self, forKey: .tags) ?? ""
        self.excludeTags = try c.decodeIfPresent(String.self, forKey: .excludeTags) ?? ""
        self.artist = try c.decodeIfPresent(String.self, forKey: .artist) ?? ""
        self.group = try c.decodeIfPresent(String.self, forKey: .group) ?? ""
        self.minPages = try c.decodeIfPresent(Int.self, forKey: .minPages) ?? 0
        self.minChapters = try c.decodeIfPresent(Int.self, forKey: .minChapters) ?? 0
    }
    
    // MARK: - Utility Methods
    
    private func parseCSV(_ csv: String) -> [String] {
        return csv.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
    
    public var isDefault: Bool {
        genres.isEmpty
            && excludedGenres.isEmpty
            && themes.isEmpty
            && excludedThemes.isEmpty
            && parodies.isEmpty
            && (types.isEmpty || types == ["All"])
            && status == "Any"
            && sort == "Popular"
            && popularWindow == "All-Time"
            && language == "English"
            && tags.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && excludeTags.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && artist.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && group.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && minPages <= 0
            && minChapters <= 0
    }
}

public struct MangaPage: Identifiable, Codable, Hashable, Sendable {
    public let index: Int
    public let imageURL: String
    public let headers: [String: String]?

    public var id: Int { index }

    public init(index: Int, imageURL: String, headers: [String: String]? = nil) {
        self.index = index
        self.imageURL = imageURL
        self.headers = headers
    }
}

public struct HistoryEntry: Identifiable, Codable, Hashable, Sendable {
    public var id: String { "\(manga.compositeKey)::\(chapter.id)" }
    public let manga: Manga
    public let chapter: Chapter
    public var readAt: Date

    public init(manga: Manga, chapter: Chapter, readAt: Date = Date()) {
        self.manga = manga
        self.chapter = chapter
        self.readAt = readAt
    }
}

public struct UpdateEntry: Identifiable, Codable, Hashable, Sendable {
    public var id: String { "\(manga.compositeKey)::\(chapter.id)" }
    public let manga: Manga
    public let chapter: Chapter
    public let discoveredAt: Date

    public init(manga: Manga, chapter: Chapter, discoveredAt: Date = Date()) {
        self.manga = manga
        self.chapter = chapter
        self.discoveredAt = discoveredAt
    }
}

public struct DownloadItem: Identifiable, Sendable {
    public let id: String
    public let mangaTitle: String
    public let chapter: Chapter
    public var progress: Double
    public var totalPages: Int
    public var downloadedPages: Int
    public var status: DownloadStatus

    public enum DownloadStatus: String, Sendable {
        case queued = "Queued"
        case downloading = "Downloading"
        case completed = "Completed"
        case failed = "Failed"
    }
}

/// Parsed entry from a Tachiyomi / Mihon / Keiyoushi / Yuzono repository (`index.min.json`).
public struct TachiyomiRepoExtension: Identifiable, Hashable, Sendable {
    public var id: String { pkg }
    public let name: String
    public let pkg: String
    public let apk: String?
    public let lang: String
    public let version: String
    public let iconURL: String?
    public let sourceNames: [String]
    public let isNsfw: Bool
    public let matchedBuiltInId: String?

    public init(
        name: String,
        pkg: String,
        apk: String? = nil,
        lang: String = "en",
        version: String = "1.0",
        iconURL: String? = nil,
        sourceNames: [String] = [],
        isNsfw: Bool = false,
        matchedBuiltInId: String? = nil
    ) {
        self.name = name
        self.pkg = pkg
        self.apk = apk
        self.lang = lang
        self.version = version
        self.iconURL = iconURL
        self.sourceNames = sourceNames
        self.isNsfw = isNsfw
        self.matchedBuiltInId = matchedBuiltInId
    }
}

/// End-to-end health diagnostic report for an extension.
public struct ExtensionHealthReport: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let popularOK: Bool
    public let detailsOK: Bool
    public let chaptersOK: Bool
    public let pagesOK: Bool
    public let latencyMs: Int
    public let sampleTitle: String?
    public let error: String?

    public var isHealthy: Bool {
        popularOK && detailsOK && chaptersOK && pagesOK
    }

    public init(
        id: String,
        name: String,
        popularOK: Bool,
        detailsOK: Bool,
        chaptersOK: Bool,
        pagesOK: Bool,
        latencyMs: Int,
        sampleTitle: String? = nil,
        error: String? = nil
    ) {
        self.id = id
        self.name = name
        self.popularOK = popularOK
        self.detailsOK = detailsOK
        self.chaptersOK = chaptersOK
        self.pagesOK = pagesOK
        self.latencyMs = latencyMs
        self.sampleTitle = sampleTitle
        self.error = error
    }
}
