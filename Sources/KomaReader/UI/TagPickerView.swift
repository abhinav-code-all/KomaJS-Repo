import SwiftUI

/// Searchable tag/genre/theme/artist/group picker with Include/Exclude toggles
/// and live autocomplete + "Did you mean?" fuzzy suggestions.
struct TagPickerView: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let kind: String
    let sourceId: String?
    let allTags: [String]
    @Binding var includedTags: [String]
    @Binding var excludedTags: [String]
    let supportsExclude: Bool

    @State private var query = ""
    @State private var showAllTags = false
    @State private var liveSuggestions: [FilterSuggestion] = []
    @State private var isLoadingSuggestions = false
    @State private var searchTask: Task<Void, Never>?

    init(
        title: String,
        kind: String = "tag",
        sourceId: String? = nil,
        allTags: [String],
        includedTags: Binding<[String]>,
        excludedTags: Binding<[String]>,
        supportsExclude: Bool = true
    ) {
        self.title = title
        self.kind = kind
        self.sourceId = sourceId
        self.allTags = allTags
        self._includedTags = includedTags
        self._excludedTags = excludedTags
        self.supportsExclude = supportsExclude
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Active Include / Exclude chips at top
                if !includedTags.isEmpty || !excludedTags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(includedTags, id: \.self) { tag in
                                FilterChip(
                                    text: tag,
                                    icon: "plus.circle.fill",
                                    color: .blue,
                                    onRemove: {
                                        includedTags.removeAll { $0 == tag }
                                    }
                                )
                            }

                            ForEach(excludedTags, id: \.self) { tag in
                                FilterChip(
                                    text: tag,
                                    icon: "minus.circle.fill",
                                    color: .red,
                                    onRemove: {
                                        excludedTags.removeAll { $0 == tag }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                    Divider()
                }

                List {
                    let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

                    // 1-tap custom entry for any typed term
                    if !trimmed.isEmpty {
                        Section("Add \"\(trimmed)\"") {
                            Button {
                                includeTag(trimmed)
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
                            if supportsExclude {
                                Button {
                                    excludeTag(trimmed)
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

                    // Live site autocomplete & "Did you mean?" fuzzy suggestions
                    if !trimmed.isEmpty && (isLoadingSuggestions || !liveSuggestions.isEmpty) {
                        Section {
                            if isLoadingSuggestions && liveSuggestions.isEmpty {
                                HStack(spacing: 8) {
                                    ProgressView()
                                    Text("Searching site suggestions...")
                                        .foregroundStyle(.secondary)
                                        .font(.subheadline)
                                }
                            } else {
                                ForEach(liveSuggestions) { suggestion in
                                    TagRow(
                                        tag: suggestion.name,
                                        subtitle: suggestion.isFuzzyMatch ? "Did you mean?" : (suggestion.count.map { "\($0) titles" }),
                                        includedTags: $includedTags,
                                        excludedTags: $excludedTags,
                                        supportsExclude: supportsExclude
                                    )
                                }
                            }
                        } header: {
                            Text("Suggestions")
                        }
                    }

                    // Local matching / full list
                    let displayed = filteredTags
                    if !displayed.isEmpty {
                        Section(trimmed.isEmpty ? "All \(title) (\(displayed.count))" : "Matching \(title) (\(displayed.count))") {
                            ForEach(displayed, id: \.self) { tag in
                                TagRow(
                                    tag: tag,
                                    includedTags: $includedTags,
                                    excludedTags: $excludedTags,
                                    supportsExclude: supportsExclude
                                )
                            }
                            if trimmed.isEmpty && !showAllTags && allTags.count > displayed.count {
                                Button("Show All \(allTags.count) \(title)") {
                                    showAllTags = true
                                }
                                .frame(minHeight: 44)
                                .contentShape(Rectangle())
                            }
                        }
                    } else if trimmed.isEmpty {
                        Section {
                            ContentUnavailableView {
                                Label("No Saved \(title)", systemImage: "tag")
                            } description: {
                                Text("No \(title.lowercased()) saved for this source yet. Type above to search live suggestions or add any term.")
                            }
                            .frame(maxWidth: .infinity)
                        }
                    } else if !trimmed.isEmpty && liveSuggestions.isEmpty && !isLoadingSuggestions {
                        Section {
                            Text("No built-in matches. You can still include or exclude \"\(trimmed)\" above.")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .searchable(text: $query, prompt: "Search or type \(title.lowercased())...")
                .onChange(of: query) { _, newValue in
                    scheduleSuggestions(for: newValue)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Clear") {
                        includedTags.removeAll()
                        excludedTags.removeAll()
                    }
                    .disabled(includedTags.isEmpty && excludedTags.isEmpty)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onDisappear {
                searchTask?.cancel()
            }
        }
    }

    private var filteredTags: [String] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            return showAllTags ? allTags : Array(allTags.prefix(120))
        }
        return allTags.filter { $0.localizedCaseInsensitiveContains(trimmed) }
    }

    private func includeTag(_ tag: String) {
        excludedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
        if !includedTags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) {
            includedTags.append(tag)
        }
    }

    private func excludeTag(_ tag: String) {
        guard supportsExclude else { return }
        includedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
        if !excludedTags.contains(where: { $0.caseInsensitiveCompare(tag) == .orderedSame }) {
            excludedTags.append(tag)
        }
    }

    private func scheduleSuggestions(for rawQuery: String) {
        searchTask?.cancel()
        let trimmed = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let sourceId else {
            liveSuggestions = []
            isLoadingSuggestions = false
            return
        }
        isLoadingSuggestions = true
        searchTask = Task {
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            let results = await ExtensionEngine.shared.suggestFilterOptions(
                sourceId: sourceId,
                kind: kind,
                query: trimmed
            )
            guard !Task.isCancelled else { return }
            await MainActor.run {
                liveSuggestions = results
                isLoadingSuggestions = false
            }
        }
    }
}

// MARK: - Supporting Views

struct TagRow: View {
    let tag: String
    var subtitle: String? = nil
    @Binding var includedTags: [String]
    @Binding var excludedTags: [String]
    var supportsExclude: Bool = true

    private var isIncluded: Bool {
        includedTags.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
    }

    private var isExcluded: Bool {
        excludedTags.contains { $0.caseInsensitiveCompare(tag) == .orderedSame }
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(tag)
                    .foregroundStyle(isIncluded ? .blue : (isExcluded ? .red : .primary))
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            HStack(spacing: supportsExclude ? 4 : 0) {
                Button {
                    toggleInclude()
                } label: {
                    Image(systemName: isIncluded ? "plus.circle.fill" : "plus.circle")
                        .font(.title3)
                        .foregroundStyle(isIncluded ? .blue : .secondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isIncluded ? "Remove \(tag) from included" : "Include \(tag)")

                if supportsExclude {
                    Button {
                        toggleExclude()
                    } label: {
                        Image(systemName: isExcluded ? "minus.circle.fill" : "minus.circle")
                            .font(.title3)
                            .foregroundStyle(isExcluded ? .red : .secondary)
                            .frame(width: 44, height: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isExcluded ? "Remove \(tag) from excluded" : "Exclude \(tag)")
                }
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            handleTap()
        }
    }

    private func toggleInclude() {
        if isIncluded {
            includedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
        } else {
            excludedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
            includedTags.append(tag)
        }
    }

    private func toggleExclude() {
        guard supportsExclude else { return }
        if isExcluded {
            excludedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
        } else {
            includedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
            excludedTags.append(tag)
        }
    }

    private func handleTap() {
        // Tapping an included/unselected row toggles Include <-> Off (never jumps to Exclude).
        // Exclude is controlled explicitly by the minus button.
        if isIncluded {
            includedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
        } else {
            excludedTags.removeAll { $0.caseInsensitiveCompare(tag) == .orderedSame }
            includedTags.append(tag)
        }
    }
}
