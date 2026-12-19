// @id org.manga18fx.en
// @name Manga18fx
// @version 1.0.0
// @language en
// @baseURL https://manga18fx.com
// @iconURL https://manga18fx.com/favicon.ico
// @nsfw true

const BASE = "https://manga18fx.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adult", "Comedy", "Drama", "Ecchi", "Fantasy", "Harem", "Historical", "Horror", "Mature", "Mystery", "Psychological", "Romance", "School Life", "Sci-Fi", "Slice of Life", "Smut", "Sports", "Supernatural", "Yaoi", "Yuri"],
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
    const cards = JSON.parse(htmlSelect(html, "div.page-item, div.listupd div.bsx, div.hot-item") || "[]");
    for (const c of cards) {
        const links = JSON.parse(htmlSelect(c.html, "h3 a, a[href*='/manga/']") || "[]");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href] || href.includes("/chapter")) continue;
        const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
        const cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
        const title = (links[0].text || links[0].attrs.title || (imgs[0] && imgs[0].attrs.alt) || "").trim();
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

function getPopular(page) { return fetchCards(`${BASE}/page/${page}?orderby=views`); }
function getLatest(page) { return fetchCards(`${BASE}/page/${page}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
        return fetchCards(`${BASE}/manga-genre/${slug}/page/${page}`);
    }
    return f.sort === "Popular" ? getPopular(page) : getLatest(page);
}

function search(query, page) {
    return fetchCards(`${BASE}/search?q=${encodeURIComponent(query)}&page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "div.post-title h1, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "div.post-title h1, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.summary_image img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "div.dsct p, div.summary__content p") || "[]");
    const genres = JSON.parse(htmlSelect(html, "div.genres-content a") || "[]");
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
    const url = absUrl(mangaId);
    let html = httpGet(url, HEADERS);
    let rows = JSON.parse(htmlSelect(html, "ul.row-content-chapter li, li.a-h") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "ul.row-content-chapter li, li.a-h") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const row of rows) {
        const links = JSON.parse(htmlSelect(row.html, "a") || "[]");
        if (links.length === 0) continue;
        const href = absUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;
        const title = (links[0].text || "").trim() || "Chapter";
        const m = title.match(/(\d+(?:\.\d+)?)/);
        const dates = JSON.parse(htmlSelect(row.html, "span.chapter-time, span.chapter-release-date") || "[]");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "Manga18fx",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "div.read-content img, div.page-break img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "div.read-content img, div.page-break img") || "[]");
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
