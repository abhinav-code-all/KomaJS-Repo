// @id org.webtoon.en
// @name Webtoon
// @version 1.0.0
// @language en
// @baseURL https://www.webtoons.com
// @iconURL https://www.webtoons.com/favicon.ico
// @nsfw false

const BASE = "https://www.webtoons.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Comedy", "Drama", "Fantasy", "Heartwarming", "Historical", "Horror", "Mystery", "Romance", "Sci-Fi", "Slice of Life", "Sports", "Superhero", "Supernatural", "Thriller"],
        types: ["All", "Webtoon"],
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
    const links = JSON.parse(htmlSelect(html, "ul.card_lst li a, ul.daily_card li a, a[href*='title_no=']") || "[]");
    for (const el of links) {
        const href = absUrl((el.attrs && el.attrs.href) || "");
        if (!href || !href.includes("title_no=") || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
        if (imgs.length === 0) continue;
        const subj = JSON.parse(htmlSelect(el.html, "p.subj, span.subj, strong.title") || "[]");
        const title = ((subj.length > 0 ? subj[0].text : imgs[0].attrs.alt || el.text) || "").trim();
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

function getPopular(page) { return fetchCards(`${BASE}/en/originals?sortOrder=MANA&page=${page || 1}`); }
function getLatest(page) { return fetchCards(`${BASE}/en/originals?sortOrder=UPDATE&page=${page || 1}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const sortMap = { "Popular": "MANA", "Latest": "UPDATE", "Top Rated": "LIKEIT" };
    if (Array.isArray(f.genres) && f.genres.length > 0) {
        const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
        return fetchCards(`${BASE}/en/genres/${slug}?sortOrder=${sortMap[f.sort] || "MANA"}&page=${page || 1}`);
    }
    return fetchCards(`${BASE}/en/originals?sortOrder=${sortMap[f.sort] || "MANA"}&page=${page || 1}`);
}

function search(query, page) {
    return fetchCards(`${BASE}/en/search?keyword=${encodeURIComponent(query)}&page=${page || 1}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "h1.subj, h3.subj, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "h1.subj, h3.subj, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "span.thmb img, div.detail_body img") || "[]");
    const descs = JSON.parse(htmlSelect(html, "p.summary") || "[]");
    const authors = JSON.parse(htmlSelect(html, "div.author_area") || "[]");
    const genres = JSON.parse(htmlSelect(html, "h2.genre") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Webtoon",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: authors.length > 0 ? authors[0].text.trim() : null,
        status: null,
        summary: descs.length > 0 ? descs[0].text.trim() : "",
        genres: genres.map(g => (g.text || "").trim()).filter(Boolean)
    });
}

function getChapters(mangaId) {
    const url = absUrl(mangaId);
    let html = httpGet(url, HEADERS);
    let rows = JSON.parse(htmlSelect(html, "ul#_listUl li") || "[]");
    if (rows.length === 0) {
        html = webViewGet(url);
        rows = JSON.parse(htmlSelect(html, "ul#_listUl li") || "[]");
    }
    const seen = {};
    const chapters = [];
    for (const row of rows) {
        const links = JSON.parse(htmlSelect(row.html, "a") || "[]");
        if (links.length === 0) continue;
        const href = absUrl(links[0].attrs && links[0].attrs.href);
        if (!href || seen[href]) continue;
        seen[href] = true;
        const subj = JSON.parse(htmlSelect(row.html, "span.subj span, span.subj") || "[]");
        const title = ((subj.length > 0 ? subj[0].text : links[0].text) || "").trim() || "Episode";
        const m = title.match(/(\d+(?:\.\d+)?)/);
        const dates = JSON.parse(htmlSelect(row.html, "span.date") || "[]");
        chapters.push({
            id: href,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "Webtoon",
            uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
        });
    }
    return JSON.stringify(chapters);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "div#_imageList img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "div#_imageList img") || "[]");
    }
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = img.attrs && (img.attrs["data-url"] || img.attrs["data-src"] || img.attrs.src);
        if (!src || src.startsWith("data:")) continue;
        pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": "https://www.webtoons.com/" } });
    }
    return JSON.stringify(pages);
}
