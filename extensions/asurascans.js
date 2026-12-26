const BASE = "https://asurascans.com";
const BLOCKED_GENRES = [
    "bookmark", "follow", "share", "discord", "reddit", "weekly", "monthly",
    "all", "resources", "search", "login", "register", "home", "series",
    "comics", "novels", "ebooks", "guilds", "users", "announcements"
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

function absUrl(u) {
    if (!u || typeof u !== "string") return null;
    const trimmed = u.trim();
    if (!trimmed) return null;
    if (trimmed.startsWith("//")) return "https:" + trimmed;
    if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
    return trimmed.startsWith("/") ? BASE + trimmed : BASE + "/" + trimmed;
}

function normalizeSiteUrl(u) {
    if (!u || typeof u !== "string") return BASE;
    const replaced = u
        .replace(/https?:\/\/(?:www\.)?asuracomic\.net/gi, BASE)
        .replace(/https?:\/\/(?:www\.)?asuratoon\.com/gi, BASE);
    const full = absUrl(replaced) || BASE;
    return full.split("#")[0].split("?")[0].replace(/\/+$/, "");
}

function slugifyFilter(value) {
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
        low.includes("patreon") ||
        low.includes("banner") ||
        low.includes("promo");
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

function isBadTitle(t) {
    if (!t || t.length < 2) return true;
    const low = t.toLowerCase();
    return /^[\d.\s★☆]+$/.test(t) ||
        /^\d+\s*chapters?$/i.test(t) ||
        /^(ongoing|completed|hiatus|dropped|bookmark|new|hot|read the novel)$/i.test(t) ||
        low.includes("rating") ||
        low.includes("review") ||
        /^chapter\s*\d+/i.test(t);
}

function extractTitle(html) {
    const titles = safeSelect(
        html,
        "div.series-title h1, div.title h1, h1.manga-title, h1.title, main h1, h1, span.title, h2"
    );
    for (const el of titles) {
        const t = (el.text || "").trim();
        if (!isBadTitle(t)) return t;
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
            "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror",
            "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life",
            "Sports", "Supernatural", "Thriller", "Martial Arts", "Murim",
            "Isekai", "Reincarnation", "Regression", "System", "Tower",
            "Dungeon", "Academy", "Magic", "Monsters", "Demons", "Villainess",
            "Ecchi", "Harem", "Shounen", "Seinen", "Tragedy", "Time Travel"
        ],
        themes: [],
        types: [],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Dropped"],
        sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function isSeriesHref(href) {
    if (!href) return false;
    const path = normalizeSiteUrl(href).replace(BASE, "");
    if (!path || path.includes("/chapter") || path.includes("/novel") || path.includes("/ebook")) {
        return false;
    }
    return /^\/(?:series|comics)\/[a-zA-Z0-9\-_]+$/.test(path);
}

function parseCards(html) {
    if (!html) return "[]";
    const links = safeSelect(html, "a[href*='/series/'], a[href*='/comics/']");
    const seen = {};
    const items = [];

    for (const el of links) {
        const href = el.attrs && el.attrs.href;
        if (!isSeriesHref(href)) continue;
        const id = normalizeSiteUrl(href);
        if (seen[id]) continue;

        const imgs = safeSelect(el.html, "img");
        let cover = null;
        for (const img of imgs) {
            cover = pickImageSrc(img.attrs);
            if (cover) break;
        }
        if (!cover) continue;

        let title = ((el.attrs && el.attrs.title) || "").trim();
        if (isBadTitle(title)) title = "";

        if (!title) {
            const spans = safeSelect(el.html, "h3, h4, h2, span.font-bold, span.text-sm.font-bold, div.title, p.font-bold");
            for (const sp of spans) {
                const t = (sp.text || "").trim();
                if (!isBadTitle(t)) {
                    title = t;
                    break;
                }
            }
        }
        if (!title && imgs.length > 0) {
            const alt = ((imgs[0].attrs && imgs[0].attrs.alt) || "").trim();
            if (!isBadTitle(alt)) title = alt;
        }
        if (!title) continue;

        seen[id] = true;
        items.push({
            id: id,
            title: title,
            coverURL: cover,
            status: extractStatus(el.text)
        });
    }
    return JSON.stringify(items);
}

function fetchAndParseCards(url) {
    const hdrs = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml"
    });
    let html = httpGet(url, hdrs);
    let parsed = parseCards(html);
    if (parsed === "[]") {
        html = webViewGet(url, 10, "a[href*='/series/'], a[href*='/comics/']");
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${p}&order=popular`);
    if (browse !== "[]") return browse;
    return fetchAndParseCards(`${BASE}/series?page=${p}&order=popular`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${p}&order=update`);
    if (browse !== "[]") return browse;
    return fetchAndParseCards(`${BASE}/series?page=${p}&order=update`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    let f = {};
    try { f = JSON.parse(filtersJSON || "{}"); } catch (_) { f = {}; }

    const orderMap = {
        "Popular": "popular",
        "Latest": "update",
        "Top Rated": "rating",
        "A-Z": "title"
    };
    let url = `${BASE}/browse/comics?page=${p}&order=${orderMap[f.sort] || "popular"}`;

    if (f.status && f.status !== "Any") {
        url += `&status=${encodeURIComponent(slugifyFilter(f.status))}`;
    }
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slugs = f.genres.map(slugifyFilter).filter(Boolean);
        if (slugs.length > 0) {
            url += `&genres=${encodeURIComponent(slugs.join(","))}`;
        }
    }

    const browse = fetchAndParseCards(url);
    if (browse !== "[]") return browse;
    return fetchAndParseCards(url.replace("/browse/comics?", "/browse?"));
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);

    const enc = encodeURIComponent(q);
    const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${p}&name=${enc}`);
    if (browse !== "[]") return browse;
    return fetchAndParseCards(`${BASE}/series?page=${p}&name=${enc}`);
}

function getMangaDetails(id) {
    const url = normalizeSiteUrl(id);
    const hdrs = JSON.stringify({ "Referer": BASE + "/" });
    let html = httpGet(url, hdrs);
    let title = extractTitle(html);

    if (!title) {
        html = webViewGet(url, 10, "h1, main img");
        title = extractTitle(html);
    }

    const covers = safeSelect(html, "img[src*='covers'], img[alt*='poster'], div.cover img, main img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickImageSrc(img.attrs);
        if (coverURL) break;
    }

    const descs = safeSelect(
        html,
        "span.font-medium.text-sm.text-\\[\\#A2A2A2\\], div.prose p, div.description, p.summary, main p"
    );
    const summary = descs
        .map(d => (d.text || "").trim())
        .filter(t => t.length > 15 && !/enable javascript|asura\+|subscribe/i.test(t))
        .slice(0, 3)
        .join("\n");

    const genreEls = safeSelect(
        html,
        "a[href*='genres='], a[href*='/genres/'], div.genres a, button[class*='bg-\\[#343434\\]']"
    );
    const genreSeen = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").trim();
        const key = t.toLowerCase();
        if (t.length > 1 && t.length < 28 && !BLOCKED_GENRES.includes(key) && !genreSeen[key]) {
            genreSeen[key] = true;
            genres.push(t);
        }
    }

    let author = null;
    let status = null;
    const metaBlocks = safeSelect(html, "div.grid div, dl div, main span, main p");
    for (const el of metaBlocks) {
        const txt = (el.text || "").replace(/\s+/g, " ").trim();
        if (!author && /^author\s*:?\s*(.+)$/i.test(txt)) {
            const val = txt.replace(/^author\s*:?\s*/i, "").trim();
            if (val && val !== "_" && val !== "-" && val.length < 80) author = val;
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
        artists: author ? [author] : [],
        status: status,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const url = normalizeSiteUrl(mangaId);
    const hdrs = JSON.stringify({ "Referer": BASE + "/" });
    const slugMatch = url.match(/\/(?:series|comics)\/([^\/?#]+)/);
    const slug = slugMatch ? slugMatch[1] : "";
    const slugRegex = slug ? new RegExp(`/(?:series|comics)/${escapeRegex(slug)}/chapter`, "i") : null;

    let html = httpGet(url, hdrs);
    let links = safeSelect(html, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']");

    if (links.length <= 5) {
        const wvHtml = webViewGet(url, 10, "a[href*='/chapter']");
        const wvLinks = safeSelect(wvHtml, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']");
        if (wvLinks.length > links.length) {
            html = wvHtml;
            links = wvLinks;
        }
    }

    const byNum = {};
    const seenFallback = {};
    const fallback = [];
    const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|last\s+week|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

    for (const el of links) {
        const rawHref = el.attrs && el.attrs.href;
        if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
        const href = normalizeSiteUrl(rawHref);
        if (!href || href.includes("/novel")) continue;
        if (slugRegex && !slugRegex.test(href)) continue;

        const rawText = (el.text || "").replace(/\s+/g, " ").trim();
        const dateMatch = rawText.match(dateRegex);
        const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

        const urlNum = href.match(/\/chapter[\/-](\d+(?:\.\d+)?)(?:$|[\/?#])/i);
        const textNum = cleanedText.match(/Chapter\s*(\d+(?:\.\d+)?)/i);
        const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1]) : NaN);

        const isGeneric = !cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText);
        const title = isGeneric
            ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
            : cleanedText;

        const entry = {
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "Asura Scans",
            uploadedAt: dateMatch ? dateMatch[0] : null
        };

        if (!isNaN(num)) {
            const key = String(num);
            const prev = byNum[key];
            if (!prev || (!prev.uploadedAt && entry.uploadedAt) || (prev.title === `Chapter ${num}` && entry.title !== prev.title)) {
                byNum[key] = entry;
            }
        } else if (!seenFallback[href]) {
            seenFallback[href] = true;
            fallback.push(entry);
        }
    }

    const chapters = Object.values(byNum).concat(fallback);
    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = normalizeSiteUrl(chapterId);
    const hdrs = JSON.stringify({ "Referer": BASE + "/" });
    const selector = "img[src*='asura-images/chapters'], img[alt*='chapter page'], main img[src*='cdn'], div.reader-area img, div#reader img";
    let html = httpGet(url, hdrs);
    let imgs = safeSelect(html, selector);
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = safeSelect(html, selector);
    }
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickImageSrc(img.attrs);
        if (!src || src.includes("cover") || src.includes("avatar") || src.includes("logo")) continue;
        pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}