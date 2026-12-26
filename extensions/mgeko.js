// @id org.mgeko.en
// @name Mgeko
// @version 1.0.1
// @language en
// @baseURL https://www.mgeko.cc
// @iconURL https://www.mgeko.cc/favicon.ico
// @nsfw false

const BASE = "https://www.mgeko.cc";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml"
});
const BLOCKED_GENRES = [
    "home", "browse", "genres", "all", "latest", "popular", "search",
    "login", "register", "bookmark", "bookmarks", "comics", "manga"
];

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
    try { return JSON.parse(text); } catch (_) { return fallback; }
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

function isNoiseImage(src) {
    if (!src) return true;
    const low = src.toLowerCase();
    return low.startsWith("data:") ||
        low.endsWith(".svg") ||
        low.includes("logo") ||
        low.includes("favicon") ||
        low.includes("avatar") ||
        low.includes("icon") ||
        low.includes("banner") ||
        low.includes("discord") ||
        low.includes("placeholder");
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const c = [
        img.attrs["data-src"],
        img.attrs["data-lazy-src"],
        img.attrs["data-original"],
        img.attrs.src
    ];
    if (img.attrs.srcset) {
        const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
        if (first) c.push(first);
    }
    for (const x of c) {
        if (x && !isNoiseImage(x)) return absUrl(x);
    }
    return null;
}

function normalizeStatus(raw) {
    if (!raw) return null;
    const low = String(raw).toLowerCase();
    if (low.includes("ongoing")) return "Ongoing";
    if (low.includes("complet")) return "Completed";
    if (low.includes("hiatus")) return "Hiatus";
    return null;
}

function splitTagInput(val) {
    if (Array.isArray(val)) return val.map(v => String(v || "").trim()).filter(Boolean);
    if (typeof val === "string" && val.trim()) {
        return val.split(",").map(s => s.trim()).filter(Boolean);
    }
    return [];
}

function getFilterSchema() {
    return JSON.stringify({
        genres: [
            "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Harem",
            "Historical", "Horror", "Martial Arts", "Mature", "Mystery",
            "Psychological", "Romance", "Sci-Fi", "Slice of Life", "Sports",
            "Supernatural"
        ],
        themes: [],
        types: [],
        statuses: ["Any", "Ongoing", "Completed"],
        sorts: ["Popular", "Latest", "Top Rated"],
        supportsExcludeTags: true,
        supportsTagAutocomplete: false
    });
}

function parseCards(html) {
    if (!html) return "[]";
    const items = [];
    const seen = {};
    const cards = safeSelect(html, "li.novel-item, div.manga-item, article");

    for (const c of cards) {
        const links = safeSelect(c.html, "a[href*='/manga/']");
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

        const titleEl = safeSelect(c.html, "h4.novel-title, h3, h4");
        const linkTitle = (links[0].attrs && links[0].attrs.title) || "";
        const title = ((titleEl.length > 0 ? titleEl[0].text : linkTitle || altTitle) || "").replace(/\s+/g, " ").trim();
        if (!title) continue;

        seen[href] = true;
        items.push({ id: href, title: title, coverURL: cover, status: null });
    }
    return JSON.stringify(items);
}

function fetchCards(url) {
    let html = httpGet(url, HEADERS);
    let parsed = parseCards(html);
    if (parsed === "[]") {
        html = webViewGet(url, 10, "li.novel-item, div.manga-item, a[href*='/manga/']");
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/browse-comics/?results=${p}&filter=Views`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/browse-comics/?results=${p}&filter=Updated`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON, {});
    const sortMap = { "Popular": "Views", "Latest": "Updated", "Top Rated": "Rating" };
    let url = `${BASE}/browse-comics/?results=${p}&filter=${sortMap[f.sort] || "Views"}`;

    if (f.status && f.status !== "Any") {
        url += `&status=${encodeURIComponent(f.status)}`;
    }
    const inc = splitTagInput(f.genres);
    if (inc.length > 0) {
        url += `&genre_included=${encodeURIComponent(inc.join(","))}`;
    }
    const exc = Array.from(new Set(splitTagInput(f.excludedGenres).concat(splitTagInput(f.excludeTags))));
    if (exc.length > 0) {
        url += `&genre_excluded=${encodeURIComponent(exc.join(","))}`;
    }
    return fetchCards(url);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    return fetchCards(`${BASE}/search/?search=${encodeURIComponent(q)}&page=${p}`);
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "h1.novel-title, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1.novel-title, h1");
        titles = safeSelect(html, "h1.novel-title, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Series";
    const covers = safeSelect(html, "div.fixed-img img, figure.cover img, main img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "p.description, div.summary .content");
    const summary = descs.map(d => (d.text || "").replace(/\s+/g, " ").trim()).filter(Boolean).join("\n");

    const genreEls = safeSelect(html, "div.categories a, a[href*='genre_included='], a[href*='/genre/']");
    const seenG = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").trim();
        const k = t.toLowerCase();
        if (t.length > 1 && t.length < 32 && !BLOCKED_GENRES.includes(k) && !seenG[k]) {
            seenG[k] = true;
            genres.push(t);
        }
    }

    const authorEls = safeSelect(html, "div.author a, span[itemprop='author'], a[href*='author']");
    const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(t => t && t.toLowerCase() !== "updating")));

    const statusEls = safeSelect(html, "div.header-stats strong, span.status, strong.ongoing, strong.completed");
    let status = null;
    for (const s of statusEls) {
        status = normalizeStatus(s.text);
        if (status) break;
    }

    return JSON.stringify({
        id: url,
        title: title || "Series",
        coverURL: coverURL,
        author: authors.length > 0 ? authors.join(", ") : null,
        status: status,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const base = normalizeUrl(mangaId);
    const url = base.endsWith("/all-chapters") ? `${base}/` : `${base}/all-chapters/`;
    let html = httpGet(url, HEADERS);
    let rows = safeSelect(html, "ul.chapter-list li");
    if (rows.length === 0) {
        html = httpGet(base, HEADERS);
        rows = safeSelect(html, "ul.chapter-list li");
    }
    if (rows.length === 0) {
        html = webViewGet(url, 10, "ul.chapter-list li");
        rows = safeSelect(html, "ul.chapter-list li");
    }

    const seen = {};
    const chapters = [];
    for (const row of rows) {
        const links = safeSelect(row.html, "a");
        if (links.length === 0) continue;
        const href = normalizeUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;

        const titleEl = safeSelect(row.html, "strong.chapter-title, span.chapter-title");
        const title = ((titleEl.length > 0 ? titleEl[0].text : links[0].text) || "").replace(/\s+/g, " ").trim() || "Chapter";
        const urlNum = href.match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
        const textNum = title.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
        const rawNum = urlNum ? urlNum[1].replace("-", ".") : (textNum ? textNum[1] : null);
        const num = rawNum ? parseFloat(rawNum) : 0;

        const dates = safeSelect(row.html, "time.chapter-update, time");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "Mgeko",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }

    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractChapterPages(html) {
    const imgs = safeSelect(html, "div#chapter-reader img, section.page-in img");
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
        html = webViewGet(url, 10, "div#chapter-reader img, section.page-in img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}