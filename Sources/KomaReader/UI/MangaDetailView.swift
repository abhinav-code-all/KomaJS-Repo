import SwiftUI

public struct MangaDetailView: View {
    @Environment(LibraryStore.self) private var store
    @State private var manga: Manga
    @State private var chapters: [Chapter] = []
    @State private var isLoading = true
    @State private var errorMessage: String?
    @State private var activeChapter: Chapter?
    @State private var filterSchema: ExtensionFilterSchema?

    @State private var showCategoriesSheet = false
    @State private var showTrackerSheet = false
    @State private var showMigrateSheet = false
    @State private var showWebViewSheet = false
    @State private var showUndoToast = false
    @State private var isSummaryExpanded = false
    @State private var isTagsExpanded = false

    @State private var sortDescending = true
    @State private var chapterFilter: ChapterFilter = .all
    @State private var isSelectingChapters = false
    @State private var selectedChapterIds: Set<String> = []

    public enum ChapterFilter: String, CaseIterable, Identifiable {
        case all = "All"
        case unread = "Unread"
        case downloaded = "Downloaded"
        case bookmarked = "Bookmarked"
        public var id: String { rawValue }
    }

    public init(manga: Manga) {
        self._manga = State(initialValue: manga)
    }

    private var sourceDisplayName: String {
        if manga.sourceId == LocalArchiveService.localSourceId { return "Local Archive" }
        if manga.sourceId.hasPrefix(SuwayomiClient.sourcePrefix) { return "Suwayomi" }
        return store.sources.first(where: { $0.id == manga.sourceId })?.name
            .replacingOccurrences(of: " (Built-in)", with: "") ?? manga.sourceId
    }

    private var displayedChapters: [Chapter] {
        var list = chapters
        switch chapterFilter {
        case .all:
            break
        case .unread:
            list = list.filter { !store.isChapterRead($0) }
        case .downloaded:
            list = list.filter {
                DownloadManager.shared.isChapterDownloaded(sourceId: $0.sourceId, mangaId: $0.mangaId, chapterId: $0.id)
            }
        case .bookmarked:
            list = list.filter { store.isChapterBookmarked($0) }
        }
        return sortDescending ? list : list.reversed()
    }

    private var hasStartedReading: Bool {
        if let lastId = store.lastReadChapterId(for: manga),
           chapters.contains(where: { $0.id == lastId }) {
            return true
        }
        return chapters.contains(where: { store.isChapterRead($0) })
    }

    private var resumeChapter: Chapter? {
        guard !chapters.isEmpty else { return nil }
        if let lastId = store.lastReadChapterId(for: manga),
           let idx = chapters.firstIndex(where: { $0.id == lastId }) {
            // If the last opened chapter is still in progress (not finished), resume it directly
            if !store.isChapterRead(chapters[idx]) {
                return chapters[idx]
            }
            // Otherwise advance to the next unread chapter (chapters are newest-first, so walk toward index 0)
            if idx > 0 {
                for i in stride(from: idx - 1, through: 0, by: -1) {
                    if !store.isChapterRead(chapters[i]) {
                        return chapters[i]
                    }
                }
            }
            return chapters[idx]
        }
        // Never opened yet -> earliest unread chapter (Ch. 1)
        return chapters.last(where: { !store.isChapterRead($0) }) ?? chapters.last
    }

    private var showsGenreTagMetadata: Bool {
        guard let schema = filterSchema else { return false }
        return schema.tags != nil || schema.genres != nil || schema.themes != nil
    }

