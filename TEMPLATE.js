// @id org.example.en
// @name Example Source
// @version 1.0.0
// @language en
// @baseURL https://example.com
// @iconURL https://example.com/favicon.ico
// @nsfw false

// Available KomaJS Runtime APIs:
// - httpGet(url, headersJSON?) -> string
// - httpPost(url, body, headersJSON?) -> string
// - httpGetWithMeta(url, headersJSON?) -> JSON { statusCode, body, finalURL, headers, error }
// - webViewGet(url, waitSeconds?, selector?) -> rendered HTML string (Cloudflare/SPA solver)
// - htmlSelect(html, cssSelector) -> JSON array of { text, html, attrs }
// - htmlSelectFirst(html, cssSelector) -> JSON object { text, html, attrs } | null
// - getStorage(key) / setStorage(key, value) -> per-extension persistent UserDefaults storage
// - btoa(str) / atob(b64) -> Base64 encode/decode
// - URLSearchParams -> standard query string builder
// - console.log / console.warn / console.error
// - komaNSFWEnabled() -> boolean

const BASE = "https://example.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Romance"],
        themes: ["Isekai", "Murim", "Regression", "System"],
        types: ["All", "Manga", "Manhwa", "Manhua"],
        statuses: ["Any", "Ongoing", "Completed"],
        sorts: ["Popular", "Latest", "Top Rated"],
        languages: ["English", "Japanese", "Chinese", "Korean", "All"],
        isDoujinshiSource: false
    });
}

function getPopular(page) {
    const html = httpGet(`${BASE}/popular?page=${page}`, HEADERS);
    return parseCards(html);
}

function getLatest(page) {
    const html = httpGet(`${BASE}/latest?page=${page}`, HEADERS);
    return parseCards(html);
}

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    // f.genres, f.excludedGenres, f.themes, f.excludedThemes, f.tags, f.excludeTags, f.artist, f.group, f.language, f.type, f.status, f.sort, f.minPages
    return f.sort === "Latest" ? getLatest(page) : getPopular(page);
}

function search(query, page, filtersJSON) {
    const html = httpGet(`${BASE}/search?q=${encodeURIComponent(query)}&page=${page}`, HEADERS);
    return parseCards(html);
}

function parseCards(html) {
    if (!html) return "[]";
    const cards = JSON.parse(htmlSelect(html, "div.card") || "[]");
    const items = cards.map(c => {
        const link = JSON.parse(htmlSelectFirst(c.html, "a") || "null");
        const img = JSON.parse(htmlSelectFirst(c.html, "img") || "null");
        if (!link || !link.attrs || !link.attrs.href) return null;
        return {
            id: link.attrs.href,
            title: (link.text || "").trim(),
            coverURL: img && img.attrs ? (img.attrs["data-src"] || img.attrs.src) : null,
            status: null
        };
    }).filter(Boolean);
    return JSON.stringify(items);
}

function getMangaDetails(id) {
    const html = httpGet(id, HEADERS);
    const title = JSON.parse(htmlSelectFirst(html, "h1") || "null");
    const cover = JSON.parse(htmlSelectFirst(html, "img.cover") || "null");
    const desc = JSON.parse(htmlSelectFirst(html, "p.summary") || "null");
    const tags = JSON.parse(htmlSelect(html, "a.genre") || "[]").map(t => t.text.trim()).filter(Boolean);
    return JSON.stringify({
        id: id,
        title: title ? title.text.trim() : "Untitled",
        coverURL: cover && cover.attrs ? cover.attrs.src : null,
        author: null,
        status: "ongoing",
        summary: desc ? desc.text.trim() : "",
        genres: tags
    });
}

function getChapters(mangaId) {
    const html = httpGet(mangaId, HEADERS);
    const links = JSON.parse(htmlSelect(html, "ul.chapters a") || "[]");
    const chapters = links.map((el, i) => ({
        id: el.attrs.href,
        title: el.text.trim() || `Chapter ${i + 1}`,
        chapterNumber: i + 1,
        scanlator: "Example",
        uploadedAt: null // ISO-8601 or "3 days ago" -> rendered as a relative pill in KomaReader!
    }));
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const html = httpGet(chapterId, HEADERS);
    const imgs = JSON.parse(htmlSelect(html, "div.pages img") || "[]");
    return JSON.stringify(imgs.map((img, idx) => ({
        index: idx,
        imageURL: img.attrs["data-src"] || img.attrs.src,
        headers: { "Referer": BASE + "/" }
    })));
}
