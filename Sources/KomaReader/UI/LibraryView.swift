import SwiftUI
import UniformTypeIdentifiers

public struct LibraryView: View {
    @Environment(LibraryStore.self) private var store
    @State private var searchText = ""
    @State private var selectedCategoryId: String? = nil
    @State private var showAddCategory = false
    @State private var newCategoryName = ""
    @State private var showCBZImporter = false
    @State private var importError: String?
    @State private var lastRemovedManga: Manga?
    @State private var isGridView = true
    @State private var showUnreadOnly = false
    @State private var showDownloadedOnly = false
    @State private var showManageCategories = false
    @Namespace private var categoryNamespace
    @Environment(\.displayScale) private var displayScale

    private let columns = [
        GridItem(.adaptive(minimum: 110, maximum: 150), spacing: 14)
    ]

    public init() {}

    private var filteredLibrary: [Manga] {
        var list = store.library
        if let catId = selectedCategoryId {
            list = list.filter { $0.categories.contains(catId) }
        }
        if showUnreadOnly {
            list = list.filter { (store.unreadCounts[$0.compositeKey] ?? 1) > 0 }
        }
        if showDownloadedOnly {
            list = list.filter {
                $0.sourceId == LocalArchiveService.localSourceId
                || DownloadManager.shared.hasAnyDownloadedChapter(sourceId: $0.sourceId, mangaId: $0.id)
            }
        }
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            list = list.filter { $0.title.localizedCaseInsensitiveContains(query) }
        }
        switch store.librarySortOrder {
        case .lastRead:
            list.sort { ($0.lastReadAt ?? .distantPast) > ($1.lastReadAt ?? .distantPast) }
        case .titleAZ:
            list.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .dateAdded:
            list.sort { ($0.dateAdded ?? .distantPast) > ($1.dateAdded ?? .distantPast) }
        }
        return list
    }

    public var body: some View {
        @Bindable var bindableStore = store
        let items = filteredLibrary
        let categoryCounts: [String: Int] = store.library.reduce(into: [:]) { counts, manga in
            for catId in manga.categories {
                counts[catId, default: 0] += 1
            }
        }

        NavigationStack {
            VStack(spacing: 0) {
                if !store.categories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            CategoryChip(
                                title: "All (\(store.library.count))",
                                isSelected: selectedCategoryId == nil,
                                namespace: categoryNamespace
                            ) {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                                    selectedCategoryId = nil
                                }
                            }
                            ForEach(store.categories) { cat in
                                let count = categoryCounts[cat.id] ?? 0
                                CategoryChip(
                                    title: "\(cat.name) (\(count))",
                                    isSelected: selectedCategoryId == cat.id,
                                    namespace: categoryNamespace
                                ) {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                                        selectedCategoryId = cat.id
                                    }
                                }
                            }
                            Button {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                                    showDownloadedOnly.toggle()
                                }
                            } label: {
                                Label("Downloaded", systemImage: showDownloadedOnly ? "arrow.down.circle.fill" : "arrow.down.circle")
                                    .font(.subheadline.weight(.semibold))
                                    .lineLimit(1)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(showDownloadedOnly ? Color.green : Color.secondary.opacity(0.15), in: Capsule())
                                    .foregroundStyle(showDownloadedOnly ? Color.black : Color.primary)
                                    .frame(minHeight: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(showDownloadedOnly ? .isSelected : [])
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 8)
                    }
                }

                if store.library.isEmpty {
                    ContentUnavailableView(
                        "Your Library is Empty",
                        systemImage: "book.closed",
                        description: Text("Browse built-in sources or import your Tachimanga/Suwayomi backup in More → Backup & Restore.")
                    )
                } else if items.isEmpty {
                    ContentUnavailableView(
                        "No Matches",
                        systemImage: "magnifyingglass",
                        description: Text("No manga in this category match your filter.")
                    )
                } else {
                    ScrollView {
                        if isGridView {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(items) { manga in
                                    NavigationLink(value: manga) {
                                        MangaCard(manga: manga, unreadCount: store.unreadCounts[manga.compositeKey])
                                    }
                                    .buttonStyle(.plain)
                                    .transition(.scale(scale: 0.94).combined(with: .opacity))
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                                lastRemovedManga = manga
                                                store.toggleLibrary(manga)
                                            }
                                        } label: {
                                            Label("Remove from Library", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .animation(.spring(response: 0.38, dampingFraction: 0.82), value: items.map(\.compositeKey))
                            .padding()
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(items) { manga in
                                    NavigationLink(value: manga) {
                                        HStack(spacing: 12) {
                                            AuthenticatedImage(
                                                urlString: manga.coverURL,
                                                sourceId: manga.sourceId,
                                                fallbackTitle: manga.title,
                                                maxPixelSize: max(1, Int(74 * displayScale))
                                            )
                                                .frame(width: 52, height: 74)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                            VStack(alignment: .leading, spacing: 4) {
                                                Text(manga.title)
                                                    .font(.subheadline.weight(.semibold))
                                                    .lineLimit(2)
                                                if let status = manga.status {
                                                    Text(status.capitalized)
                                                        .font(.caption)
                                                        .foregroundStyle(.secondary)
                                                }
                                            }
                                            Spacer()
                                            if let unread = store.unreadCounts[manga.compositeKey], unread > 0 {
                                                Text("\(unread)")
                                                    .font(.caption.weight(.bold).monospacedDigit())
                                                    .padding(.horizontal, 7)
                                                    .padding(.vertical, 3)
                                                    .background(.blue, in: Capsule())
                                                    .foregroundStyle(.white)
                                            }
                                        }
                                        .padding(.horizontal)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical)
                        }
                    }
                    .overlay(alignment: .bottom) {
                        if let removed = lastRemovedManga {
                            HStack(spacing: 12) {
                                Text("Removed \"\(removed.title)\"")
                                    .font(.subheadline.weight(.medium))
                                    .lineLimit(1)
                                Spacer()
                                Button {
                                    withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                        store.toggleLibrary(removed)
                                        lastRemovedManga = nil
                                    }
                                } label: {
                                    Text("Undo")
                                        .font(.subheadline.weight(.bold))
                                        .frame(minWidth: 44, minHeight: 44)
                                        .contentShape(Rectangle())
                                }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                            .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 12))
                            .shadow(radius: 8)
                            .padding()
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                    }
                }
            }
            .navigationTitle("Library")
            .searchable(text: $searchText, prompt: "Filter library")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Picker("Sort By", selection: $bindableStore.librarySortOrder) {
                            ForEach(LibrarySortOrder.allCases) { order in
                                Text(order.rawValue).tag(order)
                            }
                        }
                        .onChange(of: store.librarySortOrder) { _, _ in
                            store.save()
                        }

                        Divider()

                        Button {
                            withAnimation { isGridView.toggle() }
                        } label: {
                            Label(isGridView ? "List View" : "Grid View", systemImage: isGridView ? "list.bullet" : "square.grid.2x2")
                        }

                        Button {
                            withAnimation { showUnreadOnly.toggle() }
                        } label: {
                            Label(showUnreadOnly ? "Show All" : "Unread Only", systemImage: showUnreadOnly ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
                        }

                        Button {
                            withAnimation { showDownloadedOnly.toggle() }
                        } label: {
                            Label(showDownloadedOnly ? "Show All (Downloads)" : "Downloaded Only", systemImage: showDownloadedOnly ? "arrow.down.circle.fill" : "arrow.down.circle")
                        }

                        Divider()

                        Button {
                            showManageCategories = true
                        } label: {
                            Label("Manage & Reorder Categories", systemImage: "folder.badge.gearshape")
                        }

                        Button {
                            showAddCategory = true
                        } label: {
                            Label("New Category", systemImage: "folder.badge.plus")
                        }

                        Button {
                            showCBZImporter = true
                        } label: {
                            Label("Import Local CBZ / ZIP", systemImage: "doc.badge.plus")
                        }
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .fileImporter(
                isPresented: $showCBZImporter,
                allowedContentTypes: [.zip, .data, .item]
            ) { result in
                if case .success(let url) = result,
                   url.startAccessingSecurityScopedResource() {
                    defer { url.stopAccessingSecurityScopedResource() }
                    do {
                        _ = try store.importLocalCBZ(from: url)
                    } catch {
                        importError = error.localizedDescription
                    }
                }
            }
            .alert("Import Error", isPresented: Binding(get: { importError != nil }, set: { if !$0 { importError = nil } })) {
                Button("OK", role: .cancel) { importError = nil }
            } message: {
                Text(importError ?? "")
            }
            .alert("New Category", isPresented: $showAddCategory) {
                TextField("Category name", text: $newCategoryName)
                Button("Add") {
                    store.addCategory(name: newCategoryName)
                    newCategoryName = ""
                }
                Button("Cancel", role: .cancel) {
                    newCategoryName = ""
                }
            }
            .navigationDestination(for: Manga.self) { manga in
                MangaDetailView(manga: manga)
            }
            .sheet(isPresented: $showManageCategories) {
                ManageCategoriesSheet()
            }
        }
    }
}

