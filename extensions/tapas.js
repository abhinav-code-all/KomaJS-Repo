// @id org.tapas.en
// @name Tapas
// @version 1.0.0
// @language en
// @baseURL https://tapas.io
// @iconURL https://tapas.io/favicon.ico
// @nsfw false

const BASE = "https://tapas.io";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Comedy", "Drama", "Fantasy", "Mystery", "Romance", "Sci-Fi", "Slice of Life", "BL", "GL"],
        types: ["All", "Webtoon"],
        statuses: ["Any", "Ongoing", "Completed"],
        sorts: ["Popular", "Latest"]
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
    const links = JSON.parse(htmlSelect(html, "a[href*='/series/']") || "[]");
    for (const el of links) {
        const rawHref = (el.attrs && el.attrs.href) || "";
        if (!rawHref || rawHref.includes("/episode")) continue;
        const href = absUrl(rawHref.split("?")[0]);
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
        if (imgs.length === 0) continue;
        const title = (imgs[0].attrs.alt || el.attrs.title || el.text || "").trim();
        if (!title) continue;
        seen[href] = true;
        items.push({ id: href, title: title, coverURL: pickSrc(imgs[0]), status: null });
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

function getPopular(page) { return fetchCards(`${BASE}/comics?b=ALL&g=0&f=NONE&s=SUBSCRIBE&pageNumber=${page}`); }
function getLatest(page) { return fetchCards(`${BASE}/comics?b=ALL&g=0&f=NONE&s=NEW&pageNumber=${page}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const sort = f.sort === "Latest" ? "NEW" : "SUBSCRIBE";
    return fetchCards(`${BASE}/comics?b=ALL&g=0&f=NONE&s=${sort}&pageNumber=${page}`);
}

function search(query, page) {
    return fetchCards(`${BASE}/search?q=${encodeURIComponent(query)}&t=COMICS&pageNumber=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "a.title, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "a.title, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.thumb img, main img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "span.description__body, p.description") || "[]");
    const genres = JSON.parse(htmlSelect(html, "a.genre-btn") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Comic",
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
    let rows = JSON.parse(htmlSelect(html, "ul.episode-list li, a[href*='/episode/']") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "ul.episode-list li, a[href*='/episode/']") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const row of rows) {
        let links = JSON.parse(htmlSelect(row.html, "a") || "[]");
        if (links.length === 0 && row.attrs && row.attrs.href) links = [row];
        if (links.length === 0) continue;
        const href = absUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;
        const title = (links[0].text || "").trim() || "Episode";
        const m = title.match(/(\d+(?:\.\d+)?)/);
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "Tapas",
            uploadedAt: null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "img.content__img, article.viewer__body img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "img.content__img, article.viewer__body img") || "[]");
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
