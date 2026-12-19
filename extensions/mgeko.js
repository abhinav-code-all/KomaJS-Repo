// @id org.mgeko.en
// @name Mgeko
// @version 1.0.0
// @language en
// @baseURL https://www.mgeko.cc
// @iconURL https://www.mgeko.cc/favicon.ico
// @nsfw false

const BASE = "https://www.mgeko.cc";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Harem", "Historical", "Horror", "Martial Arts", "Mature", "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life", "Sports", "Supernatural"],
        statuses: ["Any", "Ongoing", "Completed"],
        sorts: ["Popular", "Latest", "Top Rated"]
    });
}

function absUrl(u) {
    if (!u) return null;
    if (u.startsWith("http")) return u;
    return u.startsWith("/") ? BASE + u : BASE + "/" + u;
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const c = [img.attrs["data-src"], img.attrs["data-lazy-src"], img.attrs.src];
    for (const x of c) {
        if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
    }
    return null;
}

function parseCards(html) {
    if (!html) return "[]";
    const items = [];
    const seen = {};
    const cards = JSON.parse(htmlSelect(html, "li.novel-item, div.manga-item, article") || "[]");
    for (const c of cards) {
        const links = JSON.parse(htmlSelect(c.html, "a[href*='/manga/']") || "[]");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
        const cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
        const titleEl = JSON.parse(htmlSelect(c.html, "h4.novel-title, h3, h4") || "[]");
        const title = ((titleEl.length > 0 ? titleEl[0].text : links[0].attrs.title || (imgs[0] && imgs[0].attrs.alt)) || "").trim();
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

function getPopular(page) { return fetchCards(`${BASE}/browse-comics/?results=${page}&filter=Views`); }
function getLatest(page) { return fetchCards(`${BASE}/browse-comics/?results=${page}&filter=Updated`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const sortMap = { "Popular": "Views", "Latest": "Updated", "Top Rated": "Rating" };
    let url = `${BASE}/browse-comics/?results=${page}&filter=${sortMap[f.sort] || "Views"}`;
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        url += `&genre_included=${encodeURIComponent(f.genres.join(","))}`;
    }
    if (Array.isArray(f.excludedGenres) && f.excludedGenres.length > 0) {
        url += `&genre_excluded=${encodeURIComponent(f.excludedGenres.join(","))}`;
    }
    return fetchCards(url);
}

function search(query, page) {
    return fetchCards(`${BASE}/search/?search=${encodeURIComponent(query)}&page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "h1.novel-title, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "h1.novel-title, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.fixed-img img, figure.cover img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "p.description, div.summary .content") || "[]");
    const genres = JSON.parse(htmlSelect(html, "div.categories a, a[href*='genre']") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Series",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: null,
        status: null,
        summary: descs.map(d => d.text.trim()).filter(Boolean).join("\n"),
        genres: Array.from(new Set(genres.map(g => (g.text || "").trim()).filter(Boolean)))
    });
}

function getChapters(mangaId) {
    const base = absUrl(mangaId).replace(/\/$/, "");
    const url = base.endsWith("/all-chapters") ? base : `${base}/all-chapters/`;
    let html = httpGet(url, HEADERS);
    let rows = JSON.parse(htmlSelect(html, "ul.chapter-list li") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "ul.chapter-list li") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const row of rows) {
        const links = JSON.parse(htmlSelect(row.html, "a") || "[]");
        if (links.length === 0) continue;
        const href = absUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;
        const titleEl = JSON.parse(htmlSelect(row.html, "strong.chapter-title, span.chapter-title") || "[]");
        const title = ((titleEl.length > 0 ? titleEl[0].text : links[0].text) || "").trim() || "Chapter";
        const m = title.match(/(\d+(?:\.\d+)?)/);
        const dates = JSON.parse(htmlSelect(row.html, "time.chapter-update, time") || "[]");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "Mgeko",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "div#chapter-reader img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "div#chapter-reader img") || "[]");
    }
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickSrc(img);
        if (!src || src.includes("logo") || src.includes("avatar")) continue;
        pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
