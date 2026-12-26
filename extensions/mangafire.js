const BASE = "https://mangafire.to";
const DEFAULT_LANG = "en";

const GENRE_IDS = {
    "Action": "1",
    "Adventure": "78",
    "Avant Garde": "3",
    "Boys Love": "4",
    "Comedy": "5",
    "Demons": "77",
    "Drama": "6",
    "Ecchi": "7",
    "Fantasy": "79",
    "Girls Love": "9",
    "Gourmet": "10",
    "Harem": "11",
    "Horror": "530",
    "Isekai": "13",
    "Iyashikei": "531",
    "Magic": "539",
    "Mahou Shoujo": "533",
    "Martial Arts": "534",
    "Mecha": "19",
    "Reverse Harem": "25",
    "Romance": "26",
    "School": "73",
    "Sci-Fi": "28",
    "Seinen": "537",
    "Shoujo": "30",
    "Shounen": "31",
    "Slice of Life": "538",
    "Space": "33",
    "Sports": "34",
    "SuperPower": "75",
    "Supernatural": "76",
    "Suspense": "37",
    "Thriller": "38",
    "Vampire": "39"
};

const TYPE_MAP = {
    "Manga": "manga",
    "One-Shot": "one_shot",
    "Doujinshi": "doujinshi",
    "Novel": "novel",
    "Manhwa": "manhwa",
    "Manhua": "manhua"
};

const STATUS_MAP = {
    "Ongoing": "releasing",
    "Completed": "completed",
    "Hiatus": "on_hiatus",
    "Discontinued": "discontinued"
};

