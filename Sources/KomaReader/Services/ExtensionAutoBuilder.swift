import Foundation

/// Auto-detected manga CMS layout used by the in-app custom site builder.
public enum AutoExtensionTemplate: String, Sendable, CaseIterable {
    case madara
    case mangaStream = "mstream"
    case generic

    public var displayName: String {
        switch self {
        case .madara: return "Madara (WordPress)"
        case .mangaStream: return "MangaStream / Themesia"
        case .generic: return "Generic HTML"
        }
    }
}

/// A generated, smoke-tested extension ready to preview or save.
public struct AutoBuiltExtension: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let baseURL: String
    public let template: AutoExtensionTemplate
    public let isNSFW: Bool
    public let script: String
    public let previewCount: Int
    public let previewTitles: [String]

    public init(
        id: String,
        name: String,
        baseURL: String,
        template: AutoExtensionTemplate,
        isNSFW: Bool,
        script: String,
        previewCount: Int,
        previewTitles: [String]
    ) {
        self.id = id
        self.name = name
        self.baseURL = baseURL
        self.template = template
        self.isNSFW = isNSFW
        self.script = script
        self.previewCount = previewCount
        self.previewTitles = previewTitles
    }
}

public enum ExtensionAutoBuilderError: LocalizedError, Sendable {
    case invalidName
    case invalidURL(String)
    case insecureURL(String)
    case unreachable(host: String, detail: String)
    case cloudflareBlocked(host: String)
    case unrecognizedSite(host: String)
    case smokeTestFailed(template: String, host: String, detail: String)
    case saveFailed(String)

    public var errorDescription: String? {
        switch self {
        case .invalidName:
            return "Enter a site name, for example \"My Manga Site\"."
        case .invalidURL(let detail):
            return "Invalid site URL. \(detail)"
        case .insecureURL(let detail):
            return "Secure URL required. \(detail)"
        case .unreachable(let host, let detail):
            return "Could not reach \(host). \(detail)"
        case .cloudflareBlocked(let host):
            return "\(host) is protected by Cloudflare or needs manual verification. Open it in the WebView (Verify), finish the human check once, then probe again, or install a KomaJS repo extension for this site."
        case .unrecognizedSite(let host):
            return "Could not recognize \(host) as a manga site. Enter the site's homepage URL (not a search, chapter, or reader link). If the site shows a browser check, open it in WebView (Verify) and retry."
        case .smokeTestFailed(let template, let host, let detail):
            return "Detected a \(template) layout on \(host), but the generated extension did not return usable manga (\(detail)). The site may block background requests, require JavaScript, or use a modified layout. Open it in WebView (Verify) and retry, or install a KomaJS repo extension."
        case .saveFailed(let detail):
            return "Could not save the extension: \(detail)"
        }
    }
}

