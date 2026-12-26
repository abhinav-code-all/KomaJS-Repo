import SwiftUI
import UIKit

/// Custom authenticated image view backed by `PageImageCache` (memory + disk cache + per-source Referer/User-Agent headers).
public struct AuthenticatedImage: View {
    public let urlString: String?
    public let sourceId: String?
    public let fallbackTitle: String
    public var contentMode: ContentMode
    public var maxPixelSize: Int?

    @State private var image: UIImage?
    @State private var didFail = false

    public init(
        urlString: String?,
        sourceId: String? = nil,
        fallbackTitle: String = "",
        contentMode: ContentMode = .fill,
        maxPixelSize: Int? = nil
    ) {
        self.urlString = urlString
        self.sourceId = sourceId
        self.fallbackTitle = fallbackTitle
        self.contentMode = contentMode
        self.maxPixelSize = maxPixelSize
    }

    public var body: some View {
        ZStack {
            if let image {
                if contentMode == .fill {
                    Color.clear
                        .overlay {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                        }
                        .clipped()
                        .transition(.opacity.animation(.easeOut(duration: 0.22)))
                } else {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .transition(.opacity.animation(.easeOut(duration: 0.22)))
                }
            } else if didFail || (urlString ?? "").isEmpty {
                ZStack {
                    Rectangle().fill(Color.secondary.opacity(0.16))
                    VStack(spacing: 4) {
                        Image(systemName: "book.closed")
                            .font(.title3)
                            .foregroundStyle(.secondary.opacity(0.6))
                        if !fallbackTitle.isEmpty {
                            Text(fallbackTitle.prefix(2).uppercased())
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.secondary.opacity(0.6))
                        }
                    }
                }
            } else {
                ZStack {
                    CoverShimmerView()
                    if !fallbackTitle.isEmpty {
                        Text(fallbackTitle.prefix(2).uppercased())
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.secondary.opacity(0.45))
                    }
                }
            }
        }
        .task(id: "\(sourceId ?? "")::\(urlString ?? "")::\(maxPixelSize ?? 0)") {
            didFail = false
            image = nil
            if let loaded = await PageImageCache.shared.loadImage(
                urlString: urlString,
                sourceId: sourceId,
                maxPixelSize: maxPixelSize
            ) {
                image = loaded
            } else {
                didFail = true
            }
        }
    }
}

private struct CoverShimmerView: View {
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
