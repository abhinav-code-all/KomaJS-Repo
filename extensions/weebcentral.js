const BASE = "https://weebcentral.com";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml"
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

function isNoiseImage(src, alt) {
    if (!src) return true;
    const low = src.toLowerCase();
    const lowAlt = String(alt || "").toLowerCase();
    return low.startsWith("data:") ||
        low.endsWith(".svg") ||
        low.includes("brand") ||
        low.includes("logo") ||
        low.includes("favicon") ||
        low.includes("avatar") ||
        low.includes("icon") ||
        lowAlt.includes("logo");
}

function pickImgSrc(img) {
    if (!img || !img.attrs) return null;
    const alt = img.attrs.alt || "";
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
    for (const c of candidates) {
        if (c && !isNoiseImage(c, alt)) return absUrl(c);
    }
    return null;
}

function normalizeStatus(raw) {
    if (!raw) return null;
    const low = String(raw).toLowerCase();
    if (low.includes("ongoing")) return "Ongoing";
    if (low.includes("complet")) return "Completed";
    if (low.includes("hiatus")) return "Hiatus";
    if (low.includes("cancel") || low.includes("drop")) return "Canceled";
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
            "Action", "Adventure", "Comedy", "Doujinshi", "Drama", "Ecchi",
            "Fantasy", "Harem", "Historical", "Horror", "Isekai", "Josei",
            "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological",
            "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen",
            "Slice of Life", "Smut", "Sports", "Supernatural", "Thriller",
            "Tragedy", "Yaoi", "Yuri"
        ],
        themes: [
            "Academy", "Demons", "Magic", "Monsters", "Murim",
            "Office Workers", "Regression", "Reincarnation", "School Life",
            "System", "Time Travel", "Tower/Dungeon"
        ],
        types: ["All", "Manga", "Manhwa", "Manhua", "OEL", "One-shot"],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Canceled"],
        sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
        supportsExcludeTags: true,
        supportsTagAutocomplete: false
    });
}

