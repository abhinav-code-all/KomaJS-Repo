// @id org.readmanga.en
// @name ReadManga
// @version 1.0.0
// @language en
// @baseURL https://www.natomanga.com
// @iconURL https://www.natomanga.com/favicon.ico
// @nsfw false

const BASE = "https://www.natomanga.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Harem", "Historical", "Horror", "Josei", "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological", "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen", "Slice of Life", "Sports", "Supernatural", "Tragedy"],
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
    const cards = JSON.parse(htmlSelect(html, "div.list-truyen-item-wrap, div.content-genres-item, div.search-story-item") || "[]");
    for (const c of cards) {
        const links = JSON.parse(htmlSelect(c.html, "h3 a, a.item-img, a") || "[]");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
        const cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
        const title = (links[0].attrs.title || links[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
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

function getPopular(page) { return fetchCards(`${BASE}/manga-list/hot-manga?page=${page}`); }
function getLatest(page) { return fetchCards(`${BASE}/manga-list/latest-manga?page=${page}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
        return fetchCards(`${BASE}/genre/${slug}?page=${page}`);
    }
    return f.sort === "Latest" ? getLatest(page) : getPopular(page);
}

function search(query, page) {
    const slug = encodeURIComponent(query.trim().replace(/\s+/g, "_"));
    return fetchCards(`${BASE}/search/story/${slug}?page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "ul.manga-info-text h1, div.story-info-right h1, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "ul.manga-info-text h1, div.story-info-right h1, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.manga-info-pic img, span.info-image img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "div#contentBox, div.panel-story-info-description") || "[]");
    const genres = JSON.parse(htmlSelect(html, "a[href*='/genre/']") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Manga",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: null,
        status: null,
        summary: descs.map(d => d.text.replace(/^Description\s*:/i, "").trim()).filter(Boolean).join("\n"),
        genres: Array.from(new Set(genres.map(g => (g.text || "").trim()).filter(Boolean)))
    });
}

function getChapters(mangaId) {
    const url = absUrl(mangaId);
    let html = httpGet(url, HEADERS);
    let rows = JSON.parse(htmlSelect(html, "div.chapter-list div.row, ul.row-content-chapter li") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "div.chapter-list div.row, ul.row-content-chapter li") || "[]");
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
        const spans = JSON.parse(htmlSelect(row.html, "span") || "[]");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "ReadManga",
            uploadedAt: spans.length > 0 ? (spans[spans.length - 1].text || "").trim() : null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "div.container-chapter-reader img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "div.container-chapter-reader img") || "[]");
    }
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickSrc(img);
        if (!src) continue;
        pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
