const BASES = ["https://comix.li", "https://comix.name"];
const BASE = BASES[0];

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

function absUrl(u, base) {
    if (!u || typeof u !== "string") return null;
    const trimmed = u.trim();
    if (!trimmed) return null;
    if (trimmed.startsWith("//")) return "https:" + trimmed;
    if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
    const root = base || BASE;
    return trimmed.startsWith("/") ? root + trimmed : root + "/" + trimmed;
}

function normalizeUrl(u) {
    if (!u || typeof u !== "string") return BASE;
    const replaced = u.replace(/https?:\/\/(?:www\.)?comix\.name/gi, BASE);
    const full = absUrl(replaced) || BASE;
    return full.split("#")[0].split("?")[0].replace(/\/+$/, "");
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
        low.includes("banner") ||
        low.includes("discord");
}

function pickImgSrc(img) {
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

function extractStatus(text) {
    if (!text) return null;
    const m = String(text).match(/\b(ongoing|completed|hiatus|dropped|releasing)\b/i);
    if (!m) return null;
    const raw = m[1].toLowerCase();
    if (raw === "releasing") return "Ongoing";
    return raw.charAt(0).toUpperCase() + raw.slice(1);
}

function getFilterSchema() {
    return JSON.stringify({
        genres: [
            "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
            "Historical", "Horror", "Isekai", "Josei", "Martial Arts", "Mature",
            "Mecha", "Mystery", "Psychological", "Romance", "Sci-Fi", "Seinen",
            "Shoujo", "Shounen", "Slice of Life", "Sports", "Supernatural",
            "Thriller", "Tragedy", "Villainess"
        ],
        themes: [
            "Academy", "Demons", "Harem", "Magic", "Monsters", "Murim",
            "Office Workers", "Regression", "Reincarnation", "School Life",
            "System", "Time Travel", "Tower/Dungeon", "Yaoi", "Yuri"
        ],
        types: [],
        statuses: ["Any", "Ongoing", "Completed"],
        sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function isSeriesHref(href) {
    if (!href) return false;
    const path = normalizeUrl(href).replace(BASE, "");
    return /^\/(?:title|manga)\/[a-zA-Z0-9\-_]+$/.test(path) && !path.includes("/chapter");
}

function parseCards(html) {
    if (!html) return "[]";

    // 1. Handle JSON responses from /api/manga/* endpoints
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
                const slug = m.hash_id || m.slug || m.id || "";
                const title = String(m.title || m.name || "").trim();
                if (!slug || !title) continue;
                const id = String(slug).startsWith("http") ? normalizeUrl(slug) : `${BASE}/title/${slug}`;
                if (seenJson[id]) continue;
                seenJson[id] = true;

                const rawCover = m.poster || m.cover || m.cover_url || null;
                let coverURL = null;
                if (typeof rawCover === "string") {
                    coverURL = isNoiseImage(rawCover) ? null : absUrl(rawCover);
                } else if (rawCover && typeof rawCover === "object") {
                    const picked = rawCover.large || rawCover.medium || rawCover.small || rawCover.url || null;
                    coverURL = picked && !isNoiseImage(picked) ? absUrl(picked) : null;
                }

                out.push({
                    id: id,
                    title: title,
                    coverURL: coverURL,
                    status: extractStatus(m.status)
                });
            }
            if (out.length > 0) return JSON.stringify(out);
        }
    }

    // 2. HTML card parsing
    const items = [];
    const seen = {};
    const cards = safeSelect(html, "div.comic-item, div.comic-card, div.item, article.comic-item, article");
    for (const c of cards) {
        const links = safeSelect(c.html, "a[href*='/title/'], a[href*='/manga/']");
        let href = null;
        let title = "";
        for (const a of links) {
            const h = a.attrs && a.attrs.href;
            if (!isSeriesHref(h)) continue;
            if (!href) href = normalizeUrl(h);
            const t = ((a.attrs && a.attrs.title) || a.text || "").trim();
            if (t && t.length > 1 && !/^ch(?:apter)?\.?\s*\d+/i.test(t)) {
                title = t;
            }
        }
        if (!href || seen[href]) continue;

        const imgs = safeSelect(c.html, "img");
        let cover = null;
        for (const img of imgs) {
            cover = pickImgSrc(img);
            if (cover) {
                if (!title && img.attrs && img.attrs.alt) title = img.attrs.alt.trim();
                break;
            }
        }
        if (!title || !cover) continue;

        seen[href] = true;
        items.push({
            id: href,
            title: title,
            coverURL: cover,
            status: extractStatus(c.text)
        });
    }

    // 3. Fallback: scan all series links directly
    if (items.length === 0) {
        const allLinks = safeSelect(html, "a[href*='/title/'], a[href*='/manga/']");
        for (const el of allLinks) {
            const rawHref = el.attrs && el.attrs.href;
            if (!isSeriesHref(rawHref)) continue;
            const href = normalizeUrl(rawHref);
            if (seen[href]) continue;

            const imgs = safeSelect(el.html, "img");
            let cover = null;
            for (const img of imgs) {
                cover = pickImgSrc(img);
                if (cover) break;
            }
            const title = (
                (el.attrs && el.attrs.title) ||
                (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) ||
                el.text || ""
            ).trim();
            if (!title || !cover) continue;

            seen[href] = true;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }
    }

    return JSON.stringify(items);
}

function fetchCards(apiPath, browsePath) {
    const hdrs = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "application/json,text/html,application/xhtml+xml"
    });

    if (apiPath) {
        const apiRes = httpGet(BASE + apiPath, hdrs);
        const parsedApi = parseCards(apiRes);
        if (parsedApi !== "[]") return parsedApi;
    }

    for (const root of BASES) {
        const html = httpGet(root + browsePath, JSON.stringify({ "Referer": root + "/" }));
        const parsed = parseCards(html);
        if (parsed !== "[]") return parsed;
    }

    const wvHtml = webViewGet(BASE + browsePath, 10, "a[href*='/title/'], a[href*='/manga/']");
    return parseCards(wvHtml);
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(
        `/api/manga/browse?sort=views_7d:desc&page=${p}`,
        `/browse?sort=views_7d:desc&page=${p}`
    );
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(
        `/api/manga/browse?sort=updated_at:desc&page=${p}`,
        `/browse?sort=updated_at:desc&page=${p}`
    );
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON) || {};
    const sortMap = {
        "Popular": "views_7d:desc",
        "Latest": "updated_at:desc",
        "Top Rated": "rated_avg:desc",
        "A-Z": "title:asc"
    };
    const sort = sortMap[f.sort] || "views_7d:desc";
    const params = [`sort=${encodeURIComponent(sort)}`, `page=${p}`];

    if (f.status && f.status !== "Any") {
        params.push(`status=${encodeURIComponent(slugify(f.status))}`);
    }
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slugs = f.genres.map(slugify).filter(Boolean);
        if (slugs.length > 0) params.push(`genres=${encodeURIComponent(slugs.join(","))}`);
    }
    if (Array.isArray(f.themes) && f.themes.length > 0) {
        const slugs = f.themes.map(slugify).filter(Boolean);
        if (slugs.length > 0) params.push(`tags=${encodeURIComponent(slugs.join(","))}`);
    }

    const qs = params.join("&");
    return fetchCards(`/api/manga/filter?${qs}`, `/browse?${qs}`);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    const enc = encodeURIComponent(q);
    return fetchCards(
        `/api/manga/search?q=${enc}&page=${p}`,
        `/browse?keyword=${enc}&page=${p}`
    );
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    const hdrs = JSON.stringify({ "Referer": BASE + "/" });
    let html = httpGet(url, hdrs);
    let titles = safeSelect(html, "div.comic-title h1, h1, h2.title");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1, div.comic-title h1");
        titles = safeSelect(html, "div.comic-title h1, h1, h2.title");
    }

    const title = titles.length > 0 ? (titles[0].text || "").trim() : "Series";
    const covers = safeSelect(html, "div.poster img, div.cover img, main img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickImgSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "div.description, div.summary, p.synopsis, main p");
    const summary = descs
        .map(d => (d.text || "").replace(/\s+/g, " ").trim())
        .filter(t => t.length > 15)
        .slice(0, 3)
        .join("\n");

    const genreEls = safeSelect(html, "a[href*='genres='], a[href*='/genre/'], div.genres a");
    const seenG = {};
    const genres = [];
    for (const g of genreEls) {
        const t = (g.text || "").trim();
        const key = t.toLowerCase();
        if (t.length > 1 && t.length < 32 && !seenG[key]) {
            seenG[key] = true;
            genres.push(t);
        }
    }

    const authorEls = safeSelect(html, "a[href*='/author/'], a[href*='/artist/']");
    const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

    const metaEls = safeSelect(html, "div.status, span.status, div.meta span, div.meta div, main span");
    let status = null;
    for (const el of metaEls) {
        status = extractStatus(el.text);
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
    const url = normalizeUrl(mangaId);
    const slugMatch = url.match(/\/(?:title|manga)\/([^\/?#]+)/);
    const slug = slugMatch ? slugMatch[1] : "";
    const slugRegex = slug ? new RegExp(`/${escapeRegex(slug)}(?:/|$)`, "i") : null;
    const hdrs = JSON.stringify({ "Referer": BASE + "/" });

    let html = httpGet(url, hdrs);
    let links = safeSelect(html, "div.chapter-list a, ul.chapter-list a, div.chapters a, a[href*='chapter']");
    if (links.length === 0) {
        html = webViewGet(url, 10, "div.chapter-list a, ul.chapter-list a, a[href*='chapter']");
        links = safeSelect(html, "div.chapter-list a, ul.chapter-list a, div.chapters a, a[href*='chapter']");
    }

    const byNum = {};
    const seenFallback = {};
    const fallback = [];
    const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

    for (const el of links) {
        const rawHref = el.attrs && el.attrs.href;
        if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
        const href = normalizeUrl(rawHref);
        if (!href || href.includes("?cm_id=") || href.includes("avatar") || href.includes("logo")) continue;
        if (slugRegex && !slugRegex.test(href) && !/\/chapter[\/-]/i.test(href)) continue;

        const rawText = (el.text || "").replace(/\s+/g, " ").trim();
        const dateMatch = rawText.match(dateRegex);
        const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

        const urlNum = href.match(/\/chapter[\/-](\d+(?:\.\d+)?)(?:$|[\/?#])/i);
        const textNum = cleanedText.match(/(?:Ch\.?|Chapter)\s*(\d+(?:\.\d+)?)/i);
        const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1]) : NaN);

        const isGeneric = !cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText);
        const title = isGeneric
            ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
            : cleanedText;

        const entry = {
            id: href,
            title: title,
            chapterNumber: isNaN(num) ? 0 : num,
            scanlator: "Comix",
            uploadedAt: dateMatch ? dateMatch[0] : null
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
    const imgs = safeSelect(html, "div.read-container img, div.chapter-images img, .reading-content img, main img");
    const seen = {};
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickImgSrc(img);
        if (!src || src.includes("/cover") || seen[src]) continue;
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
    const hdrs = JSON.stringify({ "Referer": BASE + "/" });
    let html = httpGet(url, hdrs);
    let pages = extractChapterPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "div.read-container img, div.chapter-images img, .reading-content img, main img");
        pages = extractChapterPages(html);
    }
    return JSON.stringify(pages);
}