function parseCards(html) {
    if (!html) return "[]";
    const links = safeSelect(html, "a[href*='/series/']");
    const seen = {};
    const items = [];

    for (const el of links) {
        const rawHref = el.attrs && el.attrs.href;
        if (!rawHref) continue;
        const href = normalizeUrl(rawHref);
        if (!href || seen[href]) continue;

        const imgs = safeSelect(el.html, "img");
        let cover = null;
        let altTitle = "";
        for (const img of imgs) {
            cover = pickImgSrc(img);
            if (cover) {
                altTitle = (img.attrs && img.attrs.alt) || "";
                break;
            }
        }
        if (!cover) continue;

        const title = (altTitle || el.text || "").replace(/\s+cover$/i, "").replace(/\s+/g, " ").trim();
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
        html = webViewGet(url, 10, "a[href*='/series/']");
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/search/data?limit=24&offset=${(p - 1) * 24}&sort=Popularity&order=Descending`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/search/data?limit=24&offset=${(p - 1) * 24}&sort=Latest%20Updates&order=Descending`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON) || {};
    const offset = (p - 1) * 24;
    const sortMap = {
        "Popular": "Popularity",
        "Latest": "Latest Updates",
        "Top Rated": "Subscribers",
        "A-Z": "Alphabet"
    };
    const parts = [
        "limit=24",
        `offset=${offset}`,
        `sort=${encodeURIComponent(sortMap[f.sort] || "Popularity")}`,
        `order=${f.sort === "A-Z" ? "Ascending" : "Descending"}`
    ];

    if (f.status && f.status !== "Any") {
        const st = f.status === "Completed" ? "Complete" : f.status;
        parts.push(`included_status=${encodeURIComponent(st)}`);
    }
    const selType = Array.isArray(f.types)
        ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
        : (f.type && f.type !== "All" ? f.type : null);
    if (selType) {
        parts.push(`included_type=${encodeURIComponent(selType)}`);
    }

    const incTags = []
        .concat(splitTagInput(f.genres))
        .concat(splitTagInput(f.themes))
        .concat(splitTagInput(f.tags));
    for (const t of Array.from(new Set(incTags))) {
        parts.push(`included_tag=${encodeURIComponent(t)}`);
    }

    const excTags = []
        .concat(splitTagInput(f.excludedGenres))
        .concat(splitTagInput(f.excludedThemes))
        .concat(splitTagInput(f.excludeTags));
    for (const t of Array.from(new Set(excTags))) {
        parts.push(`excluded_tag=${encodeURIComponent(t)}`);
    }

    return fetchCards(`${BASE}/search/data?${parts.join("&")}`);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    return fetchCards(`${BASE}/search/data?limit=24&offset=${(p - 1) * 24}&text=${encodeURIComponent(q)}`);
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1");
        titles = safeSelect(html, "h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").trim() : "Manga";
    const allImgs = safeSelect(html, "section picture img, img[src*='compsci88'], img[src*='leanbox'], img[alt*='cover'], main img");
    let coverURL = null;
    for (const img of allImgs) {
        coverURL = pickImgSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "p.whitespace-pre-line, section p");
    const summary = descs
        .map(d => (d.text || "").trim())
        .filter(t => t.length > 10)
        .slice(0, 3)
        .join("\n");

    const genreEls = safeSelect(html, "a[href*='included_tag=']");
    const seenG = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").trim();
        const k = t.toLowerCase();
        if (t.length > 1 && t.length < 30 && !seenG[k]) {
            seenG[k] = true;
            genres.push(t);
        }
    }

    const authorEls = safeSelect(html, "a[href*='author=']");
    const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

    const statusEls = safeSelect(html, "a[href*='included_status=']");
    let status = null;
    for (const s of statusEls) {
        status = normalizeStatus(s.text);
        if (status) break;
    }

    return JSON.stringify({
        id: url,
        title: title || "Manga",
        coverURL: coverURL,
        author: authors.length > 0 ? authors.join(", ") : null,
        status: status,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const url = normalizeUrl(mangaId);
    const idMatch = url.match(/\/series\/([^\/?#]+)/);
    const listUrl = idMatch
        ? `${BASE}/series/${idMatch[1]}/full-chapter-list`
        : `${url.replace(/\/[^\/]+$/, "")}/full-chapter-list`;

    let html = httpGet(listUrl, HEADERS);
    let links = safeSelect(html, "a[href*='/chapters/']");
    if (links.length === 0) {
        html = webViewGet(listUrl, 10, "a[href*='/chapters/']");
        links = safeSelect(html, "a[href*='/chapters/']");
    }

    const seen = {};
    const chapters = [];
    for (const el of links) {
        const href = normalizeUrl(el.attrs && el.attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;

        const spans = safeSelect(el.html, "span.grow span, span");
        let rawTitle = "";
        for (const sp of spans) {
            const txt = (sp.text || "").trim();
            if (txt && !txt.includes("Last Read") && !/^\d{4}-\d{2}-\d{2}T/.test(txt)) {
                rawTitle = txt;
                break;
            }
        }
        if (!rawTitle) {
            rawTitle = (el.text || "")
                .replace(/Last Read/gi, "")
                .replace(/\d{4}-\d{2}-\d{2}T[\d:.]+Z?/g, "")
                .replace(/\s+/g, " ")
                .trim();
        }
        const title = rawTitle || "Chapter";
        const chMatch = title.match(/(?:Chapter|Ch\.?|Episode|Ep\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
        const times = safeSelect(el.html, "time");
        const uploadedAt = times.length > 0 ? ((times[0].attrs && times[0].attrs.datetime) || (times[0].text || "").trim() || null) : null;

        chapters.push({
            id: href,
            title: title,
            chapterNumber: chMatch ? parseFloat(chMatch[1]) : 0,
            scanlator: "WeebCentral",
            uploadedAt: uploadedAt
        });
    }

    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractChapterPages(html) {
    const imgs = safeSelect(html, "section img, main img, img");
    const seen = {};
    const pages = [];
    let idx = 0;

    for (const img of imgs) {
        const src = pickImgSrc(img);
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
    const base = normalizeUrl(chapterId);
    const url = `${base}/images?is_prev=False&current_page=1&reading_style=long_strip`;
    let html = httpGet(url, HEADERS);
    let pages = extractChapterPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}