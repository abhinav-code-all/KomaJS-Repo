import SwiftUI

/// hentairead.com-style Advanced Search & Filter Sheet with Include/Exclude support,
/// chip-based active filter overview, and live autocomplete + "Did you mean?" suggestions.
struct EnhancedFilterSheetView: View {
    @Environment(\.dismiss) private var dismiss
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

    init(schema: ExtensionFilterSchema, selection: Binding<FilterSelection>, onApply: @escaping () -> Void, sourceId: String) {
        self.schema = schema
        self._selection = selection
        self.onApply = onApply
        self.sourceId = sourceId
        self._viewModel = StateObject(wrappedValue: FilterSheetViewModel(sourceId: sourceId, schema: schema, selection: selection))
    }

    var body: some View {
        NavigationStack {
            Form {
                // Active Filter Chips
                if hasActiveFilters {
                    Section("Active Filters") {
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
                                ForEach(selection.types.filter { $0 != "All" }, id: \.self) { type in
                                    let isExc = type.hasPrefix("Exclude:")
                                    FilterChip(
                                        text: isExc ? String(type.dropFirst("Exclude:".count)) : type,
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
                                    FilterChip(text: tag, icon: "minus.circle.fill", color: .red) {
                                        viewModel.removeExcludedTag(tag)
                                    }
                                }
                                ForEach(viewModel.includedArtists, id: \.self) { artist in
                                    FilterChip(text: artist, icon: "person.fill", color: .orange) {
                                        viewModel.removeIncludedArtist(artist)
                                    }
                                }
                                ForEach(viewModel.includedGroups, id: \.self) { group in
                                    FilterChip(text: group, icon: "person.2.fill", color: .teal) {
                                        viewModel.removeIncludedGroup(group)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }

                // Categories (NSFW doujinshi sources focus on Tags/Artist/Group without SFW Genre/Theme clutter)
                Section(schema.isDoujinshiSource ? "Tags, Artist & Group" : "Categories & Metadata") {
                    if !schema.isDoujinshiSource {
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

                // Type (multi-select Include / Exclude)
                Section("Type") {
                    let availableTypes = schema.types ?? ExtensionFilterSchema.defaultTypes
                    if availableTypes.count > 1 {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(availableTypes, id: \.self) { typeName in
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
                        Text("Tap to include, tap again to exclude.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("All Types")
                            .foregroundStyle(.secondary)
                    }
                }

                // Sort & Popular Window
                Section("Sort & Ranking") {
                    Picker("Sort", selection: $selection.sort) {
                        ForEach(schema.sorts ?? ["Popular", "Latest", "Top Rated", "A-Z"], id: \.self) { sort in
                            Text(sort).tag(sort)
                        }
                    }
                    .pickerStyle(.menu)

                    if selection.sort == "Popular" {
                        let windows = schema.popularWindows ?? ExtensionFilterSchema.defaultPopularWindows
                        Picker("Popular Window", selection: $selection.popularWindow) {
                            ForEach(windows, id: \.self) { win in
                                Text(win).tag(win)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }

                // Language & Status
                Section("Language & Status") {
                    Picker("Language", selection: $selection.language) {
                        ForEach(schema.languages ?? ExtensionFilterSchema.defaultLanguages, id: \.self) { lang in
                            Text(lang).tag(lang)
                        }
                    }
                    .pickerStyle(.menu)

                    Picker("Status", selection: $selection.status) {
                        ForEach(schema.statuses ?? ["Any", "Ongoing", "Completed", "Hiatus"], id: \.self) { status in
                            Text(status).tag(status)
                        }
                    }
                    .pickerStyle(.menu)
                }

                // Length constraints
                Section("Minimum Length") {
                    Stepper(
                        "Min Chapters: \(selection.minChapters == 0 ? "Any" : "\(selection.minChapters)")",
                        value: $selection.minChapters,
                        in: 0...500,
                        step: 5
                    )
                    Stepper(
                        "Min Pages: \(selection.minPages == 0 ? "Any" : "\(selection.minPages)")",
                        value: $selection.minPages,
                        in: 0...500,
                        step: 10
                    )
                }
            }
            .navigationTitle("Advanced Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") {
                        viewModel.resetSelection()
                    }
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
                    allTags: schema.genres ?? ExtensionFilterSchema.defaultGenres,
                    includedTags: $selection.genres,
                    excludedTags: $selection.excludedGenres
                )
            }
            .sheet(isPresented: $showingThemePicker) {
                TagPickerView(
                    title: "Themes",
                    kind: "theme",
                    sourceId: sourceId,
                    allTags: schema.themes ?? ExtensionFilterSchema.defaultThemes,
                    includedTags: $selection.themes,
                    excludedTags: $selection.excludedThemes
                )
            }
            .sheet(isPresented: $showingTagPicker) {
                let mergedTags = schema.isDoujinshiSource
                    ? Array(Set((schema.tags ?? []) + (schema.genres ?? []))).sorted()
                    : Array(Set((schema.tags ?? []) + (schema.genres ?? ExtensionFilterSchema.defaultGenres) + (schema.themes ?? []))).sorted()
                TagPickerView(
                    title: "Tags",
                    kind: "tag",
                    sourceId: sourceId,
                    allTags: mergedTags,
                    includedTags: $viewModel.includedTags,
                    excludedTags: $viewModel.excludedTags
                )
            }
            .sheet(isPresented: $showingArtistPicker) {
                TagPickerView(
                    title: "Artists",
                    kind: "artist",
                    sourceId: sourceId,
                    allTags: schema.artists ?? [],
                    includedTags: $viewModel.includedArtists,
                    excludedTags: .constant([])
                )
            }
            .sheet(isPresented: $showingGroupPicker) {
                TagPickerView(
                    title: "Groups / Circles",
                    kind: "group",
                    sourceId: sourceId,
                    allTags: schema.groups ?? [],
                    includedTags: $viewModel.includedGroups,
                    excludedTags: .constant([])
                )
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
        selection.types != ["All"] ||
        !viewModel.includedTags.isEmpty ||
        !viewModel.excludedTags.isEmpty ||
        !viewModel.includedArtists.isEmpty ||
        !viewModel.includedGroups.isEmpty
    }

    private func handleTypeSelection(_ type: String) {
        if type == "All" {
            selection.types = ["All"]
            return
        }
        selection.types.removeAll { $0 == "All" }

        let excKey = "Exclude:\(type)"
        if selection.types.contains(type) {
            selection.types.removeAll { $0 == type }
            selection.types.append(excKey)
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
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2)
            Text(text)
                .font(.caption)
            Button(action: onRemove) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.15), in: Capsule())
        .foregroundStyle(color)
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
                .font(.caption.weight(.medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected ? Color.blue : (isExcluded ? Color.red : Color.secondary.opacity(0.15)),
                    in: Capsule()
                )
                .foregroundStyle(isSelected || isExcluded ? .white : .primary)
        }
        .buttonStyle(.plain)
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
        get { selection.artist.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
        set { selection.artist = newValue.joined(separator: ", ") }
    }

    var includedGroups: [String] {
        get { selection.group.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
        set { selection.group = newValue.joined(separator: ", ") }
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
        let current = includedArtists.filter { $0 != artist }
        selection.artist = current.joined(separator: ", ")
    }

    func removeIncludedGroup(_ group: String) {
        let current = includedGroups.filter { $0 != group }
        selection.group = current.joined(separator: ", ")
    }

    func resetSelection() {
        selection = FilterSelection()
        tagSearchQuery = ""
        artistSearchQuery = ""
        groupSearchQuery = ""
    }
}