const SORT_MAP = {
    "Popular": "trending",
    "Latest": "recently_updated",
    "Top Rated": "scores",
    "Newest": "recently_added",
    "A-Z": "title_az"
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
    const trimmed = text.trim();
    if (!trimmed || (trimmed[0] !== "{" && trimmed[0] !== "[")) return null;
    try {
        return JSON.parse(trimmed);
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
    return full ? full.split("#")[0].replace(/\/+$/, "") : BASE;
}

function extractMangaId(url) {
    if (!url) return "";
    // New format: /title/<id>-<slug>
    const titleMatch = url.match(/\/title\/([a-zA-Z0-9]+)(?:-|$|\/|\?)/);
    if (titleMatch) return titleMatch[1];
    // Legacy format: /manga/<slug>.<id>
    const legacyMatch = url.match(/\/manga\/[^\/?#]+\.([a-zA-Z0-9]+)(?:$|\/|\?)/);
    if (legacyMatch) return legacyMatch[1];
    return "";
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
        low.includes("placeholder") ||
        low.includes("banner");
}

function pickImageSrc(attrs) {
    if (!attrs) return null;
    const candidates = [
        attrs.src,
        attrs["data-src"],
        attrs["data-lazy-src"],
        attrs["data-original"]
    ];
    if (attrs.srcset) {
        const first = String(attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
        if (first) candidates.push(first);
    }
    for (const c of candidates) {
        if (c && !isNoiseImage(c)) return absUrl(c);
    }
    return null;
}

function normalizeStatus(raw) {
    if (!raw) return null;
    const low = String(raw).toLowerCase();
    if (low.includes("releas") || low.includes("ongoing")) return "Ongoing";
    if (low.includes("complet")) return "Completed";
    if (low.includes("hiatus")) return "Hiatus";
    if (low.includes("discontinu") || low.includes("drop")) return "Discontinued";
    return null;
}

function getFilterSchema() {
    return JSON.stringify({
        genres: Object.keys(GENRE_IDS),
        themes: [],
        types: ["All", "Manga", "Manhwa", "Manhua", "One-Shot", "Doujinshi", "Novel"],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Discontinued"],
        sorts: ["Popular", "Latest", "Top Rated", "Newest", "A-Z"],
        supportsExcludeTags: true,
        supportsTagAutocomplete: false
    });
}

function isSeriesHref(href) {
    if (!href) return false;
    const path = normalizeUrl(href).replace(BASE, "");
    return /^\/(?:title|manga)\/[^\/?#]+$/.test(path);
}

function parseCards(html) {
    if (!html) return "[]";
    const cards = safeSelect(html, "div.original.card-lg div.unit, div.unit, div.manga-card, article");
    const seen = {};
    const items = [];

    for (const card of cards) {
        const links = safeSelect(card.html, "a[href*='/title/'], a[href*='/manga/']");
        let href = null;
        let title = "";
        for (const a of links) {
            const h = a.attrs && a.attrs.href;
            if (!isSeriesHref(h)) continue;
            if (!href) href = h;
            const t = ((a.attrs && a.attrs.title) || a.text || "").trim();
            if (t && t.length > 1 && !/^ch\.?\s*\d+/i.test(t) && !/^vol\.?\s*\d+/i.test(t)) {
                title = t;
            }
        }
        if (!href) continue;
        const id = normalizeUrl(href);
        if (seen[id]) continue;

        const imgs = safeSelect(card.html, "img");
        let cover = null;
        for (const img of imgs) {
            cover = pickImageSrc(img.attrs);
            if (cover) {
                if (!title && img.attrs && img.attrs.alt) title = img.attrs.alt.trim();
                break;
            }
        }
        if (!title || !cover) continue;

        seen[id] = true;
        items.push({
            id: id,
            title: title,
            coverURL: cover,
            status: normalizeStatus(card.text)
        });
    }

    // Fallback: direct link scan if card container classes changed
    if (items.length === 0) {
        const links = safeSelect(html, "a[href*='/title/'], a[href*='/manga/']");
        for (const el of links) {
            const href = el.attrs && el.attrs.href;
            if (!isSeriesHref(href)) continue;
            const id = normalizeUrl(href);
            if (seen[id]) continue;
            const imgs = safeSelect(el.html, "img");
            let cover = null;
            for (const img of imgs) {
                cover = pickImageSrc(img.attrs);
                if (cover) break;
            }
            if (!cover) continue;
            const title = (
                (el.attrs && el.attrs.title) ||
                (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) ||
                el.text || ""
            ).trim();
            if (!title || title.length < 2) continue;
            seen[id] = true;
            items.push({ id: id, title: title, coverURL: cover, status: null });
        }
    }

    return JSON.stringify(items);
}

function fetchCards(url) {
    const hdrs = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml"
    });
    let html = httpGet(url, hdrs);
    let parsed = parseCards(html);
    if (parsed === "[]") {
        html = webViewGet(url, 10, "a[href*='/title/'], a[href*='/manga/']");
        parsed = parseCards(html);
    }
    return parsed;
}

function buildFilterUrl(params) {
    const parts = [];
    if (params.keyword) parts.push("keyword=" + encodeURIComponent(params.keyword));
    if (params.sort) parts.push("sort=" + encodeURIComponent(params.sort));
    if (params.type) parts.push("type[]=" + encodeURIComponent(params.type));
    if (params.status) parts.push("status[]=" + encodeURIComponent(params.status));
    if (Array.isArray(params.genres)) {
        for (const g of params.genres) parts.push("genre[]=" + encodeURIComponent(g));
    }
    parts.push("language[]=" + DEFAULT_LANG);
    parts.push("page=" + Math.max(1, parseInt(params.page, 10) || 1));
    return `${BASE}/filter?${parts.join("&")}`;
}

function getPopular(page) {
    return fetchCards(buildFilterUrl({ sort: "trending", page: page }));
}

function getLatest(page) {
    return fetchCards(buildFilterUrl({ sort: "recently_updated", page: page }));
}

function search(query, page) {
    const q = String(query || "").trim();
    if (!q) return getPopular(page);
    return fetchCards(buildFilterUrl({ keyword: q, sort: "most_relevance", page: page }));
}

function getFiltered(filtersJSON, page) {
    const f = safeJSON(filtersJSON) || {};
    const genreParams = [];

    if (Array.isArray(f.genres)) {
        for (const name of f.genres) {
            const id = GENRE_IDS[name];
            if (id) genreParams.push(id);
        }
    }
    if (Array.isArray(f.excludeTags)) {
        for (const name of f.excludeTags) {
            const id = GENRE_IDS[name];
            if (id) genreParams.push("-" + id);
        }
    }

    return fetchCards(buildFilterUrl({
        sort: SORT_MAP[f.sort] || "trending",
        type: (f.type && f.type !== "All") ? TYPE_MAP[f.type] : null,
        status: (f.status && f.status !== "Any") ? STATUS_MAP[f.status] : null,
        genres: genreParams,
        page: page
    }));
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    const mangaId = extractMangaId(url);
    const hdrs = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

    // 1. Try JSON API first if available
    if (mangaId) {
        const apiJson = safeJSON(httpGet(`${BASE}/api/titles/${mangaId}`, hdrs));
        const d = apiJson && apiJson.data;
        if (d && d.title) {
            const genres = Array.isArray(d.genres)
                ? d.genres.map(g => (typeof g === "string" ? g : g.title || g.name || "")).filter(Boolean)
                : [];
            const authors = Array.isArray(d.authors)
                ? d.authors.map(a => (typeof a === "string" ? a : a.title || a.name || "")).filter(Boolean)
                : [];
            const summary = (d.synopsis || d.description || "")
                .replace(/<[^>]+>/g, " ")
                .replace(/\s+/g, " ")
                .trim();
            return JSON.stringify({
                id: url,
                title: String(d.title).trim(),
                coverURL: absUrl((d.poster && (d.poster.large || d.poster.medium)) || d.cover),
                author: authors.length > 0 ? authors.join(", ") : null,
                status: normalizeStatus(d.status),
                summary: summary,
                genres: Array.from(new Set(genres))
            });
        }
    }

    // 2. HTML + WebView fallback
    let html = httpGet(url, hdrs);
    let titles = safeSelect(html, "h1[itemprop='name'], div.info h1, main h1, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1");
        titles = safeSelect(html, "h1[itemprop='name'], div.info h1, main h1, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").trim() : "Manga";
    const imgs = safeSelect(html, "div.poster img, img[itemprop='image'], main img");
    let coverURL = null;
    for (const img of imgs) {
        coverURL = pickImageSrc(img.attrs);
        if (coverURL) break;
    }

    const descEls = safeSelect(html, "div.description, div#synopsis, div.synopsis, p[itemprop='description']");
    const summary = descEls
        .map(el => (el.text || "").replace(/\s+/g, " ").trim())
        .filter(t => t.length > 10)
        .slice(0, 3)
        .join("\n");

    const authorEls = safeSelect(html, "a[href*='/author/'], span[itemprop='author']");
    const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

    const genreEls = safeSelect(html, "a[href*='/genre/'], a[href*='genre[]=']");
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

    const statusEls = safeSelect(html, "div.info p, div.meta span, div.meta div");
    let status = null;
    for (const el of statusEls) {
        status = normalizeStatus(el.text);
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
    const id = extractMangaId(url);
    const hdrs = JSON.stringify({ "Referer": url, "Accept": "application/json,text/html" });

    // 1. Try MangaFire JSON chapters API first
    if (id) {
        const chapters = [];
        const seen = {};
        for (let page = 1; page <= 20; page++) {
            const apiUrl = `${BASE}/api/titles/${id}/chapters?language=${DEFAULT_LANG}&sort=number&order=desc&limit=200&page=${page}`;
            const json = safeJSON(httpGet(apiUrl, hdrs));
            const list = json && json.data && (Array.isArray(json.data.items) ? json.data.items : Array.isArray(json.data) ? json.data : null);
            if (!list || list.length === 0) break;

            for (const ch of list) {
                const num = parseFloat(ch.number);
                const chId = ch.id ? `${BASE}/api/chapters/${ch.id}` : absUrl(ch.url);
                if (!chId || seen[chId]) continue;
                seen[chId] = true;
                const label = ch.title ? `Chapter ${ch.number}: ${ch.title}` : `Chapter ${ch.number}`;
                chapters.push({
                    id: chId,
                    title: label.trim(),
                    chapterNumber: isNaN(num) ? 0 : num,
                    scanlator: ch.group || "MangaFire",
                    uploadedAt: ch.created_at || ch.updated_at || null
                });
            }
            if (list.length < 200) break;
        }
        if (chapters.length > 0) {
            chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
            return JSON.stringify(chapters);
        }
    }

    // 2. HTML + WebView fallback for chapter links
    let html = httpGet(url, hdrs);
    let links = safeSelect(html, "ul.scroll-sm li.item a, div.list-body a[href*='/read/'], a[href*='/chapter-']");
    if (links.length === 0) {
        html = webViewGet(url, 10, "a[href*='/read/'], a[href*='/chapter-']");
        links = safeSelect(html, "ul.scroll-sm li.item a, div.list-body a[href*='/read/'], a[href*='/chapter-']");
    }

    const byKey = {};
    for (const el of links) {
        const href = absUrl(el.attrs && el.attrs.href);
        if (!href) continue;
        // Prefer English chapters if language segment exists in URL
        if (/\/read\/[^\/]+\/(?!en\/)[a-z]{2}(?:-[a-z]{2})?\//i.test(href)) continue;

        const numAttr = el.attrs && el.attrs["data-number"];
        const urlNum = href.match(/chapter-(\d+(?:\.\d+)?)/i);
        const text = (el.text || "").replace(/\s+/g, " ").trim();
        const textNum = text.match(/(?:Ch\.?|Chapter)\s*(\d+(?:\.\d+)?)/i);
        const num = numAttr ? parseFloat(numAttr)
            : urlNum ? parseFloat(urlNum[1])
            : textNum ? parseFloat(textNum[1]) : NaN;

        const key = isNaN(num) ? href : String(num);
        if (byKey[key]) continue;

        const dateMatch = text.match(/((?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4}|\d+\s+(?:min|hour|day|week|month|year)s?\s+ago)/i);
        const cleanTitle = text.replace(dateMatch ? dateMatch[0] : "", "").trim();

        byKey[key] = {
            id: href,
            title: cleanTitle || (isNaN(num) ? "Chapter" : `Chapter ${num}`),
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "MangaFire",
            uploadedAt: dateMatch ? dateMatch[0] : null
        };
    }

    const chapters = Object.values(byKey);
    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractReaderPages(html) {
    const imgs = safeSelect(html, "div.pages img, div#pages img, div.page img, main img");
    const seen = {};
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickImageSrc(img.attrs);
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
    const url = absUrl(chapterId);
    if (!url) return "[]";
    const hdrs = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

    // 1. Direct JSON chapter pages if chapterId came from /api/chapters/<id>
    if (url.includes("/api/chapters/")) {
        const json = safeJSON(httpGet(url, hdrs));
        const rawPages = json && json.data && Array.isArray(json.data.pages) ? json.data.pages : [];
        const pages = [];
        for (let i = 0; i < rawPages.length; i++) {
            const p = rawPages[i];
            const imgUrl = absUrl(typeof p === "string" ? p : (p.url || p.src || p.image));
            if (imgUrl) {
                pages.push({
                    index: pages.length,
                    imageURL: imgUrl,
                    headers: { "Referer": BASE + "/" }
                });
            }
        }
        if (pages.length > 0) return JSON.stringify(pages);
    }

    // 2. WebView reader DOM fallback
    let html = httpGet(url, hdrs);
    let pages = extractReaderPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 12, "div.pages img, div#pages img, div.page img, main img");
        pages = extractReaderPages(html);
    }
    return JSON.stringify(pages);
}