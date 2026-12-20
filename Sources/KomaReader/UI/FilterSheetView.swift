import SwiftUI

/// Enhanced Filter Sheet View with live suggestions and chip-based selections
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
    @State private var activeTypePicker = false
    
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
                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                // Genre chips
                                ForEach(selection.genres, id: \.self) { genre in
                                    FilterChip(
                                        text: genre,
                                        icon: "book",
                                        color: .blue,
                                        onRemove: {
                                            selection.genres.removeAll { $0 == genre }
                                            viewModel.refreshSuggestionCache()
                                        }
                                    )
                                }
                                
                                // Theme chips
                                ForEach(selection.themes, id: \.self) { theme in
                                    FilterChip(
                                        text: theme,
                                        icon: "palette",
                                        color: .purple,
                                        onRemove: {
                                            selection.themes.removeAll { $0 == theme }
                                            viewModel.refreshSuggestionCache()
                                        }
                                    )
                                }
                                
                                // Type chips
                                ForEach(selection.types, id: \.self) { type in
                                    FilterChip(
                                        text: type,
                                        icon: "list.bullet",
                                        color: .green,
                                        onRemove: {
                                            selection.types.removeAll { $0 == type }
                                            if selection.types.isEmpty { selection.types = ["All"] }
                                        }
                                    )
                                }
                                
                                // Included tags
                                ForEach(viewModel.includedTags, id: \.self) { tag in
                                    FilterChip(
                                        text: tag,
                                        icon: "tag",
                                        color: .blue,
                                        onRemove: {
                                            viewModel.removeIncludedTag(tag)
                                        }
                                    )
                                }
                                
                                // Excluded tags (red chips)
                                ForEach(viewModel.excludedTags, id: \.self) { tag in
                                    FilterChip(
                                        text: tag,
                                        icon: "minus.circle",
                                        color: .red,
                                        onRemove: {
                                            viewModel.removeExcludedTag(tag)
                                        }
                                    )
                                }
                                
                                // Artist chips
                                ForEach(viewModel.includedArtists, id: \.self) { artist in
                                    FilterChip(
                                        text: artist,
                                        icon: "person",
                                        color: .orange,
                                        onRemove: {
                                            viewModel.removeIncludedArtist(artist)
                                        }
                                    )
                                }
                            }
                            .padding(.vertical, 4)
                        }
                    }
                }
                
                // Sort & Status
                Section("Sort Order") {
                    Picker("Sort", selection: $selection.sort) {
                        ForEach(schema.sorts ?? ["Popular", "Latest", "Top Rated", "A-Z"], id: \.self) { sort in
                            Text(sort).tag(sort)
                        }
                    }
                    .pickerStyle(.menu)
                    
                    if selection.sort == "Popular" && schema.isDoujinshiSource {
                        Picker("Popular Window", selection: $selection.popularWindow) {
                            ForEach(schema.popularWindows ?? ["All-Time"], id: \.self) { win in
                                Text(win).tag(win)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }
                
                // Language
                Section("Language") {
                    Picker("Language", selection: $selection.language) {
                        ForEach(schema.languages ?? ["English"], id: \.self) { lang in
                            Text(lang).tag(lang)
                        }
                    }
                    .pickerStyle(.menu)
                }
                
                // Type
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
                    } else {
                        Text("All Types")
                            .foregroundStyle(.secondary)
                    }
                }
                
                // Status
                Section("Status") {
                    Picker("Status", selection: $selection.status) {
                        Text("Any").tag("Any")
                        Text("Ongoing").tag("Ongoing")
                        Text("Completed").tag("Completed")
                        Text("Hiatus").tag("Hiatus")
                    }
                    .pickerStyle(.segmented)
                }
                
                // Doujinshi-specific fields
                if schema.isDoujinshiSource {
                    doujinshiFieldsSection
                }
                
                #if HARDCORE_FILTERS
                // Advanced filters (visible with long press or settings)
                Section("Advanced") {
                    TextField("Min Chapters", value: $selection.minChapters, format: .number)
                        .keyboardType(.numberPad)
                    TextField("Min Pages", value: $selection.minPages, format: .number)
                        .keyboardType(.numberPad)
                }
                #endif
            }
            .navigationTitle("Filters")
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
                }
            }
            .sheet(isPresented: $showingTagPicker) {
                TagPickerView(
                    title: "Tags",
                    allTags: schema.tags ?? [],
                    includedTags: $viewModel.includedTags,
                    excludedTags: $viewModel.excludedTags
                )
            }
        }
    }
    
    private var hasActiveFilters: Bool {
        !selection.genres.isEmpty || 
        !selection.themes.isEmpty || 
        selection.types != ["All"] ||
        !viewModel.includedTags.isEmpty || 
        !viewModel.excludedTags.isEmpty ||
        !viewModel.includedArtists.isEmpty
    }
    
    private func handleTypeSelection(_ type: String) {
        if type == "All" {
            selection.types = ["All"]
            return
        }
        
        if selection.types.contains(type) {
            selection.types.removeAll { $0 == type }
        } else {
            // Remove any "Exclude:" prefix types
            selection.types.removeAll { $0.hasPrefix("Exclude:") }
            selection.types.append(type)
        }
        
        if selection.types.isEmpty {
            selection.types = ["All"]
        }
    }
    
    private var doujinshiFieldsSection: some View {
        Section("Gallery Options") {
            NavigationLink {
                SearchableTagPickerView(
                    title: "Tags",
                    availableOptions: schema.tags ?? [],
                    includedCSV: $selection.tags,
                    excludedCSV: $selection.excludeTags,
                    allowExclude: true
                )
            } label: {
                LabeledContent("Tags") {
                    Text(viewModel.tagSummary)
                        .foregroundStyle(.secondary)
                }
            }
            
            TextField("Artist", text: $selection.artist)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            
            TextField("Group", text: $selection.group)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            
            Stepper("Min Pages: \(selection.minPages == 0 ? "Any" : "\(selection.minPages)")", 
                    value: $selection.minPages, in: 0...500, step: 10)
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
            Button {
                onRemove()
            } label: {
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
                .font(.caption)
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
    
    // Cached suggestions
    @Published var tagSuggestions: [FilterSuggestion] = []
    @Published var artistSuggestions: [FilterSuggestion] = []
    @Published var groupSuggestions: [FilterSuggestion] = []
    
    // Debounced search queries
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
        refreshSuggestionCache()
    }
    
    func removeExcludedTag(_ tag: String) {
        selection.excludedTags.removeAll { $0 == tag }
        refreshSuggestionCache()
    }
    
    func removeIncludedArtist(_ artist: String) {
        let current = includedArtists.filter { $0 != artist }
        selection.artist = current.joined(separator: ", ")
    }
    
    func resetSelection() {
        selection = FilterSelection()
        tagSearchQuery = ""
        artistSearchQuery = ""
        groupSearchQuery = ""
    }
    
    /// Refresh the suggestion cache by re-fetching from site
    func refreshSuggestionCache() {
        Task {
            await fetchSuggestions()
        }
    }
    
    private func fetchSuggestions() async {
        let engine = ExtensionEngine.shared
        
        // Fetch tags with debounce
        if !tagSearchQuery.isEmpty {
            tagSuggestions = await engine.getSuggestions(sourceId: sourceId, kind: "tag", query: tagSearchQuery)
        }
        
        // Fetch artists
        if !artistSearchQuery.isEmpty {
            artistSuggestions = await engine.getSuggestions(sourceId: sourceId, kind: "artist", query: artistSearchQuery)
        }
        
        // Fetch groups
        if !groupSearchQuery.isEmpty {
            groupSuggestions = await engine.getSuggestions(sourceId: sourceId, kind: "group", query: groupSearchQuery)
        }
    }
}