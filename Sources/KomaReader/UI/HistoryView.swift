import SwiftUI

public struct HistoryView: View {
    @Environment(LibraryStore.self) private var store
    @State private var activeEntry: HistoryEntry?

    public init() {}

    public var body: some View {
        NavigationStack {
            Group {
                if store.history.isEmpty {
                    ContentUnavailableView(
                        "No Reading History",
                        systemImage: "clock",
                        description: Text("Chapters you read will appear here so you can resume in one tap.")
                    )
                } else {
                    List {
                        ForEach(store.history) { entry in
                            Button {
                                activeEntry = entry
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
                                        let savedPage = store.savedPageIndex(for: entry.chapter)
                                        HStack(spacing: 6) {
                                            Text(entry.readAt, style: .relative)
                                            if savedPage > 0 {
                                                Text("• Page \(savedPage + 1)")
                                            }
                                        }
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("Resume")
                                        .font(.caption.weight(.semibold))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background(Color.accentColor.opacity(0.18), in: Capsule())
                                        .foregroundStyle(.primary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("History")
            .toolbar {
                if !store.history.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        HoldToClearButton {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                store.clearHistory()
                            }
                        }
                    }
                }
            }
            .fullScreenCover(item: $activeEntry) { entry in
                ReaderChaptersLoader(manga: entry.manga, chapter: entry.chapter)
            }
        }
    }
}

private struct HoldToClearButton: View {
    let onConfirm: () -> Void
    @State private var isPressing = false
    @State private var progress: CGFloat = 0
    @State private var holdTask: Task<Void, Never>?

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(Color.red.opacity(0.15))
            Capsule()
                .fill(Color.red.opacity(0.85))
                .scaleEffect(x: progress, y: 1, anchor: .leading)
            Text(isPressing ? "Holding..." : "Hold to Clear")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(progress > 0.45 ? Color.white : Color.red)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
        }
        .fixedSize()
        .frame(minWidth: 44, minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Hold to clear reading history")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction {
            onConfirm()
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    guard !isPressing else { return }
                    isPressing = true
                    withAnimation(.linear(duration: 0.8)) {
                        progress = 1.0
                    }
                    holdTask = Task {
                        try? await Task.sleep(for: .milliseconds(800))
                        guard !Task.isCancelled else { return }
                        onConfirm()
                        isPressing = false
                        progress = 0
                    }
                }
                .onEnded { _ in
                    holdTask?.cancel()
                    isPressing = false
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        progress = 0
                    }
                }
        )
    }
}
