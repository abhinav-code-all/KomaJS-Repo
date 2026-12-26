// @id org.vortexscans.en
// @name Vortex Scans
// @version 1.0.1
// @language en
// @baseURL https://vortexscans.org
// @iconURL https://vortexscans.org/favicon.ico
// @nsfw false

const BASE = "https://vortexscans.org";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml"
});
const BLOCKED_GENRES = [
    "home", "browse", "series", "comics", "bookmarks", "discord", "login",
    "register", "search", "all", "latest", "popular", "genres"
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

function escapeRegex(str) {
    return String(str || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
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
        low.includes("discord") ||
        low.includes("banner") ||
        low.includes("promo");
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

function extractStatus(text) {
    if (!text) return null;
    const m = String(text).match(/\b(ongoing|completed|hiatus|dropped|season\s*end)\b/i);
    if (!m) return null;
    const raw = m[1].toLowerCase();
    if (raw.startsWith("season")) return "Hiatus";
    return raw.charAt(0).toUpperCase() + raw.slice(1);
}

function getFilterSchema() {
    return JSON.stringify({
        genres: [
            "Action", "Adventure", "Comedy", "Drama", "Fantasy",
            "Martial Arts", "Mystery", "Romance", "Sci-Fi", "Supernatural"
        ],
        themes: [],
        types: ["All", "Manhwa", "Manhua", "Manga"],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
        sorts: ["Popular", "Latest", "Top Rated"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function isSeriesHref(href) {
    if (!href) return false;
    const path = normalizeUrl(href).replace(BASE, "");
    return /^\/series\/[a-zA-Z0-9\-_]+$/.test(path) && !path.includes("/chapter");
}

function parseCards(html) {
    if (!html) return "[]";
    const items = [];
    const seen = {};
    const links = safeSelect(html, "a[href*='/series/'], div.bsx a, article a");

    for (const el of links) {
        const rawHref = (el.attrs && el.attrs.href) || "";
        if (!isSeriesHref(rawHref)) continue;
        const href = normalizeUrl(rawHref);
        if (!href || seen[href]) continue;

        const imgs = safeSelect(el.html, "img");
        let cover = null;
        let altTitle = "";
        for (const img of imgs) {
            cover = pickSrc(img);
            if (cover) {
                altTitle = (img.attrs && img.attrs.alt) || "";
                break;
            }
        }
        if (!cover) continue;

        let title = ((el.attrs && el.attrs.title) || "").trim();
        if (!title) {
            const ts = safeSelect(el.html, "h3, h4, h2, div.tt, span.title, span");
            for (const t of ts) {
                const s = (t.text || "").replace(/\s+/g, " ").trim();
                if (s && s.length > 1 && !/^ch(?:apter)?\.?\s*\d+/i.test(s) && !/^[\d.\s★☆]+$/.test(s)) {
                    title = s;
                    break;
                }
            }
        }
        if (!title) title = altTitle.trim();
        if (!title) continue;

        seen[href] = true;
        items.push({
            id: href,
            title: title,
            coverURL: cover,
            status: extractStatus(el.text)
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
    return fetchCards(`${BASE}/series?order=popular&page=${p}`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/series?order=update&page=${p}`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON) || {};
    const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating" };
    let url = `${BASE}/series?order=${orderMap[f.sort] || "popular"}&page=${p}`;

    if (f.status && f.status !== "Any") {
        url += `&status=${encodeURIComponent(slugify(f.status))}`;
    }
    const selType = Array.isArray(f.types)
        ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
        : (f.type && f.type !== "All" ? f.type : null);
    if (selType) {
        url += `&type=${encodeURIComponent(slugify(selType))}`;
    }
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slugs = f.genres.map(slugify).filter(Boolean);
        if (slugs.length > 0) {
            url += `&genre=${encodeURIComponent(slugs.join(","))}`;
        }
    }
    return fetchCards(url);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    return fetchCards(`${BASE}/series?search=${encodeURIComponent(q)}&page=${p}`);
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "h1.entry-title, div.infox h1, main h1, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1");
        titles = safeSelect(html, "h1.entry-title, div.infox h1, main h1, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Series";
    const covers = safeSelect(html, "div.thumb img, img[alt*='cover'], main img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "div.entry-content p, div[class*='description'] p, main p");
    const summary = descs
        .map(d => (d.text || "").replace(/\s+/g, " ").trim())
        .filter(t => t.length > 15)
        .slice(0, 3)
        .join("\n");

    const genreEls = safeSelect(html, "div.mgen a, a[href*='genre='], a[href*='/genre/']");
    const seenG = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").trim();
        const k = t.toLowerCase();
        if (t.length > 1 && t.length < 30 && !BLOCKED_GENRES.includes(k) && !seenG[k]) {
            seenG[k] = true;
            genres.push(t);
        }
    }

    let author = null;
    let status = null;
    const metaBlocks = safeSelect(html, "div.fmed, div.imptdt, div.tsinfo div, main span, main p");
    for (const el of metaBlocks) {
        const txt = (el.text || "").replace(/\s+/g, " ").trim();
        if (!author && /^(?:author|artist)\s*:?\s*(.+)$/i.test(txt)) {
            const val = txt.replace(/^(?:author|artist)\s*:?\s*/i, "").trim();
            if (val && val !== "-" && val !== "_" && val.length < 80) author = val;
        }
        if (!status && /^status\s*:?\s*(.+)$/i.test(txt)) {
            status = extractStatus(txt);
        }
        if (author && status) break;
    }

    return JSON.stringify({
        id: url,
        title: title || "Series",
        coverURL: coverURL,
        author: author,
        status: status,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const url = normalizeUrl(mangaId);
    const slugMatch = url.match(/\/series\/([^\/?#]+)/);
    const slug = slugMatch ? slugMatch[1] : "";
    const slugRegex = slug ? new RegExp(`/series/${escapeRegex(slug)}/`, "i") : null;

    let html = httpGet(url, HEADERS);
    const selector = slug
        ? `div#chapterlist li, a[href*='/series/${slug}/'], a[href*='/chapter']`
        : "div#chapterlist li, a[href*='/chapter']";
    let rows = safeSelect(html, selector);
    if (rows.length === 0) {
        html = webViewGet(url, 10, selector);
        rows = safeSelect(html, selector);
    }

    const byNum = {};
    const seenFallback = {};
    const fallback = [];
    const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

    for (const row of rows) {
        let links = safeSelect(row.html, "a");
        if (links.length === 0 && row.attrs && row.attrs.href) links = [row];
        if (links.length === 0) continue;

        const rawHref = links[0].attrs && links[0].attrs.href;
        if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
        const href = normalizeUrl(rawHref);
        if (!href) continue;

        const isValid = (slugRegex && slugRegex.test(href)) || href.includes("/chapter");
        if (!isValid) continue;

        const dates = safeSelect(row.html, "span.chapterdate, time");
        let uploadedAt = dates.length > 0 ? (dates[0].text || "").trim() : null;

        const rawText = (links[0].text || "").replace(/\s+/g, " ").trim();
        const dateMatch = rawText.match(dateRegex);
        if (!uploadedAt && dateMatch) uploadedAt = dateMatch[0];
        const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

        const urlNum = href.match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
        const textNum = cleanedText.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i);
        const rawNum = urlNum ? urlNum[1].replace("-", ".") : (textNum ? textNum[1] : null);
        const num = rawNum ? parseFloat(rawNum) : NaN;

        const title = (!cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText))
            ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
            : cleanedText;

        const entry = {
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "Vortex Scans",
            uploadedAt: uploadedAt || null
        };

        if (!isNaN(num)) {
            const key = String(num);
            const prev = byNum[key];
            if (!prev || (!prev.uploadedAt && entry.uploadedAt)) byNum[key] = entry;
        } else if (!seenFallback[href]) {
            seenFallback[href] = true;
            fallback.push(entry);
        }
    }

    const chapters = Object.values(byNum).concat(fallback);
    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractChapterPages(html) {
    const imgs = safeSelect(html, "div#readerarea img, main img");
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
    const url = normalizeUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let pages = extractChapterPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "div#readerarea img, main img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}