/// Probes a site's homepage, generates a matching KomaReader JS extension, smoke-tests it in
/// `ExtensionEngine`, and persists it through `LibraryStore`.
public actor ExtensionAutoBuilder {
    public static let shared = ExtensionAutoBuilder()

    private let session: URLSession

    private struct SiteInfo: Sendable {
        let url: URL
        let baseURLString: String
        let host: String
        let path: String
    }

    private struct SmokeOutcome: Sendable {
        let items: [Manga]
        let schemaOK: Bool
    }

    private init() {
        let config = URLSessionConfiguration.default
        config.httpCookieAcceptPolicy = .always
        config.httpShouldSetCookies = true
        config.httpCookieStorage = .shared
        config.timeoutIntervalForRequest = 20
        config.httpAdditionalHeaders = [
            "User-Agent": WebViewSolver.defaultUserAgent,
            "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
            "Accept-Language": "en-US,en;q=0.9"
        ]
        self.session = URLSession(configuration: config)
    }

    // MARK: - Public API

    /// Fetches the homepage once, detects the CMS template, generates JS, and smoke-tests it.
    public func probe(name: String, baseURL: String, isNSFW: Bool) async throws -> AutoBuiltExtension {
        let cleanName = normalizeName(name)
        guard !cleanName.isEmpty else { throw ExtensionAutoBuilderError.invalidName }
        let site = try normalizeSite(baseURL)
        let html = try await fetchHomepage(site: site)
        let detected = Self.detectTemplate(in: html)

        var candidates: [AutoExtensionTemplate] = [detected]
        if detected != .generic { candidates.append(.generic) }

        var lastDetail = ""
        for template in candidates {
            do {
                let outcome = try await smokeTest(
                    name: cleanName,
                    site: site,
                    template: template,
                    isNSFW: isNSFW
                )
                if !outcome.schemaOK {
                    lastDetail = "getFilterSchema() returned no usable filters."
                    continue
                }
                guard !outcome.items.isEmpty else {
                    lastDetail = "getPopular(1) returned no manga."
                    continue
                }
                let id = Self.makeSourceId(site: site)
                let script = Self.buildScript(
                    id: id,
                    name: cleanName,
                    baseURL: site.baseURLString,
                    template: template,
                    isNSFW: isNSFW
                )
                return AutoBuiltExtension(
                    id: id,
                    name: cleanName,
                    baseURL: site.baseURLString,
                    template: template,
                    isNSFW: isNSFW,
                    script: script,
                    previewCount: outcome.items.count,
                    previewTitles: outcome.items.prefix(3).map(\.title)
                )
            } catch {
                let mapped = Self.mapSmokeError(error, site: site, template: template)
                if case .cloudflareBlocked = mapped { throw mapped }
                lastDetail = error.localizedDescription
            }
        }

        if detected == .generic {
            throw ExtensionAutoBuilderError.unrecognizedSite(host: site.host)
        }
        throw ExtensionAutoBuilderError.smokeTestFailed(
            template: detected.displayName,
            host: site.host,
            detail: lastDetail.isEmpty ? "no usable manga cards found." : lastDetail
        )
    }

    /// Registers the extension in `ExtensionEngine` and persists it to `LibraryStore` + `scripts/<id>.js`.
    /// Reuses the deterministic id, so saving the same site updates it instead of duplicating entries.
    @discardableResult
    public func save(_ built: AutoBuiltExtension) async throws -> ExtensionSource {
        let source = ExtensionSource(
            id: built.id,
            name: built.name,
            version: "1.0.0",
            language: "en",
            baseURL: built.baseURL,
            script: built.script,
            iconURL: built.baseURL + "/favicon.ico",
            isEnabled: true,
            isBuiltIn: false,
            isNSFW: built.isNSFW
        )
        do {
            try await LibraryStore.shared.addOrUpdateSource(source)
        } catch {
            throw ExtensionAutoBuilderError.saveFailed(error.localizedDescription)
        }
        return source
    }

    // MARK: - Validation & Homepage Fetch

    private func normalizeName(_ raw: String) -> String {
        let collapsed = raw
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
        return String(collapsed.prefix(80))
    }

    private func normalizeSite(_ raw: String) throws -> SiteInfo {
        var input = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !input.isEmpty else {
            throw ExtensionAutoBuilderError.invalidURL("Enter the homepage URL, for example https://example.com.")
        }
        if !input.lowercased().hasPrefix("http://"), !input.lowercased().hasPrefix("https://") {
            input = "https://" + input
        }
        guard let parsed = URLComponents(string: input),
              let rawHost = parsed.host,
              !rawHost.isEmpty,
              let scheme = parsed.scheme?.lowercased(),
              scheme == "http" || scheme == "https" else {
            throw ExtensionAutoBuilderError.invalidURL("Use a URL like https://example.com.")
        }

        var clean = URLComponents()
        clean.scheme = scheme
        clean.host = rawHost.lowercased()
        clean.port = parsed.port
        var path = parsed.path
        while path.hasSuffix("/"), path.count > 1 { path.removeLast() }
        if path == "/" { path = "" }
        clean.path = path
        guard let url = clean.url else {
            throw ExtensionAutoBuilderError.invalidURL("Use a URL like https://example.com.")
        }
        guard NetworkSecurity.hasWebScheme(url),
              let host = url.host,
              !host.isEmpty,
              NetworkSecurity.isSecureRemoteURL(url) else {
            throw ExtensionAutoBuilderError.insecureURL(
                "HTTPS is required for remote hosts (http:// only works for local/LAN hosts). Use https://\(rawHost.lowercased())."
            )
        }
        return SiteInfo(
            url: url,
            baseURLString: url.absoluteString.hasSuffix("/") && url.path.isEmpty ? String(url.absoluteString.dropLast()) : url.absoluteString,
            host: host.lowercased(),
            path: path
        )
    }

    private func fetchHomepage(site: SiteInfo) async throws -> String {
        var request = URLRequest(url: site.url)
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(WebViewSolver.defaultUserAgent, forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("en-US,en;q=0.9", forHTTPHeaderField: "Accept-Language")

        var html = ""
        var statusCode = 0
        var networkError: String?
        do {
            let (data, response) = try await session.data(for: request)
            statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0
            html = String(data: data, encoding: .utf8)
                ?? String(data: data, encoding: .isoLatin1)
                ?? ""
        } catch {
            networkError = error.localizedDescription
        }

        if statusCode >= 400, statusCode != 403, statusCode != 503, statusCode != 429 {
            throw ExtensionAutoBuilderError.unreachable(
                host: site.host,
                detail: "HTTP \(statusCode) from \(site.baseURLString). Check that this is the site's homepage URL."
            )
        }
        let blocked = statusCode == 403 || statusCode == 503 || Self.looksBlocked(html)
        let badStatus = statusCode < 200 || statusCode >= 300
        let tooSmall = html.utf8.count < 512
        let lower = html.lowercased()
        let looksLikeShell = Self.detectTemplate(in: html) == .generic && (
            lower.contains("id=\"root\"")
                || lower.contains("id=\"app\"")
                || lower.contains("__next_data__")
                || lower.contains("__nuxt__")
                || lower.contains("enable javascript")
                || lower.contains("javascript is required")
        )
        let needsFallback = blocked || badStatus || tooSmall || looksLikeShell || networkError != nil

        if needsFallback {
            let rendered = await fetchViaWebView(site.url, waitSeconds: 10)
            if !rendered.isEmpty, !Self.looksBlocked(rendered) {
                html = rendered
                statusCode = 200
                networkError = nil
            } else {
                if blocked || WebViewSolver.isVerificationPage(rendered) || Self.looksBlocked(rendered) {
                    throw ExtensionAutoBuilderError.cloudflareBlocked(host: site.host)
                }
                if html.isEmpty {
                    throw ExtensionAutoBuilderError.unreachable(
                        host: site.host,
                        detail: networkError ?? "The server did not return any HTML."
                    )
                }
                if badStatus {
                    throw ExtensionAutoBuilderError.unreachable(
                        host: site.host,
                        detail: "HTTP \(statusCode) from \(site.baseURLString)."
                    )
                }
            }
        }

        if html.isEmpty {
            throw ExtensionAutoBuilderError.unreachable(
                host: site.host,
                detail: networkError ?? "The server returned an empty response."
            )
        }
        if Self.looksBlocked(html) {
            throw ExtensionAutoBuilderError.cloudflareBlocked(host: site.host)
        }
        return html
    }

    private func fetchViaWebView(_ url: URL, waitSeconds: TimeInterval) async -> String {
        await Task { @MainActor in
            await WebViewSolver.shared.fetchHTML(url: url, waitSeconds: waitSeconds)
        }.value
    }

    // MARK: - Detection & Smoke Test

    private static func detectTemplate(in html: String) -> AutoExtensionTemplate {
        let lower = html.lowercased()
        var madaraScore = 0
        var mangaStreamScore = 0

        if lower.contains("wp-manga") { madaraScore += 4 }
        if lower.contains("wp-content/themes/madara") { madaraScore += 3 }
        if lower.contains("manga-chapters-holder") { madaraScore += 2 }
        if lower.contains("/wp-json/") && lower.contains("post_type=wp-manga") { madaraScore += 1 }

        if lower.contains("listupd") { mangaStreamScore += 4 }
        if lower.contains("chapterlist") || lower.contains("chapter-list") { mangaStreamScore += 3 }
        if lower.contains("themesia") || lower.contains("mangastream") { mangaStreamScore += 3 }
        if lower.contains("class=\"bsx\"") || lower.contains("class='bsx'") { mangaStreamScore += 2 }
        if lower.contains("ts_reader") || lower.contains("readerarea") { mangaStreamScore += 1 }

        if madaraScore == 0 && mangaStreamScore == 0 { return .generic }
        return madaraScore >= mangaStreamScore ? .madara : .mangaStream
    }

    private static func looksBlocked(_ html: String) -> Bool {
        guard !html.isEmpty else { return false }
        if WebViewSolver.isVerificationPage(html) { return true }
        guard html.utf8.count < 200_000 else { return false }
        let lower = html.lowercased()
        return lower.contains("<title>just a moment")
            || lower.contains("cf-browser-verification")
            || lower.contains("cf-turnstile")
            || lower.contains("checking your browser")
            || lower.contains("attention required! | cloudflare")
            || (lower.contains("please enable cookies") && lower.contains("cloudflare"))
    }

    private func smokeTest(
        name: String,
        site: SiteInfo,
        template: AutoExtensionTemplate,
        isNSFW: Bool
    ) async throws -> SmokeOutcome {
        let scratchId = "probe.\(UUID().uuidString.lowercased())"
        let script = Self.buildScript(
            id: scratchId,
            name: name,
            baseURL: site.baseURLString,
            template: template,
            isNSFW: isNSFW
        )
        let probeSource = ExtensionSource(
            id: scratchId,
            name: name,
            version: "1.0.0",
            language: "en",
            baseURL: site.baseURLString,
            script: script,
            iconURL: site.baseURLString + "/favicon.ico",
            isEnabled: true,
            isBuiltIn: false,
            isNSFW: isNSFW
        )
        try await ExtensionEngine.shared.register(source: probeSource)
        do {
            let schema = await ExtensionEngine.shared.getFilterSchema(sourceId: scratchId)
            let items = try await ExtensionEngine.shared.getPopular(sourceId: scratchId, page: 1)
            await ExtensionEngine.shared.unregister(sourceId: scratchId)
            let schemaOK = !(schema.genres ?? []).isEmpty && !(schema.sorts ?? []).isEmpty
            return SmokeOutcome(items: items, schemaOK: schemaOK)
        } catch {
            await ExtensionEngine.shared.unregister(sourceId: scratchId)
            throw error
        }
    }

    private static func mapSmokeError(
        _ error: Error,
        site: SiteInfo,
        template: AutoExtensionTemplate
    ) -> ExtensionAutoBuilderError {
        let lower = error.localizedDescription.lowercased()
        if lower.contains("verification")
            || lower.contains("cloudflare")
            || lower.contains("just a moment")
            || lower.contains("cf-turnstile")
            || lower.contains("http 403")
            || lower.contains("http 503") {
            return .cloudflareBlocked(host: site.host)
        }
        return .smokeTestFailed(
            template: template.displayName,
            host: site.host,
            detail: error.localizedDescription
        )
    }

    private static func makeSourceId(site: SiteInfo) -> String {
        func slug(_ value: String) -> String {
            value.lowercased()
                .replacingOccurrences(of: #"[^a-z0-9]+"#, with: "-", options: .regularExpression)
                .trimmingCharacters(in: CharacterSet(charactersIn: "-"))
        }
        var name = slug(site.host)
        if name.isEmpty { name = "site" }
        let pathSlug = slug(site.path)
        if !pathSlug.isEmpty { name += "-" + pathSlug }
        if name.count > 64 { name = String(name.prefix(64)) }
        return "custom." + name
    }

    // MARK: - Script Generation

    private static func jsStringLiteral(_ value: String) -> String {
        if let data = try? JSONSerialization.data(withJSONObject: [value], options: [.withoutEscapingSlashes]),
           let text = String(data: data, encoding: .utf8),
           text.count >= 2 {
            return String(text.dropFirst().dropLast())
        }
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\r")
        return "\"\(escaped)\""
    }

    private static func buildScript(
        id: String,
        name: String,
        baseURL: String,
        template: AutoExtensionTemplate,
        isNSFW: Bool
    ) -> String {
        let headerSafeName = name.replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: " ")
        let headerBase = baseURL.replacingOccurrences(of: "\n", with: "").replacingOccurrences(of: "\r", with: "")
        return scriptTemplate
            .replacingOccurrences(of: "__KOMA_ID__", with: id)
            .replacingOccurrences(of: "__KOMA_NAME_META__", with: headerSafeName)
            .replacingOccurrences(of: "__KOMA_BASE_META__", with: headerBase)
            .replacingOccurrences(of: "__KOMA_NSFW__", with: isNSFW ? "true" : "false")
            .replacingOccurrences(of: "__KOMA_NAME_JS__", with: jsStringLiteral(name))
            .replacingOccurrences(of: "__KOMA_BASE_JS__", with: jsStringLiteral(baseURL))
            .replacingOccurrences(of: "__KOMA_TEMPLATE_JS__", with: jsStringLiteral(template.rawValue))
    }

    /// Verified Madara / MangaStream/Themesia / Generic-HTML extension generated on-device.
    private static let scriptTemplate = #"""
// @id __KOMA_ID__
// @name __KOMA_NAME_META__
// @version 1.0.0
// @language en
// @baseURL __KOMA_BASE_META__
// @iconURL __KOMA_BASE_META__/favicon.ico
// @nsfw __KOMA_NSFW__

const BASE = __KOMA_BASE_JS__;
const SITE_NAME = __KOMA_NAME_JS__;
const TEMPLATE = __KOMA_TEMPLATE_JS__;
const IS_NSFW = __KOMA_NSFW__;

const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
    "Accept-Language": "en-US,en;q=0.9"
});
const POST_HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
    "X-Requested-With": "XMLHttpRequest"
});

