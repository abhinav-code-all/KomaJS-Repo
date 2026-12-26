// @id org.toonily.en
// @name Toonily
// @version 1.0.1
// @language en
// @baseURL https://toonily.com
// @iconURL https://toonily.com/favicon.ico
// @nsfw true

const BASE = "https://toonily.com";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml",
    "Cookie": "toonily-mature=1"
});

const STATUS_MAP = {
    "Ongoing": "on-going",
    "Completed": "end",
    "Hiatus": "on-hold"
};

function safeSelect(html, selector) {
    if (!html) return [];
    try {
        const res = JSON.parse(htmlSelect(html, selector) || "[]");
        return Array.isArray(res) ? res : [];
    } catch (_) {
        return [];
    }
}

function safeJSON(text) {
    if (!text || typeof text !== "string") return null;
    try {
        return JSON.parse(text);
    } catch (_) {
        return null;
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

function normalizeUrl(u) {
    const full = absUrl(u);
    return full ? full.split("#")[0].split("?")[0].replace(/\/+$/, "") : BASE;
}

function slugify(value) {
    return String(value || "")
        .toLowerCase()
        .trim()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "");
}

function isNoiseImage(src) {
    if (!src) return true;
    const low = src.toLowerCase();
    return low.startsWith("data:") ||
        low.endsWith(".svg") ||
        low.includes("logo") ||
        low.includes("favicon") ||
        low.includes("avatar") ||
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
    if (img.attrs.srcset) {
        const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
        if (first) candidates.push(first);
    }
    for (const x of candidates) {
        if (x && !isNoiseImage(x)) return absUrl(x);
    }
    return null;
}

function normalizeStatus(raw) {
    if (!raw) return null;
    const low = String(raw).toLowerCase();
    if (low.includes("ongoing") || low.includes("on-going")) return "Ongoing";
    if (low.includes("complet") || low === "end") return "Completed";
    if (low.includes("hiatus") || low.includes("on hold") || low.includes("on-hold")) return "Hiatus";
    return null;
}

function getFilterSchema() {
    return JSON.stringify({
        genres: [
            "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Harem",
            "Historical", "Horror", "Mature", "Mystery", "Psychological",
            "Romance", "Sci-Fi", "Slice of Life", "Smut", "Sports",
            "Supernatural", "Yaoi", "Yuri"
        ],
        themes: [],
        types: [],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
        sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function parseCards(html) {
    if (!html) return "[]";
    const items = [];
    const seen = {};
    const cards = safeSelect(html, "div.page-item-detail, div.c-tabs-item__content, div.row.c-tabs-item__content");

    for (const c of cards) {
        const links = safeSelect(c.html, "div.post-title a, h3 a, a");
        if (links.length === 0) continue;
        const rawHref = (links[0].attrs && links[0].attrs.href) || "";
        if (!rawHref || rawHref.includes("/chapter")) continue;
        const href = normalizeUrl(rawHref);
        if (!href || seen[href]) continue;

        const imgs = safeSelect(c.html, "img");
        let cover = null;
        let altTitle = "";
        for (const img of imgs) {
            cover = pickSrc(img);
            if (cover) {
                altTitle = (img.attrs && img.attrs.alt) || "";
                break;
            }
        }

        const linkAttrs = links[0].attrs || {};
        const title = (links[0].text || linkAttrs.title || altTitle || "").replace(/\s+/g, " ").trim();
        if (!title) continue;

        seen[href] = true;
        items.push({
            id: href,
            title: title,
            coverURL: cover,
            status: null
        });
    }
    return JSON.stringify(items);
}

function fetchCards(url) {
    let html = httpGet(url, HEADERS);
    let parsed = parseCards(html);
    if (parsed === "[]") {
        html = webViewGet(url, 10, "div.page-item-detail, div.c-tabs-item__content");
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const path = p === 1 ? "/webtoon/?m_orderby=views" : `/webtoon/page/${p}/?m_orderby=views`;
    return fetchCards(BASE + path);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const path = p === 1 ? "/webtoon/?m_orderby=latest" : `/webtoon/page/${p}/?m_orderby=latest`;
    return fetchCards(BASE + path);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON) || {};
    const orderMap = {
        "Popular": "views",
        "Latest": "latest",
        "Top Rated": "rating",
        "A-Z": "alphabet"
    };
    const order = orderMap[f.sort] || "views";
    const genres = Array.isArray(f.genres) ? f.genres.map(slugify).filter(Boolean) : [];
    const statusParam = (f.status && f.status !== "Any") ? STATUS_MAP[f.status] : null;

    if (genres.length === 1 && !statusParam) {
        const path = p === 1
            ? `/webtoon-genre/${encodeURIComponent(genres[0])}/?m_orderby=${order}`
            : `/webtoon-genre/${encodeURIComponent(genres[0])}/page/${p}/?m_orderby=${order}`;
        return fetchCards(BASE + path);
    }

    if (genres.length > 0 || statusParam) {
        const params = ["s=", "post_type=wp-manga", `m_orderby=${order}`];
        for (const g of genres) params.push(`genre[]=${encodeURIComponent(g)}`);
        if (statusParam) params.push(`status[]=${encodeURIComponent(statusParam)}`);
        const prefix = p === 1 ? "/" : `/page/${p}/`;
        return fetchCards(`${BASE}${prefix}?${params.join("&")}`);
    }

    const path = p === 1 ? `/webtoon/?m_orderby=${order}` : `/webtoon/page/${p}/?m_orderby=${order}`;
    return fetchCards(BASE + path);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    const prefix = p === 1 ? "/" : `/page/${p}/`;
    return fetchCards(`${BASE}${prefix}?s=${encodeURIComponent(q)}&post_type=wp-manga`);
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "div.post-title h1, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "div.post-title h1, h1");
        titles = safeSelect(html, "div.post-title h1, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Webtoon";
    const covers = safeSelect(html, "div.summary_image img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "div.summary__content p, div.description-summary p");
    const summary = descs
        .map(d => (d.text || "").replace(/\s+/g, " ").trim())
        .filter(Boolean)
        .join("\n");

    const genreEls = safeSelect(html, "div.genres-content a");
    const seenG = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").trim();
        const k = t.toLowerCase();
        if (t && !seenG[k]) {
            seenG[k] = true;
            genres.push(t);
        }
    }

    const authorEls = safeSelect(html, "div.author-content a, div.artist-content a");
    const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

    const statusEls = safeSelect(html, "div.post-status div.summary-content");
    let status = null;
    for (const el of statusEls) {
        status = normalizeStatus(el.text);
        if (status) break;
    }

    return JSON.stringify({
        id: url,
        title: title || "Webtoon",
        coverURL: coverURL,
        author: authors.length > 0 ? authors.join(", ") : null,
        status: status,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const url = normalizeUrl(mangaId);
    let html = httpGet(url, HEADERS);
    let rows = safeSelect(html, "li.wp-manga-chapter");
    if (rows.length === 0) {
        html = webViewGet(url, 10, "li.wp-manga-chapter");
        rows = safeSelect(html, "li.wp-manga-chapter");
    }

    const seen = {};
    const chapters = [];
    for (const row of rows) {
        const links = safeSelect(row.html, "a");
        if (links.length === 0) continue;
        const href = normalizeUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;

        const title = (links[0].text || "").replace(/\s+/g, " ").trim() || "Chapter";
        const urlMatch = href.match(/chapter-(\d+(?:[-.]\d+)?)/i);
        const titleMatch = title.match(/(?:Chapter|Ch\.?|Ep\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
        const rawNum = urlMatch ? urlMatch[1].replace("-", ".") : (titleMatch ? titleMatch[1] : null);
        const num = rawNum ? parseFloat(rawNum) : 0;

        const dates = safeSelect(row.html, "span.chapter-release-date");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "Toonily",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }

    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractChapterPages(html) {
    const imgs = safeSelect(html, "div.reading-content img, img.wp-manga-chapter-img");
    const seen = {};
    const pages = [];
    let idx = 0;

    for (const img of imgs) {
        const src = pickSrc(img);
        if (!src || seen[src]) continue;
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
    const url = normalizeUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let pages = extractChapterPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "div.reading-content img, img.wp-manga-chapter-img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}