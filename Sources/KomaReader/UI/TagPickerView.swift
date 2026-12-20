import SwiftUI

/// Searchable tag picker with include/exclude toggles
struct TagPickerView: View {
    let title: String
    let allTags: [String]
    @Binding var includedTags: [String]
    @Binding var excludedTags: [String]
    
    @State private var query = ""
    @State private var showAllTags = false
    
    var body: some View {
        NavigationStack {
            VStack {
                // Active filters at top
                if !includedTags.isEmpty || !excludedTags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(includedTags, id: \.self) { tag in
                                FilterChip(
                                    text: tag,
                                    icon: "plus.circle",
                                    color: .blue,
                                    onRemove: {
                                        includedTags.removeAll { $0 == tag }
                                    }
                                )
                            }
                            
                            ForEach(excludedTags, id: \.self) { tag in
                                FilterChip(
                                    text: tag,
                                    icon: "minus.circle",
                                    color: .red,
                                    onRemove: {
                                        excludedTags.removeAll { $0 == tag }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 8)
                }
                
                // Filter list
                List {
                    // Search bar section for custom entry
                    if !query.isEmpty {
                        Section("Search Results") {
                            ForEach(filteredTags, id: \.self) { tag in
                                TagRow(tag: tag, includedTags: $includedTags, excludedTags: $excludedTags)
                            }
                        }
                    } else {
                        Section("All Tags (\(allTags.count))") {
                            if showAllTags {
                                ForEach(allTags, id: \.self) { tag in
                                    TagRow(tag: tag, includedTags: $includedTags, excludedTags: $excludedTags)
                                }
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .searchable(text: $query, prompt: "Search tags...")
                .onChange(of: query) { _, _ in
                    // Clear selection when search changes
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        // Sheet will dismiss via parent
                    }
                }
            }
        }
    }
    
    var filteredTags: [String] {
        if query.isEmpty { return showAllTags ? allTags : Array(allTags.prefix(100)) }
        return allTags.filter { $0.localizedCaseInsensitiveContains(query) }
    }
}

// MARK: - Supporting Views

struct TagRow: View {
    let tag: String
    @Binding var includedTags: [String]
    @Binding var excludedTags: [String]
    
    @State private var isHovered = false
    
    private var isIncluded: Bool { includedTags.contains(tag) }
    private var isExcluded: Bool { excludedTags.contains(tag) }

    var body: some View {
        HStack {
            Text(tag)
                .foregroundStyle(isIncluded ? .blue : (isExcluded ? .red : .primary))
            
            Spacer()
            
            if isIncluded {
                Label("Include", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.blue)
            } else if isExcluded {
                Label("Exclude", systemImage: "minus.circle.fill")
                    .foregroundStyle(.red)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            handleTap()
        }
        .padding(.vertical, 2)
    }
    
    private func handleTap() {
        if isIncluded {
            // Cycle: Include -> Exclude -> None
            includedTags.removeAll { $0 == tag }
            excludedTags.append(tag)
        } else if isExcluded {
            // Remove both
            excludedTags.removeAll { $0 == tag }
        } else {
            // Add to included
            excludedTags.removeAll { $0 == tag }
            includedTags.append(tag)
        }
    }
}