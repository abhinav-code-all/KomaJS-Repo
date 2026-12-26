// @id org.webtoon.en
// @name Webtoon
// @version 1.0.1
// @language en
// @baseURL https://www.webtoons.com
// @iconURL https://www.webtoons.com/favicon.ico
// @nsfw false

const BASE = "https://www.webtoons.com";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml"
});

const GENRE_SLUGS = {
    "Action": "action",
    "Comedy": "comedy",
    "Drama": "drama",
    "Fantasy": "fantasy",
    "Heartwarming": "heartwarming",
    "Historical": "historical",
    "Horror": "horror",
    "Mystery": "mystery",
    "Romance": "romance",
    "Sci-Fi": "sf",
    "Slice of Life": "slice_of_life",
    "Sports": "sports",
    "Superhero": "super_hero",
    "Supernatural": "supernatural",
    "Thriller": "thriller"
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

function isNoiseImage(src) {
    if (!src) return true;
    const low = src.toLowerCase();
    return low.startsWith("data:") ||
        low.endsWith(".svg") ||
        low.includes("logo") ||
        low.includes("favicon") ||
        low.includes("avatar") ||
        low.includes("bg_transparency") ||
        low.includes("blank") ||
        low.includes("placeholder");
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const candidates = [
        img.attrs["data-url"],
        img.attrs["data-src"],
        img.attrs["data-lazy-src"],
        img.attrs.src
    ];
    for (const x of candidates) {
        if (x && !isNoiseImage(x)) return absUrl(x);
    }
    return null;
}

function getFilterSchema() {
    return JSON.stringify({
        genres: Object.keys(GENRE_SLUGS),
        themes: [],
        types: [],
        statuses: [],
        sorts: ["Popular", "Latest", "Top Rated"],
        supportsExcludeTags: false,
        supportsTagAutocomplete: false
    });
}

function parseCards(html) {
    if (!html) return "[]";
    const items = [];
    const seen = {};
    const links = safeSelect(html, "ul.card_lst li a, ul.daily_card li a, a[href*='title_no=']");

    for (const el of links) {
        const href = absUrl(el.attrs && el.attrs.href);
        if (!href || !href.includes("title_no=")) continue;
        const idMatch = href.match(/title_no=(\d+)/);
        const dedupeKey = idMatch ? idMatch[1] : href.split("#")[0];
        if (seen[dedupeKey]) continue;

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

        const subj = safeSelect(el.html, "p.subj, span.subj, strong.title");
        const title = ((subj.length > 0 ? subj[0].text : altTitle || el.text) || "").replace(/\s+/g, " ").trim();
        if (!title) continue;

        seen[dedupeKey] = true;
        items.push({
            id: href.split("#")[0],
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
        html = webViewGet(url, 10, "a[href*='title_no=']");
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/en/originals?sortOrder=MANA&page=${p}`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/en/originals?sortOrder=UPDATE&page=${p}`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON) || {};
    const sortMap = { "Popular": "MANA", "Latest": "UPDATE", "Top Rated": "LIKEIT" };
    const sort = sortMap[f.sort] || "MANA";

    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const chosen = f.genres[0];
        const slug = GENRE_SLUGS[chosen] || String(chosen).toLowerCase().trim().replace(/\s+/g, "_");
        return fetchCards(`${BASE}/en/genres/${encodeURIComponent(slug)}?sortOrder=${sort}&page=${p}`);
    }
    return fetchCards(`${BASE}/en/originals?sortOrder=${sort}&page=${p}`);
}

function search(query, page) {
    const q = String(query || "").trim();
    const p = Math.max(1, parseInt(page, 10) || 1);
    if (!q) return getPopular(p);
    return fetchCards(`${BASE}/en/search?keyword=${encodeURIComponent(q)}&page=${p}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "h1.subj, h3.subj, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1.subj, h3.subj, h1");
        titles = safeSelect(html, "h1.subj, h3.subj, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Webtoon";
    const covers = safeSelect(html, "span.thmb img, div.detail_body img, main img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickSrc(img);
        if (coverURL) break;
    }

    const descs = safeSelect(html, "p.summary");
    const summary = descs.map(d => (d.text || "").replace(/\s+/g, " ").trim()).filter(Boolean).join("\n");

    const authorEls = safeSelect(html, "div.author_area a.author, div.author_area");
    let author = null;
    if (authorEls.length > 0) {
        const rawAuthor = (authorEls[0].text || "")
            .replace(/author\s*info/gi, "")
            .replace(/\s+/g, " ")
            .trim();
        if (rawAuthor) author = rawAuthor;
    }

    const dayInfo = safeSelect(html, "p.day_info");
    let status = null;
    if (dayInfo.length > 0) {
        const txt = (dayInfo[0].text || "").toLowerCase();
        if (txt.includes("completed")) status = "Completed";
        else if (txt.includes("hiatus")) status = "Hiatus";
        else if (txt.includes("every") || txt.includes("up")) status = "Ongoing";
    }

    const genreEls = safeSelect(html, "h2.genre");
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

    return JSON.stringify({
        id: url,
        title: title || "Webtoon",
        coverURL: coverURL,
        author: author,
        status: status,
        summary: summary,
        genres: genres
    });
}

function getChapters(mangaId) {
    const baseUrl = (absUrl(mangaId) || "").split("#")[0].replace(/[&?]page=\d+/gi, "");
    const byNum = {};
    const seenHref = {};
    const fallback = [];
    const maxPages = 25;

    for (let p = 1; p <= maxPages; p++) {
        const sep = baseUrl.includes("?") ? "&" : "?";
        const pageUrl = p === 1 ? baseUrl : `${baseUrl}${sep}page=${p}`;
        let html = httpGet(pageUrl, HEADERS);
        let rows = safeSelect(html, "ul#_listUl li");
        if (p === 1 && rows.length === 0) {
            html = webViewGet(pageUrl, 10, "ul#_listUl li");
            rows = safeSelect(html, "ul#_listUl li");
        }
        if (rows.length === 0) break;

        let addedOnPage = 0;
        for (const row of rows) {
            const links = safeSelect(row.html, "a");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seenHref[href]) continue;
            seenHref[href] = true;

            const subj = safeSelect(row.html, "span.subj span, span.subj");
            const title = ((subj.length > 0 ? subj[0].text : links[0].text) || "").replace(/\s+/g, " ").trim() || "Episode";
            const dates = safeSelect(row.html, "span.date");
            const tx = safeSelect(row.html, "span.tx");

            const dataEp = row.attrs && row.attrs["data-episode-no"];
            const urlEp = href.match(/episode_no=(\d+)/i);
            const txEp = tx.length > 0 ? (tx[0].text || "").match(/#?(\d+(?:\.\d+)?)/) : null;
            const titleEp = title.match(/(?:Ep\.?|Episode|#)\s*(\d+(?:\.\d+)?)/i);

            const num = dataEp ? parseFloat(dataEp)
                : urlEp ? parseFloat(urlEp[1])
                : txEp ? parseFloat(txEp[1])
                : titleEp ? parseFloat(titleEp[1]) : NaN;

            const entry = {
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Webtoon",
                uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
            };

            if (!isNaN(num)) {
                const key = String(num);
                if (!byNum[key]) {
                    byNum[key] = entry;
                    addedOnPage++;
                }
            } else {
                fallback.push(entry);
                addedOnPage++;
            }
        }

        const hasNext = safeSelect(html, "div.paginate a.pg_next, div.paginate a[href*='page=" + (p + 1) + "']").length > 0;
        if (addedOnPage === 0 || !hasNext) break;
    }

    const chapters = Object.values(byNum).concat(fallback);
    chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
    return JSON.stringify(chapters);
}

function extractReaderPages(html) {
    const imgs = safeSelect(html, "div#_imageList img");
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
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let pages = extractReaderPages(html);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "div#_imageList img");
        pages = extractReaderPages(html);
    }
    return JSON.stringify(pages);
}