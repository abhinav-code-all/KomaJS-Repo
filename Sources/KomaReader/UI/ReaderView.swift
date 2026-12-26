import SwiftUI
import UIKit

public struct ReaderView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(LibraryStore.self) private var store

    public let manga: Manga
    @State private var chapter: Chapter
    public let allChapters: [Chapter]

    @State private var pages: [MangaPage] = []
    @State private var currentPageIndex = 0
    @State private var readingMode: ReadingMode = .rtl
    @State private var didInitializeReadingMode = false
    @State private var isRestoringWebtoonScroll = false
    @State private var showHUD = true
    @State private var isLoading = true
    @State private var errorMessage: String?

    @State private var dimmerOpacity: Double = 0.0
    @State private var warmthEnabled = false
    @State private var autoScrollEnabled = false
    @State private var autoScrollSpeed: Double = 1.0

    @State private var showOCRResults = false
    @State private var ocrLines: [String] = []
    @State private var isRunningOCR = false

    public init(manga: Manga, chapter: Chapter, allChapters: [Chapter] = []) {
        self.manga = manga
        self._chapter = State(initialValue: chapter)
        self.allChapters = allChapters.sortedForReading()
    }

    private var currentChapterIndex: Int? {
        allChapters.firstIndex(where: { $0.id == chapter.id })
    }

    private var nextChapter: Chapter? {
        guard let idx = currentChapterIndex, idx > 0 else { return nil }
        return allChapters[idx - 1]
    }

    private var previousChapter: Chapter? {
        guard let idx = currentChapterIndex, idx + 1 < allChapters.count else { return nil }
        return allChapters[idx + 1]
    }

    private func normalizedPageIndex(_ raw: Int, pageCount: Int? = nil) -> Int {
        let count = pageCount ?? pages.count
        guard count > 0 else { return max(0, raw) }
        let clamped = min(max(raw, 0), count - 1)
        if readingMode == .doublePage {
            return clamped - (clamped % 2)
        }
        return clamped
    }

    private func setCurrentPageIndex(_ raw: Int) {
        let normalized = normalizedPageIndex(raw)
        if currentPageIndex != normalized {
            currentPageIndex = normalized
        }
    }

    private func applyLoadedPages(_ loaded: [MangaPage]) {
        pages = loaded
        let normalized = normalizedPageIndex(currentPageIndex, pageCount: loaded.count)
        if currentPageIndex != normalized {
            currentPageIndex = normalized
        }
        PageImageCache.shared.prefetch(pages: loaded, startingAt: normalized, chapter: chapter, count: 4)
    }

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if isLoading {
                ProgressView("Loading pages...")
                    .tint(.white)
                    .foregroundStyle(.white)
            } else if let errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.title2)
                        .foregroundStyle(.white.opacity(0.85))
                    Text(errorMessage)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button("Retry") {
                            Task { await loadPages() }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        Button("Close") { dismiss() }
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                            .tint(.white)
                    }
                }
                .padding(.horizontal, 24)
            } else if pages.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.title2)
                        .foregroundStyle(.white.opacity(0.9))
                    Text("No pages found for this chapter.")
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    HStack(spacing: 12) {
                        Button("Retry") {
                            Task { await loadPages() }
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        Button("Close") { dismiss() }
                            .buttonStyle(.bordered)
                            .controlSize(.large)
                            .tint(.white)
                    }
                }
                .padding(.horizontal, 24)
            } else {
                GeometryReader { geo in
                    readerBody(containerSize: geo.size)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .contentShape(Rectangle())
                        .onTapGesture { location in
                            handleTap(at: location, in: geo.size)
                        }
                }
                .ignoresSafeArea()
            }

            if warmthEnabled {
                Color.orange
                    .opacity(0.16)
                    .blendMode(.multiply)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            if dimmerOpacity > 0 {
                Color.black
                    .opacity(dimmerOpacity)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            if showHUD {
                hudOverlay
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: showHUD)
        .statusBarHidden(!showHUD)
        .persistentSystemOverlays(showHUD ? .automatic : .hidden)
        .task(id: chapter.id) {
            if !didInitializeReadingMode {
                readingMode = manga.preferredReadingMode ?? store.defaultReadingMode
                didInitializeReadingMode = true
            }
            currentPageIndex = store.savedPageIndex(for: chapter)
            isRestoringWebtoonScroll = readingMode == .webtoon
            await loadPages()
        }
        .onChange(of: readingMode) { _, newMode in
            if newMode != .webtoon {
                autoScrollEnabled = false
            }
            isRestoringWebtoonScroll = newMode == .webtoon
            setCurrentPageIndex(currentPageIndex)
        }
        .onChange(of: currentPageIndex) { _, newIdx in
            let normalized = normalizedPageIndex(newIdx)
            PageImageCache.shared.prefetch(pages: pages, startingAt: normalized, chapter: chapter, count: 4)
        }
        .task(id: autoScrollEnabled) {
            guard autoScrollEnabled, readingMode == .webtoon else { return }
            while autoScrollEnabled && !Task.isCancelled {
                try? await Task.sleep(for: .seconds(max(0.8, 3.5 - autoScrollSpeed)))
                if currentPageIndex + 1 < pages.count {
                    currentPageIndex += 1
                } else {
                    autoScrollEnabled = false
                }
            }
        }
        .sheet(isPresented: $showOCRResults) {
            NavigationStack {
                List {
                    if isRunningOCR {
                        ProgressView("Scanning text on-device...")
                    } else if ocrLines.isEmpty {
                        Text("No readable text detected on this page.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(ocrLines, id: \.self) { line in
                            Text(line)
                                .textSelection(.enabled)
                        }
                    }
                }
                .navigationTitle("On-Device OCR")
                .toolbar {
                    if !ocrLines.isEmpty {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Copy All") {
                                UIPasteboard.general.string = ocrLines.joined(separator: "\n")
                            }
                        }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { showOCRResults = false }
                    }
                }
            }
        }
    }

    private func handleTap(at location: CGPoint, in size: CGSize) {
        let ratio = location.x / max(size.width, 1)
        if readingMode == .webtoon || (ratio > 0.25 && ratio < 0.75) {
            withAnimation(.easeInOut(duration: 0.2)) {
                showHUD.toggle()
            }
            return
        }

        let step = readingMode == .doublePage ? 2 : 1
        let isLeft = ratio <= 0.25
        let moveForward = (readingMode == .ltr) ? !isLeft : isLeft
        let baseIndex = normalizedPageIndex(currentPageIndex)
        if moveForward {
            setCurrentPageIndex(min(max(pages.count - 1, 0), baseIndex + step))
        } else {
            setCurrentPageIndex(max(0, baseIndex - step))
        }
    }

    @ViewBuilder
    private func readerBody(containerSize: CGSize) -> some View {
        switch readingMode {
        case .webtoon:
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 0) {
                        ForEach(pages) { page in
                            ReaderPageImage(
                                manga: manga,
                                chapter: chapter,
                                page: page,
                                zoomEnabled: false,
                                targetWidth: containerSize.width
                            )
                            .id(page.index)
                            .onAppear {
                                guard !isRestoringWebtoonScroll else { return }
                                if currentPageIndex != page.index {
                                    currentPageIndex = page.index
                                }
                                if store.savedPageIndex(for: chapter) != page.index {
                                    store.updateProgress(manga: manga, chapter: chapter, pageIndex: page.index, totalPages: pages.count)
                                }
                            }
                        }
                    }
                    .frame(width: containerSize.width)
                }
                .ignoresSafeArea()
                .onAppear {
                    guard !pages.isEmpty else { return }
                    isRestoringWebtoonScroll = true
                    let target = normalizedPageIndex(currentPageIndex)
                    DispatchQueue.main.async {
                        proxy.scrollTo(target, anchor: .top)
                        DispatchQueue.main.async {
                            if isRestoringWebtoonScroll {
                                currentPageIndex = target
                                isRestoringWebtoonScroll = false
                            }
                        }
                    }
                }
                .onChange(of: currentPageIndex) { _, newIdx in
                    if autoScrollEnabled {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            proxy.scrollTo(newIdx, anchor: .top)
                        }
                    }
                }
            }

        case .rtl, .ltr:
            TabView(selection: $currentPageIndex) {
                ForEach(pages) { page in
                    ReaderPageImage(manga: manga, chapter: chapter, page: page, zoomEnabled: true, targetWidth: containerSize.width)
                        .frame(width: containerSize.width, height: containerSize.height)
                        .ignoresSafeArea()
                        .tag(page.index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
            .environment(\.layoutDirection, readingMode == .rtl ? .rightToLeft : .leftToRight)
            .onChange(of: currentPageIndex) { _, newValue in
                let normalized = normalizedPageIndex(newValue)
                store.updateProgress(manga: manga, chapter: chapter, pageIndex: normalized, totalPages: pages.count)
                if normalized != newValue {
                    currentPageIndex = normalized
                }
            }

        case .doublePage:
            let spreadIndices = stride(from: 0, to: pages.count, by: 2).map { $0 }
            TabView(selection: Binding(
                get: { normalizedPageIndex(currentPageIndex) },
                set: { currentPageIndex = normalizedPageIndex($0) }
            )) {
                ForEach(spreadIndices, id: \.self) { startIdx in
                    HStack(spacing: 0) {
                        ReaderPageImage(manga: manga, chapter: chapter, page: pages[startIdx], zoomEnabled: true, targetWidth: containerSize.width / 2)
                            .frame(width: containerSize.width / 2, height: containerSize.height)
                        if startIdx + 1 < pages.count {
                            ReaderPageImage(manga: manga, chapter: chapter, page: pages[startIdx + 1], zoomEnabled: true, targetWidth: containerSize.width / 2)
                                .frame(width: containerSize.width / 2, height: containerSize.height)
                        }
                    }
                    .ignoresSafeArea()
                    .tag(startIdx)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
            .environment(\.layoutDirection, .rightToLeft)
            .onChange(of: currentPageIndex) { _, newValue in
                let normalized = normalizedPageIndex(newValue)
                store.updateProgress(manga: manga, chapter: chapter, pageIndex: normalized, totalPages: pages.count)
                if normalized != newValue {
                    currentPageIndex = normalized
                }
            }
        }
    }

    private var hudOverlay: some View {
        VStack {
            HStack(spacing: 10) {
                Button {
                    autoScrollEnabled = false
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .accessibilityLabel("Close reader")

                VStack(alignment: .leading) {
                    HStack(spacing: 4) {
                        Text(manga.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        if store.incognitoMode {
                            Image(systemName: "eye.slash.fill")
                                .font(.caption)
                                .foregroundStyle(.purple)
                                .accessibilityHidden(true)
                        }
                    }
                    Text(chapter.title)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)

                Spacer(minLength: 4)

                Button {
                    Task { await runOCROnCurrentPage() }
                } label: {
                    Image(systemName: "text.viewfinder")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .accessibilityLabel("Scan text on current page")

                if readingMode == .webtoon {
                    Button {
                        autoScrollEnabled.toggle()
                    } label: {
                        Image(systemName: autoScrollEnabled ? "pause.circle.fill" : "play.circle")
                            .font(.body.weight(.semibold))
                            .frame(width: 44, height: 44)
                            .background(.ultraThinMaterial, in: Circle())
                            .contentShape(Circle())
                    }
                    .accessibilityLabel(autoScrollEnabled ? "Pause auto-scroll" : "Start auto-scroll")
                }

                Menu {
                    Picker("Reading Mode", selection: $readingMode) {
                        ForEach(ReadingMode.allCases) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    Divider()
                    Button(warmthEnabled ? "Disable Night Warmth" : "Enable Night Warmth") {
                        warmthEnabled.toggle()
                    }
                    Button(dimmerOpacity > 0 ? "Reset Dimmer" : "Dim Screen (30%)") {
                        dimmerOpacity = dimmerOpacity > 0 ? 0.0 : 0.3
                    }
                    Button(store.incognitoMode ? "Disable Incognito" : "Enable Incognito") {
                        store.incognitoMode.toggle()
                        store.save()
                    }
                } label: {
                    Image(systemName: "book.pages")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                        .contentShape(Circle())
                }
                .accessibilityLabel("Reading mode and reader options")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .foregroundStyle(.white)
            .background(
                LinearGradient(
                    colors: [.black.opacity(0.82), .black.opacity(0.4), .clear],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea(edges: .top)
            )

            Spacer()

            if !pages.isEmpty {
                VStack(spacing: 10) {
                    HStack {
                        if let previousChapter {
                            Button {
                                autoScrollEnabled = false
                                chapter = previousChapter
                            } label: {
                                Label("Prev", systemImage: "chevron.left")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .frame(minHeight: 44)
                                    .background(.ultraThinMaterial, in: Capsule())
                                    .contentShape(Capsule())
                            }
                            .accessibilityLabel("Previous chapter")
                        }

                        Spacer()

                        Text("Page \(min(currentPageIndex + 1, pages.count)) / \(pages.count)")
                            .font(.subheadline.monospacedDigit().weight(.medium))
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: currentPageIndex)
                            .accessibilityLabel("Page \(min(currentPageIndex + 1, pages.count)) of \(pages.count)")

                        Spacer()

                        if let nextChapter {
                            Button {
                                autoScrollEnabled = false
                                chapter = nextChapter
                            } label: {
                                Label("Next", systemImage: "chevron.right")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 12)
                                    .frame(minHeight: 44)
                                    .background(.ultraThinMaterial, in: Capsule())
                                    .contentShape(Capsule())
                            }
                            .accessibilityLabel("Next chapter")
                        }
                    }
                    .foregroundStyle(.white)

                    if pages.count > 1 {
                        if readingMode == .doublePage {
                            let spreadCount = (pages.count + 1) / 2
                            Slider(
                                value: Binding(
                                    get: { Double(normalizedPageIndex(currentPageIndex) / 2) },
                                    set: { currentPageIndex = normalizedPageIndex(Int($0) * 2) }
                                ),
                                in: 0...Double(max(spreadCount - 1, 0)),
                                step: 1
                            )
                            .tint(.white)
                            .accessibilityLabel("Page slider")
                            .accessibilityValue("Page \(min(currentPageIndex + 1, pages.count)) of \(pages.count)")
                        } else {
                            Slider(
                                value: Binding(
                                    get: { Double(normalizedPageIndex(currentPageIndex)) },
                                    set: { currentPageIndex = normalizedPageIndex(Int($0)) }
                                ),
                                in: 0...Double(pages.count - 1),
                                step: 1
                            )
                            .tint(.white)
                            .accessibilityLabel("Page slider")
                            .accessibilityValue("Page \(min(currentPageIndex + 1, pages.count)) of \(pages.count)")
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 10)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.5), .black.opacity(0.85)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea(edges: .bottom)
                )
            }
        }
    }

    private func loadPages() async {
        isLoading = true
        errorMessage = nil

        if chapter.sourceId == LocalArchiveService.localSourceId,
           let localPages = LocalArchiveService.loadLocalPages(mangaId: chapter.mangaId) {
            applyLoadedPages(localPages)
            self.isLoading = false
            return
        }

        let dir = DownloadManager.shared.chapterDirectory(
            sourceId: chapter.sourceId,
            mangaId: chapter.mangaId,
            chapterId: chapter.id
        )
        let localManifest = dir.appendingPathComponent("pages.json")
        if let data = try? Data(contentsOf: localManifest),
           let cached = try? JSONDecoder().decode([MangaPage].self, from: data) {
            applyLoadedPages(cached)
            self.isLoading = false
            return
        }

        do {
            let loaded = try await ExtensionEngine.shared.getPages(sourceId: chapter.sourceId, chapterId: chapter.id)
            applyLoadedPages(loaded)
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func runOCROnCurrentPage() async {
        guard !pages.isEmpty, currentPageIndex >= 0, currentPageIndex < pages.count else { return }
        showOCRResults = true
        isRunningOCR = true
        let page = pages[currentPageIndex]
        if let uiImage = await PageImageCache.shared.image(for: page, chapter: chapter) {
            ocrLines = await VisionService.recognizeText(in: uiImage)
        }
        isRunningOCR = false
    }
}

/// Loads full chapter navigation for entry points (History/Updates) that only carry one chapter.
struct ReaderChaptersLoader: View {
    let manga: Manga
    let chapter: Chapter
    @State private var chapters: [Chapter]

    init(manga: Manga, chapter: Chapter) {
        self.manga = manga
        self.chapter = chapter
        self._chapters = State(initialValue: [chapter])
    }

    var body: some View {
        ReaderView(manga: manga, chapter: chapter, allChapters: chapters)
            .task(id: "\(chapter.sourceId)::\(chapter.mangaId)::\(chapter.id)") {
                guard chapter.sourceId != LocalArchiveService.localSourceId,
                      let loaded = try? await ExtensionEngine.shared.getChapters(
                          sourceId: chapter.sourceId,
                          mangaId: chapter.mangaId
                      ),
                      !loaded.isEmpty else { return }
                var combined = loaded
                if !combined.contains(where: { $0.id == chapter.id }) {
                    combined.append(chapter)
                }
                let sorted = combined.sortedForReading()
                if sorted.map(\.id) != chapters.map(\.id) {
                    chapters = sorted
                }
            }
    }
}

private struct ReaderPageImage: View {
    let manga: Manga
    let chapter: Chapter
    let page: MangaPage
    let zoomEnabled: Bool
    let targetWidth: CGFloat

    @State private var loadedImage: UIImage?
    @State private var isLoading = true
    @State private var loadFailed = false
    @State private var retryToken = 0
    @Environment(\.displayScale) private var displayScale

    private var maxPixelWidth: Int? {
        guard !zoomEnabled else { return nil }
        return max(1, Int((targetWidth * displayScale).rounded()))
    }

    var body: some View {
        Group {
            if let loadedImage {
                if zoomEnabled {
                    ZoomableImageView(image: loadedImage, accessibilityLabel: "Page \(page.index + 1)")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    let ratio = loadedImage.size.height / max(loadedImage.size.width, 1)
                    Image(uiImage: loadedImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: targetWidth, height: targetWidth * ratio)
                        .accessibilityLabel("Page \(page.index + 1)")
                }
            } else if loadFailed {
                VStack(spacing: 10) {
                    Image(systemName: "photo.badge.exclamationmark")
                        .font(.title2)
                        .foregroundStyle(.white.opacity(0.8))
                    Text("Page \(page.index + 1) failed to load")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.9))
                    if let host = URL(string: page.imageURL)?.host {
                        Text(host)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.65))
                    }
                    Button("Retry") {
                        retryToken += 1
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityLabel("Retry loading page \(page.index + 1)")
                }
                .frame(width: zoomEnabled ? nil : targetWidth, height: 320)
                .frame(maxWidth: .infinity)
                .background(.black)
            } else {
                Rectangle()
                    .fill(.black)
                    .frame(width: zoomEnabled ? nil : targetWidth, height: 380)
                    .frame(maxWidth: .infinity)
                    .overlay(
                        ProgressView()
                            .tint(.white)
                            .accessibilityLabel("Loading page \(page.index + 1)")
                    )
            }
        }
        .task(id: "\(page.id)-\(retryToken)-\(maxPixelWidth ?? 0)") {
            isLoading = true
            loadFailed = false
            let img = await PageImageCache.shared.image(for: page, chapter: chapter, maxPixelWidth: maxPixelWidth)
            guard !Task.isCancelled else { return }
            loadedImage = img
            loadFailed = (img == nil)
            isLoading = false
        }
    }
}

private final class FullFitScrollView: UIScrollView {
    weak var fittedImageView: UIImageView?

    override func layoutSubviews() {
        super.layoutSubviews()
        guard let iv = fittedImageView, zoomScale <= 1.01, bounds.width > 0, bounds.height > 0 else { return }
        if iv.frame.size != bounds.size {
            iv.frame = bounds
            contentSize = bounds.size
        }
    }
}

private struct ZoomableImageView: UIViewRepresentable {
    let image: UIImage
    let accessibilityLabel: String

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> UIScrollView {
        let scrollView = FullFitScrollView()
        scrollView.backgroundColor = .black
        scrollView.minimumZoomScale = 1.0
        scrollView.maximumZoomScale = 4.0
        scrollView.bouncesZoom = true
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.delegate = context.coordinator

        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.frame = scrollView.bounds
        imageView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        imageView.isAccessibilityElement = true
        imageView.accessibilityTraits = .image
        imageView.accessibilityLabel = accessibilityLabel
        scrollView.addSubview(imageView)
        scrollView.fittedImageView = imageView
        context.coordinator.imageView = imageView
        context.coordinator.scrollView = scrollView

        let doubleTap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)

        return scrollView
    }

    func updateUIView(_ uiView: UIScrollView, context: Context) {
        guard let iv = context.coordinator.imageView else { return }
        if iv.image !== image {
            iv.image = image
            uiView.setZoomScale(1.0, animated: false)
            if uiView.bounds.width > 0 && uiView.bounds.height > 0 {
                iv.frame = uiView.bounds
                uiView.contentSize = uiView.bounds.size
            }
        }
    }

    final class Coordinator: NSObject, UIScrollViewDelegate {
        weak var imageView: UIImageView?
        weak var scrollView: UIScrollView?

        func viewForZooming(in scrollView: UIScrollView) -> UIView? {
            imageView
        }

        @objc func handleDoubleTap(_ gesture: UITapGestureRecognizer) {
            guard let scrollView, let imageView else { return }
            if scrollView.zoomScale > 1.05 {
                scrollView.setZoomScale(1.0, animated: true)
            } else {
                let point = gesture.location(in: imageView)
                let size = CGSize(width: scrollView.bounds.width / 2.2, height: scrollView.bounds.height / 2.2)
                let rect = CGRect(x: point.x - size.width / 2, y: point.y - size.height / 2, width: size.width, height: size.height)
                scrollView.zoom(to: rect, animated: true)
            }
        }
    }
}
