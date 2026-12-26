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
                                        .foregroundStyle(item.status == .failed ? .red : .secondary)
                                }
                                Text(item.chapter.title)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)

                                if item.status == .failed {
                                    HStack(alignment: .center, spacing: 8) {
                                        Text("Download failed. Check your connection and retry.")
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                            .fixedSize(horizontal: false, vertical: true)
                                        Spacer()
                                        Button("Retry") {
                                            downloader.cancelDownload(id: item.id)
                                            downloader.enqueue(mangaTitle: item.mangaTitle, chapters: [item.chapter])
                                        }
                                        .font(.subheadline.weight(.semibold))
                                        .buttonStyle(.bordered)
                                        .controlSize(.large)
                                        .accessibilityLabel("Retry download of \(item.chapter.title)")
                                    }
                                } else {
                                    ProgressView(value: item.progress)
                                    if item.totalPages > 0 {
                                        Text("\(item.downloadedPages) / \(item.totalPages) pages")
                                            .font(.caption.monospacedDigit())
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .swipeActions {
                                if item.status == .failed {
                                    Button {
                                        downloader.cancelDownload(id: item.id)
                                        downloader.enqueue(mangaTitle: item.mangaTitle, chapters: [item.chapter])
                                    } label: {
                                        Label("Retry", systemImage: "arrow.clockwise")
                                    }
                                    .tint(.blue)
                                }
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
