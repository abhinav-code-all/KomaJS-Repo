import SwiftUI

/// hentairead.com-style Advanced Search & Filter Sheet with Include/Exclude support,
/// chip-based active filter overview, and live autocomplete + "Did you mean?" suggestions.
struct EnhancedFilterSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryStore.self) private var store
    let schema: ExtensionFilterSchema
    @Binding var selection: FilterSelection
    let onApply: () -> Void
    let sourceId: String

    @StateObject private var viewModel: FilterSheetViewModel
    @State private var showingTagPicker = false
    @State private var showingArtistPicker = false
    @State private var showingGroupPicker = false
    @State private var showingGenrePicker = false
    @State private var showingThemePicker = false
    @State private var showingParodyPicker = false

    init(schema: ExtensionFilterSchema, selection: Binding<FilterSelection>, onApply: @escaping () -> Void, sourceId: String) {
        self.schema = schema
        self._selection = selection
        self.onApply = onApply
        self.sourceId = sourceId
        self._viewModel = StateObject(wrappedValue: FilterSheetViewModel(sourceId: sourceId, schema: schema, selection: selection))
    }

    private var currentSchema: ExtensionFilterSchema {
        store.mergedSchema(schema, sourceId: sourceId)
    }

    private var schemaGenres: [String] { currentSchema.genres ?? [] }
    private var schemaThemes: [String] { currentSchema.themes ?? [] }
    private var schemaTags: [String] { currentSchema.tags ?? [] }
    private var schemaArtists: [String] { currentSchema.artists ?? [] }
    private var schemaGroups: [String] { currentSchema.groups ?? [] }
    private var schemaParodies: [String] { currentSchema.parodies ?? [] }
    private var schemaTypes: [String] { currentSchema.types ?? [] }
    private var schemaSorts: [String] { currentSchema.sorts ?? [] }
    private var schemaPopularWindows: [String] { currentSchema.popularWindows ?? [] }
    private var schemaLanguages: [String] { currentSchema.languages ?? [] }
    private var schemaStatuses: [String] { currentSchema.statuses ?? [] }

    private var mergedTagOptions: [String] {
        let extras = currentSchema.isDoujinshiSource ? schemaGenres : schemaGenres + schemaThemes
        return LibraryStore.mergedCaseInsensitive(schemaTags, extras).sorted()
    }

    private var hasAnyAvailableFilter: Bool {
        let s = currentSchema
        return !schemaGenres.isEmpty || !schemaThemes.isEmpty
            || s.tags != nil || s.supportsExcludeTags
            || s.artists != nil || s.supportsArtistAutocomplete
            || s.groups != nil || s.supportsGroupAutocomplete
            || s.parodies != nil || s.supportsParodyAutocomplete
            || !schemaTypes.isEmpty || !schemaSorts.isEmpty
            || !schemaLanguages.isEmpty || !schemaStatuses.isEmpty
            || s.supportsChaptersFilter || s.supportsMinPagesFilter
    }

    var body: some View {
        NavigationStack {
            Form {
                if !hasAnyAvailableFilter {
                    Section {
                        Label(
                            "No filter options are available for this source yet. Use search or browse Popular / Latest, or open Tags to add custom terms.",
                            systemImage: "info.circle"
                        )
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                }
                activeChipsSection
                categoriesSection
                typeSection
                sortSection
                languageStatusSection
                lengthSection
            }
            .navigationTitle("Advanced Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") {
                        viewModel.resetSelection()
                    }
                    .disabled(selection.isDefault)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showingGenrePicker) {
                TagPickerView(
                    title: "Genres",
                    kind: "genre",
                    sourceId: sourceId,
                    allTags: schemaGenres,
                    includedTags: $selection.genres,
                    excludedTags: $selection.excludedGenres,
                    supportsExclude: currentSchema.supportsExcludeTags
                )
            }
            .sheet(isPresented: $showingThemePicker) {
                TagPickerView(
                    title: "Themes",
                    kind: "theme",
                    sourceId: sourceId,
                    allTags: schemaThemes,
                    includedTags: $selection.themes,
                    excludedTags: $selection.excludedThemes,
                    supportsExclude: currentSchema.supportsExcludeTags
                )
            }
            .sheet(isPresented: $showingTagPicker) {
                TagPickerView(
                    title: "Tags",
                    kind: "tag",
                    sourceId: sourceId,
                    allTags: mergedTagOptions,
                    includedTags: $viewModel.includedTags,
                    excludedTags: $viewModel.excludedTags,
                    supportsExclude: currentSchema.supportsExcludeTags
                )
            }
            .sheet(isPresented: $showingArtistPicker) {
                TagPickerView(
                    title: "Artists",
                    kind: "artist",
                    sourceId: sourceId,
                    allTags: schemaArtists,
                    includedTags: $viewModel.includedArtists,
                    excludedTags: .constant([]),
                    supportsExclude: false
                )
            }
            .sheet(isPresented: $showingGroupPicker) {
                TagPickerView(
                    title: "Groups / Circles",
                    kind: "group",
                    sourceId: sourceId,
                    allTags: schemaGroups,
                    includedTags: $viewModel.includedGroups,
                    excludedTags: .constant([]),
                    supportsExclude: false
                )
            }
            .sheet(isPresented: $showingParodyPicker) {
                TagPickerView(
                    title: "Parodies",
                    kind: "parody",
                    sourceId: sourceId,
                    allTags: schemaParodies,
                    includedTags: $selection.parodies,
                    excludedTags: .constant([]),
                    supportsExclude: false
                )
            }
        }
    }

    @ViewBuilder
    private var activeChipsSection: some View {
        if hasActiveFilters {
            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(selection.genres, id: \.self) { genre in
                            FilterChip(text: genre, icon: "book", color: .blue) {
                                selection.genres.removeAll { $0 == genre }
                            }
                        }
                        ForEach(selection.excludedGenres, id: \.self) { genre in
                            FilterChip(text: genre, icon: "minus.circle", color: .red) {
                                selection.excludedGenres.removeAll { $0 == genre }
                            }
                        }
                        ForEach(selection.themes, id: \.self) { theme in
                            FilterChip(text: theme, icon: "sparkles", color: .purple) {
                                selection.themes.removeAll { $0 == theme }
                            }
                        }
                        ForEach(selection.excludedThemes, id: \.self) { theme in
                            FilterChip(text: theme, icon: "minus.circle", color: .red) {
                                selection.excludedThemes.removeAll { $0 == theme }
                            }
                        }
                        ForEach(selection.parodies, id: \.self) { parody in
                            FilterChip(text: "Parody: \(parody)", icon: "theatermasks.fill", color: .pink) {
                                selection.parodies.removeAll { $0 == parody }
                            }
                        }
                        ForEach(selection.types.filter { $0 != "All" }, id: \.self) { type in
                            let isExc = type.hasPrefix("Exclude:")
                            FilterChip(
                                text: isExc ? "Exclude: \(String(type.dropFirst("Exclude:".count)))" : type,
                                icon: isExc ? "minus.circle" : "square.grid.2x2",
                                color: isExc ? .red : .green
                            ) {
                                selection.types.removeAll { $0 == type }
                                if selection.types.isEmpty { selection.types = ["All"] }
                            }
                        }
                        ForEach(viewModel.includedTags, id: \.self) { tag in
                            FilterChip(text: tag, icon: "tag.fill", color: .blue) {
                                viewModel.removeIncludedTag(tag)
                            }
                        }
                        ForEach(viewModel.excludedTags, id: \.self) { tag in
                            FilterChip(text: "Exclude: \(tag)", icon: "minus.circle.fill", color: .red) {
                                viewModel.removeExcludedTag(tag)
                            }
                        }
                        ForEach(viewModel.includedArtists, id: \.self) { artist in
                            FilterChip(text: "Artist: \(artist)", icon: "person.fill", color: .orange) {
                                viewModel.removeIncludedArtist(artist)
                            }
                        }
                        ForEach(viewModel.includedGroups, id: \.self) { group in
                            FilterChip(text: "Group: \(group)", icon: "person.2.fill", color: .teal) {
                                viewModel.removeIncludedGroup(group)
                            }
                        }
                        if selection.status != "Any" {
                            FilterChip(text: "Status: \(selection.status)", icon: "circle.lefthalf.filled", color: .indigo) {
                                selection.status = "Any"
                            }
                        }
                        if selection.language != "English" {
                            FilterChip(text: "Language: \(selection.language)", icon: "globe", color: .blue) {
                                selection.language = "English"
                            }
                        }
                        if selection.sort != "Popular" {
                            FilterChip(text: "Sort: \(selection.sort)", icon: "arrow.up.arrow.down", color: .gray) {
                                selection.sort = "Popular"
                            }
                        }
                        if selection.minChapters > 0 {
                            FilterChip(text: "≥ \(selection.minChapters) ch.", icon: "number", color: .green) {
                                selection.minChapters = 0
                            }
                        }
                        if selection.minPages > 0 {
                            FilterChip(text: "≥ \(selection.minPages) pages", icon: "doc.text", color: .green) {
                                selection.minPages = 0
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            } header: {
                HStack {
                    Text("Active Filters")
                    Spacer()
                    Button("Clear All") {
                        withAnimation(.snappy) {
                            viewModel.resetSelection()
                        }
                    }
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.red)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                    .accessibilityLabel("Clear all active filters")
                }
            }
        }
    }

    @ViewBuilder
    private var categoriesSection: some View {
        let showGenres = !currentSchema.isDoujinshiSource && !schemaGenres.isEmpty
        let showThemes = !currentSchema.isDoujinshiSource && !schemaThemes.isEmpty
        // Only expose harvested artists/groups/parodies when the base extension schema supports them.
        let showArtists = schema.artists != nil || schema.supportsArtistAutocomplete
        let showGroups = schema.groups != nil || schema.supportsGroupAutocomplete
        let showParodies = schema.parodies != nil || schema.supportsParodyAutocomplete
        Section(currentSchema.isDoujinshiSource ? "Tags, Artist & Group" : "Categories & Metadata") {
            if showGenres {
                Button {
                    showingGenrePicker = true
                } label: {
                    LabeledContent {
                        Text(summaryText(inc: selection.genres.count, exc: selection.excludedGenres.count))
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("Genres", systemImage: "book")
                    }
                }
                .foregroundStyle(.primary)
            }

            if showThemes {
                Button {
                    showingThemePicker = true
                } label: {
                    LabeledContent {
                        Text(summaryText(inc: selection.themes.count, exc: selection.excludedThemes.count))
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("Themes", systemImage: "sparkles")
                    }
                }
                .foregroundStyle(.primary)
            }

            Button {
                showingTagPicker = true
            } label: {
                LabeledContent {
                    Text(viewModel.tagSummary)
                        .foregroundStyle(.secondary)
                } label: {
                    Label("Tags (Include / Exclude)", systemImage: "tag")
                }
            }
            .foregroundStyle(.primary)

            if showArtists {
                Button {
                    showingArtistPicker = true
                } label: {
                    LabeledContent {
                        Text(selection.artist.trimmingCharacters(in: .whitespaces).isEmpty ? "Any" : selection.artist)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } label: {
                        Label("Artist", systemImage: "person")
                    }
                }
                .foregroundStyle(.primary)
            }

            if showGroups {
                Button {
                    showingGroupPicker = true
                } label: {
                    LabeledContent {
                        Text(selection.group.trimmingCharacters(in: .whitespaces).isEmpty ? "Any" : selection.group)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    } label: {
                        Label("Group / Circle", systemImage: "person.2")
                    }
                }
                .foregroundStyle(.primary)
            }

            if showParodies {
                Button {
                    showingParodyPicker = true
                } label: {
                    LabeledContent {
                        Text(summaryText(inc: selection.parodies.count, exc: 0))
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("Parodies", systemImage: "theatermasks")
                    }
                }
                .foregroundStyle(.primary)
            }
        }
    }

    @ViewBuilder
    private var typeSection: some View {
        if !schemaTypes.isEmpty {
            Section("Type") {
                if schemaTypes.count > 1 {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(schemaTypes, id: \.self) { typeName in
                                TypeSelectionButton(
                                    text: typeName,
                                    isSelected: selection.types.contains(typeName),
                                    isExcluded: selection.types.contains("Exclude:\(typeName)"),
                                    action: {
                                        handleTypeSelection(typeName)
                                    }
                                )
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    Text("Tap to include, tap again to remove.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                } else {
                    Text(schemaTypes.first ?? "All")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    @ViewBuilder
    private var sortSection: some View {
        if !schemaSorts.isEmpty {
            Section("Sort & Ranking") {
                Picker("Sort", selection: $selection.sort) {
                    ForEach(schemaSorts, id: \.self) { sort in
                        Text(sort).tag(sort)
                    }
                }
                .pickerStyle(.menu)

                if selection.sort == "Popular" && !schemaPopularWindows.isEmpty {
                    Picker("Popular Window", selection: $selection.popularWindow) {
                        ForEach(schemaPopularWindows, id: \.self) { win in
                            Text(win).tag(win)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
        }
    }

    private var languageStatusSection: some View {
        @Bindable var bindableStore = store
        return Section("Language, Status & Content") {
            if !schemaLanguages.isEmpty {
                Picker("Language", selection: $selection.language) {
                    ForEach(schemaLanguages, id: \.self) { lang in
                        Text(lang).tag(lang)
                    }
                }
                .pickerStyle(.menu)
            }

            if !schemaStatuses.isEmpty {
                Picker("Status", selection: $selection.status) {
                    ForEach(schemaStatuses, id: \.self) { status in
                        Text(status).tag(status)
                    }
                }
                .pickerStyle(.menu)
            }

            Toggle("Include NSFW / 18+ Content", isOn: $bindableStore.showNSFW)
                .onChange(of: store.showNSFW) { _, newValue in
                    UserDefaults.standard.set(newValue, forKey: "koma.nsfw.enabled")
                    store.save()
                }
        }
    }

    @ViewBuilder
    private var lengthSection: some View {
        let showChapters = currentSchema.supportsChaptersFilter
        let showPages = currentSchema.supportsMinPagesFilter
        if showChapters || showPages {
            Section("Minimum Length") {
                if showChapters {
                    Stepper(
                        "Min Chapters: \(selection.minChapters == 0 ? "Any" : "\(selection.minChapters)")",
                        value: $selection.minChapters,
                        in: 0...500,
                        step: 5
                    )
                }
                if showPages {
                    Stepper(
                        "Min Pages: \(selection.minPages == 0 ? "Any" : "\(selection.minPages)")",
                        value: $selection.minPages,
                        in: 0...500,
                        step: 10
                    )
                }
            }
        }
    }

    private func summaryText(inc: Int, exc: Int) -> String {
        if inc == 0 && exc == 0 { return "Any" }
        var parts: [String] = []
        if inc > 0 { parts.append("+\(inc)") }
        if exc > 0 { parts.append("-\(exc)") }
        return parts.joined(separator: " / ")
    }

    private var hasActiveFilters: Bool {
        !selection.genres.isEmpty ||
        !selection.excludedGenres.isEmpty ||
        !selection.themes.isEmpty ||
        !selection.excludedThemes.isEmpty ||
        !selection.parodies.isEmpty ||
        selection.types != ["All"] ||
        !viewModel.includedTags.isEmpty ||
        !viewModel.excludedTags.isEmpty ||
        !viewModel.includedArtists.isEmpty ||
        !viewModel.includedGroups.isEmpty ||
        selection.status != "Any" ||
        selection.language != "English" ||
        selection.sort != "Popular" ||
        selection.minChapters > 0 ||
        selection.minPages > 0
    }

    private func handleTypeSelection(_ type: String) {
        if type == "All" {
            selection.types = ["All"]
            return
        }
        selection.types.removeAll { $0 == "All" }

        let excKey = "Exclude:\(type)"
        if selection.types.contains(type) {
            // Consistent toggle UX: tapping an included type removes it instead of jumping to Exclude.
            selection.types.removeAll { $0 == type }
        } else if selection.types.contains(excKey) {
            selection.types.removeAll { $0 == excKey }
        } else {
            selection.types.append(type)
        }

        if selection.types.isEmpty {
            selection.types = ["All"]
        }
    }
}

// MARK: - Supporting Views

struct FilterChip: View {
    let text: String
    let icon: String
    let color: Color
    let onRemove: () -> Void

    var body: some View {
        Button(action: onRemove) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(color)
                Text(text)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                Image(systemName: "xmark.circle.fill")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(color.opacity(0.16), in: Capsule())
            .overlay(Capsule().strokeBorder(color.opacity(0.28), lineWidth: 0.5))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Remove \(text) filter")
    }
}

struct TypeSelectionButton: View {
    let text: String
    let isSelected: Bool
    let isExcluded: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(
                    isSelected ? Color.blue : (isExcluded ? Color.red : Color.secondary.opacity(0.15)),
                    in: Capsule()
                )
                .foregroundStyle(isSelected || isExcluded ? .white : .primary)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected || isExcluded ? .isSelected : [])
    }
}

// MARK: - View Model

@MainActor
class FilterSheetViewModel: ObservableObject {
    let sourceId: String
    let schema: ExtensionFilterSchema
    @Binding var selection: FilterSelection

    @Published var tagSuggestions: [FilterSuggestion] = []
    @Published var artistSuggestions: [FilterSuggestion] = []
    @Published var groupSuggestions: [FilterSuggestion] = []

    @Published var tagSearchQuery = ""
    @Published var artistSearchQuery = ""
    @Published var groupSearchQuery = ""

    init(sourceId: String, schema: ExtensionFilterSchema, selection: Binding<FilterSelection>) {
        self.sourceId = sourceId
        self.schema = schema
        self._selection = selection
    }

    var includedTags: [String] {
        get { selection.includedTags }
        set { selection.includedTags = newValue }
    }

    var excludedTags: [String] {
        get { selection.excludedTags }
        set { selection.excludedTags = newValue }
    }

    var includedArtists: [String] {
        get { selection.artists }
        set { selection.artists = newValue }
    }

    var includedGroups: [String] {
        get { selection.groups }
        set { selection.groups = newValue }
    }

    var tagSummary: String {
        let inc = includedTags.count
        let exc = excludedTags.count
        if inc == 0 && exc == 0 { return "Any" }
        var parts: [String] = []
        if inc > 0 { parts.append("+\(inc)") }
        if exc > 0 { parts.append("-\(exc)") }
        return parts.joined(separator: " / ")
    }

    func removeIncludedTag(_ tag: String) {
        selection.includedTags.removeAll { $0 == tag }
    }

    func removeExcludedTag(_ tag: String) {
        selection.excludedTags.removeAll { $0 == tag }
    }

    func removeIncludedArtist(_ artist: String) {
        selection.artists = selection.artists.filter { $0 != artist }
    }

    func removeIncludedGroup(_ group: String) {
        selection.groups = selection.groups.filter { $0 != group }
    }

    func resetSelection() {
        selection = FilterSelection()
        tagSearchQuery = ""
        artistSearchQuery = ""
        groupSearchQuery = ""
    }
}
