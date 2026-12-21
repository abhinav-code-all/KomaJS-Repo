// @id org.rizzfables.en
// @name RizzFables
// @version 1.0.0
// @language en
// @baseURL https://rizzfables.com
// @iconURL https://rizzfables.com/favicon.ico
// @nsfw false

const BASE = "https://rizzfables.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Martial Arts", "Mystery", "Romance", "Sci-Fi", "Supernatural"],
        themes: ["Isekai", "Murim", "Regression", "Reincarnation", "System", "Magic", "Academy", "Monsters"],
        types: ["All", "Manhwa", "Manhua", "Manga"],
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
    const cards = JSON.parse(htmlSelect(html, "div.bsx, div.listupd div.bs, a[href*='/series/']") || "[]");
    for (const c of cards) {
        let links = JSON.parse(htmlSelect(c.html, "a") || "[]");
        if (links.length === 0 && c.attrs && c.attrs.href) links = [c];
        if (links.length === 0) continue;
        const rawHref = (links[0].attrs && links[0].attrs.href) || "";
        if (!rawHref || rawHref.includes("/chapter") || !rawHref.includes("/series/")) continue;
        const href = absUrl(rawHref.split("?")[0]);
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
        const cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
        const tt = JSON.parse(htmlSelect(c.html, "div.tt, h3, h4") || "[]");
        const title = ((tt.length > 0 ? tt[0].text : (links[0].attrs.title || (imgs[0] && imgs[0].attrs.alt) || "")) || "").trim();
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

function getPopular(page) { return fetchCards(`${BASE}/series?order=popular&page=${page}`); }
function getLatest(page) { return fetchCards(`${BASE}/series?order=update&page=${page}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating", "A-Z": "title" };
    let url = `${BASE}/series?order=${orderMap[f.sort] || "popular"}&page=${page}`;
    if (f.status && f.status !== "Any") url += `&status=${encodeURIComponent(f.status.toLowerCase())}`;
    const selType = Array.isArray(f.types)
        ? f.types.find(t => t && t !== "All" && !t.startsWith("Exclude:"))
        : (f.type && f.type !== "All" ? f.type : null);
    if (selType) url += `&type=${encodeURIComponent(selType.toLowerCase())}`;
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        for (const g of f.genres) {
            url += `&genre%5B%5D=${encodeURIComponent(g.toLowerCase())}`;
        }
    }
    return fetchCards(url);
}

function search(query, page) {
    return fetchCards(`${BASE}/?s=${encodeURIComponent(query)}&page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "h1.entry-title, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "h1.entry-title, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.thumb img, div.infox img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "div.entry-content p, div[itemprop='description'] p") || "[]");
    const genres = JSON.parse(htmlSelect(html, "div.mgen a, a[href*='/genres/']") || "[]");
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
    let rows = JSON.parse(htmlSelect(html, "div#chapterlist li, ul.clstyle li") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "div#chapterlist li, ul.clstyle li") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const row of rows) {
        const links = JSON.parse(htmlSelect(row.html, "a") || "[]");
        if (links.length === 0) continue;
        const href = absUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;
        const spans = JSON.parse(htmlSelect(row.html, "span.chapternum") || "[]");
        const title = (spans.length > 0 ? spans[0].text : links[0].text || "").trim() || "Chapter";
        const m = title.match(/(\d+(?:\.\d+)?)/);
        const dates = JSON.parse(htmlSelect(row.html, "span.chapterdate") || "[]");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "RizzFables",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "div#readerarea img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "div#readerarea img") || "[]");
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
