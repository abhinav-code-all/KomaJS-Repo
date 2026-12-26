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
                    if store.lastRefreshError != nil && !store.library.isEmpty {
                        ContentUnavailableView {
                            Label("Couldn't Check Updates", systemImage: "exclamationmark.triangle")
                        } description: {
                            Text(store.lastRefreshError ?? "One or more sources failed to respond.")
                        } actions: {
                            Button("Retry") {
                                Task { await refresh() }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(isRefreshing)
                        }
                    } else {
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
                    }
                } else {
                    List {
                        if let refreshError = store.lastRefreshError {
                            Section {
                                HStack(alignment: .top, spacing: 10) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundStyle(.orange)
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text("\(store.lastRefreshFailedCount) source(s) failed to refresh")
                                            .font(.subheadline.weight(.semibold))
                                        Text(refreshError)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                        Button("Retry") {
                                            Task { await refresh() }
                                        }
                                        .font(.subheadline.weight(.semibold))
                                        .buttonStyle(.bordered)
                                        .controlSize(.large)
                                        .disabled(isRefreshing)
                                    }
                                }
                            }
                        }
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
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "play.circle.fill")
                                        .foregroundStyle(.blue)
                                        .accessibilityHidden(true)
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
                    .accessibilityLabel(isRefreshing ? "Refreshing updates" : "Refresh updates")
                }
            }
            .refreshable {
                await refresh()
            }
            .fullScreenCover(item: $selectedEntry) { entry in
                ReaderChaptersLoader(manga: entry.manga, chapter: entry.chapter)
            }
        }
    }

    private func refresh() async {
        isRefreshing = true
        _ = await store.refreshLibraryUpdates()
        isRefreshing = false
    }
}
