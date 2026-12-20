import Foundation
import WebKit
import SwiftUI
import UIKit
import Observation

/// Off-screen window-attached & interactive WKWebView helper that renders JS-heavy sites,
/// solves Cloudflare JS challenges, and syncs cookies with `HTTPCookieStorage.shared`.
@MainActor
@Observable
public final class WebViewSolver: NSObject, WKNavigationDelegate {
    public static let shared = WebViewSolver()

    public nonisolated static let defaultUserAgent =
        "Mozilla/5.0 (iPhone; CPU iPhone OS 17_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.5 Mobile/15E148 Safari/604.1"

    public var pendingChallengeURL: URL?
    public var showInteractiveSheet = false

    private var activeWebView: WKWebView?
    private var continuation: CheckedContinuation<String, Never>?
    private var timeoutTask: Task<Void, Never>?
    private var targetSelector: String?

    private override init() {
        super.init()
    }

    /// Loads `url` in a window-attached off-screen WKWebView (so iOS does not throttle JS),
    /// waits for Cloudflare/JS rendering, syncs cookies, and returns the rendered HTML.
    public func fetchHTML(url: URL, waitSeconds: TimeInterval = 12, waitForSelector: String? = nil) async -> String {
        if let existing = continuation {
            existing.resume(returning: "")
            continuation = nil
        }
        timeoutTask?.cancel()
        cleanupWebView()
        self.targetSelector = waitForSelector

        // Push existing HTTPCookieStorage cookies into WKHTTPCookieStore first
        let cookieStore = WKWebsiteDataStore.default().httpCookieStore
        if let sharedCookies = HTTPCookieStorage.shared.cookies(for: url) {
            for cookie in sharedCookies {
                await cookieStore.setCookie(cookie)
            }
        }

        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let stealthJS = """
        Object.defineProperty(navigator, 'webdriver', { get: () => false });
        window.chrome = window.chrome || { runtime: {} };
        """
        let userScript = WKUserScript(source: stealthJS, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        config.userContentController.addUserScript(userScript)

        let webView = WKWebView(frame: CGRect(x: -4000, y: -4000, width: 390, height: 844), configuration: config)
        webView.customUserAgent = Self.defaultUserAgent
        webView.navigationDelegate = self
        webView.alpha = 0.01
        webView.isUserInteractionEnabled = false

        // Attach to key window so WebKit runs JS timers and IntersectionObservers normally
        if let window = Self.keyWindow() {
            window.addSubview(webView)
        }
        self.activeWebView = webView

        return await withCheckedContinuation { cont in
            self.continuation = cont
            var req = URLRequest(url: url)
            req.setValue(Self.defaultUserAgent, forHTTPHeaderField: "User-Agent")
            webView.load(req)

            self.timeoutTask = Task { @MainActor [weak self] in
                try? await Task.sleep(for: .seconds(waitSeconds))
                guard let self, let activeCont = self.continuation else { return }
                let html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""
                await self.syncCookies()
                self.continuation = nil
                self.cleanupWebView()
                activeCont.resume(returning: html)
            }
        }
    }

    public func syncCookies() async {
        let cookies = await WKWebsiteDataStore.default().httpCookieStore.allCookies()
        for cookie in cookies {
            HTTPCookieStorage.shared.setCookie(cookie)
        }
    }

    public func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        Task { @MainActor [weak self] in
            guard let self, self.continuation != nil else { return }
            // Auto-dismiss simple 18+ self-attestation age-gate modals (not CAPTCHAs)
            let gateAction = (try? await webView.evaluateJavaScript("""
                (function() {
                    const txt = (document.body && document.body.innerText || "").toLowerCase();
                    if (txt.includes("are you 18 or older") || txt.includes("yes, i'm 18 or older") || txt.includes("enter your date of birth")) {
                        const nativeSetter = Object.getOwnPropertyDescriptor(window.HTMLInputElement.prototype, "value");
                        const setVal = (inp, val) => {
                            if (nativeSetter && nativeSetter.set) nativeSetter.set.call(inp, val);
                            else inp.value = val;
                            inp.dispatchEvent(new Event("input", { bubbles: true }));
                            inp.dispatchEvent(new Event("change", { bubbles: true }));
                            inp.dispatchEvent(new Event("blur", { bubbles: true }));
                        };
                        const inputs = Array.from(document.querySelectorAll("input"));
                        for (const inp of inputs) {
                            const ph = (inp.placeholder || "").toLowerCase();
                            const name = (inp.name || "").toLowerCase();
                            const id = (inp.id || "").toLowerCase();
                            const hint = ph + " " + name + " " + id;
                            if (!inp.value) {
                                if (ph === "mm" || hint.includes("month")) setVal(inp, "01");
                                else if (ph === "dd" || hint.includes("day")) setVal(inp, "01");
                                else if (ph === "yyyy" || hint.includes("year")) setVal(inp, "1995");
                            }
                        }
                        const btn = Array.from(document.querySelectorAll("button, a, input[type='submit']")).find(b => {
                            const t = (b.innerText || b.value || "").toLowerCase().trim();
                            return t.includes("yes, i'm 18") || t.includes("yes, i am 18") || t.includes("i am 18") || t.includes("i'm 18 or older");
                        });
                        if (btn) { btn.click(); return "clicked"; }
                    }
                    return "none";
                })();
            """) as? String) ?? "none"
            if gateAction == "clicked" {
                try? await Task.sleep(for: .milliseconds(1200))
            }
            var html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""
            let lower = html.lowercased()
            let isChallenge = lower.contains("just a moment")
                || lower.contains("cf-browser-verification")
                || lower.contains("challenge-platform")

            if isChallenge {
                // Give Cloudflare JS challenge time to auto-complete
                for _ in 0..<4 {
                    try? await Task.sleep(for: .seconds(1.5))
                    html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""
                    let check = html.lowercased()
                    if !check.contains("just a moment") && !check.contains("cf-browser-verification") {
                        break
                    }
                }
                // If still gated by interactive Turnstile/CAPTCHA, expose URL for InteractiveWebViewSheet
                let stillGated = html.lowercased().contains("just a moment") || html.lowercased().contains("cf-turnstile")
                if stillGated, let currentURL = webView.url {
                    self.pendingChallengeURL = currentURL
                }
            } else if let selector = self.targetSelector, !selector.isEmpty {
                // Wait briefly for client-side hydration (Next.js / SPA)
                for _ in 0..<5 {
                    let count = (try? await webView.evaluateJavaScript("document.querySelectorAll('\(selector)').length") as? Int) ?? 0
                    if count > 0 { break }
                    try? await Task.sleep(for: .milliseconds(500))
                }
                html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""
            } else {
                // Brief settle for async XHR/hydration
                try? await Task.sleep(for: .milliseconds(450))
                html = (try? await webView.evaluateJavaScript("document.documentElement.outerHTML") as? String) ?? ""
            }

            await self.syncCookies()
            if let activeCont = self.continuation {
                self.timeoutTask?.cancel()
                self.continuation = nil
                self.cleanupWebView()
                activeCont.resume(returning: html)
            }
        }
    }

    public func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        finishWithEmpty()
    }

    public func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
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

/// Interactive WebView sheet so the user can manually tap a Turnstile/Cloudflare check if needed.
public struct InteractiveWebViewSheet: View {
    @Environment(\.dismiss) private var dismiss
    public let url: URL
    public var onDone: () -> Void

    public init(url: URL, onDone: @escaping () -> Void) {
        self.url = url
        self.onDone = onDone
    }

    public var body: some View {
        NavigationStack {
            InteractiveWebViewRepresentable(url: url)
                .navigationTitle("Verify Site")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") {
                            Task {
                                await WebViewSolver.shared.syncCookies()
                                WebViewSolver.shared.pendingChallengeURL = nil
                                onDone()
                                dismiss()
                            }
                        }
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

private struct InteractiveWebViewRepresentable: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        let stealthJS = "Object.defineProperty(navigator, 'webdriver', { get: () => false });"
        config.userContentController.addUserScript(
            WKUserScript(source: stealthJS, injectionTime: .atDocumentStart, forMainFrameOnly: false)
        )
        let wv = WKWebView(frame: .zero, configuration: config)
        wv.customUserAgent = WebViewSolver.defaultUserAgent
        wv.load(URLRequest(url: url))
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
