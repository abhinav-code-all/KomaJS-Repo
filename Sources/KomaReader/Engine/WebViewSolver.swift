import Foundation
import WebKit
import SwiftUI
import UIKit
import Observation

/// Shared WebKit session bridge. Human-verification pages are never solved or automated.
@MainActor
@Observable
public final class WebViewSolver: NSObject, WKNavigationDelegate {
    public static let shared = WebViewSolver()

    /// Keep this identical to the User-Agent used by ExtensionEngine's URLSession.
    public nonisolated static let defaultUserAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1"

    public var pendingChallengeURL: URL?
    public var showInteractiveSheet = false

    private var activeWebView: WKWebView?
    private var continuation: CheckedContinuation<String, Never>?
    private var timeoutTask: Task<Void, Never>?
    private var targetSelector: String?
    private var activeWaitSeconds: TimeInterval = 12
    private var isFetching = false
    private var requestID = UUID()
    private var waiters: [CheckedContinuation<Void, Never>] = []

    private override init() {
        super.init()
    }

    /// Loads ordinary JavaScript-rendered pages. Serialized FIFO so concurrent callers (e.g. Global Search) never clobber each other.
    public func fetchHTML(url: URL, waitSeconds: TimeInterval = 12, waitForSelector: String? = nil) async -> String {
        if isFetching {
            await withCheckedContinuation { (waitCont: CheckedContinuation<Void, Never>) in
                waiters.append(waitCont)
            }
        }
        isFetching = true
        defer {
            isFetching = false
            if !waiters.isEmpty {
                let next = waiters.removeFirst()
                next.resume()
            }
        }

        requestID = UUID()
        let currentRequestID = requestID
        timeoutTask?.cancel()
        cleanupWebView()
        targetSelector = waitForSelector
        activeWaitSeconds = waitSeconds
        pendingChallengeURL = nil

        await pushCookiesToWebView(for: url)

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let webView = WKWebView(frame: CGRect(x: -4000, y: -4000, width: 390, height: 844), configuration: config)
        webView.customUserAgent = Self.defaultUserAgent
        webView.navigationDelegate = self
        webView.alpha = 0.01
        webView.isUserInteractionEnabled = false
        if let window = Self.keyWindow() {
            window.addSubview(webView)
        }
        activeWebView = webView

        return await withCheckedContinuation { cont in
            continuation = cont
            var request = URLRequest(url: url)
            request.setValue(Self.defaultUserAgent, forHTTPHeaderField: "User-Agent")
            webView.load(request)

            timeoutTask = Task { @MainActor [weak self, weak webView] in
                try? await Task.sleep(for: .seconds(waitSeconds))
                guard !Task.isCancelled,
                      let self,
                      let webView,
                      self.requestID == currentRequestID,
                      self.activeWebView === webView,
                      let activeContinuation = self.continuation else { return }
                let html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""
                await self.syncCookies(for: webView.url ?? url)
                guard !Task.isCancelled,
                      self.requestID == currentRequestID,
                      self.activeWebView === webView,
                      self.continuation != nil else { return }
                if Self.isVerificationPage(html) {
                    self.pendingChallengeURL = webView.url ?? url
                }
                self.continuation = nil
                self.cleanupWebView()
                activeContinuation.resume(returning: html)
            }
        }
    }

    /// Copies valid cookies for the requested host from shared Foundation storage into WebKit.
    public func pushCookiesToWebView(for url: URL) async {
        guard let host = url.host?.lowercased() else { return }
        let store = WKWebsiteDataStore.default().httpCookieStore
        let cookies = (HTTPCookieStorage.shared.cookies ?? []).filter { cookie in
            Self.domainMatches(host: host, cookieDomain: cookie.domain)
                && (cookie.expiresDate.map { $0 > Date() } ?? true)
        }
        for cookie in cookies {
            await store.setCookie(cookie)
        }
    }

    /// Syncs cookies from WebKit to URLSession storage, preserving each cookie's domain,
    /// path, secure flag and expiry. Stale cookies for the verified host are removed.
    public func syncCookies(for url: URL? = nil) async {
        let webCookies = await WKWebsiteDataStore.default().httpCookieStore.allCookies()
        guard let url, let host = url.host?.lowercased() else {
            HTTPCookieStorage.shared.cookieAcceptPolicy = .always
            for cookie in webCookies where cookie.expiresDate.map({ $0 > Date() }) ?? true {
                HTTPCookieStorage.shared.setCookie(cookie)
            }
            return
        }

        let relevantCookies = webCookies.filter { cookie in
            Self.domainMatches(host: host, cookieDomain: cookie.domain)
                && (cookie.expiresDate.map { $0 > Date() } ?? true)
        }
        let identity: (HTTPCookie) -> String = { cookie in
            "\(cookie.name.lowercased())|\(cookie.domain.lowercased())|\(cookie.path)"
        }
        let currentKeys = Set(relevantCookies.map(identity))
        let storage = HTTPCookieStorage.shared
        storage.cookieAcceptPolicy = .always

        for oldCookie in (storage.cookies ?? []).filter({
            Self.domainMatches(host: host, cookieDomain: $0.domain)
        }) where !currentKeys.contains(identity(oldCookie)) {
            storage.deleteCookie(oldCookie)
        }
        for cookie in relevantCookies {
            storage.setCookie(cookie)
        }
    }

