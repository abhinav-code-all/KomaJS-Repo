// @id org.reaperscans.en
// @name Reaper Scans
// @version 1.0.1
// @language en
// @baseURL https://reaperscans.com
// @iconURL https://reaperscans.com/favicon.ico
// @nsfw false

const BASE = "https://reaperscans.com";
const API = "https://api.reaperscans.com";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "application/json,text/html"
});

function safeSelect(html, selector) {
    if (!html) return [];
    try {
        const res = JSON.parse(htmlSelect(html, selector) || "[]");
        return Array.isArray(res) ? res : [];
    } catch (_) {
        return [];
    }
}

function safeJSON(text, fallback) {
    if (!text || typeof text !== "string" || text.trim().length === 0) return fallback;
    try {
        return JSON.parse(text);
    } catch (_) {
        return fallback;
    }
}

function absUrl(u) {
    if (!u || typeof u !== "string") return null;
    const trimmed = u.trim();
    if (!trimmed) return null;
    if (trimmed.startsWith("//")) return "https:" + trimmed;
    if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
    return trimmed.startsWith("/") ? BASE + trimmed : BASE + "/" + trimmed;
}

function extractSlug(id) {
    return String(id || "")
        .replace(/https?:\/\/(?:www\.)?reaperscans\.com\/series\//i, "")
        .split("?")[0]
        .split("#")[0]
        .replace(/^\/+|\/+$/g, "");
}

function isNoiseImage(src) {
    if (!src) return true;
    const low = src.toLowerCase();
    return low.startsWith("data:") ||
        low.endsWith(".svg") ||
        low.includes("logo") ||
        low.includes("favicon") ||
        low.includes("avatar") ||
        low.includes("icon") ||
        low.includes("discord") ||
        low.includes("banner") ||
        low.includes("placeholder");
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const candidates = [
        img.attrs["data-src"],
        img.attrs["data-lazy-src"],
        img.attrs["data-original"],
        img.attrs.src
    ];
    for (const c of candidates) {
        if (c && !isNoiseImage(c)) return absUrl(c);
    }
    return null;
}

function getFilterSchema() {
    return JSON.stringify({
        genres: [],
        themes: [],
        types: [],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Dropped"],
        sorts: ["Popular", "Latest", "A-Z"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function mapAPIList(data) {
    const arr = (data && Array.isArray(data.data)) ? data.data : (Array.isArray(data) ? data : []);
    const seen = {};
    const items = [];
    for (const s of arr) {
        if (!s || typeof s !== "object") continue;
        const id = s.series_slug || (s.id != null ? String(s.id) : "");
        const title = String(s.title || "").trim();
        if (!id || !title || seen[id]) continue;
        seen[id] = true;
        items.push({
            id: id,
            title: title,
            coverURL: s.thumbnail ? absUrl(s.thumbnail) : null,
            status: s.status || null
        });
    }
    return JSON.stringify(items);
}

function fetchQuery(page, orderBy, order, query, status) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    let url = `${API}/query?page=${p}&perPage=20&series_type=Comic&order=${order || "desc"}&orderBy=${encodeURIComponent(orderBy || "total_views")}`;
    if (query) url += `&query_string=${encodeURIComponent(query)}`;
    if (status && status !== "Any") url += `&status=${encodeURIComponent(status)}`;
    const body = httpGet(url, HEADERS);
    const parsed = safeJSON(body, null);
    if (parsed && (Array.isArray(parsed.data) || Array.isArray(parsed))) {
        return mapAPIList(parsed);
    }
    return "[]";
}

function getPopular(page) {
    return fetchQuery(page, "total_views", "desc", "", "");
}

function getLatest(page) {
    return fetchQuery(page, "latest", "desc", "", "");
}

function getFiltered(filtersJSON, page) {
    const f = safeJSON(filtersJSON, {});
    const isAZ = f.sort === "A-Z";
    const orderBy = f.sort === "Latest" ? "latest" : (isAZ ? "title" : "total_views");
    const order = isAZ ? "asc" : "desc";
    return fetchQuery(page, orderBy, order, "", f.status || "");
}

function search(query, page) {
    const q = String(query || "").trim();
    if (!q) return getPopular(page);
    return fetchQuery(page, "total_views", "desc", q, "");
}

function getMangaDetails(id) {
    const slug = extractSlug(id);
    const parsed = safeJSON(httpGet(`${API}/series/${encodeURIComponent(slug)}`, HEADERS), {});
    const rawTags = Array.isArray(parsed.tags) ? parsed.tags : [];
    const seenG = {};
    const genres = [];
    for (const t of rawTags) {
        const label = String((t && typeof t === "object" ? t.name : t) || "").trim();
        const key = label.toLowerCase();
        if (label && !seenG[key]) {
            seenG[key] = true;
            genres.push(label);
        }
    }

    const summary = String(parsed.description || "")
        .replace(/<[^>]+>/g, " ")
        .replace(/\s+/g, " ")
        .trim();

    return JSON.stringify({
        id: slug,
        title: (parsed.title || slug || "Series").trim(),
        coverURL: parsed.thumbnail ? absUrl(parsed.thumbnail) : null,
        author: parsed.author || null,
        status: parsed.status || null,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const slug = extractSlug(mangaId);
    const parsed = safeJSON(httpGet(`${API}/series/${encodeURIComponent(slug)}`, HEADERS), {});
    const rawChapters = Array.isArray(parsed.seasons)
        ? parsed.seasons.reduce((acc, s) => acc.concat(Array.isArray(s.chapters) ? s.chapters : []), [])
        : (Array.isArray(parsed.chapters) ? parsed.chapters : []);

    const seen = {};
    const chapters = [];
    for (const ch of rawChapters) {
        if (!ch || !ch.chapter_slug) continue;
        const chId = `${slug}/${ch.chapter_slug}`;
        if (seen[chId]) continue;
        seen[chId] = true;

        const name = String(ch.chapter_name || "").trim();
        const title = ch.chapter_title ? `${name} - ${ch.chapter_title}`.trim() : (name || "Chapter");
        const slugNum = String(ch.chapter_slug).match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
        const nameNum = name.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i) || name.match(/(\d+(?:\.\d+)?)/);
        const rawNum = slugNum ? slugNum[1].replace("-", ".") : (nameNum ? nameNum[1] : null);
        const num = rawNum ? parseFloat(rawNum) : 0;

        chapters.push({
            id: chId,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "Reaper Scans",
            uploadedAt: ch.created_at || null
        });
    }

    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractChapterPages(html) {
    const imgs = safeSelect(html, "img[src*='media.reaperscans'], div.container img, main img");
    const seen = {};
    const pages = [];
    let idx = 0;

    for (const img of imgs) {
        const src = pickSrc(img);
        if (!src || src.includes("/cover") || src.includes("thumbnail") || seen[src]) continue;
        seen[src] = true;
        pages.push({
            index: idx++,
            imageURL: src,
            headers: { "Referer": BASE + "/" }
        });
    }
    return pages;
}

function getPages(chapterId) {
    const cleanId = extractSlug(chapterId);

    // 1. Try JSON chapter API first
    const apiData = safeJSON(httpGet(`${API}/chapter/${cleanId}`, HEADERS), null);
    const rawImages = apiData && (
        (apiData.chapter && apiData.chapter.chapter_data && apiData.chapter.chapter_data.images) ||
        (apiData.chapter_data && apiData.chapter_data.images) ||
        apiData.images
    );
    if (Array.isArray(rawImages) && rawImages.length > 0) {
        const seen = {};
        const apiPages = [];
        let idx = 0;
        for (const raw of rawImages) {
            const src = absUrl(typeof raw === "string" ? raw : (raw && (raw.url || raw.src)));
            if (!src || isNoiseImage(src) || seen[src]) continue;
            seen[src] = true;
            apiPages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        if (apiPages.length > 0) return JSON.stringify(apiPages);
    }

    // 2. HTML + WebView fallback
    const url = absUrl(`/series/${cleanId}`);
    let html = httpGet(url, HEADERS);
    let pages = extractChapterPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "img[src*='media.reaperscans'], div.container img, main img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}