const GENRES = [
    "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy", "Harem",
    "Historical", "Horror", "Josei", "Martial Arts", "Mature", "Mecha",
    "Mystery", "Psychological", "Romance", "School Life", "Sci-Fi", "Seinen",
    "Shoujo", "Shounen", "Slice of Life", "Smut", "Sports", "Supernatural",
    "Thriller", "Tragedy", "Yaoi", "Yuri"
];
const THEMES = [
    "Isekai", "Murim", "Regression", "Reincarnation", "System",
    "Tower/Dungeon", "Villainess", "Academy", "Magic", "Monsters",
    "Time Travel", "Survival", "Post-Apocalyptic", "Gender Bender"
];
const BLOCKED_LABELS = [
    "home", "browse", "genres", "genre", "all", "latest", "popular", "search",
    "login", "register", "bookmark", "bookmarks", "comics", "manga", "read",
    "more", "view all", "next", "previous", "prev", "random", "trending",
    "new", "completed", "ongoing", "status"
];
const BLOCKED_PATH = /(?:^|\/)(?:chapter|chapters|login|register|signup|signin|account|user|profile|bookmark|bookmarks|search|genre|genres|tag|tags|category|categories|author|authors|artist|artists|group|groups|parody|parodies|page|wp-admin|wp-login|wp-json|feed|rss|sitemap|contact|about|privacy|terms|dmca|blog|news|faq|support|donate|patreon|discord)(?:\/|$|[?#])/i;

function safeSelect(html, selector) {
    if (!html) return [];
    try {
        var res = JSON.parse(htmlSelect(html, selector) || "[]");
        return Array.isArray(res) ? res : [];
    } catch (e) { return []; }
}
function safeJSON(text, fallback) {
    if (!text || typeof text !== "string" || !text.trim()) return fallback;
    try { return JSON.parse(text); } catch (e) { return fallback; }
}
function cleanText(value) {
    return String(value || "").replace(/\s+/g, " ").trim();
}
function absUrl(raw) {
    if (!raw || typeof raw !== "string") return "";
    var u = raw.trim();
    if (!u || u === "#" || u.indexOf("javascript:") === 0 || u.indexOf("data:") === 0) return "";
    if (u.indexOf("//") === 0) return "https:" + u;
    if (u.indexOf("http://") === 0 || u.indexOf("https://") === 0) return u;
    if (u.charAt(0) === "/") return BASE + u;
    return BASE + "/" + u;
}
function cleanUrl(raw) {
    var full = absUrl(raw);
    if (!full) return "";
    return full.split("#")[0];
}
function normalizeUrl(raw) {
    var full = cleanUrl(raw);
    if (!full) return "";
    return full.split("?")[0].replace(/\/+$/, "");
}
function attr(el, name) {
    return (el && el.attrs && el.attrs[name]) ? String(el.attrs[name]) : "";
}
function srcFromSrcset(value) {
    if (!value) return "";
    var first = String(value).split(",")[0].trim().split(/\s+/)[0];
    return first || "";
}
function isNoiseImage(src, pageMode) {
    if (!src) return true;
    var low = src.toLowerCase();
    if (low.indexOf("data:") === 0 || low.indexOf("javascript:") === 0) return true;
    if (low.indexOf(".svg") >= 0) return true;
    var noise = ["logo", "favicon", "avatar", "banner", "discord", "placeholder", "spinner", "loader", "loading", "doubleclick", "gravatar", "1x1", "pixel", "spacer", "blank.gif", "ads."];
    if (!pageMode) noise.push("icon");
    for (var i = 0; i < noise.length; i++) {
        if (low.indexOf(noise[i]) >= 0) return true;
    }
    return false;
}
function pickSrc(imgEl, pageMode) {
    if (!imgEl) return "";
    var attrs = imgEl.attrs || {};
    var candidates = [
        attrs["data-src"],
        attrs["data-lazy-src"],
        attrs["data-original"],
        attrs["data-litespeed-src"],
        attrs["data-url"],
        attrs["data-image"],
        srcFromSrcset(attrs["data-srcset"]),
        srcFromSrcset(attrs["srcset"]),
        attrs.src
    ];
    for (var i = 0; i < candidates.length; i++) {
        var raw = candidates[i];
        if (!raw) continue;
        var abs = absUrl(raw);
        if (abs && !isNoiseImage(abs, pageMode)) return abs;
    }
    return "";
}
function normalizeStatus(raw) {
    var low = cleanText(raw).toLowerCase();
    if (!low) return null;
    if (low.indexOf("ongoing") >= 0 || low.indexOf("publishing") >= 0) return "Ongoing";
    if (low.indexOf("complet") >= 0 || low.indexOf("finished") >= 0) return "Completed";
    if (low.indexOf("hiatus") >= 0) return "Hiatus";
    if (low.indexOf("cancel") >= 0 || low.indexOf("discontinued") >= 0) return "Cancelled";
    return null;
}
function parseChapterNumber(text) {
    var s = String(text || "");
    var m = s.match(/(?:chapter|chap|ch\.?|episode|ep\.?)\s*[#.:\-]?\s*(\d+(?:[.,\-]\d+)?)/i);
    if (!m) m = s.match(/(\d+(?:[.,\-]\d+)?)/);
    if (!m) return 0;
    var n = parseFloat(m[1].replace(",", ".").replace("-", "."));
    return isNaN(n) ? 0 : n;
}
function splitList(val) {
    if (Array.isArray(val)) return val.map(function (v) { return cleanText(v); }).filter(Boolean);
    if (typeof val === "string" && val.trim()) {
        return val.split(/[,;\n]/).map(function (v) { return cleanText(v); }).filter(Boolean);
    }
    return [];
}
function dedupeLabels(values) {
    var seen = {};
    var out = [];
    for (var i = 0; i < values.length; i++) {
        var v = cleanText(values[i]);
        if (v.length < 2 || v.length > 48) continue;
        var key = v.toLowerCase();
        if (seen[key] || BLOCKED_LABELS.indexOf(key) >= 0) continue;
        seen[key] = true;
        out.push(v);
    }
    return out;
}
function slugify(value) {
    return cleanText(value).toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "");
}
function joinBase(path) {
    if (!path) return BASE + "/";
    return BASE + (path.charAt(0) === "/" ? path : "/" + path);
}
function withQuery(url, query) {
    if (!query) return url;
    return url + (url.indexOf("?") >= 0 ? "&" : "?") + query;
}
function firstNonEmpty(html, selectors) {
    for (var i = 0; i < selectors.length; i++) {
        var els = safeSelect(html, selectors[i]);
        if (els.length > 0) return els;
    }
    return [];
}
function isAcceptableMangaHref(href, rawHref) {
    if (!href) return false;
    var path = href.replace(/^https?:\/\/[^\/]+/i, "");
    if (!path || path === "/") return false;
    if (/\/chapter(?:s)?(?:[\/-]|$)/i.test(path)) return false;
    if (/[?&](?:s|search|order|paged|page|add-to-cart|replytocom)=/i.test(rawHref || "")) return false;
    if (BLOCKED_PATH.test(path)) return false;
    return true;
}

var CARD_SELECTORS = {
    madara: ["div.c-tabs-item__content", "div.page-item-detail", "div.manga__item", "div.badge-item"],
    mstream: ["div.listupd .bs .bsx, div.listupd .bsx", "div.bs .bsx", "div.listupd .bsx", "div.utao .uta", "div.utao .luf ul li", "div.listupd .uta"],
    generic: [
        "div.c-tabs-item__content, div.page-item-detail, div.manga-item, li.novel-item, div.novel-item, div.bs .bsx, div.listupd .bsx, div.utao .uta, div.manga__item, div.comic-item, div.book-item, div.series-item, div.card",
        "article",
        "main div.grid > div"
    ]
};
var CARD_HINTS = {
    madara: "div.c-tabs-item__content, div.page-item-detail",
    mstream: "div.listupd .bsx, div.bs .bsx, div.utao .uta",
    generic: "main article, main a[href] img"
};

function cardTitleSelectors(template) {
    if (template === "madara") return ["h3 a", "h4 a", ".post-title", "h3", "h4"];
    if (template === "mstream") return [".tt", ".title", "h3", "h4"];
    return ["h3", "h4", ".title", ".tt", ".post-title", ".card-title", ".novel-title", ".manga-title"];
}
function pickCardTitle(cardHtml, linkEl, imgEl, template) {
    var sels = cardTitleSelectors(template);
    for (var i = 0; i < sels.length; i++) {
        var els = safeSelect(cardHtml, sels[i]);
        for (var j = 0; j < els.length; j++) {
            var t = cleanText(els[j].text);
            if (t.length > 1 && t.length < 140) return t;
        }
    }
    var tAttr = cleanText(attr(linkEl, "title"));
    if (tAttr.length > 1 && tAttr.length < 140) return tAttr;
    var alt = cleanText(attr(imgEl, "alt"));
    if (alt.length > 1 && alt.length < 140) return alt;
    if (template !== "madara") {
        var spans = safeSelect(cardHtml, ".luf span, span");
        for (var s = 0; s < spans.length; s++) {
            var st = cleanText(spans[s].text);
            if (st.length > 1 && st.length < 140) return st;
        }
    }
    var linkText = cleanText(linkEl ? linkEl.text : "");
    return linkText.length > 1 && linkText.length < 140 ? linkText : "";
}
function parseListFromHTML(html, template) {
    if (!html) return "[]";
    var cards = firstNonEmpty(html, CARD_SELECTORS[template] || CARD_SELECTORS.generic);
    if (cards.length === 0) return "[]";
    var seen = {};
    var items = [];
    var linkSel = template === "madara"
        ? "h3 a[href], h4 a[href], .post-title a[href], a[href]"
        : (template === "mstream" ? "a[href]" : "h3 a[href], h4 a[href], .title a[href], a[href]");
    for (var i = 0; i < cards.length; i++) {
        var card = cards[i];
        var cardHtml = card.html || "";
        var linkEls = safeSelect(cardHtml, linkSel);
        var chosenLink = null;
        var chosenHref = "";
        for (var l = 0; l < linkEls.length; l++) {
            var rawHref = cleanUrl(attr(linkEls[l], "href"));
            if (!rawHref) continue;
            var href = rawHref.split("?")[0].replace(/\/+$/, "");
            if (!isAcceptableMangaHref(href, rawHref)) continue;
            chosenLink = linkEls[l];
            chosenHref = href;
            break;
        }
        if (!chosenLink || !chosenHref || seen[chosenHref]) continue;
        var imgs = safeSelect(cardHtml, "img");
        var imgEl = imgs.length > 0 ? imgs[0] : null;
        var cover = "";
        for (var k = 0; k < imgs.length; k++) {
            cover = pickSrc(imgs[k], false);
            if (cover) { imgEl = imgs[k]; break; }
        }
        var title = pickCardTitle(cardHtml, chosenLink, imgEl, template);
        if (!title) continue;
        seen[chosenHref] = true;
        items.push({ id: chosenHref, title: title, coverURL: cover || null });
    }
    return JSON.stringify(items);
}
function fetchList(candidates, template, hint) {
    var urls = Array.isArray(candidates) ? candidates : [candidates];
    for (var i = 0; i < urls.length; i++) {
        if (!urls[i]) continue;
        var html = httpGet(urls[i], HEADERS);
        if (html && html.length > 100) {
            var parsed = parseListFromHTML(html, template);
            if (parsed && parsed !== "[]") return parsed;
        }
    }
    if (urls.length > 0 && urls[0]) {
        var wv = webViewGet(urls[0], 8, hint || null);
        if (wv && wv.length > 100) {
            var wvParsed = parseListFromHTML(wv, template);
            if (wvParsed && wvParsed !== "[]") return wvParsed;
        }
    }
    return "[]";
}

function detailSelectors(template) {
    if (template === "madara") {
        return {
            title: ["h1", ".post-title h1"],
            cover: ["div.summary_image img", ".summary_image img", ".c-image-hover img", "div.thumb img", "meta[property='og:image']", "meta[name='twitter:image']"],
            summary: [".summary_content .post-content", ".summary_content", ".description-summary", "[itemprop='description']", "meta[property='og:description']", "meta[name='description']"],
            genres: [".genres a", "div.genres a", "a[href*='/manga-genre/']", "a[href*='/genre/']"],
            tags: [".tags a", "a[href*='/manga-tag/']", "a[href*='/tag/']"],
            themes: [".themes a", "a[href*='/theme/']"],
            artists: [".artist-content a", "a[href*='/manga-artist/']", "a[href*='/artist/']"],
            authors: [".author-content a", "a[href*='/manga-author/']", "a[href*='/author/']"],
            groups: [".groups a", "a[href*='/group/']", "a[href*='/scanlator/']"],
            parodies: [".parodies a", "a[href*='/parody/']"],
            status: [".post-status .summary-content", ".post-status", "span[itemprop='status']", ".status"]
        };
    }
    if (template === "mstream") {
        return {
            title: ["h1.entry-title", "h1"],
            cover: ["div.thumb img", "div.summary_image img", ".info-left img", "img[itemprop='image']", "meta[property='og:image']", "meta[name='twitter:image']"],
            summary: ["div.entry-content[itemprop='description']", "div.entry-content", ".summary__content", ".description-summary", "meta[property='og:description']"],
            genres: ["div.genredetails a", ".mgen a", ".genres a", "a[href*='/manga-genre/']", "a[href*='/genre/']"],
            tags: [".tags a", "a[href*='/tag/']"],
            themes: [".themes a", "a[href*='/theme/']"],
            artists: ["a[href*='/artist/']", ".artist a"],
            authors: [".author a", ".infox a[href*='/author/']", "a[href*='/author/']"],
            groups: ["a[href*='/group/']", "a[href*='/scanlator/']"],
            parodies: ["a[href*='/parody/']"],
            status: [".infox .spe span", ".status", "span[itemprop='status']"]
        };
    }
    return {
        title: ["h1", ".entry-title", ".post-title", ".manga-title"],
        cover: ["div.summary_image img", ".summary_image img", "div.thumb img", ".cover img", "img[itemprop='image']", "meta[property='og:image']", "meta[name='twitter:image']"],
        summary: ["[itemprop='description']", ".summary__content", ".description-summary", ".entry-content", ".summary_content", "meta[property='og:description']", "meta[name='description']"],
        genres: [".genres a", ".genre a", "a[href*='/genre/']", "a[href*='/genres/']", "a[href*='/category/']"],
        tags: [".tags a", "a[href*='/tag/']", "a[href*='/tags/']"],
        themes: [".themes a", "a[href*='/theme/']"],
        artists: ["a[href*='/artist/']", ".artist a", ".artists a"],
        authors: [".author a", "a[href*='/author/']", "span[itemprop='author']"],
        groups: ["a[href*='/group/']", "a[href*='/scanlator/']", ".groups a"],
        parodies: ["a[href*='/parody/']", ".parodies a"],
        status: [".status", "span[itemprop='status']", ".post-status .summary-content", ".infox .spe span"]
    };
}
function extractText(html, selectors) {
    for (var i = 0; i < selectors.length; i++) {
        var sel = selectors[i];
        var els = safeSelect(html, sel);
        for (var j = 0; j < els.length; j++) {
            var text = sel.indexOf("meta") === 0 ? attr(els[j], "content") : els[j].text;
            text = cleanText(text);
            if (text) return text;
        }
    }
    return "";
}
function extractCover(html, selectors) {
    for (var i = 0; i < selectors.length; i++) {
        var sel = selectors[i];
        var els = safeSelect(html, sel);
        for (var j = 0; j < els.length; j++) {
            if (sel.indexOf("meta") === 0) {
                var content = absUrl(attr(els[j], "content"));
                if (content && !isNoiseImage(content, false)) return content;
            } else {
                var src = pickSrc(els[j], false);
                if (src) return src;
            }
        }
    }
    return null;
}
function extractLabels(html, selectors) {
    var values = [];
    for (var i = 0; i < selectors.length; i++) {
        var els = safeSelect(html, selectors[i]);
        for (var j = 0; j < els.length; j++) values.push(els[j].text);
    }
    return dedupeLabels(values);
}
function extractStatus(html, selectors) {
    for (var i = 0; i < selectors.length; i++) {
        var els = safeSelect(html, selectors[i]);
        for (var j = 0; j < els.length; j++) {
            var st = normalizeStatus(els[j].text);
            if (st) return st;
        }
    }
    return null;
}

var CHAPTER_ROW_SELECTORS = {
    madara: ["div.wp-manga-chapter, li.wp-manga-chapter"],
    mstream: ["div#chapterlist ul li", "#chapterlist li", ".eplister li", ".chapter-list li", "ul.chapter-list li"],
    generic: ["#chapterlist li", ".chapter-list li", ".chapterlist li", ".eplister li", ".chapters li", "ul.listing li", "div.listing li"]
};
function chapterDateSelectors(template) {
    if (template === "madara") return ["time", ".chapter-release-date", ".chapter-date", "span"];
    if (template === "mstream") return ["time", ".chapterdate", ".chapter-date", ".date"];
    return ["time", ".chapterdate", ".chapter-release-date", ".chapter-date", ".date", "span"];
}
function parseChaptersFromHTML(html, template) {
    if (!html) return "[]";
    var rows = firstNonEmpty(html, CHAPTER_ROW_SELECTORS[template] || CHAPTER_ROW_SELECTORS.generic);
    var seen = {};
    var chapters = [];
    function addChapter(hrefRaw, titleRaw, dateRaw) {
        var href = cleanUrl(hrefRaw);
        if (!href || seen[href]) return;
        var path = href.replace(/^https?:\/\/[^\/]+/i, "");
        if (!/chapter|chap|episode|ep\.?|\/read|\/\d+(?:\.\d+)?(?:-|\/|$)/i.test(path)) return;
        var title = cleanText(titleRaw) || ("Chapter " + (chapters.length + 1));
        var num = parseChapterNumber(title);
        if (num === 0) num = parseChapterNumber(href);
        seen[href] = true;
        chapters.push({
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: SITE_NAME,
            uploadedAt: cleanText(dateRaw) || null
        });
    }
    for (var i = 0; i < rows.length; i++) {
        var rowHtml = rows[i].html || "";
        var directHref = attr(rows[i], "href");
        var linkHref = directHref;
        var linkText = rows[i].text || "";
        if (!linkHref) {
            var links = safeSelect(rowHtml, "a[href]");
            if (links.length === 0) continue;
            linkHref = attr(links[0], "href");
            linkText = links[0].text;
        }
        var title = "";
        if (template === "mstream") {
            var tEls = firstNonEmpty(rowHtml, [".chapternum", ".chapter-title", ".chapter", ".title"]);
            title = tEls.length ? tEls[0].text : linkText;
        } else if (template === "generic") {
            var gT = firstNonEmpty(rowHtml, [".chapter-title", ".chapternum", ".title"]);
            title = gT.length ? gT[0].text : linkText;
        } else {
            title = linkText;
        }
        var dateEls = firstNonEmpty(rowHtml, chapterDateSelectors(template));
        var dateText = dateEls.length ? dateEls[0].text : "";
        addChapter(linkHref, title, dateText);
    }
    if (chapters.length === 0) {
        var anchors = safeSelect(html, "#chapterlist a[href], .eplister a[href], .chapter-list a[href], .chapters a[href], ul.listing a[href], a[href*='/chapter'], a[href*='chapter-']");
        for (var a = 0; a < anchors.length; a++) {
            addChapter(attr(anchors[a], "href"), anchors[a].text, "");
        }
    }
    chapters.sort(function (a, b) {
        if (b.chapterNumber !== a.chapterNumber) return b.chapterNumber - a.chapterNumber;
        return String(b.uploadedAt || "").localeCompare(String(a.uploadedAt || ""));
    });
    return JSON.stringify(chapters);
}

var PAGE_SELECTORS = {
    madara: [".reading-content .page-break img", ".reading-content img", ".page-break img", "#chapter-content img", ".chapter-content img", "div.entry-content img"],
    mstream: ["div#readerarea img", "#readerarea img", "div.reading-content img", ".reading-content img", ".chapter-content img", "div.entry-content img"],
    generic: ["#readerarea img", ".reading-content img", ".chapter-content img", "#chapter-reader img", ".page-break img", ".reader img", ".chapter-images img", ".chapter img", "article img", "main img"]
};
var PAGE_HINTS = {
    madara: ".reading-content img, .page-break img",
    mstream: "#readerarea img, .reading-content img",
    generic: "#readerarea img, .reading-content img, .page-break img"
};
function extractScriptPages(html) {
    var m = html.match(/"sources"\s*:\s*\[[\s\S]{0,4000}?"images"\s*:\s*(\[[\s\S]*?\])/);
    if (!m) m = html.match(/chapter_preloaded_images\s*[:=]\s*(\[[\s\S]*?\])/);
    if (!m) return [];
    var arr = safeJSON(m[1], null);
    if (!Array.isArray(arr)) return [];
    var out = [];
    for (var i = 0; i < arr.length; i++) {
        if (typeof arr[i] === "string") out.push(arr[i]);
    }
    return out;
}
function extractPagesFromHTML(html, template) {
    if (!html) return [];
    var pages = [];
    var seen = {};
    function pushSrc(raw) {
        var u = cleanUrl(raw);
        if (!u || seen[u]) return;
        if (isNoiseImage(u, true)) return;
        seen[u] = true;
        pages.push(u);
    }
    if (template === "mstream" || template === "generic") {
        var scriptPages = extractScriptPages(html);
        for (var sp = 0; sp < scriptPages.length; sp++) pushSrc(scriptPages[sp]);
    }
    if (pages.length === 0) {
        var sels = PAGE_SELECTORS[template] || PAGE_SELECTORS.generic;
        for (var s = 0; s < sels.length; s++) {
            var imgs = safeSelect(html, sels[s]);
            for (var i = 0; i < imgs.length; i++) {
                pushSrc(pickSrc(imgs[i], true));
            }
            if (pages.length > 0) break;
        }
    }
    var out = [];
    for (var p = 0; p < pages.length; p++) {
        out.push({ index: p, imageURL: pages[p], headers: { "Referer": BASE + "/" } });
    }
    return out;
}

function madaraCandidates(order, page) {
    return [
        joinBase("/?s=&post_type=wp-manga&m_orderby=" + encodeURIComponent(order) + "&paged=" + page),
        joinBase("/manga/page/" + page + "/?m_orderby=" + encodeURIComponent(order)),
        joinBase("/manga/?m_orderby=" + encodeURIComponent(order) + "&paged=" + page)
    ];
}
function mstreamCandidates(kind, page) {
    var out = [];
    if (kind === "popular") {
        out.push(joinBase("/popular/page/" + page + "/"));
        out.push(joinBase("/manga/page/" + page + "/?order=popular"));
        out.push(joinBase("/manga/?order=popular"));
        if (page === 1) out.push(joinBase("/popular/"));
    } else if (kind === "latest") {
        out.push(joinBase("/latest/page/" + page + "/"));
        out.push(joinBase("/manga/page/" + page + "/?order=latest"));
        out.push(joinBase("/manga/?order=latest"));
        if (page === 1) out.push(joinBase("/latest/"));
    } else {
        out.push(joinBase("/manga/page/" + page + "/"));
        out.push(joinBase("/manga/"));
    }
    if (page === 1) out.push(joinBase("/"));
    else out.push(joinBase("/page/" + page + "/"));
    return out;
}
function genericPageCandidates(page) {
    if (page <= 1) return [joinBase("/"), joinBase("/manga/")];
    return [joinBase("/page/" + page + "/"), joinBase("/manga/page/" + page + "/"), joinBase("/")];
}
function firstGenreSlug(filters) {
    var list = splitList(filters.genres);
    if (list.length === 0) list = splitList(filters.tags);
    if (list.length === 0) list = splitList(filters.themes);
    if (list.length === 0) list = splitList(filters.parodies);
    if (list.length === 0) return "";
    return slugify(list[0]);
}
function mstreamFilteredCandidates(filters, page) {
    var map = { "Popular": "popular", "Latest": "latest", "Top Rated": "rating", "Newest": "new", "Title": "title" };
    var order = map[filters.sort] || "popular";
    var extra = "";
    if (filters.status && filters.status !== "Any") extra = "status=" + encodeURIComponent(String(filters.status).toLowerCase());
    var out = [];
    var genreSlug = firstGenreSlug(filters);
    if (genreSlug) {
        out.push(withQuery(joinBase("/manga-genre/" + encodeURIComponent(genreSlug) + "/page/" + page + "/"), "order=" + order + (extra ? "&" + extra : "")));
        out.push(withQuery(joinBase("/genre/" + encodeURIComponent(genreSlug) + "/page/" + page + "/"), "order=" + order + (extra ? "&" + extra : "")));
        if (page === 1) {
            out.push(withQuery(joinBase("/manga-genre/" + encodeURIComponent(genreSlug) + "/"), "order=" + order + (extra ? "&" + extra : "")));
        }
    }
    var base = mstreamCandidates("filtered", page);
    for (var i = 0; i < base.length; i++) {
        var url = withQuery(base[i], "order=" + order + (extra ? "&" + extra : ""));
        if (out.indexOf(url) < 0) out.push(url);
    }
    return out;
}

function getFilterSchema() {
    var schema = {
        genres: GENRES,
        themes: THEMES,
        types: ["All", "Manga", "Manhwa", "Manhua", "Webtoon", "One-shot"],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
        sorts: ["Popular", "Latest", "Top Rated", "Newest"],
        tags: [],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false,
        supportsArtistAutocomplete: false,
        supportsGroupAutocomplete: false,
        supportsParodyAutocomplete: IS_NSFW,
        isDoujinshiSource: false
    };
    if (IS_NSFW && (TEMPLATE === "madara" || TEMPLATE === "mstream")) {
        schema.parodies = [];
    }
    return JSON.stringify(schema);
}

function getPopular(page) {
    var p = Math.max(1, parseInt(page, 10) || 1);
    if (TEMPLATE === "madara") return fetchList(madaraCandidates("views", p), "madara", CARD_HINTS.madara);
    if (TEMPLATE === "mstream") return fetchList(mstreamCandidates("popular", p), "mstream", CARD_HINTS.mstream);
    return fetchList(genericPageCandidates(p), "generic", CARD_HINTS.generic);
}

function getLatest(page) {
    var p = Math.max(1, parseInt(page, 10) || 1);
    if (TEMPLATE === "madara") return fetchList(madaraCandidates("latest", p), "madara", CARD_HINTS.madara);
    if (TEMPLATE === "mstream") return fetchList(mstreamCandidates("latest", p), "mstream", CARD_HINTS.mstream);
    return fetchList(genericPageCandidates(p), "generic", CARD_HINTS.generic);
}

function getFiltered(filtersJSON, page) {
    var p = Math.max(1, parseInt(page, 10) || 1);
    var f = safeJSON(filtersJSON, {}) || {};
    if (TEMPLATE === "madara") {
        var mOrderMap = { "Popular": "views", "Latest": "latest", "Top Rated": "rating", "Newest": "new", "Title": "alphabet" };
        var mOrder = mOrderMap[f.sort] || "views";
        var candidates = madaraCandidates(mOrder, p);
        var genres = splitList(f.genres).concat(splitList(f.tags)).concat(splitList(f.parodies));
        if (genres.length > 0) {
            for (var gi = 0; gi < candidates.length; gi++) {
                candidates[gi] += "&genre=" + encodeURIComponent(genres.join(","));
            }
        }
        if (f.status && f.status !== "Any") {
            for (var si = 0; si < candidates.length; si++) {
                candidates[si] += "&status=" + encodeURIComponent(String(f.status).toLowerCase());
            }
        }
        return fetchList(candidates, "madara", CARD_HINTS.madara);
    }
    if (TEMPLATE === "mstream") {
        return fetchList(mstreamFilteredCandidates(f, p), "mstream", CARD_HINTS.mstream);
    }
    var genericCandidates = genericPageCandidates(p);
    if (f.sort === "Latest") {
        genericCandidates = [joinBase("/latest/page/" + p + "/"), joinBase("/latest/"), joinBase("/page/" + p + "/"), joinBase("/")];
    }
    return fetchList(genericCandidates, "generic", CARD_HINTS.generic);
}

function search(query, page) {
    var q = cleanText(query);
    var p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    var encoded = encodeURIComponent(q);
    if (TEMPLATE === "madara") {
        return fetchList([
            joinBase("/?s=" + encoded + "&post_type=wp-manga"),
            joinBase("/?s=" + encoded + "&post_type=wp-manga&paged=" + p),
            joinBase("/search/" + encoded + "/")
        ], "madara", CARD_HINTS.madara);
    }
    if (TEMPLATE === "mstream") {
        return fetchList([
            joinBase("/?s=" + encoded + "&post_type=manga"),
            joinBase("/?s=" + encoded),
            joinBase("/search/" + encoded + "/"),
            joinBase("/search?q=" + encoded)
        ], "mstream", CARD_HINTS.mstream);
    }
    return fetchList([
        joinBase("/?s=" + encoded),
        joinBase("/search?q=" + encoded),
        joinBase("/search/" + encoded + "/")
    ], "generic", CARD_HINTS.generic);
}

function getMangaDetails(id) {
    var url = normalizeUrl(id);
    if (!url) return "{}";
    var html = httpGet(url, HEADERS);
    if (!html || html.length < 100) html = webViewGet(url, 9, CARD_HINTS.generic);
    if (!html) return "{}";
    var sel = detailSelectors(TEMPLATE);
    var title = extractText(html, sel.title);
    if (!title) title = extractText(html, ["meta[property='og:title']", "meta[name='twitter:title']"]);
    var cover = extractCover(html, sel.cover);
    var summary = extractText(html, sel.summary);
    var genres = extractLabels(html, sel.genres);
    var tags = extractLabels(html, sel.tags);
    var themes = extractLabels(html, sel.themes);
    var authors = extractLabels(html, sel.authors);
    var artists = extractLabels(html, sel.artists);
    var groups = extractLabels(html, sel.groups);
    var parodies = extractLabels(html, sel.parodies);
    var status = extractStatus(html, sel.status);
    if (artists.length === 0) artists = authors.slice(0);
    if (tags.length === 0) tags = genres.slice(0);
    return JSON.stringify({
        id: url,
        title: title || "Series",
        coverURL: cover || null,
        author: authors.length > 0 ? authors.join(", ") : (artists.length > 0 ? artists.join(", ") : null),
        status: status,
        summary: summary || null,
        genres: genres,
        themes: themes,
        tags: tags,
        artists: artists,
        groups: groups,
        parodies: parodies
    });
}

function getChapters(mangaId) {
    var url = normalizeUrl(mangaId);
    if (!url) return "[]";
    var hint = TEMPLATE === "madara"
        ? "div.wp-manga-chapter, li.wp-manga-chapter"
        : (TEMPLATE === "mstream" ? "#chapterlist li, .eplister li" : "#chapterlist a, .chapter-list a, a[href*='/chapter']");
    var html = httpGet(url, HEADERS);
    if (!html || html.length < 100) html = webViewGet(url, 9, hint);
    var parsed = parseChaptersFromHTML(html, TEMPLATE);
    if (parsed !== "[]" || TEMPLATE !== "madara") return parsed;
    var postId = "";
    var holders = safeSelect(html, "#manga-chapters-holder");
    if (holders.length > 0) postId = attr(holders[0], "data-id") || attr(holders[0], "value");
    if (!postId) {
        var ratings = safeSelect(html, "input.rating-post-id");
        if (ratings.length > 0) postId = attr(ratings[0], "value");
    }
    if (postId) {
        var body = "action=manga_get_chapters&manga=" + encodeURIComponent(postId);
        var ajax = httpPost(joinBase("/wp-admin/admin-ajax.php"), body, POST_HEADERS);
        if (ajax && ajax.length > 20) {
            var ajaxParsed = parseChaptersFromHTML(ajax, "madara");
            if (ajaxParsed !== "[]") return ajaxParsed;
        }
    }
    return parsed;
}

function getPages(chapterId) {
    var url = cleanUrl(chapterId);
    if (!url) return "[]";
    var hint = PAGE_HINTS[TEMPLATE] || PAGE_HINTS.generic;
    var html = httpGet(url, HEADERS);
    var pages = extractPagesFromHTML(html, TEMPLATE);
    if (pages.length === 0) {
        var wv = webViewGet(url, 10, hint);
        pages = extractPagesFromHTML(wv, TEMPLATE);
    }
    return JSON.stringify(pages);
}
"""#
}
