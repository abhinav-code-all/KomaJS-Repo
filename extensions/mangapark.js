// @id org.mangapark.en
// @name MangaPark
// @version 1.0.0
// @language en
// @baseURL https://mangapark.net
// @iconURL https://mangapark.net/favicon.ico
// @nsfw false

const BASE = "https://mangapark.net";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy", "Harem", "Historical", "Horror", "Josei", "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological", "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen", "Slice of Life", "Sports", "Supernatural", "Tragedy"],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
        sorts: ["Popular", "Latest", "Top Rated", "A-Z"]
    });
}

function absUrl(u) {
    if (!u) return null;
    if (u.startsWith("http")) return u;
    return u.startsWith("/") ? BASE + u : BASE + "/" + u;
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const c = [img.attrs["data-src"], img.attrs.src];
    for (const x of c) {
        if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
    }
    return null;
}

function parseCards(html) {
    if (!html) return "[]";
    const items = [];
    const seen = {};
    const links = JSON.parse(htmlSelect(html, "a[href*='/title/']") || "[]");
    for (const el of links) {
        const rawHref = (el.attrs && el.attrs.href) || "";
        if (!rawHref || rawHref.includes("/chapter")) continue;
        const href = absUrl(rawHref.split("?")[0]);
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
        if (imgs.length === 0) continue;
        const cover = pickSrc(imgs[0]);
        const title = (imgs[0].attrs.alt || el.attrs.title || el.text || "").trim();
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
        html = webViewGet(url);
        parsed = parseCards(html);
    }
    return parsed;
}

function getPopular(page) { return fetchCards(`${BASE}/search?sortby=field_follow&page=${page}`); }
function getLatest(page) { return fetchCards(`${BASE}/search?sortby=field_update&page=${page}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const sortMap = { "Popular": "field_follow", "Latest": "field_update", "Top Rated": "field_score", "A-Z": "field_name" };
    let url = `${BASE}/search?sortby=${sortMap[f.sort] || "field_follow"}&page=${page}`;
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        url += `&genres=${encodeURIComponent(f.genres.map(g => g.toLowerCase().replace(/\s+/g, "_")).join(","))}`;
    }
    return fetchCards(url);
}

function search(query, page) {
    return fetchCards(`${BASE}/search?word=${encodeURIComponent(query)}&page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "h3 a[href*='/title/'], h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "h3 a[href*='/title/'], h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "img[src*='thumb'], main img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "div.limit-html, div[data-name='synopsis']") || "[]");
    const genres = JSON.parse(htmlSelect(html, "a[href*='genres=']") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Manga",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: null,
        status: null,
        summary: descs.map(d => d.text.trim()).filter(Boolean).slice(0, 2).join("\n"),
        genres: Array.from(new Set(genres.map(g => (g.text || "").trim()).filter(Boolean)))
    });
}

function getChapters(mangaId) {
    const url = absUrl(mangaId);
    let html = httpGet(url, HEADERS);
    let links = JSON.parse(htmlSelect(html, "a[href*='/title/'][class*='visited']") || "[]");
    if (links.length === 0) {
        html = webViewGet(url);
        links = JSON.parse(htmlSelect(html, "div[data-name='chapter-list'] a[href*='/title/'], a[href*='/c']") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const el of links) {
        const href = absUrl(el.attrs && el.attrs.href);
        if (!href || seen[href] || href === url) continue;
        seen[href] = true;
        const title = (el.text || "").trim() || "Chapter";
        const m = title.match(/(\d+(?:\.\d+)?)/);
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "MangaPark",
            uploadedAt: null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    const html = webViewGet(url);
    const imgs = JSON.parse(htmlSelect(html, "div[data-name='image-item'] img, main img") || "[]");
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickSrc(img);
        if (!src || src.includes("logo") || src.includes("avatar")) continue;
        pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
