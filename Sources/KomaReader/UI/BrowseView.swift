import SwiftUI

public struct BrowseView: View {
    @Environment(LibraryStore.self) private var store
    @State private var suwayomi = SuwayomiClient.shared

    @State private var activeTab: BrowseTab = .sources
    @State private var showAddRepoSheet = false
    @State private var repoURLInput = ""
    @State private var repoStatus: String?
    @State private var parsedTachiyomiEntries: [TachiyomiRepoExtension] = []
    @State private var lastRepoURL: String?
    @State private var extSearchText = ""
    @State private var extFilterMode: ExtFilterMode = .all
    @State private var installingExtIds: Set<String> = []
    @State private var isRefreshingRepos = false

    private enum ExtFilterMode: String, CaseIterable, Identifiable {
        case all = "All"
        case sfw = "SFW"
        case nsfw = "NSFW"
        case notInstalled = "Available"
        public var id: String { rawValue }
    }

    public enum BrowseTab: String, CaseIterable, Identifiable {
        case sources = "Sources"
        case extensions = "Extensions"
        case globalSearch = "Global Search"
        public var id: String { rawValue }
    }

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Browse Mode", selection: $activeTab) {
                    ForEach(BrowseTab.allCases) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.vertical, 8)

                switch activeTab {
                case .sources:
                    sourcesList
                case .extensions:
                    extensionsList
                case .globalSearch:
                    GlobalSearchView()
                }
            }
            .navigationTitle("Browse")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddRepoSheet = true
                    } label: {
                        Image(systemName: "plus.circle")
                    }
                }
            }
            .navigationDestination(for: Manga.self) { manga in
                MangaDetailView(manga: manga)
            }
            .navigationDestination(for: SourceDestination.self) { dest in
                SourceFeedView(sourceId: dest.id, sourceName: dest.name, baseURL: dest.baseURL)
            }
            .sheet(isPresented: $showAddRepoSheet) {
                addRepoSheet
            }
        }
    }

    // MARK: - Sources Tab

    private var sourcesList: some View {
        List {
            let pinned = store.sources.filter { $0.isEnabled && store.pinnedSourceIds.contains($0.id) && (store.showNSFW || !$0.isNSFW) }
            if !pinned.isEmpty {
                Section("Pinned Sources") {
                    ForEach(pinned) { src in
                        sourceRow(id: src.id, name: src.name.replacingOccurrences(of: " (Built-in)", with: ""), lang: src.language, iconURL: src.iconURL, baseURL: src.baseURL)
                    }
                }
            }

            Section("Built-in & KomaJS Sources") {
                ForEach(store.sources.filter { $0.isEnabled && (store.showNSFW || !$0.isNSFW) }) { src in
                    sourceRow(id: src.id, name: src.name.replacingOccurrences(of: " (Built-in)", with: ""), lang: src.language, iconURL: src.iconURL, baseURL: src.baseURL)
                }
            }

            if suwayomi.isConnected && !suwayomi.sources.isEmpty {
                Section("Suwayomi Server (\(suwayomi.sources.count))") {
                    ForEach(suwayomi.sources) { src in
                        sourceRow(id: src.prefixedId, name: src.name, lang: src.lang, iconURL: src.iconURL, baseURL: suwayomi.normalizedBaseURL)
                    }
                }
            }
        }
    }

    private func sourceRow(id: String, name: String, lang: String, iconURL: String?, baseURL: String) -> some View {
        NavigationLink(value: SourceDestination(id: id, name: name, baseURL: baseURL)) {
            HStack(spacing: 12) {
                AuthenticatedImage(urlString: iconURL, sourceId: id, fallbackTitle: name)
                    .frame(width: 34, height: 34)
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                VStack(alignment: .leading, spacing: 2) {
                    Text(name)
                        .font(.subheadline.weight(.semibold))
                    Text(lang.uppercased())
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    store.togglePinSource(id)
                } label: {
                    Image(systemName: store.pinnedSourceIds.contains(id) ? "pin.fill" : "pin")
                        .foregroundStyle(store.pinnedSourceIds.contains(id) ? .blue : .secondary)
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Extensions Tab

    private var extensionsList: some View {
        List {
            Section {
                if store.savedRepos.isEmpty {
                    Text("No KomaJS repositories added yet. Tap + to add a repo.json or direct .js extension URL.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.savedRepos) { repo in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(repo.name)
                                    .font(.subheadline.weight(.semibold))
                                Text("\(repo.sources.count) extension(s) • Synced \(repo.lastSyncedAt.formatted(.relative(presentation: .named)))")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                Text(repo.url)
                                    .font(.caption2)
                                    .foregroundStyle(.tertiary)
                                    .lineLimit(1)
                            }
                            Spacer()
                        }
                        .swipeActions(edge: .trailing) {
                            Button("Remove", role: .destructive) {
                                store.removeRepo(url: repo.url)
                            }
                        }
                    }
                }
                HStack {
                    Button("Add Repository URL...") {
                        showAddRepoSheet = true
                    }
                    Spacer()
                    if !store.savedRepos.isEmpty {
                        Button {
                            Task {
                                isRefreshingRepos = true
                                await store.refreshAllRepos()
                                isRefreshingRepos = false
                            }
                        } label: {
                            if isRefreshingRepos {
                                ProgressView().controlSize(.small)
                            } else {
                                Label("Refresh All", systemImage: "arrow.clockwise")
                                    .font(.caption.weight(.semibold))
                            }
                        }
                        .buttonStyle(.borderless)
                    }
                }
            } header: {
                Text("KomaJS Repositories (\(store.savedRepos.count))")
            }

            Section("Installed Extensions (\(store.sources.count))") {
                ForEach(store.sources) { src in
                    HStack(spacing: 10) {
                        AuthenticatedImage(urlString: src.iconURL, sourceId: src.id, fallbackTitle: src.name)
                            .frame(width: 30, height: 30)
                            .clipShape(RoundedRectangle(cornerRadius: 6))

                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 5) {
                                Text(src.name.replacingOccurrences(of: " (Built-in)", with: ""))
                                    .font(.subheadline.weight(.medium))
                                    .lineLimit(1)
                                Text(src.isBuiltIn ? "Built-in" : "Repo")
                                    .font(.system(size: 9, weight: .bold))
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(src.isBuiltIn ? Color.blue.opacity(0.15) : Color.green.opacity(0.15), in: Capsule())
                                    .foregroundStyle(src.isBuiltIn ? .blue : .green)
                                if src.isNSFW {
                                    Text("18+")
                                        .font(.system(size: 9, weight: .bold))
                                        .padding(.horizontal, 5)
                                        .padding(.vertical, 2)
                                        .background(Color.red.opacity(0.18), in: Capsule())
                                        .foregroundStyle(.red)
                                }
                            }
                            Text("\(src.language.uppercased()) • v\(src.version)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let update = store.availableUpdate(for: src) {
                            Button {
                                Task {
                                    installingExtIds.insert(update.id)
                                    try? await store.installOrUpdate(entry: update)
                                    installingExtIds.remove(update.id)
                                }
                            } label: {
                                if installingExtIds.contains(update.id) {
                                    ProgressView().controlSize(.mini)
                                } else {
                                    Text("Update v\(update.version)")
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .controlSize(.mini)
                        }
                        Toggle("", isOn: Binding(
                            get: { src.isEnabled },
                            set: { newVal in
                                if let idx = store.sources.firstIndex(where: { $0.id == src.id }) {
                                    store.sources[idx].isEnabled = newVal
                                    store.save()
                                }
                            }
                        ))
                        .labelsHidden()
                    }
                    .swipeActions(edge: .trailing) {
                        if !src.isBuiltIn {
                            Button("Uninstall", role: .destructive) {
                                Task { await store.removeSource(src) }
                            }
                        }
                    }
                }
            }

            let availableSources = filteredAvailableRepoSources
            if !store.allAvailableRepoSources.isEmpty {
                Section("Available from Repos (\(availableSources.count))") {
                    TextField("Search repo extensions...", text: $extSearchText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Picker("Filter", selection: $extFilterMode) {
                        ForEach(ExtFilterMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    ForEach(availableSources) { entry in
                        let installed = store.sources.first(where: { $0.id == entry.id })
                        let hasUpdate = installed.map { ExtensionVersion.isNewer(entry.version, than: $0.version) } ?? false
                        HStack(spacing: 10) {
                            AuthenticatedImage(urlString: entry.iconURL, sourceId: entry.id, fallbackTitle: entry.name)
                                .frame(width: 30, height: 30)
                                .clipShape(RoundedRectangle(cornerRadius: 6))

                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 5) {
                                    Text(entry.name)
                                        .font(.subheadline.weight(.medium))
                                    if entry.isNsfw {
                                        Text("18+")
                                            .font(.system(size: 9, weight: .bold))
                                            .padding(.horizontal, 5)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.18), in: Capsule())
                                            .foregroundStyle(.red)
                                    }
                                }
                                Text("\(entry.language.uppercased()) • v\(entry.version)" + (entry.description.map { " • \($0)" } ?? ""))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .lineLimit(1)
                            }
                            Spacer()
                            if installingExtIds.contains(entry.id) {
                                ProgressView().controlSize(.small)
                            } else if hasUpdate {
                                Button("Update") {
                                    Task {
                                        installingExtIds.insert(entry.id)
                                        try? await store.installOrUpdate(entry: entry)
                                        installingExtIds.remove(entry.id)
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.mini)
                            } else if installed != nil {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            } else {
                                Button("Install") {
                                    Task {
                                        installingExtIds.insert(entry.id)
                                        try? await store.installOrUpdate(entry: entry)
                                        installingExtIds.remove(entry.id)
                                    }
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                            }
                        }
                    }
                }
            }

            if suwayomi.isConnected {
                Section("Suwayomi Server Extensions (\(suwayomi.extensions.count))") {
                    if suwayomi.extensions.isEmpty {
                        Button("Fetch Suwayomi Extensions") {
                            Task { try? await suwayomi.fetchExtensions(refresh: true) }
                        }
                    } else {
                        ForEach(suwayomi.extensions.prefix(80)) { ext in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(ext.name)
                                        .font(.subheadline.weight(.medium))
                                    Text("\(ext.lang.uppercased()) • v\(ext.versionName)")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if ext.hasUpdate {
                                    Button("Update") {
                                        Task { try? await suwayomi.updateExtension(pkgName: ext.pkgName, update: true) }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.mini)
                                } else if ext.isInstalled {
                                    Button("Uninstall", role: .destructive) {
                                        Task { try? await suwayomi.updateExtension(pkgName: ext.pkgName, uninstall: true) }
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                } else {
                                    Button("Install") {
                                        Task { try? await suwayomi.updateExtension(pkgName: ext.pkgName, install: true) }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.mini)
                                }
                            }
                        }
                    }
                }
            }
        }
        .refreshable {
            await store.refreshAllRepos()
        }
    }

    private var filteredAvailableRepoSources: [RepoSourceEntry] {
        store.allAvailableRepoSources.filter { entry in
            if !store.showNSFW && entry.isNsfw { return false }
            switch extFilterMode {
            case .all: break
            case .sfw: if entry.isNsfw { return false }
            case .nsfw: if !entry.isNsfw { return false }
            case .notInstalled: if store.sources.contains(where: { $0.id == entry.id }) { return false }
            }
            let q = extSearchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !q.isEmpty {
                let hay = "\(entry.name) \(entry.tags.joined(separator: " ")) \(entry.description ?? "")".lowercased()
                if !hay.contains(q) { return false }
            }
            return true
        }
    }

    // MARK: - Add Repo Sheet

    private var addRepoSheet: some View {
        NavigationStack {
            Form {
                Section("Install KomaJS, .js, or Tachiyomi/Yuzono Repo") {
                    TextField("https://example.com/index.min.json", text: $repoURLInput)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                    Button("Fetch & Inspect Repo") {
                        Task { await installFromRepo() }
                    }
                    if let repoStatus {
                        Text(repoStatus)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                if suwayomi.isConnected, let lastRepoURL {
                    Section("Suwayomi Server Connected") {
                        Button("Add Repo Directly to Suwayomi") {
                            Task {
                                do {
                                    try await suwayomi.addExtensionRepo(url: lastRepoURL)
                                    repoStatus = "Added repo to Suwayomi and refreshed extensions!"
                                } catch {
                                    repoStatus = "Suwayomi error: \(error.localizedDescription)"
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Add Extension Repo")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { showAddRepoSheet = false }
                }
            }
        }
    }

    private func installFromRepo() async {
        guard let url = URL(string: repoURLInput.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            repoStatus = "Invalid URL format. Enter a GitHub raw URL or repo.json link."
            return
        }
        repoStatus = "Fetching repository..."
        lastRepoURL = url.absoluteString
        // Try KomaJS repo.json manifest first so user gets the full Store UI (Available + 1-Tap Install/Update)
        if url.pathExtension.lowercased() == "json",
           let savedRepo = try? await store.addOrRefreshRepo(url: url) {
            repoStatus = "Added '\(savedRepo.name)' with \(savedRepo.sources.count) extension(s)! Switch to the Extensions tab to install or update."
            return
        }
        do {
            let outcome = try await ExtensionEngine.shared.installFromRepoURL(url)
            if !store.repoURLs.contains(url.absoluteString) {
                store.repoURLs.append(url.absoluteString)
                store.save()
            }
            switch outcome {
            case .installedJS(let repoName, let count):
                repoStatus = "Installed \(count) JS extension(s) from \(repoName)."
            case .tachiyomiRepo(_, let entries, let matched):
                self.parsedTachiyomiEntries = entries
                let names = matched.map { $0.name.replacingOccurrences(of: " (Built-in)", with: "") }.joined(separator: ", ")
                if entries.isEmpty {
                    repoStatus = "This is an Android (.apk) repo — iOS cannot run .apk binaries directly. All \(matched.count) KomaReader built-in native extensions are enabled and ready on-device (plus KomaJS .js repos are supported)."
                } else if matched.isEmpty {
                    repoStatus = "Android (.apk) repo detected (\(entries.count) entries). KomaReader runs built-in native sources and KomaJS .js extensions directly on iOS."
                } else {
                    repoStatus = "Matched & enabled \(matched.count) built-in native source(s): \(names)."
                }
            }
        } catch ExtensionError.networkFailure {
            repoStatus = "Network error. Check internet connection."
        } catch ExtensionError.invalidResponse {
            repoStatus = "Invalid repo format. This may not be a valid KomaJS repo.json."
        } catch {
            repoStatus = "Failed: \(error.localizedDescription). The repo may be Cloudflare-protected or temporarily unavailable."
        }
    }
}

public struct SourceDestination: Hashable {
    public let id: String
    public let name: String
    public let baseURL: String
}

// MARK: - Per-Source Feed View (Popular / Latest / Filter / Search)

public struct SourceFeedView: View {
    public let sourceId: String
    public let sourceName: String
    public let baseURL: String

    @State private var feedMode: FeedMode = .popular
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var currentPage = 1
    @State private var hasMorePages = true
    @State private var errorMessage: String?
    
    @StateObject private var feedState = FeedState()
    @StateObject private var scrollPositionTracker = ScrollPositionTracker()
    @StateObject private var feedCache = FeedCache()

    @State private var filterSchema = ExtensionFilterSchema()
    @State private var filterSelection = FilterSelection()
    @State private var showFilterSheet = false
    @State private var showWebViewSheet = false
    @State private var showTagPicker = false
    
    private enum FeedMode: String, CaseIterable {
        case popular = "Popular"
        case latest = "Latest"
        case filtered = "Filtered"
    }

    private let columns = [
        GridItem(.adaptive(minimum: 110, maximum: 150), spacing: 14)
    ]
    
    private func makeCacheKey() -> String {
        let filterHash = filterSelection.hashValue
        return FeedCache.makeKey(sourceId: sourceId, feedMode: feedMode.rawValue, searchText: searchText, filterHash: filterHash)
    }

    public var body: some View {
        VStack(spacing: 0) {
            Picker("Feed", selection: $feedMode) {
                ForEach(FeedMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            if isLoading {
                Spacer()
                ProgressView("Loading \(sourceName)...")
                Spacer()
            } else if let errorMessage {
                ContentUnavailableView {
                    Label("Source Error", systemImage: "exclamationmark.triangle")
                } description: {
                    Text("\(errorMessage)\n\nFix: Tap \"Verify in WebView\" if Cloudflare blocked the request, or retry.")
                } actions: {
                    HStack(spacing: 12) {
                        Button("Retry") {
                            Task { await loadManga(isSearch: !searchText.isEmpty) }
                        }
                        .buttonStyle(.borderedProminent)

                        if let url = URL(string: baseURL), url.scheme?.hasPrefix("http") == true {
                            Button("Verify in WebView") {
                                showWebViewSheet = true
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                }
            } else if results.isEmpty {
                ContentUnavailableView {
                    Label("No Results", systemImage: "tray")
                } description: {
                    Text("No manga returned. Try clearing filters or searching another title.")
                } actions: {
                    if !filterSelection.isDefault {
                        Button("Clear Filters") {
                            filterSelection = FilterSelection()
                            feedMode = .popular
                            Task { await loadManga(isSearch: false) }
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(results) { manga in
                            NavigationLink(value: manga) {
                                MangaCard(manga: manga)
                            }
                            .buttonStyle(.plain)
                            .onAppear {
                                if manga.id == results.last?.id, hasMorePages, !isLoadingMore {
                                    Task { await loadNextPage() }
                                }
                            }
                            .id(manga.id)  // Add id for scroll position tracking
                        }
                    }
                    .padding()

                    if isLoadingMore {
                        ProgressView("Loading more...")
                            .padding(.bottom, 20)
                    }
                }
            }
        }
        .navigationTitle(sourceName)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $searchText, prompt: "Search \(sourceName)")
        .onSubmit(of: .search) {
            feedState.reset()
            Task { await loadManga(isSearch: true) }
        }
        .task(id: feedState.feedKey) {
            // Check if we have cached results before loading
            let key = makeCacheKey()
            if feedCache.hasCachedResults(for: key) && results.count > 0 {
                // Data exists in cache, restore scroll position
                feedState.load(key: key, page: currentPage)
                // Restore scroll position
                let (mangaId, offset) = feedCache.savedScrollPosition
                scrollPositionTracker.updatePosition(id: mangaId, offset: offset)
                return
            }
            filterSchema = await ExtensionEngine.shared.getFilterSchema(sourceId: sourceId)
            await loadManga(isSearch: !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            feedState.load(key: key, page: currentPage)
        }
        .onAppear {
            // When returning from MangaDetailView, check if we need to restore state
            // Also clear error state if we have cached results
            let key = makeCacheKey()
            if !feedCache.hasCachedResults(for: key) && errorMessage != nil {
                errorMessage = nil
            }
        }
        .onChange(of: feedMode) { _ in
            // Force reload when switching feed modes
            feedState.reset()
            Task { await loadManga(isSearch: false) }
        }
        .onChange(of: searchText) { _ in
            // Reset when search changes
            feedState.reset()
        }
        .onChange(of: filterSelection.hashValue) { _ in
            // Reset when filters change
            feedState.reset()
            Task { await loadManga(isSearch: !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
        }
        .sheet(isPresented: $showFilterSheet) {
            EnhancedFilterSheetView(
                schema: filterSchema,
                selection: $filterSelection,
                onApply: {
                    feedMode = .filtered
                    feedState.reset()
                    Task { await loadManga(isSearch: !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) }
                },
                sourceId: sourceId
            )
        }
        .sheet(isPresented: $showWebViewSheet) {
            if let url = URL(string: baseURL) {
                InteractiveWebViewSheet(url: url) {
                    feedState.reset()
                    Task { await loadManga(isSearch: !searchText.isEmpty) }
                }
            }
        }
    }

    private func loadManga(isSearch: Bool) async {
        isLoading = true
        errorMessage = nil
        currentPage = 1
        hasMorePages = true
        do {
            let fetched = try await fetchPage(1, isSearch: isSearch)
            results = fetched
            hasMorePages = !fetched.isEmpty
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    /// Load existing feed when returning from MangaDetailView (preserves scroll position)
    private func loadExistingFeedIfNeeded() async {
        // No longer needed - scroll position is preserved via feedState
    }

    private func loadNextPage() async {
        guard !isLoadingMore, hasMorePages else { return }
        isLoadingMore = true
        let nextPage = currentPage + 1
        do {
            let fetched = try await fetchPage(nextPage, isSearch: !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            let existingIds = Set(results.map(\.compositeKey))
            let newItems = fetched.filter { !existingIds.contains($0.compositeKey) }
            if newItems.isEmpty {
                hasMorePages = false
            } else {
                results.append(contentsOf: newItems)
                currentPage = nextPage
            }
        } catch {
            hasMorePages = false
        }
        isLoadingMore = false
    }

    private func fetchPage(_ page: Int, isSearch: Bool) async throws -> [Manga] {
        if isSearch && !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return try await ExtensionEngine.shared.search(
                sourceId: sourceId,
                query: searchText,
                page: page,
                filters: filterSelection
            )
        }
        switch feedMode {
        case .popular:
            return try await ExtensionEngine.shared.getPopular(sourceId: sourceId, page: page)
        case .latest:
            return try await ExtensionEngine.shared.getLatest(sourceId: sourceId, page: page)
        case .filtered:
            return try await ExtensionEngine.shared.getFiltered(sourceId: sourceId, filters: filterSelection, page: page)
        }
    }
}

private struct FilterSheetView: View {
    @Environment(\.dismiss) private var dismiss
    let schema: ExtensionFilterSchema
    @Binding var selection: FilterSelection
    let onApply: () -> Void

    @State private var showAdvanced = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Sort Order") {
                    Picker("Sort", selection: $selection.sort) {
                        ForEach(schema.sorts, id: \.self) { sort in
                            Text(sort).tag(sort)
                        }
                    }
                    .pickerStyle(.inline)

                    if selection.sort == "Popular" && schema.isDoujinshiSource {
                        Picker("Popular Window", selection: $selection.popularWindow) {
                            ForEach(schema.popularWindows, id: \.self) { win in
                                Text(win).tag(win)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }

                Section("Language") {
                    Picker("Language", selection: $selection.language) {
                        ForEach(schema.languages, id: \.self) { lang in
                            Text(lang).tag(lang)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Type") {
                    Picker("Type", selection: $selection.type) {
                        ForEach(schema.types, id: \.self) { typeName in
                            Text(typeName).tag(typeName)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Section("Status") {
                    Picker("Status", selection: $selection.status) {
                        ForEach(schema.statuses, id: \.self) { status in
                            Text(status).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                if schema.isDoujinshiSource {
                    doujinshiFieldsSection
                }

                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                        ForEach(schema.genres, id: \.self) { genre in
                            let isIncluded = selection.genres.contains(genre)
                            let isExcluded = selection.excludedGenres.contains(genre)
                            Button {
                                // Tri-state cycle: Neutral -> Include (Blue) -> Exclude (Red) -> Neutral
                                if isIncluded {
                                    selection.genres.removeAll(where: { $0 == genre })
                                    selection.excludedGenres.append(genre)
                                } else if isExcluded {
                                    selection.excludedGenres.removeAll(where: { $0 == genre })
                                } else {
                                    selection.genres.append(genre)
                                }
                            } label: {
                                HStack(spacing: 3) {
                                    if isExcluded {
                                        Image(systemName: "minus.circle.fill").font(.caption2)
                                    } else if isIncluded {
                                        Image(systemName: "checkmark.circle.fill").font(.caption2)
                                    }
                                    Text(genre)
                                        .font(.caption.weight(.medium))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 4)
                                .background(
                                    isIncluded ? Color.blue : (isExcluded ? Color.red.opacity(0.85) : Color.secondary.opacity(0.15)),
                                    in: RoundedRectangle(cornerRadius: 8)
                                )
                                .foregroundStyle((isIncluded || isExcluded) ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Genres")
                } footer: {
                    Text("Tap once to Include (blue), twice to Exclude (red), three times to clear.")
                }

                Section {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 105), spacing: 8)], spacing: 8) {
                        ForEach(schema.themes, id: \.self) { theme in
                            let isIncluded = selection.themes.contains(theme)
                            let isExcluded = selection.excludedThemes.contains(theme)
                            Button {
                                if isIncluded {
                                    selection.themes.removeAll(where: { $0 == theme })
                                    selection.excludedThemes.append(theme)
                                } else if isExcluded {
                                    selection.excludedThemes.removeAll(where: { $0 == theme })
                                } else {
                                    selection.themes.append(theme)
                                }
                            } label: {
                                HStack(spacing: 3) {
                                    if isExcluded {
                                        Image(systemName: "minus.circle.fill").font(.caption2)
                                    } else if isIncluded {
                                        Image(systemName: "checkmark.circle.fill").font(.caption2)
                                    }
                                    Text(theme)
                                        .font(.caption.weight(.medium))
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 4)
                                .background(
                                    isIncluded ? Color.indigo : (isExcluded ? Color.red.opacity(0.85) : Color.secondary.opacity(0.15)),
                                    in: RoundedRectangle(cornerRadius: 8)
                                )
                                .foregroundStyle((isIncluded || isExcluded) ? .white : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Themes")
                }

                if !schema.isDoujinshiSource {
                    Section {
                        DisclosureGroup("Include / Exclude Tags, Artist & Group", isExpanded: $showAdvanced) {
                            TextField("Include Tags (comma-separated)", text: $selection.tags)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            TextField("Exclude Tags (comma-separated)", text: $selection.excludeTags)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            TextField("Artist", text: $selection.artist)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            TextField("Group / Circle", text: $selection.group)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            Stepper("Min Pages: \(selection.minPages == 0 ? "Any" : "\(selection.minPages)")", value: $selection.minPages, in: 0...500, step: 10)
                        }
                    }
                }
            }
            .navigationTitle("Filters")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") {
                        selection = FilterSelection()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply()
                        dismiss()
                    }
                }
            }
        }
    }

    private var doujinshiFieldsSection: some View {
        Section("Tags, Artist, Group & Pages") {
            NavigationLink {
                SearchableTagPickerView(
                    title: "Tags",
                    availableOptions: schema.tags,
                    includedCSV: $selection.tags,
                    excludedCSV: $selection.excludeTags,
                    allowExclude: true
                )
            } label: {
                LabeledContent("Tags") {
                    Text(tagSummaryText)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            NavigationLink {
                SearchableSinglePickerView(
                    title: "Artist",
                    availableOptions: schema.artists,
                    selectedValue: $selection.artist
                )
            } label: {
                LabeledContent("Artist") {
                    Text(selection.artist.isEmpty ? "Any" : selection.artist)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            NavigationLink {
                SearchableSinglePickerView(
                    title: "Group / Circle",
                    availableOptions: schema.groups,
                    selectedValue: $selection.group
                )
            } label: {
                LabeledContent("Group / Circle") {
                    Text(selection.group.isEmpty ? "Any" : selection.group)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }

            Stepper("Min Pages: \(selection.minPages == 0 ? "Any" : "\(selection.minPages)")", value: $selection.minPages, in: 0...500, step: 10)
        }
    }

    private var tagSummaryText: String {
        let inc = selection.tags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        let exc = selection.excludeTags.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if inc.isEmpty && exc.isEmpty { return "Any" }
        var parts: [String] = []
        if !inc.isEmpty { parts.append("+\(inc.count)") }
        if !exc.isEmpty { parts.append("-\(exc.count)") }
        return parts.joined(separator: " / ")
    }
}

private struct SearchableTagPickerView: View {
    let title: String
    let availableOptions: [String]
    @Binding var includedCSV: String
    @Binding var excludedCSV: String
    var allowExclude: Bool = true

    @State private var query = ""

    private var includedSet: Set<String> {
        Set(includedCSV.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces).lowercased() }.filter { !$0.isEmpty })
    }

    private var excludedSet: Set<String> {
        Set(excludedCSV.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces).lowercased() }.filter { !$0.isEmpty })
    }

    private var filteredOptions: [String] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return availableOptions }
        return availableOptions.filter { $0.lowercased().contains(q) }
    }

    var body: some View {
        List {
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                Section("Custom Entry") {
                    Button {
                        toggleInclude(trimmed)
                        query = ""
                    } label: {
                        Label("Include \"\(trimmed)\"", systemImage: "plus.circle.fill")
                            .foregroundStyle(.blue)
                    }
                    if allowExclude {
                        Button {
                            toggleExclude(trimmed)
                            query = ""
                        } label: {
                            Label("Exclude \"\(trimmed)\"", systemImage: "minus.circle.fill")
                                .foregroundStyle(.red)
                        }
                    }
                }
            }

            if !includedSet.isEmpty || !excludedSet.isEmpty {
                Section("Active") {
                    ForEach(Array(includedSet).sorted(), id: \.self) { tag in
                        HStack {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue)
                            Text(tag)
                            Spacer()
                            Button("Remove") { removeTag(tag) }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    ForEach(Array(excludedSet).sorted(), id: \.self) { tag in
                        HStack {
                            Image(systemName: "minus.circle.fill").foregroundStyle(.red)
                            Text(tag)
                            Spacer()
                            Button("Remove") { removeTag(tag) }
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !filteredOptions.isEmpty {
                Section("Available \(title)") {
                    ForEach(filteredOptions, id: \.self) { option in
                        let lower = option.lowercased()
                        let isInc = includedSet.contains(lower)
                        let isExc = excludedSet.contains(lower)
                        Button {
                            if isInc {
                                if allowExclude {
                                    toggleExclude(option)
                                } else {
                                    removeTag(option)
                                }
                            } else if isExc {
                                removeTag(option)
                            } else {
                                toggleInclude(option)
                            }
                        } label: {
                            HStack {
                                Text(option)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if isInc {
                                    Text("Include")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.blue)
                                } else if isExc {
                                    Text("Exclude")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.red)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Search or add \(title.lowercased())...")
    }

    private func parseList(_ csv: String) -> [String] {
        csv.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    private func toggleInclude(_ raw: String) {
        let key = raw.trimmingCharacters(in: .whitespaces).lowercased()
        var inc = parseList(includedCSV).filter { $0.lowercased() != key }
        let exc = parseList(excludedCSV).filter { $0.lowercased() != key }
        inc.append(raw.trimmingCharacters(in: .whitespaces))
        includedCSV = inc.joined(separator: ", ")
        excludedCSV = exc.joined(separator: ", ")
    }

    private func toggleExclude(_ raw: String) {
        let key = raw.trimmingCharacters(in: .whitespaces).lowercased()
        let inc = parseList(includedCSV).filter { $0.lowercased() != key }
        var exc = parseList(excludedCSV).filter { $0.lowercased() != key }
        exc.append(raw.trimmingCharacters(in: .whitespaces))
        includedCSV = inc.joined(separator: ", ")
        excludedCSV = exc.joined(separator: ", ")
    }

    private func removeTag(_ raw: String) {
        let key = raw.trimmingCharacters(in: .whitespaces).lowercased()
        includedCSV = parseList(includedCSV).filter { $0.lowercased() != key }.joined(separator: ", ")
        excludedCSV = parseList(excludedCSV).filter { $0.lowercased() != key }.joined(separator: ", ")
    }
}

private struct SearchableSinglePickerView: View {
    let title: String
    let availableOptions: [String]
    @Binding var selectedValue: String

    @State private var query = ""

    private var filteredOptions: [String] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return availableOptions }
        return availableOptions.filter { $0.lowercased().contains(q) }
    }

    var body: some View {
        List {
            let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                Section("Custom Entry") {
                    Button {
                        selectedValue = trimmed
                        query = ""
                    } label: {
                        Label("Use \"\(trimmed)\"", systemImage: "checkmark.circle.fill")
                    }
                }
            }

            if !selectedValue.isEmpty {
                Section("Selected") {
                    HStack {
                        Text(selectedValue)
                        Spacer()
                        Button("Clear") { selectedValue = "" }
                            .foregroundStyle(.red)
                    }
                }
            }

            if !filteredOptions.isEmpty {
                Section("Available \(title)") {
                    ForEach(filteredOptions, id: \.self) { option in
                        Button {
                            selectedValue = option
                        } label: {
                            HStack {
                                Text(option).foregroundStyle(.primary)
                                Spacer()
                                if selectedValue.lowercased() == option.lowercased() {
                                    Image(systemName: "checkmark").foregroundStyle(.blue)
                                }
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Search or enter \(title.lowercased())...")
    }
}

// MARK: - Helper Types for State Management

/// Tracks feed state to prevent unnecessary reloads
@Observable
final class FeedState {
    var feedKey: String = ""
    private var lastLoadedKey: String = ""
    
    func setKey(_ key: String) {
        feedKey = key
        lastLoadedKey = key
    }
    
    func needsReload(feedKey: String) -> Bool {
        return lastLoadedKey != feedKey
    }
    
    func reset() {
        lastLoadedKey = ""
    }
}

/// Tracks scroll position for preserving view state
@Observable
final class ScrollPositionTracker {
    var position: Int = 0
    private let itemHeight: Int = 110  // Approximate item height in grid
    
    func updatePosition(_ index: Int) {
        position = index * itemHeight
    }
    
    func offsetForIndex(_ index: Int) -> CGFloat {
        return CGFloat(index * itemHeight)
    }
}
