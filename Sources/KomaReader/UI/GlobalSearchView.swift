import SwiftUI

public struct GlobalSearchView: View {
    @Environment(LibraryStore.self) private var store
    @State private var suwayomi = SuwayomiClient.shared

    @State private var query = ""
    @State private var scope: SearchScope = .all
    @State private var selectedLanguage = "All"
    @State private var rowStates: [String: SourceSearchRowState] = [:]
    @State private var isSearching = false

    public enum SearchScope: String, CaseIterable, Identifiable {
        case all = "All Enabled"
        case pinned = "Pinned Only"
        public var id: String { rawValue }
    }

    public struct SourceTarget: Identifiable, Hashable {
        public let id: String
        public let name: String
        public let language: String
    }

    public enum SourceSearchRowState {
        case loading
        case loaded([Manga])
        case failed(String)
    }

    public init() {}

    private var availableTargets: [SourceTarget] {
        var targets: [SourceTarget] = store.sources
            .filter { $0.isEnabled && (store.showNSFW || !$0.isNSFW) }
            .map { SourceTarget(id: $0.id, name: $0.name.replacingOccurrences(of: " (Built-in)", with: ""), language: $0.language) }
        if suwayomi.isConnected {
            targets.append(contentsOf: suwayomi.sources.map {
                SourceTarget(id: $0.prefixedId, name: "\($0.name) (Suwayomi)", language: $0.lang)
            })
        }
        if scope == .pinned {
            targets = targets.filter { store.pinnedSourceIds.contains($0.id) }
        }
        if selectedLanguage != "All" {
            targets = targets.filter { $0.language.lowercased() == selectedLanguage.lowercased() }
        }
        return targets
    }

    private var availableLanguages: [String] {
        var langs = Set(store.sources.filter(\.isEnabled).map(\.language))
        if suwayomi.isConnected {
            langs.formUnion(suwayomi.sources.map(\.lang))
        }
        return ["All"] + langs.sorted()
    }

    public var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                TextField("Search across all extensions...", text: $query)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.search)
                    .onSubmit {
                        Task { await runGlobalSearch() }
                    }

                Button("Search") {
                    Task { await runGlobalSearch() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal)
            .padding(.top, 8)

            HStack(spacing: 8) {
                Picker("Scope", selection: $scope) {
                    ForEach(SearchScope.allCases) { s in
                        Text(s.rawValue).tag(s)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Lang", selection: $selectedLanguage) {
                    ForEach(availableLanguages, id: \.self) { lang in
                        Text(lang.uppercased()).tag(lang)
                    }
                }
                .pickerStyle(.menu)
            }
            .padding(.horizontal)
            .padding(.vertical, 8)

            if rowStates.isEmpty && !isSearching {
                ContentUnavailableView(
                    "Global Search",
                    systemImage: "magnifyingglass.circle",
                    description: Text("Search \(availableTargets.count) enabled source(s) simultaneously for any manga or manhwa title.")
                )
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 18) {
                        ForEach(availableTargets) { target in
                            GlobalSearchSourceRow(
                                target: target,
                                state: rowStates[target.id],
                                query: query
                            )
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }

    private func runGlobalSearch() async {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let targets = availableTargets
        isSearching = true
        for t in targets {
            rowStates[t.id] = .loading
        }

        await withTaskGroup(of: (String, SourceSearchRowState).self) { group in
            for target in targets {
                group.addTask {
                    do {
                        let items = try await ExtensionEngine.shared.search(sourceId: target.id, query: trimmed, page: 1)
                        return (target.id, .loaded(items))
                    } catch {
                        return (target.id, .failed(error.localizedDescription))
                    }
                }
            }
            for await (sourceId, state) in group {
                rowStates[sourceId] = state
            }
        }
        isSearching = false
    }
}

private struct GlobalSearchSourceRow: View {
    let target: GlobalSearchView.SourceTarget
    let state: GlobalSearchView.SourceSearchRowState?
    let query: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(target.name)
                    .font(.subheadline.weight(.bold))
                Text(target.language.uppercased())
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(.secondary.opacity(0.15), in: Capsule())

                Spacer()

                if case .loaded(let items) = state {
                    NavigationLink {
                        GlobalSearchFullGridView(target: target, initialItems: items, query: query)
                    } label: {
                        HStack(spacing: 2) {
                            Text("\(items.count) • See All")
                            Image(systemName: "chevron.right")
                        }
                        .font(.caption.weight(.semibold))
                    }
                }
            }
            .padding(.horizontal)

            switch state {
            case .none, .loading:
                HStack(spacing: 10) {
                    ProgressView()
                    Text("Searching \(target.name)...")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
                .frame(height: 150)

            case .failed(let message):
                Text(message)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(.horizontal)

            case .loaded(let items):
                if items.isEmpty {
                    Text("No matches on \(target.name).")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(items) { manga in
                                NavigationLink(value: manga) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Color.clear
                                            .frame(width: 102, height: 150)
                                            .overlay {
                                                AuthenticatedImage(
                                                    urlString: manga.coverURL,
                                                    sourceId: manga.sourceId,
                                                    fallbackTitle: manga.title
                                                )
                                            }
                                            .clipped()
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                            .contentShape(Rectangle())

                                        Text(manga.title)
                                            .font(.caption2.weight(.medium))
                                            .lineLimit(2)
                                            .frame(width: 102, alignment: .leading)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
            }
        }
    }
}

private struct GlobalSearchFullGridView: View {
    let target: GlobalSearchView.SourceTarget
    let initialItems: [Manga]
    let query: String

    private let columns = [
        GridItem(.adaptive(minimum: 110, maximum: 150), spacing: 14)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(initialItems) { manga in
                    NavigationLink(value: manga) {
                        MangaCard(manga: manga)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("\(target.name): \(query)")
        .navigationBarTitleDisplayMode(.inline)
    }
}
