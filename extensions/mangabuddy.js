const BASE = "https://mangabuddy.com";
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
        low.includes("icon") ||
        low.includes("placeholder") ||
        low.includes("banner") ||
        low.includes("discord");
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
    for (const c of candidates) {
        if (c && !isNoiseImage(c)) return absUrl(c);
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
        themes: [],
        types: [],
        statuses: ["Any", "Ongoing", "Completed"],
        sorts: ["Popular", "Latest", "Top Rated"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function parseCards(html) {
    if (!html) return "[]";

    // 1. Handle JSON responses if returned by an API endpoint
    const parsed = safeJSON(html);
    if (parsed) {
        const rawList = Array.isArray(parsed)
            ? parsed
            : (parsed.data || parsed.items || parsed.results || (parsed.result && parsed.result.items) || []);
        if (Array.isArray(rawList) && rawList.length > 0) {
            const seenJson = {};
            const out = [];
            for (const m of rawList) {
                if (!m || typeof m !== "object") continue;
                const slug = m.slug || m.hash_id || m.id || "";
                const title = String(m.title || m.name || "").trim();
                if (!slug || !title) continue;
                const id = String(slug).startsWith("http") ? normalizeUrl(slug) : `${BASE}/${String(slug).replace(/^\/+/, "")}`;
                if (seenJson[id]) continue;
                seenJson[id] = true;

                const rawCover = m.cover || m.cover_url || m.poster || null;
                let coverURL = null;
                if (typeof rawCover === "string" && !isNoiseImage(rawCover)) {
                    coverURL = absUrl(rawCover);
                } else if (rawCover && typeof rawCover === "object") {
                    const picked = rawCover.large || rawCover.medium || rawCover.small || rawCover.url || null;
                    if (picked && !isNoiseImage(picked)) coverURL = absUrl(picked);
                }
                out.push({
                    id: id,
                    title: title,
                    coverURL: coverURL,
                    status: normalizeStatus(m.status)
                });
            }
            if (out.length > 0) return JSON.stringify(out);
        }
    }

    // 2. HTML card parsing
    const items = [];
    const seen = {};
    const blocked = [
        "/auth/", "/genres/", "/popular", "/latest", "/search", "/history",
        "/bookmark", "/home", "/top-", "/top/", "/status/", "/authors/", "/novel"
    ];
    const cards = safeSelect(html, "div.book-item, div.latest-item, div.comic-item, div.item");

    for (const c of cards) {
        const links = safeSelect(c.html, "div.title a, h3 a, a");
        if (links.length === 0) continue;
        const rawHref = (links[0].attrs && links[0].attrs.href) || "";
        const href = normalizeUrl(rawHref);
        const path = href.replace(BASE, "");
        if (!path || path === "/" || path.includes("/chapter") || blocked.some(b => path.startsWith(b))) continue;
        if (seen[href]) continue;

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
        const title = (linkAttrs.title || links[0].text || altTitle || "").replace(/\s+/g, " ").trim();
        if (!title || !cover) continue;

        seen[href] = true;
        items.push({ id: href, title: title, coverURL: cover, status: null });
    }

    // 3. Fallback for root-level /<slug> card templates
    if (items.length === 0) {
        const allLinks = safeSelect(html, "a[href^='/']");
        for (const el of allLinks) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            const cleanPath = rawHref.split("?")[0].split("#")[0];
            if (!cleanPath || cleanPath === "/" || cleanPath.includes("/chapter")) continue;
            if (blocked.some(b => cleanPath.startsWith(b))) continue;
            if (!/^\/[a-zA-Z0-9\-_]+\/?$/.test(cleanPath)) continue;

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

            const href = normalizeUrl(cleanPath);
            if (seen[href]) continue;
            const title = ((el.attrs && el.attrs.title) || altTitle || el.text || "").replace(/\s+/g, " ").trim();
            if (!title) continue;

            seen[href] = true;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }
    }

    return JSON.stringify(items);
}

function fetchAndParse(url) {
    let html = httpGet(url, HEADERS);
    let parsed = parseCards(html);
    if (parsed === "[]") {
        html = webViewGet(url, 10, "div.book-item, div.latest-item, a[href^='/'] img");
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const main = fetchAndParse(`${BASE}/status/all?sort=views&page=${p}`);
    if (main !== "[]") return main;
    return fetchAndParse(`${BASE}/popular?page=${p}`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const main = fetchAndParse(`${BASE}/status/all?sort=updated_at&page=${p}`);
    if (main !== "[]") return main;
    return fetchAndParse(`${BASE}/latest?page=${p}`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON) || {};
    const sortMap = { "Popular": "views", "Latest": "updated_at", "Top Rated": "rating" };
    const sort = sortMap[f.sort] || "views";

    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slug = slugify(f.genres[0]);
        if (slug) {
            return fetchAndParse(`${BASE}/genres/${encodeURIComponent(slug)}?sort=${sort}&page=${p}`);
        }
    }

    const statusSlug = (f.status && f.status !== "Any") ? slugify(f.status) : "all";
    return fetchAndParse(`${BASE}/status/${encodeURIComponent(statusSlug)}?sort=${sort}&page=${p}`);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    return fetchAndParse(`${BASE}/search?q=${encodeURIComponent(q)}&page=${p}`);
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "div.name.box h1, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "div.name.box h1, h1");
        titles = safeSelect(html, "div.name.box h1, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Manga";
    const covers = safeSelect(html, "div.img-cover img, main img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "div.section-body.summary p, p.content");
    const summary = descs.map(d => (d.text || "").replace(/\s+/g, " ").trim()).filter(Boolean).join("\n");

    const genreEls = safeSelect(html, "div.meta-data a[href*='/genres/'], a[href*='/genres/']");
    const seenG = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").replace(/,$/, "").trim();
        const k = t.toLowerCase();
        if (t.length > 1 && t.length < 32 && !seenG[k]) {
            seenG[k] = true;
            genres.push(t);
        }
    }

    const authorEls = safeSelect(html, "div.meta-data a[href*='/authors/'], a[href*='/authors/']");
    const authors = Array.from(new Set(authorEls.map(a => (a.text || "").replace(/,$/, "").trim()).filter(Boolean)));

    const statusEls = safeSelect(html, "div.meta-data a[href*='/status/'], a[href*='/status/']");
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
    const xhrHeaders = JSON.stringify({ "Referer": url, "X-Requested-With": "XMLHttpRequest" });
    const slug = url.replace(BASE, "").replace(/^\/+|\/+$/g, "").split("/")[0];
    let rows = [];

    const detailHtml = httpGet(url, HEADERS);
    const bookIdMatch = (detailHtml || "").match(/var\s+bookId\s*=\s*['"]?(\d+)['"]?/i)
        || (detailHtml || "").match(/book_id\s*[:=]\s*['"]?(\d+)['"]?/i);
    const apiKey = bookIdMatch ? bookIdMatch[1] : slug;

    if (apiKey) {
        const apiHtml = httpGet(`${BASE}/api/manga/${apiKey}/chapters?source=detail`, xhrHeaders);
        rows = safeSelect(apiHtml, "li, a[href*='/chapter']");
    }
    if (rows.length === 0 && slug && apiKey !== slug) {
        const apiHtml2 = httpGet(`${BASE}/api/manga/${slug}/chapters?source=detail`, xhrHeaders);
        rows = safeSelect(apiHtml2, "li, a[href*='/chapter']");
    }
    if (rows.length === 0 && detailHtml) {
        rows = safeSelect(detailHtml, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a");
    }
    if (rows.length === 0) {
        const wvHtml = webViewGet(url, 10, "ul#chapter-list li, div.chapter-list li, a[href*='/chapter']");
        rows = safeSelect(wvHtml, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a");
    }

    const seen = {};
    const chapters = [];
    const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

    for (const el of rows) {
        const links = (el.attrs && el.attrs.href) ? [el] : safeSelect(el.html, "a");
        if (links.length === 0) continue;
        const href = normalizeUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href] || !href.includes("chapter")) continue;
        seen[href] = true;

        const times = safeSelect(el.html, "time, span.chapter-update, span.time");
        let uploadedAt = times.length > 0 ? (times[0].text || "").trim() : null;

        const rawText = (links[0].text || "").replace(/\s+/g, " ").trim();
        const dateMatch = rawText.match(dateRegex);
        if (!uploadedAt && dateMatch) uploadedAt = dateMatch[0];
        const title = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim() || "Chapter";

        const urlNum = href.match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
        const textNum = title.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
        const rawNum = urlNum ? urlNum[1].replace("-", ".") : (textNum ? textNum[1] : null);
        const num = rawNum ? parseFloat(rawNum) : 0;

        chapters.push({
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "MangaBuddy",
            uploadedAt: uploadedAt || null
        });
    }

    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractChapterPages(html) {
    if (!html) return [];
    const seen = {};
    const pages = [];
    let idx = 0;

    // 1. Fast path: MangaBuddy often embeds comma-separated URLs in `var chapImages = '...'`
    const varMatch = html.match(/var\s+chapImages\s*=\s*['"]([^'"]+)['"]/i);
    if (varMatch && varMatch[1]) {
        const rawUrls = varMatch[1].split(",");
        for (const raw of rawUrls) {
            const src = absUrl(raw.trim());
            if (!src || isNoiseImage(src) || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        if (pages.length > 0) return pages;
    }

    // 2. DOM image path
    const imgs = safeSelect(html, "div#chapter-images img, div.chapter-image img");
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
        html = webViewGet(url, 10, "div#chapter-images img, div.chapter-image img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}