private struct ManageCategoriesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryStore.self) private var store
    @State private var newName = ""
    @State private var editingCategory: LibraryCategory?
    @State private var renameText = ""

    var body: some View {
        NavigationStack {
            List {
                Section("Add Category") {
                    HStack {
                        TextField("Category name (e.g. Favorites, Peak)", text: $newName)
                        Button("Add") {
                            store.addCategory(name: newName)
                            newName = ""
                        }
                        .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }

                Section("Categories (Drag to Reorder)") {
                    ForEach(store.categories) { cat in
                        HStack {
                            Text(cat.name)
                            Spacer()
                            Button {
                                editingCategory = cat
                                renameText = cat.name
                            } label: {
                                Image(systemName: "pencil")
                                    .foregroundStyle(.blue)
                                    .frame(width: 44, height: 44)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Rename \(cat.name)")
                        }
                    }
                    .onMove { source, destination in
                        store.moveCategories(from: source, to: destination)
                    }
                    .onDelete { offsets in
                        for idx in offsets {
                            store.removeCategory(id: store.categories[idx].id)
                        }
                    }
                }
            }
            .navigationTitle("Manage Categories")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Rename Category", isPresented: Binding(get: { editingCategory != nil }, set: { if !$0 { editingCategory = nil } })) {
                TextField("Category name", text: $renameText)
                Button("Save") {
                    if let cat = editingCategory {
                        store.renameCategory(id: cat.id, name: renameText)
                    }
                    editingCategory = nil
                }
                Button("Cancel", role: .cancel) { editingCategory = nil }
            }
        }
    }
}

private struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let namespace: Namespace.ID
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background {
                    if isSelected {
                        Capsule()
                            .fill(Color.blue)
                            .matchedGeometryEffect(id: "activeCategoryPill", in: namespace)
                    } else {
                        Capsule()
                            .fill(Color.secondary.opacity(0.15))
                    }
                }
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

public struct MangaCard: View {
    public let manga: Manga
    public let unreadCount: Int?
    @Environment(\.displayScale) private var displayScale

    public init(manga: Manga, unreadCount: Int? = nil) {
        self.manga = manga
        self.unreadCount = unreadCount
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ZStack(alignment: .topTrailing) {
                Color.secondary.opacity(0.12)
                    .frame(maxWidth: .infinity)
                    .aspectRatio(2 / 3, contentMode: .fit)
                    .overlay {
                        GeometryReader { geo in
                            AuthenticatedImage(
                                urlString: manga.coverURL,
                                sourceId: manga.sourceId,
                                fallbackTitle: manga.title,
                                maxPixelSize: max(1, Int(max(geo.size.width, geo.size.height) * displayScale))
                            )
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(.white.opacity(0.08), lineWidth: 1)
                    )
                    .contentShape(Rectangle())

                if let unreadCount, unreadCount > 0 {
                    Text("\(unreadCount)")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .contentTransition(.numericText())
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(.blue, in: Capsule())
                        .foregroundStyle(.white)
                        .padding(6)
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                        .animation(.spring(response: 0.3, dampingFraction: 0.55), value: unreadCount)
                }
            }

            Text(manga.title)
                .font(.footnote.weight(.medium))
                .foregroundStyle(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(manga.title)
        .accessibilityValue((unreadCount ?? 0) > 0 ? "\(unreadCount ?? 0) unread" : "")
    }

    private var localOrRemoteURL: URL? {
        guard let raw = manga.coverURL else { return nil }
        return URL(string: raw)
    }
}

private struct ShimmerPlaceholder: View {
    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { geo in
            Rectangle()
                .fill(Color.secondary.opacity(0.14))
                .overlay(
                    LinearGradient(
                        colors: [.clear, .white.opacity(0.16), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geo.size.width * 0.7)
                    .offset(x: phase * geo.size.width * 1.4)
                )
                .clipped()
        }
        .onAppear {
            withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }
}
