import SwiftUI

public struct BrowseView: View {
    @Environment(LibraryStore.self) private var store
    @State private var suwayomi = SuwayomiClient.shared

    @State private var activeTab: BrowseTab = .sources
    @State private var showAddRepoSheet = false
    @State private var showAddCustomSiteSheet = false
    @State private var repoURLInput = ""
    @State private var repoStatus: String?
    @State private var parsedTachiyomiEntries: [TachiyomiRepoExtension] = []
    @State private var lastRepoURL: String?
    @State private var extSearchText = ""
    @State private var extFilterMode: ExtFilterMode = .all
    @State private var installingExtIds: Set<String> = []
    @State private var isRefreshingRepos = false
    @State private var installError: String?
    @State private var repoRefreshError: String?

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
                .frame(minHeight: 44)
                .padding(.horizontal)
                .padding(.vertical, 4)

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
                    .accessibilityLabel("Add repository")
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
            .sheet(isPresented: $showAddCustomSiteSheet) {
                AddCustomSiteSheet()
            }
            .alert("Action Failed", isPresented: Binding(get: { installError != nil }, set: { if !$0 { installError = nil } })) {
                Button("OK", role: .cancel) { installError = nil }
            } message: {
                Text(installError ?? "")
            }
        }
    }

    // MARK: - Sources Tab

    @ViewBuilder
    private var sourcesList: some View {
        let visibleSources = store.sources.filter { $0.isEnabled && (store.showNSFW || !$0.isNSFW) }
        let suwayomiSources = suwayomi.isConnected ? suwayomi.sources : []
        if visibleSources.isEmpty && suwayomiSources.isEmpty {
            ContentUnavailableView {
                Label("No Sources Enabled", systemImage: "safari")
            } description: {
                Text(store.showNSFW
                    ? "Enable at least one extension in Browse → Extensions to start browsing."
                    : "Enable an extension in Browse → Extensions, or turn on Show NSFW in More → Reader to reveal 18+ sources.")
            } actions: {
                Button("Show Installed Extensions") {
                    activeTab = .extensions
                }
                .buttonStyle(.borderedProminent)
            }
        } else {
            List {
                let pinned = visibleSources.filter { store.pinnedSourceIds.contains($0.id) }
                if !pinned.isEmpty {
                    Section("Pinned Sources") {
                        ForEach(pinned) { src in
                            sourceRow(id: src.id, name: src.name.replacingOccurrences(of: " (Built-in)", with: ""), lang: src.language, iconURL: src.iconURL, baseURL: src.baseURL)
                        }
                    }
                }

                Section("Built-in & KomaJS Sources") {
                    ForEach(visibleSources) { src in
                        sourceRow(id: src.id, name: src.name.replacingOccurrences(of: " (Built-in)", with: ""), lang: src.language, iconURL: src.iconURL, baseURL: src.baseURL)
                    }
                }

                if !suwayomiSources.isEmpty {
                    Section("Suwayomi Server (\(suwayomiSources.count))") {
                        ForEach(suwayomiSources) { src in
                            sourceRow(id: src.prefixedId, name: src.name, lang: src.lang, iconURL: src.iconURL, baseURL: suwayomi.normalizedBaseURL)
                        }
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
                        .font(.footnote.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(store.pinnedSourceIds.contains(id) ? "Unpin \(name)" : "Pin \(name)")
            }
        }
    }

    // MARK: - Extensions Tab

    private var extensionsList: some View {
        let allRepoSources = store.allAvailableRepoSources
        let repoEntryById = Dictionary(allRepoSources.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let installedById = Dictionary(store.sources.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let availableSources = filteredAvailableRepoSources(from: allRepoSources, installedById: installedById)
        return List {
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
                                    .foregroundStyle(.secondary)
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
                    .frame(minHeight: 44)
                    Spacer()
                    if !store.savedRepos.isEmpty {
                        Button {
                            Task {
                                isRefreshingRepos = true
                                repoRefreshError = await store.refreshAllRepos()
                                isRefreshingRepos = false
                            }
                        } label: {
                            if isRefreshingRepos {
                                ProgressView().controlSize(.small)
                            } else {
                                Label("Refresh All", systemImage: "arrow.clockwise")
                                    .font(.caption.weight(.semibold))
                                    .frame(minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel("Refresh all repositories")
                    }
                }
            } header: {
                Text("KomaJS Repositories (\(store.savedRepos.count))")
            }

            if let repoRefreshError {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Some repositories failed to refresh", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.orange)
                        Text(repoRefreshError)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Button("Retry Refresh") {
                            Task {
                                isRefreshingRepos = true
                                self.repoRefreshError = await store.refreshAllRepos()
                                isRefreshingRepos = false
                            }
                        }
                        .font(.caption.weight(.semibold))
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                        .disabled(isRefreshingRepos)
                    }
                }
            }

            Section {
                Button {
                    showAddCustomSiteSheet = true
                } label: {
                    Label("Add Custom Site (Name + URL)", systemImage: "wand.and.stars")
                }
            } header: {
                Text("Custom Site Builder")
            } footer: {
                Text("Enter a site name and URL; KomaReader probes the homepage, picks Madara / MangaStream / Generic HTML, smoke-tests it, and saves it with filter harvesting enabled.")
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
                                    .font(.caption2.weight(.bold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(src.isBuiltIn ? Color.blue.opacity(0.15) : Color.green.opacity(0.15), in: Capsule())
                                    .foregroundStyle(.primary)
                                if src.isNSFW {
                                    Text("18+")
                                        .font(.caption2.weight(.bold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Color.red.opacity(0.18), in: Capsule())
                                        .foregroundStyle(.primary)
                                }
                            }
                            Text("\(src.language.uppercased()) • v\(src.version)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let update = availableUpdate(for: src, in: repoEntryById) {
                            Button {
                                Task {
                                    installingExtIds.insert(update.id)
                                    do {
                                        try await store.installOrUpdate(entry: update)
                                    } catch {
                                        installError = "Couldn't update \(update.name): \(error.localizedDescription)"
                                    }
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
                            .controlSize(.small)
                            .frame(minHeight: 44)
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
                        .accessibilityLabel("Enable \(src.name)")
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

            if !allRepoSources.isEmpty {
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
                    .frame(minHeight: 44)

                    if availableSources.isEmpty {
                        Text("No repo extensions match your search or filter.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    ForEach(availableSources) { entry in
                        let installed = installedById[entry.id]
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
                                            .font(.caption2.weight(.bold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Color.red.opacity(0.18), in: Capsule())
                                            .foregroundStyle(.primary)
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
                                        do {
                                            try await store.installOrUpdate(entry: entry)
                                        } catch {
                                            installError = "Couldn't update \(entry.name): \(error.localizedDescription)"
                                        }
                                        installingExtIds.remove(entry.id)
                                    }
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.small)
                                .frame(minHeight: 44)
                                .accessibilityLabel("Update \(entry.name)")
                            } else if installed != nil {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                    .accessibilityLabel("\(entry.name) installed")
                            } else {
                                Button("Install") {
                                    Task {
                                        installingExtIds.insert(entry.id)
                                        do {
                                            try await store.installOrUpdate(entry: entry)
                                        } catch {
                                            installError = "Couldn't install \(entry.name): \(error.localizedDescription)"
                                        }
                                        installingExtIds.remove(entry.id)
                                    }
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.small)
                                .frame(minHeight: 44)
                                .accessibilityLabel("Install \(entry.name)")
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
                                    .controlSize(.small)
                                    .frame(minHeight: 44)
                                } else if ext.isInstalled {
                                    Button("Uninstall", role: .destructive) {
                                        Task { try? await suwayomi.updateExtension(pkgName: ext.pkgName, uninstall: true) }
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.small)
                                    .frame(minHeight: 44)
                                } else {
                                    Button("Install") {
                                        Task { try? await suwayomi.updateExtension(pkgName: ext.pkgName, install: true) }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .controlSize(.small)
                                    .frame(minHeight: 44)
                                }
                            }
                        }
                    }
                }
            }
        }
        .refreshable {
            repoRefreshError = await store.refreshAllRepos()
        }
    }

    private func filteredAvailableRepoSources(
        from all: [RepoSourceEntry],
        installedById: [String: ExtensionSource]
    ) -> [RepoSourceEntry] {
        all.filter { entry in
            if !store.showNSFW && entry.isNsfw { return false }
            switch extFilterMode {
            case .all: break
            case .sfw: if entry.isNsfw { return false }
            case .nsfw: if !entry.isNsfw { return false }
            case .notInstalled: if installedById[entry.id] != nil { return false }
            }
            let q = extSearchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !q.isEmpty {
                let hay = "\(entry.name) \(entry.tags.joined(separator: " ")) \(entry.description ?? "")".lowercased()
                if !hay.contains(q) { return false }
            }
            return true
        }
    }

    private func availableUpdate(
        for source: ExtensionSource,
        in repoEntryById: [String: RepoSourceEntry]
    ) -> RepoSourceEntry? {
        guard let entry = repoEntryById[source.id],
              ExtensionVersion.isNewer(entry.version, than: source.version) else { return nil }
        return entry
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
                    if matched.isEmpty {
                        repoStatus = "Android (.apk) repo detected, but no readable sibling index.min.json was found to match built-in sources. Nothing was enabled."
                    } else {
                        repoStatus = "This is an Android (.apk) repo — iOS cannot run .apk binaries directly. \(matched.count) matching KomaReader built-in source(s) are enabled and ready on-device (plus KomaJS .js repos are supported)."
                    }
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

private struct ActiveFilterChip: Identifiable {
    let id: String
    let text: String
    let icon: String
    let color: Color
    let remove: () -> Void
}

// MARK: - Per-Source Feed View (Popular / Latest / Filter / Search)

public struct SourceFeedView: View {
    public let sourceId: String
    public let sourceName: String
    public let baseURL: String
    public let initialFilter: FilterSelection?

    @Environment(LibraryStore.self) private var store

    public init(sourceId: String, sourceName: String, baseURL: String, initialFilter: FilterSelection? = nil) {
        self.sourceId = sourceId
        self.sourceName = sourceName
        self.baseURL = baseURL
        self.initialFilter = initialFilter
        if let initialFilter, !initialFilter.isDefault {
            self._filterSelection = State(initialValue: initialFilter)
            self._appliedFilterSelection = State(initialValue: initialFilter)
            self._feedMode = State(initialValue: .filtered)
        }
    }

    @State private var results: [Manga] = []
    @State private var feedMode: FeedMode = .popular
    @State private var searchText = ""
    @State private var isLoading = false
    @State private var isLoadingMore = false
    @State private var currentPage = 1
    @State private var hasMorePages = true
    @State private var errorMessage: String?
    @State private var loadMoreError: String?
    @State private var scrollID: String?

    @State private var feedCache = FeedCache()

    @State private var baseFilterSchema = ExtensionFilterSchema()
    @State private var hasLoadedFilterSchema = false
    @State private var requestedTagDirectory = false
    @State private var filterSelection = FilterSelection()
    @State private var appliedFilterSelection = FilterSelection()
    @State private var showFilterSheet = false
    @State private var showWebViewSheet = false
    @State private var reloadGeneration = 0

    private enum FeedMode: String, CaseIterable, Hashable {
        case popular = "Popular"
        case latest = "Latest"
        case filtered = "Filtered"
    }

    private struct FeedLoadID: Equatable {
        let mode: FeedMode
        let searchText: String
        let filters: FilterSelection
        let generation: Int
    }

    private let columns = [
        GridItem(.adaptive(minimum: 110, maximum: 150), spacing: 14)
    ]

    private var filterSchema: ExtensionFilterSchema {
        store.mergedSchema(baseFilterSchema, sourceId: sourceId)
    }

    private var feedLoadID: FeedLoadID {
        FeedLoadID(
            mode: feedMode,
            searchText: searchText,
            filters: appliedFilterSelection,
            generation: reloadGeneration
        )
    }

    private func makeCacheKey(for request: FeedLoadID) -> String {
        let filterFingerprint = (try? JSONEncoder().encode(request.filters).base64EncodedString())
            ?? String(request.filters.hashValue)
        return FeedCache.makeKey(
            sourceId: sourceId,
            feedMode: request.mode.rawValue,
            searchText: request.searchText,
            filterHash: request.filters.hashValue
        ) + "|generation:\(request.generation)|filters:\(filterFingerprint)"
    }

    private var activeFilterCount: Int {
        appliedFilterChips.count
    }

    private var appliedFilterChips: [ActiveFilterChip] {
        let s = appliedFilterSelection
        var chips: [ActiveFilterChip] = []
        for g in s.genres where !g.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = g
            chips.append(ActiveFilterChip(id: "g:\(value)", text: value, icon: "book", color: .blue) {
                removeAppliedFilter { $0.genres.removeAll { $0 == value } }
            })
        }
        for g in s.excludedGenres where !g.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = g
            chips.append(ActiveFilterChip(id: "xg:\(value)", text: "Exclude: \(value)", icon: "minus.circle", color: .red) {
                removeAppliedFilter { $0.excludedGenres.removeAll { $0 == value } }
            })
        }
        for t in s.themes where !t.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = t
            chips.append(ActiveFilterChip(id: "t:\(value)", text: value, icon: "sparkles", color: .purple) {
                removeAppliedFilter { $0.themes.removeAll { $0 == value } }
            })
        }
        for t in s.excludedThemes where !t.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = t
            chips.append(ActiveFilterChip(id: "xt:\(value)", text: "Exclude: \(value)", icon: "minus.circle", color: .red) {
                removeAppliedFilter { $0.excludedThemes.removeAll { $0 == value } }
            })
        }
        for p in s.parodies where !p.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = p
            chips.append(ActiveFilterChip(id: "p:\(value)", text: "Parody: \(value)", icon: "theatermasks.fill", color: .pink) {
                removeAppliedFilter { $0.parodies.removeAll { $0 == value } }
            })
        }
        for type in s.types where type != "All" {
            let value = type
            let isExcluded = value.hasPrefix("Exclude:")
            let label = isExcluded ? "Exclude: \(String(value.dropFirst("Exclude:".count)))" : value
            chips.append(ActiveFilterChip(
                id: "type:\(value)",
                text: label,
                icon: isExcluded ? "minus.circle" : "square.grid.2x2",
                color: isExcluded ? .red : .green
            ) {
                removeAppliedFilter {
                    $0.types.removeAll { $0 == value }
                    if $0.types.isEmpty { $0.types = ["All"] }
                }
            })
        }
        for tag in s.includedTags where !tag.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = tag
            chips.append(ActiveFilterChip(id: "tag:\(value)", text: value, icon: "tag.fill", color: .blue) {
                removeAppliedFilter { $0.includedTags.removeAll { $0.caseInsensitiveCompare(value) == .orderedSame } }
            })
        }
        for tag in s.excludedTags where !tag.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = tag
            chips.append(ActiveFilterChip(id: "xtag:\(value)", text: "Exclude: \(value)", icon: "minus.circle.fill", color: .red) {
                removeAppliedFilter { $0.excludedTags.removeAll { $0.caseInsensitiveCompare(value) == .orderedSame } }
            })
        }
        for artist in s.artists where !artist.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = artist
            chips.append(ActiveFilterChip(id: "artist:\(value)", text: "Artist: \(value)", icon: "person.fill", color: .orange) {
                removeAppliedFilter { $0.artists.removeAll { $0.caseInsensitiveCompare(value) == .orderedSame } }
            })
        }
        for group in s.groups where !group.trimmingCharacters(in: .whitespaces).isEmpty {
            let value = group
            chips.append(ActiveFilterChip(id: "group:\(value)", text: "Group: \(value)", icon: "person.2.fill", color: .teal) {
                removeAppliedFilter { $0.groups.removeAll { $0.caseInsensitiveCompare(value) == .orderedSame } }
            })
        }
        if s.status != "Any" {
            chips.append(ActiveFilterChip(id: "status:\(s.status)", text: "Status: \(s.status)", icon: "circle.lefthalf.filled", color: .indigo) {
                removeAppliedFilter { $0.status = "Any" }
            })
        }
        if s.language != "English" && !s.language.isEmpty {
            chips.append(ActiveFilterChip(id: "lang:\(s.language)", text: "Language: \(s.language)", icon: "globe", color: .blue) {
                removeAppliedFilter { $0.language = "English" }
            })
        }
        if s.sort != "Popular" && !s.sort.isEmpty {
            chips.append(ActiveFilterChip(id: "sort:\(s.sort)", text: "Sort: \(s.sort)", icon: "arrow.up.arrow.down", color: .gray) {
                removeAppliedFilter { $0.sort = "Popular" }
            })
        }
        if s.popularWindow != "All-Time" && !s.popularWindow.isEmpty {
            chips.append(ActiveFilterChip(id: "window:\(s.popularWindow)", text: "Window: \(s.popularWindow)", icon: "calendar", color: .gray) {
                removeAppliedFilter { $0.popularWindow = "All-Time" }
            })
        }
        if s.minChapters > 0 {
            let value = s.minChapters
            chips.append(ActiveFilterChip(id: "minch:\(value)", text: "≥ \(value) ch.", icon: "number", color: .green) {
                removeAppliedFilter { $0.minChapters = 0 }
            })
        }
        if s.minPages > 0 {
            let value = s.minPages
            chips.append(ActiveFilterChip(id: "minpg:\(value)", text: "≥ \(value) pages", icon: "doc.text", color: .green) {
                removeAppliedFilter { $0.minPages = 0 }
            })
        }
        return chips
    }

    private func removeAppliedFilter(_ mutate: (inout FilterSelection) -> Void) {
        var updated = appliedFilterSelection
        mutate(&updated)
        withAnimation(.snappy) {
            appliedFilterSelection = updated
            filterSelection = updated
            if updated.isDefault {
                feedMode = .popular
            }
            reloadGeneration += 1
        }
    }

    private func openFilterSheet() {
        filterSelection = appliedFilterSelection
        showFilterSheet = true
    }

    public var body: some View {
        VStack(spacing: 0) {
            Picker("Feed", selection: $feedMode) {
                ForEach(FeedMode.allCases, id: \.self) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }
            .pickerStyle(.segmented)
            .frame(minHeight: 44)
            .padding(.horizontal)
            .padding(.vertical, 4)

            if feedMode == .filtered || activeFilterCount > 0 {
                VStack(spacing: 2) {
                    HStack(spacing: 10) {
                        Button {
                            openFilterSheet()
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "slider.horizontal.3")
                                    .foregroundStyle(Color.accentColor)
                                Text(activeFilterCount > 0 ? "Advanced Search (\(activeFilterCount))" : "Open Advanced Search")
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                            }
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 14)
                            .padding(.vertical, 7)
                            .background(Color.accentColor.opacity(0.14), in: Capsule())
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(activeFilterCount > 0 ? "Edit advanced search, \(activeFilterCount) active filters" : "Open advanced search")

                        Spacer()

                        if activeFilterCount > 0 {
                            Button("Clear") {
                                clearFilters()
                            }
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.red)
                            .frame(minHeight: 44)
                            .padding(.horizontal, 4)
                            .contentShape(Rectangle())
                            .accessibilityLabel("Clear all filters")
                        }
                    }
                    .padding(.horizontal)

                    if !appliedFilterChips.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(appliedFilterChips) { chip in
                                    FilterChip(text: chip.text, icon: chip.icon, color: chip.color, onRemove: chip.remove)
                                }
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 2)
                        }
                        .accessibilityLabel("Active filters")
                    }
                }
                .padding(.bottom, 6)
            }

            if isLoading {
                Spacer()
                ProgressView("Loading \(sourceName)...")
                Spacer()
            } else if let errorMessage {
                ContentUnavailableView {
                    Label("Source Error", systemImage: "exclamationmark.triangle")
                } description: {
                    Text("\(errorMessage)\n\nFix: Tap \"Verify in WebView\" if the site requires a manual check, then retry.")
                } actions: {
                    HStack(spacing: 12) {
                        Button("Retry") {
                            reloadGeneration += 1
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(minHeight: 44)

                        if let url = URL(string: baseURL), url.scheme?.hasPrefix("http") == true {
                            Button("Verify in WebView") {
                                showWebViewSheet = true
                            }
                            .buttonStyle(.bordered)
                            .frame(minHeight: 44)
                        }
                    }
                }
            } else if results.isEmpty {
                ContentUnavailableView {
                    Label("No Results", systemImage: "tray")
                } description: {
                    Text("No manga returned. Try clearing filters or searching another title.")
                } actions: {
                    HStack(spacing: 12) {
                        Button {
                            openFilterSheet()
                        } label: {
                            Label("Open Advanced Search", systemImage: "slider.horizontal.3")
                        }
                        .buttonStyle(.borderedProminent)
                        .frame(minHeight: 44)

                        if !appliedFilterSelection.isDefault {
                            Button("Clear Filters") {
                                clearFilters()
                            }
                            .buttonStyle(.bordered)
                            .frame(minHeight: 44)
                        }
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
                                if manga.id == results.last?.id, hasMorePages, !isLoadingMore, loadMoreError == nil {
                                    Task { await loadNextPage() }
                                }
                            }
                            .id(manga.id)
                        }
                    }
                    .scrollTargetLayout()
                    .padding()

                    if isLoadingMore {
                        ProgressView("Loading more...")
                            .padding(.bottom, 20)
                    } else if let loadMoreError {
                        VStack(spacing: 8) {
                            Text("Couldn't load more: \(loadMoreError)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                            Button("Retry") {
                                Task { await loadNextPage() }
                            }
                            .buttonStyle(.bordered)
                            .frame(minHeight: 44)
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 20)
                    }
                }
                .scrollPosition(id: $scrollID, anchor: .top)
            }
        }
        .navigationTitle(sourceName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    openFilterSheet()
                } label: {
                    ZStack(alignment: .topTrailing) {
                        Image(systemName: activeFilterCount > 0 ? "line.3.horizontal.decrease.circle.fill" : "slider.horizontal.3")
                        if activeFilterCount > 0 {
                            Text("\(activeFilterCount)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color(uiColor: .systemBackground))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Color.primary, in: Capsule())
                                .offset(x: 7, y: -7)
                        }
                    }
                }
                .accessibilityLabel(activeFilterCount > 0 ? "Filters and Advanced Search, \(activeFilterCount) active" : "Filters and Advanced Search")

                if let url = URL(string: baseURL), url.scheme?.hasPrefix("http") == true {
                    Button {
                        showWebViewSheet = true
                    } label: {
                        Image(systemName: "safari")
                    }
                    .accessibilityLabel("Open in WebView")
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search \(sourceName)")
        .task(id: feedLoadID) {
            await runFeedLoad(for: feedLoadID)
        }
        .onChange(of: feedMode) { _, newMode in
            if newMode == .filtered && appliedFilterSelection.isDefault {
                openFilterSheet()
            }
        }
        .onDisappear {
            feedCache.restoreScrollPosition(lastMangaId: scrollID, offset: 0)
        }
        .sheet(isPresented: $showFilterSheet) {
            EnhancedFilterSheetView(
                schema: filterSchema,
                selection: $filterSelection,
                onApply: {
                    appliedFilterSelection = filterSelection
                    feedMode = .filtered
                    reloadGeneration += 1
                },
                sourceId: sourceId
            )
        }
        .sheet(isPresented: $showWebViewSheet, onDismiss: {
            feedCache.reset()
            reloadGeneration += 1
        }) {
            if let url = URL(string: baseURL) {
                InteractiveWebViewSheet(url: url)
            }
        }
    }

    @MainActor
    private func runFeedLoad(for request: FeedLoadID) async {
        if !hasLoadedFilterSchema {
            let schema = await ExtensionEngine.shared.getFilterSchema(sourceId: sourceId)
            guard !Task.isCancelled else { return }
            baseFilterSchema = schema
            hasLoadedFilterSchema = true
        }

        if !requestedTagDirectory {
            requestedTagDirectory = true
            Task {
                _ = await ExtensionEngine.shared.fetchTagDirectory(sourceId: sourceId, page: 1)
            }
        }

        if request.mode == .filtered && request.filters.isDefault {
            openFilterSheet()
            return
        }

        if !request.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            do {
                try await Task.sleep(for: .milliseconds(350))
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
        }

        let key = makeCacheKey(for: request)
        errorMessage = nil
        loadMoreError = nil
        if feedCache.hasCachedResults(for: key) {
            results = feedCache.results
            currentPage = feedCache.currentPage
            hasMorePages = feedCache.hasMorePages
            let (mangaId, _) = feedCache.savedScrollPosition
            if let mangaId {
                await Task.yield()
                guard !Task.isCancelled else { return }
                scrollID = mangaId
            }
            isLoading = false
            return
        }

        isLoading = true
        isLoadingMore = false
        currentPage = 1
        hasMorePages = true
        do {
            let fetched = try await fetchPage(1, request: request)
            guard !Task.isCancelled else { return }
            results = fetched
            hasMorePages = !fetched.isEmpty
            currentPage = 1
            feedCache.load(key: key, results: fetched, page: 1, hasMore: hasMorePages)
            scrollID = nil
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func clearFilters() {
        withAnimation(.snappy) {
            filterSelection = FilterSelection()
            appliedFilterSelection = FilterSelection()
            feedMode = .popular
            feedCache.reset()
            reloadGeneration += 1
        }
    }

    @MainActor
    private func loadNextPage() async {
        guard !isLoadingMore, hasMorePages, loadMoreError == nil else { return }
        let request = feedLoadID
        isLoadingMore = true
        let nextPage = currentPage + 1
        do {
            let fetched = try await fetchPage(nextPage, request: request)
            guard request == feedLoadID else {
                isLoadingMore = false
                return
            }
            let existingIds = Set(results.map(\.compositeKey))
            let newItems = fetched.filter { !existingIds.contains($0.compositeKey) }
            if newItems.isEmpty {
                hasMorePages = false
            } else {
                results.append(contentsOf: newItems)
                currentPage = nextPage
                feedCache.load(key: makeCacheKey(for: request), results: results, page: currentPage, hasMore: hasMorePages)
            }
        } catch {
            guard request == feedLoadID else {
                isLoadingMore = false
                return
            }
            loadMoreError = error.localizedDescription
        }
        isLoadingMore = false
    }

    private func fetchPage(_ page: Int, request: FeedLoadID) async throws -> [Manga] {
        let isSearch = !request.searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        if isSearch {
            return try await ExtensionEngine.shared.search(
                sourceId: sourceId,
                query: request.searchText,
                page: page,
                filters: request.filters
            )
        }
        switch request.mode {
        case .popular:
            return try await ExtensionEngine.shared.getPopular(sourceId: sourceId, page: page)
        case .latest:
            return try await ExtensionEngine.shared.getLatest(sourceId: sourceId, page: page)
        case .filtered:
            return try await ExtensionEngine.shared.getFiltered(sourceId: sourceId, filters: request.filters, page: page)
        }
    }
}

struct SearchableTagPickerView: View {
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
                        HStack(spacing: 10) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.blue)
                            Text("Include \"\(trimmed)\"")
                                .foregroundStyle(.primary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    if allowExclude {
                        Button {
                            toggleExclude(trimmed)
                            query = ""
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: "minus.circle.fill")
                                    .foregroundStyle(.red)
                                Text("Exclude \"\(trimmed)\"")
                                    .foregroundStyle(.primary)
                            }
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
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
                            Button {
                                removeTag(tag)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Remove \(tag)")
                        }
                    }
                    ForEach(Array(excludedSet).sorted(), id: \.self) { tag in
                        HStack {
                            Image(systemName: "minus.circle.fill").foregroundStyle(.red)
                            Text(tag)
                            Spacer()
                            Button {
                                removeTag(tag)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Remove \(tag)")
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
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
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

