// @id org.flamecomics.en
// @name FlameComics
// @version 1.0.0
// @language en
// @baseURL https://flamecomics.xyz
// @iconURL https://flamecomics.xyz/favicon.ico
// @nsfw false

const BASE = "https://flamecomics.xyz";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror", "Martial Arts", "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life", "Supernatural", "Tragedy"],
        themes: ["Isekai", "Murim", "Regression", "Reincarnation", "System", "Tower/Dungeon", "Academy", "Magic", "Monsters", "Demons"],
        types: ["All", "Manhwa", "Manga", "Manhua"],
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
    const links = JSON.parse(htmlSelect(html, "a[href*='/series/'], div.bsx a, div.listupd a") || "[]");
    for (const el of links) {
        const rawHref = (el.attrs && el.attrs.href) || "";
        if (!rawHref || rawHref.includes("/chapter") || !rawHref.includes("/series/")) continue;
        const href = absUrl(rawHref.split("?")[0]);
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
        if (imgs.length === 0) continue;
        const cover = pickSrc(imgs[0]);
        let title = (el.attrs && el.attrs.title) || "";
        if (!title) {
            const ts = JSON.parse(htmlSelect(el.html, "div.tt, h3, h4, span.title, p") || "[]");
            if (ts.length > 0) title = ts[0].text || "";
        }
        if (!title && imgs[0].attrs) title = imgs[0].attrs.alt || "";
        title = (title || "").trim();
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

function getPopular(page) {
    return fetchCards(`${BASE}/browse?order=popular&page=${page}`);
}

function getLatest(page) {
    return fetchCards(`${BASE}/browse?order=update&page=${page}`);
}

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating", "A-Z": "title" };
    let url = `${BASE}/browse?order=${orderMap[f.sort] || "popular"}&page=${page}`;
    if (f.status && f.status !== "Any") url += `&status=${encodeURIComponent(f.status.toLowerCase())}`;
    const selType = Array.isArray(f.types)
        ? f.types.find(t => t && t !== "All" && !t.startsWith("Exclude:"))
        : (f.type && f.type !== "All" ? f.type : null);
    if (selType) url += `&type=${encodeURIComponent(selType.toLowerCase())}`;
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        url += `&genre=${encodeURIComponent(f.genres.map(g => g.toLowerCase()).join(","))}`;
    }
    return fetchCards(url);
}

function search(query, page) {
    return fetchCards(`${BASE}/browse?search=${encodeURIComponent(query)}&page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "h1, h1.entry-title, div.infox h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "h1, h1.entry-title, div.infox h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.thumb img, img[alt*='cover'], main img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "div.entry-content p, div.desc p, div[class*='description'] p") || "[]");
    const genreEls = JSON.parse(htmlSelect(html, "div.mgen a, a[href*='genre']") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Series",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: null,
        status: null,
        summary: descs.map(d => d.text.trim()).filter(Boolean).slice(0, 3).join("\n"),
        genres: Array.from(new Set(genreEls.map(g => (g.text || "").trim()).filter(Boolean)))
    });
}

function getChapters(mangaId) {
    const url = absUrl(mangaId);
    let html = httpGet(url, HEADERS);
    let rows = JSON.parse(htmlSelect(html, "div#chapterlist li, a[href*='/chapter']") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "div#chapterlist li, a[href*='/chapter']") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const row of rows) {
        let links = JSON.parse(htmlSelect(row.html, "a") || "[]");
        if (links.length === 0 && row.attrs && row.attrs.href) links = [row];
        if (links.length === 0) continue;
        const href = absUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href] || !href.includes("chapter")) continue;
        seen[href] = true;
        const rawText = (links[0].text || "").trim();
        const title = rawText || "Chapter";
        const m = title.match(/Chapter\s*(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)/i);
        const dates = JSON.parse(htmlSelect(row.html, "span.chapterdate, time") || "[]");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1] || m[2]) : 0,
            scanlator: "FlameComics",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "div#readerarea img, img[src*='cdn.flamecomics'], main img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "div#readerarea img, img[src*='cdn.flamecomics'], main img") || "[]");
    }
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = pickSrc(img);
        if (!src || src.includes("logo") || src.includes("avatar") || src.includes("discord")) continue;
        pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
