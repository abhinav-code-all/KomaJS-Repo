import SwiftUI

public struct UpdatesView: View {
    @Environment(LibraryStore.self) private var store
    @State private var isRefreshing = false
    @State private var selectedEntry: UpdateEntry?

    public init() {}

    public var body: some View {
        NavigationStack {
            Group {
                if store.updates.isEmpty {
                    ContentUnavailableView {
                        Label("No Chapter Updates Yet", systemImage: "bell.slash")
                    } description: {
                        Text("Check your saved library manga for newly released chapters.")
                    } actions: {
                        Button("Check for Updates") {
                            Task { await refresh() }
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isRefreshing || store.library.isEmpty)
                    }
                } else {
                    List {
                        ForEach(store.updates) { entry in
                            Button {
                                selectedEntry = entry
                            } label: {
                                HStack(spacing: 12) {
                                    AuthenticatedImage(urlString: entry.manga.coverURL, sourceId: entry.manga.sourceId, fallbackTitle: entry.manga.title)
                                        .frame(width: 44, height: 62)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(entry.manga.title)
                                            .font(.subheadline.weight(.semibold))
                                            .lineLimit(1)
                                        Text(entry.chapter.title)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                        Text(entry.discoveredAt, style: .relative)
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                    Spacer()
                                    Image(systemName: "play.circle.fill")
                                        .foregroundStyle(.blue)
                                }
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .leading) {
                                Button {
                                    DownloadManager.shared.enqueue(mangaTitle: entry.manga.title, chapters: [entry.chapter])
                                } label: {
                                    Label("Download", systemImage: "arrow.down.circle")
                                }
                                .tint(.blue)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Updates")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task { await refresh() }
                    } label: {
                        if isRefreshing {
                            ProgressView()
                        } else {
                            Image(systemName: "arrow.clockwise")
                        }
                    }
                    .disabled(isRefreshing)
                }
            }
            .refreshable {
                await refresh()
            }
            .fullScreenCover(item: $selectedEntry) { entry in
                ReaderView(manga: entry.manga, chapter: entry.chapter)
            }
        }
    }

    private func refresh() async {
        isRefreshing = true
        _ = await store.refreshLibraryUpdates()
        isRefreshing = false
    }
}