    private var showsParodyMetadata: Bool {
        guard let schema = filterSchema else { return false }
        return schema.parodies != nil || schema.supportsParodyAutocomplete
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                heroHeader
                actionBar
                    .padding(.horizontal)

                if let summary = manga.summary, !summary.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(summary)
                            .font(.footnote)
                            .lineSpacing(4)
                            .foregroundStyle(.secondary)
                            .lineLimit(isSummaryExpanded ? nil : 4)
                        Button(isSummaryExpanded ? "Show Less" : "Read More") {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                                isSummaryExpanded.toggle()
                            }
                        }
                        .font(.caption.weight(.semibold))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .padding(.horizontal)
                }

                if showsGenreTagMetadata && !manga.genres.isEmpty {
                    let uniqueTags = Array(NSOrderedSet(array: manga.genres.map { Self.stripTrailingTagCount($0) }.filter { !$0.isEmpty }).compactMap { $0 as? String })
                    let visibleTags = isTagsExpanded ? uniqueTags : Array(uniqueTags.prefix(12))
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Genres & Tags")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            if uniqueTags.count > 12 {
                                Spacer()
                                Button(isTagsExpanded ? "Show Less" : "Show All (\(uniqueTags.count))") {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        isTagsExpanded.toggle()
                                    }
                                }
                                .font(.caption.weight(.semibold))
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                        }
                        TagFlowLayout(spacing: 6, lineSpacing: 0) {
                            ForEach(visibleTags, id: \.self) { tag in
                                let baseURL = store.sources.first(where: { $0.id == manga.sourceId })?.baseURL ?? ""
                                NavigationLink {
                                    SourceFeedView(
                                        sourceId: manga.sourceId,
                                        sourceName: sourceDisplayName,
                                        baseURL: baseURL,
                                        initialFilter: FilterSelection(tags: tag)
                                    )
                                } label: {
                                    metadataChipLabel(tag)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal)
                }

                if showsParodyMetadata && !manga.parodies.isEmpty {
                    let uniqueParodies = Array(NSOrderedSet(array: manga.parodies.map { Self.stripTrailingTagCount($0) }.filter { !$0.isEmpty }).compactMap { $0 as? String })
                    if !uniqueParodies.isEmpty {
                        let supportsParodyFilter = filterSchema.map { $0.parodies != nil || $0.supportsParodyAutocomplete } ?? false
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Parodies")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            TagFlowLayout(spacing: 6, lineSpacing: 0) {
                                ForEach(uniqueParodies, id: \.self) { parody in
                                    if supportsParodyFilter {
                                        let baseURL = store.sources.first(where: { $0.id == manga.sourceId })?.baseURL ?? ""
                                        NavigationLink {
                                            SourceFeedView(
                                                sourceId: manga.sourceId,
                                                sourceName: sourceDisplayName,
                                                baseURL: baseURL,
                                                initialFilter: FilterSelection(parodies: [parody])
                                            )
                                        } label: {
                                            metadataChipLabel(parody, systemImage: "theatermasks.fill", tint: .pink)
                                        }
                                        .buttonStyle(.plain)
                                    } else {
                                        metadataChipLabel(parody, systemImage: "theatermasks.fill", tint: .pink)
                                    }
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(.horizontal)
                    }
                }

                chapterSection
            }
            .containerRelativeFrame(.horizontal)
            .padding(.bottom, 24)
        }
        .ignoresSafeArea(edges: .top)
        .navigationTitle(manga.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if isSelectingChapters {
                    Button("Done") {
                        isSelectingChapters = false
                        selectedChapterIds.removeAll()
                    }
                } else {
                    Menu {
                        Button {
                            isSelectingChapters = true
                        } label: {
                            Label("Select Chapters", systemImage: "checkmark.circle")
                        }
                        if store.isInLibrary(manga) {
                            Button {
                                showCategoriesSheet = true
                            } label: {
                                Label("Categories", systemImage: "folder")
                            }
                        }
                        Button {
                            showMigrateSheet = true
                        } label: {
                            Label("Migrate Source", systemImage: "arrow.triangle.2.circlepath")
                        }
                        Button {
                            Task {
                                await refreshCoverArtwork()
                            }
                        } label: {
                            Label("Refresh Cover", systemImage: "photo.badge.arrow.down")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            if isSelectingChapters && !selectedChapterIds.isEmpty {
                multiSelectBar
            } else if showUndoToast {
                HStack {
                    Text("Removed from Library")
                        .font(.caption.weight(.medium))
                    Spacer()
                    Button("Undo") {
                        withAnimation {
                            store.toggleLibrary(manga)
                            showUndoToast = false
                        }
                    }
                    .font(.caption.weight(.bold))
                    .frame(minHeight: 44)
                    .padding(.horizontal, 8)
                    .contentShape(Rectangle())
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 4)
                .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 12))
                .shadow(radius: 8)
                .padding()
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .fullScreenCover(item: $activeChapter) { chapter in
            ReaderView(manga: manga, chapter: chapter, allChapters: chapters)
        }
        .sheet(isPresented: $showCategoriesSheet) {
            CategoryAssignmentSheet(manga: manga)
        }
        .sheet(isPresented: $showTrackerSheet) {
            TrackerLinkSheet(manga: manga)
        }
        .sheet(isPresented: $showMigrateSheet) {
            MigrateSourceSheet(manga: manga) { newManga in
                self.manga = newManga
                Task { await loadDetails() }
            }
        }
        .sheet(isPresented: $showWebViewSheet, onDismiss: {
            Task { await loadDetails() }
        }) {
            if let url = URL(string: manga.id), url.scheme?.hasPrefix("http") == true {
                InteractiveWebViewSheet(url: url)
            } else if let base = store.sources.first(where: { $0.id == manga.sourceId })?.baseURL,
                      let url = URL(string: base) {
                InteractiveWebViewSheet(url: url)
            }
        }
        .task {
            await loadDetails()
        }
    }

    // MARK: - Hero Header

    private var heroHeader: some View {
        ZStack(alignment: .bottomLeading) {
            AuthenticatedImage(urlString: manga.coverURL, sourceId: manga.sourceId, fallbackTitle: manga.title)
                .containerRelativeFrame(.horizontal)
                .frame(height: 290)
                .clipped()
                .blur(radius: 18)
                .overlay(
                    LinearGradient(
                        colors: [.black.opacity(0.3), Color(uiColor: .systemBackground)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            HStack(alignment: .bottom, spacing: 14) {
                AuthenticatedImage(urlString: manga.coverURL, sourceId: manga.sourceId, fallbackTitle: manga.title)
                    .frame(width: 110, height: 165)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 5)

                VStack(alignment: .leading, spacing: 6) {
                    Text(manga.title)
                        .font(.title3.weight(.bold))
                        .lineLimit(3)

                    if let author = manga.author, !author.isEmpty {
                        let baseURL = store.sources.first(where: { $0.id == manga.sourceId })?.baseURL ?? ""
                        NavigationLink {
                            SourceFeedView(
                                sourceId: manga.sourceId,
                                sourceName: sourceDisplayName,
                                baseURL: baseURL,
                                initialFilter: FilterSelection(artist: author)
                            )
                        } label: {
                            Label("Artist: \(author)", systemImage: "person.fill")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Browse more by artist \(author)")
                    }

                    if let groupName = chapters.compactMap({ $0.scanlator }).first(where: {
                        let t = $0.trimmingCharacters(in: .whitespacesAndNewlines)
                        return !t.isEmpty && t.caseInsensitiveCompare(sourceDisplayName) != .orderedSame && t != "Local File"
                    }) {
                        let cleanGroup = groupName.replacingOccurrences(of: "Group: ", with: "")
                        let baseURL = store.sources.first(where: { $0.id == manga.sourceId })?.baseURL ?? ""
                        NavigationLink {
                            SourceFeedView(
                                sourceId: manga.sourceId,
                                sourceName: sourceDisplayName,
                                baseURL: baseURL,
                                initialFilter: FilterSelection(group: cleanGroup)
                            )
                        } label: {
                            Label("Group: \(cleanGroup)", systemImage: "person.2.fill")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Browse more by group \(cleanGroup)")
                    }

                    HStack(spacing: 6) {
                        if let status = manga.status, !status.isEmpty {
                            Text(status.capitalized)
                                .font(.caption2.weight(.semibold))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(.blue.opacity(0.16), in: Capsule())
                                .foregroundStyle(.primary)
                        }

                        Text(sourceDisplayName)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.secondary.opacity(0.16), in: Capsule())
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal)
            .padding(.bottom, 8)
        }
    }

    // MARK: - Action Bar

    private var actionBar: some View {
        VStack(spacing: 10) {
            if let resumeChapter {
                Button {
                    activeChapter = resumeChapter
                } label: {
                    let prefix = hasStartedReading ? "Continue" : "Start Reading"
                    Label("\(prefix): \(resumeChapter.title)", systemImage: "play.fill")
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .padding(.vertical, 2)
                }
                .buttonStyle(.borderedProminent)
            }

            let inLib = store.isInLibrary(manga)
            let unreadCount = chapters.filter { !store.isChapterRead($0) }.count
            HStack(spacing: 8) {
                ActionPillButton(
                    title: inLib ? "In Library" : "Add",
                    systemImage: inLib ? "checkmark.circle.fill" : "plus.circle",
                    isActive: inLib
                ) {
                    let wasIn = store.isInLibrary(manga)
                    store.toggleLibrary(manga)
                    if wasIn {
                        withAnimation { showUndoToast = true }
                        Task {
                            try? await Task.sleep(for: .seconds(4))
                            withAnimation { showUndoToast = false }
                        }
                    }
                }

                Menu {
                    let unreadAscending = Array(chapters.filter { !store.isChapterRead($0) }.reversed())
                    if !unreadAscending.isEmpty {
                        Button("Download Next 1") {
                            DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: Array(unreadAscending.prefix(1)))
                        }
                        Button("Download Next 5") {
                            DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: Array(unreadAscending.prefix(5)))
                        }
                        Button("Download Next 10") {
                            DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: Array(unreadAscending.prefix(10)))
                        }
                        Button("Download All Unread (\(unreadAscending.count))") {
                            DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: unreadAscending)
                        }
                    }
                    let downloaded = chapters.filter {
                        DownloadManager.shared.isChapterDownloaded(sourceId: $0.sourceId, mangaId: $0.mangaId, chapterId: $0.id)
                    }
                    if !downloaded.isEmpty {
                        Divider()
                        Button("Remove All Downloads (\(downloaded.count))", role: .destructive) {
                            for ch in downloaded {
                                DownloadManager.shared.deleteDownloadedChapter(sourceId: ch.sourceId, mangaId: ch.mangaId, chapterId: ch.id)
                            }
                        }
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "arrow.down.circle")
                            .font(.subheadline)
                        Text(unreadCount > 0 ? "DL (\(unreadCount))" : "Saved")
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                    .foregroundStyle(.primary)
                }
                .disabled(chapters.isEmpty)

                ActionPillButton(title: "Track", systemImage: "chart.bar.xaxis", isActive: manga.aniListId != nil || manga.malId != nil) {
                    showTrackerSheet = true
                }

                ActionPillButton(title: "Web", systemImage: "safari", isActive: false) {
                    showWebViewSheet = true
                }
            }
        }
    }

    // MARK: - Pro Chapter List

    private var chapterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("\(chapters.count) Chapters")
                    .font(.headline)
                    .contentTransition(.numericText())

                Spacer()

                Picker("Filter", selection: $chapterFilter) {
                    ForEach(ChapterFilter.allCases) { f in
                        Text(f.rawValue).tag(f)
                    }
                }
                .pickerStyle(.menu)

                Button {
                    withAnimation { sortDescending.toggle() }
                } label: {
                    Image(systemName: sortDescending ? "arrow.down" : "arrow.up")
                        .font(.subheadline.weight(.semibold))
                        .padding(6)
                        .background(.secondary.opacity(0.12), in: Circle())
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(sortDescending ? "Sort oldest first" : "Sort newest first")
            }
            .padding(.horizontal)

            if isLoading {
                HStack {
                    Spacer()
                    ProgressView("Loading chapters...")
                    Spacer()
                }
                .padding(.vertical, 32)
            } else if let errorMessage {
                VStack(spacing: 10) {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                    Button("Retry") {
                        Task { await loadDetails() }
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(minHeight: 44)
                }
                .frame(maxWidth: .infinity)
                .padding()
            } else if displayedChapters.isEmpty {
                if chapters.isEmpty {
                    VStack(spacing: 10) {
                        Text("No chapters found for this title.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                        Button("Retry") {
                            Task { await loadDetails() }
                        }
                        .buttonStyle(.bordered)
                        .frame(minHeight: 44)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                } else {
                    Text("No chapters match the current filter.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
            } else {
                LazyVStack(spacing: 0) {
                    ForEach(displayedChapters) { chapter in
                        chapterRow(chapter)
                        Divider().padding(.leading)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func chapterRow(_ chapter: Chapter) -> some View {
        let isRead = store.isChapterRead(chapter)
        let isDownloaded = DownloadManager.shared.isChapterDownloaded(
            sourceId: chapter.sourceId,
            mangaId: chapter.mangaId,
            chapterId: chapter.id
        )
        let isSelected = selectedChapterIds.contains(chapter.id)

        Button {
            if isSelectingChapters {
                if isSelected {
                    selectedChapterIds.remove(chapter.id)
                } else {
                    selectedChapterIds.insert(chapter.id)
                }
            } else {
                activeChapter = chapter
            }
        } label: {
            HStack(spacing: 12) {
                if isSelectingChapters {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? .blue : .secondary)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 5) {
                        if store.isChapterBookmarked(chapter) {
                            Image(systemName: "bookmark.fill")
                                .foregroundStyle(.blue)
                                .font(.caption2)
                        }
                        Text(chapter.title)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(isRead ? .secondary : .primary)
                            .lineLimit(1)
                    }

                    HStack(spacing: 6) {
                        if let scanlator = chapter.scanlator, !scanlator.isEmpty {
                            Text(scanlator)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        if let date = chapter.uploadedAt, !date.isEmpty {
                            let label = Self.relativeDateLabel(from: date)
                            Text(label)
                                .font(.caption2.weight(.medium))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 2)
                                .background(Color.blue.opacity(0.12), in: Capsule())
                                .foregroundStyle(.primary)
                        }
                    }
                    .lineLimit(1)
                }

                Spacer()

                if isDownloaded {
                    Menu {
                        Button("Delete Download", role: .destructive) {
                            DownloadManager.shared.deleteDownloadedChapter(
                                sourceId: chapter.sourceId,
                                mangaId: chapter.mangaId,
                                chapterId: chapter.id
                            )
                        }
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                            .font(.body)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                } else if let activeDL = DownloadManager.shared.activeDownloadItem(for: chapter) {
                    Button {
                        DownloadManager.shared.cancelDownload(id: activeDL.id)
                    } label: {
                        ProgressView(value: activeDL.progress)
                            .progressViewStyle(.circular)
                            .controlSize(.small)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Cancel download for \(chapter.title)")
                } else {
                    Button {
                        DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: [chapter])
                    } label: {
                        Image(systemName: "arrow.down.circle")
                            .foregroundStyle(.secondary)
                            .font(.body)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Download \(chapter.title)")
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                store.markChapterRead(chapter, isRead: !isRead)
            } label: {
                Label(isRead ? "Mark as Unread" : "Mark as Read", systemImage: isRead ? "eye.slash" : "checkmark")
            }
            Button {
                store.toggleBookmark(chapter)
            } label: {
                Label(store.isChapterBookmarked(chapter) ? "Remove Bookmark" : "Bookmark", systemImage: "bookmark")
            }
            if isDownloaded {
                Button(role: .destructive) {
                    DownloadManager.shared.deleteDownloadedChapter(
                        sourceId: chapter.sourceId,
                        mangaId: chapter.mangaId,
                        chapterId: chapter.id
                    )
                } label: {
                    Label("Delete Download", systemImage: "trash")
                }
            } else {
                Button {
                    DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: [chapter])
                } label: {
                    Label("Download Chapter", systemImage: "arrow.down.circle")
                }
            }
        }
    }

    private static func stripTrailingTagCount(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }
        // Remove trailing counts like "12345", "45K", "(12.3K)", "1,234" while preserving "Persona 5"
        let cleaned = trimmed.replacingOccurrences(
            of: #"\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]|\d[\d,.]*\d)\s*$"#,
            with: "",
            options: .regularExpression
        )
        return cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static let cachedISOFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let cachedISOStd: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    private static let cachedDateFormats: [DateFormatter] = {
        ["yyyy-MM-dd", "MMM dd, yyyy", "MMM d, yyyy", "MMMM d, yyyy", "dd/MM/yyyy", "MM/dd/yyyy", "MMM-dd-yy", "MMM-dd-yyyy"].map { fmt in
            let df = DateFormatter()
            df.locale = Locale(identifier: "en_US_POSIX")
            df.dateFormat = fmt
            return df
        }
    }()

    private static func relativeDateLabel(from raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "" }

        let lower = trimmed.lowercased()
        if lower.contains("ago") || lower.contains("just now") || lower == "today" || lower == "yesterday" {
            return trimmed
        }

        var parsedDate: Date? = cachedISOFrac.date(from: trimmed) ?? cachedISOStd.date(from: trimmed)
        if parsedDate == nil {
            for df in cachedDateFormats {
                if let d = df.date(from: trimmed) {
                    parsedDate = d
                    break
                }
            }
        }

        guard let date = parsedDate else {
            return String(trimmed.prefix(14))
        }

        let seconds = max(0, Int(Date().timeIntervalSince(date)))
        if seconds < 60 { return "Just now" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)m ago" }
        let hours = minutes / 60
        if hours < 24 { return "\(hours)h ago" }
        let days = hours / 24
        if days == 1 { return "Yesterday" }
        if days < 7 { return "\(days) days ago" }
        let weeks = days / 7
        if weeks < 5 { return weeks == 1 ? "1 week ago" : "\(weeks) weeks ago" }
        let months = days / 30
        if months < 12 { return months == 1 ? "1 month ago" : "\(months) months ago" }
        let years = days / 365
        return years == 1 ? "1 year ago" : "\(years) years ago"
    }

    private var multiSelectBar: some View {
        HStack(spacing: 16) {
            Button {
                for ch in chapters where selectedChapterIds.contains(ch.id) {
                    store.markChapterRead(ch, isRead: true)
                }
                isSelectingChapters = false
                selectedChapterIds.removeAll()
            } label: {
                Label("Read", systemImage: "checkmark")
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            Button {
                for ch in chapters where selectedChapterIds.contains(ch.id) {
                    store.markChapterRead(ch, isRead: false)
                }
                isSelectingChapters = false
                selectedChapterIds.removeAll()
            } label: {
                Label("Unread", systemImage: "eye.slash")
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            Button {
                let batch = chapters.filter { selectedChapterIds.contains($0.id) }
                DownloadManager.shared.enqueue(mangaTitle: manga.title, chapters: batch)
                isSelectingChapters = false
                selectedChapterIds.removeAll()
            } label: {
                Label("Download", systemImage: "arrow.down")
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            Button(role: .destructive) {
                for ch in chapters where selectedChapterIds.contains(ch.id) {
                    DownloadManager.shared.deleteDownloadedChapter(sourceId: ch.sourceId, mangaId: ch.mangaId, chapterId: ch.id)
                }
                isSelectingChapters = false
                selectedChapterIds.removeAll()
            } label: {
                Label("Delete DL", systemImage: "trash")
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
        .font(.caption.weight(.semibold))
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .frame(minHeight: 44)
        .padding(.horizontal, 18)
        .padding(.vertical, 6)
        .background(.ultraThickMaterial, in: Capsule())
        .shadow(radius: 10)
        .padding()
    }

    // MARK: - Metadata Chip

    private func metadataChipLabel(_ text: String, systemImage: String? = nil, tint: Color = .secondary) -> some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(tint)
            }
            Text(text)
                .font(.footnote.weight(.medium))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.secondary.opacity(0.14), in: Capsule())
        .overlay(Capsule().strokeBorder(Color.secondary.opacity(0.18), lineWidth: 0.5))
        .foregroundStyle(.primary)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    // MARK: - Loading

    private func loadDetails() async {
        isLoading = true
        errorMessage = nil
        if manga.sourceId == LocalArchiveService.localSourceId {
            let pagesCount = LocalArchiveService.loadLocalPages(mangaId: manga.id)?.count ?? 0
            let localCh = Chapter(
                id: "\(manga.id)-ch1",
                mangaId: manga.id,
                sourceId: LocalArchiveService.localSourceId,
                title: "Local Archive (\(pagesCount) pages)",
                chapterNumber: 1,
                scanlator: "Local File"
            )
            self.chapters = [localCh]
            store.updateUnreadCount(for: manga, chapters: [localCh])
            isLoading = false
            return
        }
        do {
            async let schemaTask = ExtensionEngine.shared.getFilterSchema(sourceId: manga.sourceId)
            async let detailTask: Manga? = try? ExtensionEngine.shared.getMangaDetails(sourceId: manga.sourceId, mangaId: manga.id)
            async let chaptersTask = ExtensionEngine.shared.getChapters(sourceId: manga.sourceId, mangaId: manga.id)
            let schema = await schemaTask
            let maybeDetailed = await detailTask
            let chs = try await chaptersTask
            self.filterSchema = schema
            if var detailed = maybeDetailed {
                if (detailed.coverURL ?? "").isEmpty {
                    detailed.coverURL = self.manga.coverURL
                } else if store.autoUpdateCovers,
                          let newCover = detailed.coverURL,
                          newCover != self.manga.coverURL {
                    store.updateCoverURL(for: self.manga, newCoverURL: newCover)
                }
                if detailed.title.isEmpty || detailed.title == "Manga" || detailed.title == "Series" {
                    detailed.title = self.manga.title
                }
                self.manga = detailed
                store.updateUnreadCount(for: detailed, chapters: chs)
            } else {
                store.updateUnreadCount(for: self.manga, chapters: chs)
            }
            self.chapters = chs.sortedForReading()
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func refreshCoverArtwork() async {
        guard manga.sourceId != LocalArchiveService.localSourceId else { return }
        if let oldCover = manga.coverURL {
            PageImageCache.shared.invalidate(urlString: oldCover, sourceId: manga.sourceId)
        }
        if let fresh = try? await ExtensionEngine.shared.getMangaDetails(sourceId: manga.sourceId, mangaId: manga.id),
           let newCover = fresh.coverURL, !newCover.isEmpty {
            store.updateCoverURL(for: manga, newCoverURL: newCover)
            var updated = manga
            updated.coverURL = newCover
            self.manga = updated
        }
    }
}

private struct TagFlowLayout: Layout {
    var spacing: CGFloat = 6
    var lineSpacing: CGFloat = 0

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxRowWidth: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            maxRowWidth = max(maxRowWidth, x - spacing)
        }
        return CGSize(width: proposal.width ?? maxRowWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let maxWidth = bounds.width
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
            if x > bounds.minX && x + size.width > bounds.minX + maxWidth {
                x = bounds.minX
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

private struct ActionPillButton: View {
    let title: String
    let systemImage: String
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: systemImage)
                    .font(.subheadline)
                    .foregroundStyle(isActive ? Color.accentColor : Color.primary)
                Text(title)
                    .font(.caption2.weight(.semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .foregroundStyle(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(isActive ? Color.blue.opacity(0.16) : Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
    }
}

private struct CategoryAssignmentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryStore.self) private var store
    let manga: Manga

    var body: some View {
        let current = store.library.first(where: { $0.compositeKey == manga.compositeKey })?.categories ?? []
        NavigationStack {
            List(store.categories) { cat in
                let isSelected = current.contains(cat.id)
                Button {
                    var updated = current
                    if isSelected {
                        updated.removeAll(where: { $0 == cat.id })
                    } else {
                        updated.append(cat.id)
                    }
                    store.setCategories(updated, for: manga)
                } label: {
                    HStack {
                        Text(cat.name)
                        Spacer()
                        if isSelected {
                            Image(systemName: "checkmark").foregroundStyle(.blue)
                        }
                    }
                }
                .foregroundStyle(.primary)
            }
            .navigationTitle("Categories")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct TrackerLinkSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryStore.self) private var store
    let manga: Manga

    @State private var aniResults: [TrackerService.AniListMedia] = []
    @State private var malResults: [TrackerService.MALManga] = []
    @State private var isSearching = false

    var body: some View {
        let stored = store.library.first(where: { $0.compositeKey == manga.compositeKey }) ?? manga
        NavigationStack {
            List {
                Section("AniList (Linked ID: \(stored.aniListId.map(String.init) ?? "None"))") {
                    ForEach(aniResults) { item in
                        Button {
                            store.linkAniList(manga: manga, mediaId: item.id)
                        } label: {
                            HStack {
                                Text(item.displayTitle)
                                Spacer()
                                if stored.aniListId == item.id {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                }
                            }
                        }
                    }
                }

                Section("MyAnimeList (Linked ID: \(stored.malId.map(String.init) ?? "None"))") {
                    if malResults.isEmpty {
                        Text("Add your MAL Client ID or Token in More → Trackers to search MyAnimeList.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(malResults) { item in
                            Button {
                                store.linkMAL(manga: manga, malId: item.id)
                            } label: {
                                HStack {
                                    Text(item.title)
                                    Spacer()
                                    if stored.malId == item.id {
                                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Link Trackers")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .task {
                isSearching = true
                aniResults = (try? await TrackerService.shared.searchAniList(title: manga.title)) ?? []
                malResults = (try? await TrackerService.shared.searchMAL(title: manga.title)) ?? []
                isSearching = false
            }
        }
    }
}

private struct MigrateSourceSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryStore.self) private var store
    let manga: Manga
    let onSelect: (Manga) -> Void

    @State private var matches: [(ExtensionSource, [Manga])] = []
    @State private var isSearching = true

    var body: some View {
        NavigationStack {
            List {
                if isSearching {
                    ProgressView("Searching other extensions...")
                } else if matches.isEmpty {
                    Text("No matches found on other enabled extensions.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(matches, id: \.0.id) { source, items in
                        Section(source.name) {
                            ForEach(items.prefix(3)) { item in
                                Button {
                                    onSelect(item)
                                    dismiss()
                                } label: {
                                    Text(item.title)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Migrate Source")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .task {
                var found: [(ExtensionSource, [Manga])] = []
                for src in store.sources where src.isEnabled && src.id != manga.sourceId {
                    if let res = try? await ExtensionEngine.shared.search(sourceId: src.id, query: manga.title, page: 1),
                       !res.isEmpty {
                        found.append((src, res))
                    }
                }
                matches = found
                isSearching = false
            }
        }
    }
}