    public nonisolated static func isVerificationPage(_ html: String) -> Bool {
        // Real Cloudflare/Turnstile challenge pages are small; normal 200 pages often include /cdn-cgi/challenge-platform/scripts/jsd/main.js
        guard html.utf8.count < 120_000 else { return false }
        let lower = html.lowercased()
        return lower.contains("<title>just a moment")
            || lower.contains("cf-browser-verification")
            || lower.contains("cf-turnstile")
            || lower.contains("verifying you are human")
            || lower.contains("verify you are human")
    }

    private static func domainMatches(host: String, cookieDomain: String) -> Bool {
        let domain = cookieDomain.trimmingCharacters(in: CharacterSet(charactersIn: ".")).lowercased()
        return host == domain || host.hasSuffix(".\(domain)")
    }

    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        guard webView === activeWebView, continuation != nil else { return }
        let currentRequestID = requestID
        Task { @MainActor [weak self, weak webView] in
            guard let self,
                  let webView,
                  self.requestID == currentRequestID,
                  self.activeWebView === webView,
                  self.continuation != nil else { return }
            var html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""

            let verificationURL: URL? = Self.isVerificationPage(html) ? webView.url : nil
            if verificationURL != nil {
                // Leave the challenge for the user to complete in InteractiveWebViewSheet.
            } else if let selector = self.targetSelector, !selector.isEmpty {
                let encodedSelector = (try? String(data: JSONEncoder().encode(selector), encoding: .utf8)) ?? "\"\""
                let deadline = Date().addingTimeInterval(min(self.activeWaitSeconds, 10))
                while Date() < deadline {
                    let count = (try? await webView.evaluateJavaScript(
                        "document.querySelectorAll(\(encodedSelector)).length"
                    ) as? Int) ?? 0
                    if count > 0 { break }
                    try? await Task.sleep(for: .milliseconds(400))
                }
                html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? html
            } else {
                try? await Task.sleep(for: .milliseconds(450))
                html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? html
            }

            await self.syncCookies(for: webView.url)
            guard self.requestID == currentRequestID,
                  self.activeWebView === webView,
                  let activeContinuation = self.continuation else { return }
            if let verificationURL {
                self.pendingChallengeURL = verificationURL
            }
            self.timeoutTask?.cancel()
            self.continuation = nil
            self.cleanupWebView()
            activeContinuation.resume(returning: html)
        }
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        guard webView === activeWebView else { return }
        finishWithEmpty()
    }

    public func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        guard webView === activeWebView else { return }
        finishWithEmpty()
    }

    private func finishWithEmpty() {
        timeoutTask?.cancel()
        cleanupWebView()
        if let cont = continuation {
            continuation = nil
            cont.resume(returning: "")
        }
    }

    private func cleanupWebView() {
        activeWebView?.stopLoading()
        activeWebView?.removeFromSuperview()
        activeWebView = nil
    }

    private static func keyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })
            ?? UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first?.windows.first
    }
}

/// Visible verification sheet. The user completes any site challenge manually.
public struct InteractiveWebViewSheet: View {
    @Environment(\.dismiss) private var dismiss
    public let url: URL
    @State private var currentURL: URL?
    @State private var isClosing = false

    public init(url: URL) {
        self.url = url
        self._currentURL = State(initialValue: url)
    }

    public var body: some View {
        NavigationStack {
            InteractiveWebViewRepresentable(url: url, currentURL: $currentURL)
                .navigationTitle("Verify Site")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            closeAndSync()
                        }
                        .disabled(isClosing)
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { closeAndSync() }
                            .disabled(isClosing)
                    }
                }
        }
        .interactiveDismissDisabled()
    }

    private func closeAndSync() {
        guard !isClosing else { return }
        isClosing = true
        Task {
            await WebViewSolver.shared.syncCookies(for: currentURL ?? url)
            WebViewSolver.shared.pendingChallengeURL = nil
            dismiss()
        }
    }
}

private struct InteractiveWebViewRepresentable: UIViewRepresentable {
    let url: URL
    @Binding var currentURL: URL?

    func makeCoordinator() -> Coordinator {
        Coordinator(currentURL: $currentURL)
    }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.customUserAgent = WebViewSolver.defaultUserAgent
        webView.navigationDelegate = context.coordinator

        Task { @MainActor in
            await WebViewSolver.shared.pushCookiesToWebView(for: url)
            var request = URLRequest(url: url)
            request.setValue(WebViewSolver.defaultUserAgent, forHTTPHeaderField: "User-Agent")
            webView.load(request)
        }
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, WKNavigationDelegate {
        private var currentURL: Binding<URL?>

        init(currentURL: Binding<URL?>) {
            self.currentURL = currentURL
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            currentURL.wrappedValue = webView.url
        }
    }
}
