import SwiftUI

public struct DownloadsView: View {
    @State private var downloader = DownloadManager.shared

    public init() {}

    public var body: some View {
        NavigationStack {
            Group {
                if downloader.activeDownloads.isEmpty {
                    ContentUnavailableView(
                        "No Active Downloads",
                        systemImage: "arrow.down.circle",
                        description: Text("Bulk and background chapter downloads are 100% free. Swipe any chapter or tap Download Unread.")
                    )
                } else {
                    List {
                        ForEach(downloader.activeDownloads) { item in
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(item.mangaTitle)
                                        .font(.headline)
                                    Spacer()
                                    Text(item.status.rawValue)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Text(item.chapter.title)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                ProgressView(value: item.progress)
                                if item.totalPages > 0 {
                                    Text("\(item.downloadedPages) / \(item.totalPages) pages")
                                        .font(.caption2.monospacedDigit())
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .swipeActions {
                                Button(role: .destructive) {
                                    downloader.cancelDownload(id: item.id)
                                } label: {
                                    Label("Cancel", systemImage: "xmark")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Downloads")
            .toolbar {
                if !downloader.activeDownloads.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear Finished") {
                            downloader.clearCompleted()
                        }
                    }
                }
            }
        }
    }
}
