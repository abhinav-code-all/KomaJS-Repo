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
        self.allChapters = allChapters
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

    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if isLoading {
                ProgressView("Loading pages...")
                    .tint(.white)
                    .foregroundStyle(.white)
            } else if let errorMessage {
                VStack(spacing: 12) {
                    Text(errorMessage).foregroundStyle(.white).multilineTextAlignment(.center)
                    Button("Close") { dismiss() }.buttonStyle(.borderedProminent)
                }
                .padding()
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
            }
        }
        .statusBarHidden(!showHUD)
        .persistentSystemOverlays(showHUD ? .automatic : .hidden)
        .task(id: chapter.id) {
            readingMode = manga.preferredReadingMode ?? store.defaultReadingMode
            currentPageIndex = store.savedPageIndex(for: chapter)
            await loadPages()
        }
        .onChange(of: currentPageIndex) { _, newIdx in
            PageImageCache.shared.prefetch(pages: pages, startingAt: newIdx, chapter: chapter, count: 4)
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
        if moveForward {
            currentPageIndex = min(max(pages.count - 1, 0), currentPageIndex + step)
        } else {
            currentPageIndex = max(0, currentPageIndex - step)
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
                                currentPageIndex = page.index
                                store.updateProgress(manga: manga, chapter: chapter, pageIndex: page.index, totalPages: pages.count)
                            }
                        }
                    }
                    .frame(width: containerSize.width)
                }
                .ignoresSafeArea()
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
                store.updateProgress(manga: manga, chapter: chapter, pageIndex: newValue, totalPages: pages.count)
            }

        case .doublePage:
            let spreadIndices = stride(from: 0, to: pages.count, by: 2).map { $0 }
            TabView(selection: $currentPageIndex) {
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
                store.updateProgress(manga: manga, chapter: chapter, pageIndex: newValue, totalPages: pages.count)
            }
        }
    }

    private var hudOverlay: some View {
        VStack {
            HStack {
                Button {
                    autoScrollEnabled = false
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .padding(10)
                        .background(.ultraThinMaterial, in: Circle())
                }

                VStack(alignment: .leading) {
                    HStack(spacing: 4) {
                        Text(manga.title)
                            .font(.subheadline.weight(.semibold))
                            .lineLimit(1)
                        if store.incognitoMode {
                            Image(systemName: "eye.slash.fill")
                                .font(.caption2)
                                .foregroundStyle(.purple)
                        }
                    }
                    Text(chapter.title)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer()

                Button {
                    Task { await runOCROnCurrentPage() }
                } label: {
                    Image(systemName: "text.viewfinder")
                        .padding(10)
                        .background(.ultraThinMaterial, in: Circle())
                }

                if readingMode == .webtoon {
                    Button {
                        autoScrollEnabled.toggle()
                    } label: {
                        Image(systemName: autoScrollEnabled ? "pause.circle.fill" : "play.circle")
                            .padding(10)
                            .background(.ultraThinMaterial, in: Circle())
                    }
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
                        .padding(10)
                        .background(.ultraThinMaterial, in: Circle())
                }
            }
            .padding()
            .foregroundStyle(.white)
            .background(LinearGradient(colors: [.black.opacity(0.75), .clear], startPoint: .top, endPoint: .bottom))

            Spacer()

            if !pages.isEmpty {
                VStack(spacing: 8) {
                    HStack {
                        if let previousChapter {
                            Button {
                                autoScrollEnabled = false
                                chapter = previousChapter
                            } label: {
                                Label("Prev Ch.", systemImage: "chevron.left")
                                    .font(.caption.weight(.semibold))
                            }
                        }

                        Spacer()

                        Text("Page \(min(currentPageIndex + 1, pages.count)) / \(pages.count)")
                            .font(.caption.monospacedDigit())
                            .contentTransition(.numericText())
                            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: currentPageIndex)

                        Spacer()

                        if let nextChapter {
                            Button {
                                autoScrollEnabled = false
                                chapter = nextChapter
                            } label: {
                                Label("Next Ch.", systemImage: "chevron.right")
                                    .font(.caption.weight(.semibold))
                            }
                        }
                    }
                    .foregroundStyle(.white)

                    if pages.count > 1 {
                        Slider(
                            value: Binding(
                                get: { Double(currentPageIndex) },
                                set: { currentPageIndex = Int($0) }
                            ),
                            in: 0...Double(pages.count - 1),
                            step: 1
                        )
                        .tint(.white)
                    }
                }
                .padding()
                .background(LinearGradient(colors: [.clear, .black.opacity(0.8)], startPoint: .top, endPoint: .bottom))
            }
        }
    }

    private func loadPages() async {
        isLoading = true
        errorMessage = nil

        if chapter.sourceId == LocalArchiveService.localSourceId,
           let localPages = LocalArchiveService.loadLocalPages(mangaId: chapter.mangaId) {
            self.pages = localPages
            self.isLoading = false
            PageImageCache.shared.prefetch(pages: localPages, startingAt: currentPageIndex, chapter: chapter, count: 4)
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
            self.pages = cached
            self.isLoading = false
            PageImageCache.shared.prefetch(pages: cached, startingAt: currentPageIndex, chapter: chapter, count: 4)
            return
        }

        do {
            let loaded = try await ExtensionEngine.shared.getPages(sourceId: chapter.sourceId, chapterId: chapter.id)
            self.pages = loaded
            PageImageCache.shared.prefetch(pages: loaded, startingAt: currentPageIndex, chapter: chapter, count: 4)
        } catch {
            self.errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    private func runOCROnCurrentPage() async {
        guard currentPageIndex < pages.count else { return }
        showOCRResults = true
        isRunningOCR = true
        let page = pages[currentPageIndex]
        if let uiImage = await PageImageCache.shared.image(for: page, chapter: chapter) {
            ocrLines = await VisionService.recognizeText(in: uiImage)
        }
        isRunningOCR = false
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

    var body: some View {
        Group {
            if let loadedImage {
                if zoomEnabled {
                    ZoomableImageView(image: loadedImage)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    let ratio = loadedImage.size.height / max(loadedImage.size.width, 1)
                    Image(uiImage: loadedImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: targetWidth, height: targetWidth * ratio)
                }
            } else if loadFailed {
                VStack(spacing: 10) {
                    Image(systemName: "photo.badge.exclamationmark")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("Page \(page.index + 1) failed to load")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.85))
                    if let host = URL(string: page.imageURL)?.host {
                        Text(host)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                    Button("Retry") {
                        retryToken += 1
                    }
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .frame(width: zoomEnabled ? nil : targetWidth, height: 320)
                .frame(maxWidth: .infinity)
                .background(.black)
            } else {
                Rectangle()
                    .fill(.black)
                    .frame(width: zoomEnabled ? nil : targetWidth, height: 380)
                    .frame(maxWidth: .infinity)
                    .overlay(ProgressView().tint(.white))
            }
        }
        .task(id: "\(page.id)-\(retryToken)") {
            isLoading = true
            loadFailed = false
            let img = await PageImageCache.shared.image(for: page, chapter: chapter)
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
