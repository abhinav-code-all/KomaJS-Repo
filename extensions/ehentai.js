// @id org.ehentai.en
// @name E-Hentai
// @version 1.0.0
// @language en
// @baseURL https://e-hentai.org
// @iconURL https://e-hentai.org/favicon.ico
// @nsfw true

const BASE = "https://e-hentai.org";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Cookie": "nw=1", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Doujinshi", "Manga", "Artist CG", "Game CG", "Western", "Non-H", "Image Set", "Cosplay", "Asian Porn", "Misc"],
        themes: ["Full Color", "Uncensored", "Schoolgirl Uniform", "Milf", "Big Breasts", "Stockings", "Nakadashi", "Anal", "Yuri", "Yaoi"],
        tags: ["female:big breasts", "female:sole female", "male:sole male", "female:milf", "female:stockings", "female:nakadashi", "female:schoolgirl uniform", "other:full color", "other:uncensored", "language:english", "language:japanese", "language:translated"],
        types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
        statuses: ["Any", "Completed"],
        sorts: ["Latest", "Popular"],
        languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
        isDoujinshiSource: true
    });
}

function absUrl(u) {
    if (!u) return null;
    if (u.startsWith("http")) return u;
    return u.startsWith("/") ? BASE + u : BASE + "/" + u;
}

function parseCards(html) {
    if (!html) return "[]";
    const rows = JSON.parse(htmlSelect(html, "table.itg tr, div.gl1t") || "[]");
    const seen = {};
    const items = [];
    for (const r of rows) {
        const links = JSON.parse(htmlSelect(r.html, "a[href*='/g/']") || "[]");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(r.html, "img") || "[]");
        const titleEl = JSON.parse(htmlSelect(r.html, "div.glink, div.gl4t") || "[]");
        const title = ((titleEl.length > 0 ? titleEl[0].text : (imgs[0] && imgs[0].attrs.alt)) || "").trim();
        if (!title) continue;
        const cover = imgs.length > 0 ? absUrl(imgs[0].attrs["data-src"] || imgs[0].attrs.src) : null;
        seen[href] = true;
        items.push({ id: href, title: title, coverURL: cover, status: "completed" });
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

function buildSearchString(query, filters) {
    const parts = [];
    if (query && query.trim()) parts.push(query.trim());
    const f = filters || {};
    const lang = f.language || "English";
    if (lang && lang !== "All") parts.push(`language:"${lang.toLowerCase()}"`);
    if (Array.isArray(f.themes)) for (const t of f.themes) parts.push(`"${t.toLowerCase()}"`);
    if (f.tags && f.tags.trim()) {
        for (const tok of f.tags.split(",")) {
            const s = tok.trim();
            if (s) parts.push(s);
        }
    }
    if (f.excludeTags && f.excludeTags.trim()) {
        for (const tok of f.excludeTags.split(",")) {
            const s = tok.trim().replace(/^-+/, "");
            if (s) parts.push(`-${s}`);
        }
    }
    if (f.artist && f.artist.trim()) parts.push(`artist:"${f.artist.trim().toLowerCase()}"`);
    if (f.group && f.group.trim()) parts.push(`group:"${f.group.trim().toLowerCase()}"`);
    return parts.join(" ").trim();
}

function getPopular(page) { return fetchCards(`${BASE}/popular`); }
function getLatest(page) { return fetchCards(`${BASE}/?page=${Math.max(0, page - 1)}&f_search=${encodeURIComponent('language:"english"')}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const q = buildSearchString("", f);
    if (f.sort === "Popular" && !q) return getPopular(page);
    return fetchCards(`${BASE}/?page=${Math.max(0, page - 1)}&f_search=${encodeURIComponent(q)}`);
}

function search(query, page, filtersJSON) {
    const q = buildSearchString(query, JSON.parse(filtersJSON || "{}"));
    return fetchCards(`${BASE}/?page=${Math.max(0, page - 1)}&f_search=${encodeURIComponent(q)}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "h1#gn, h1#gj, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "h1#gn, h1#gj, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div#gd1 div") || "[]");
    let coverURL = null;
    if (covers.length > 0 && covers[0].attrs && covers[0].attrs.style) {
        const m = covers[0].attrs.style.match(/url\(([^)]+)\)/);
        if (m) coverURL = m[1].replace(/['"]/g, "");
    }
    const tags = JSON.parse(htmlSelect(html, "div#taglist a") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
        coverURL: coverURL,
        author: null,
        status: "completed",
        summary: "",
        genres: Array.from(new Set(tags.map(t => (t.text || "").trim()).filter(Boolean)))
    });
}

function getChapters(mangaId) {
    return JSON.stringify([{
        id: absUrl(mangaId),
        title: "Full Gallery",
        chapterNumber: 1,
        scanlator: "E-Hentai",
        uploadedAt: null
    }]);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let links = JSON.parse(htmlSelect(html, "div#gdt a[href*='/s/']") || "[]");
    if (links.length === 0) {
        html = webViewGet(url);
        links = JSON.parse(htmlSelect(html, "div#gdt a[href*='/s/']") || "[]");
    }
    const pages = [];
    const maxPages = Math.min(links.length, 40);
    for (let i = 0; i < maxPages; i++) {
        const sUrl = absUrl(links[i].attrs && links[i].attrs.href);
        if (!sUrl) continue;
        const pHtml = httpGet(sUrl, HEADERS);
        const imgs = JSON.parse(htmlSelect(pHtml, "img#img") || "[]");
        if (imgs.length > 0 && imgs[0].attrs && imgs[0].attrs.src) {
            pages.push({ index: i, imageURL: imgs[0].attrs.src, headers: { "Referer": BASE + "/" } });
        }
    }
    return JSON.stringify(pages);
}
