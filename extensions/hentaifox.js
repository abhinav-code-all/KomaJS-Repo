// @id org.hentaifox.en
// @name HentaiFox
// @version 1.0.0
// @language en
// @baseURL https://hentaifox.com
// @iconURL https://hentaifox.com/favicon.ico
// @nsfw true

const BASE = "https://hentaifox.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Big Breasts", "Milf", "Incest", "Full Color", "Uncensored", "Schoolgirl Uniform", "Stockings", "Nakadashi", "Anal", "Blowjob", "Harem", "Romance", "Yuri", "Yaoi", "Netorare", "Femdom", "Bondage", "Ahegao", "Sole Female", "Sole Male"],
        themes: ["Isekai", "Fantasy", "Elf", "Demons", "Monster Girl", "Maid", "Cosplay", "Office Workers"],
        tags: ["big breasts", "sole female", "sole male", "full color", "uncensored", "milf", "stockings", "nakadashi", "schoolgirl uniform", "anal", "blowjob", "ahegao", "netorare", "yuri", "yaoi", "incest", "mind break", "paizuri", "femdom", "bondage", "defloration", "double penetration", "group", "glasses", "swimsuit", "cheating", "rape", "dark skin", "kemonomimi", "elf"],
        types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
        statuses: ["Any", "Completed"],
        sorts: ["Popular", "Latest"],
        languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
        popularWindows: ["All-Time", "Today", "Week"],
        isDoujinshiSource: true
    });
}

function absUrl(u) {
    if (!u) return null;
    if (u.startsWith("http")) return u;
    return u.startsWith("/") ? BASE + u : BASE + "/" + u;
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const c = [img.attrs["data-src"], img.attrs["data-original"], img.attrs.src];
    for (const x of c) {
        if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
    }
    return null;
}

function parseCards(html) {
    if (!html) return "[]";
    const cards = JSON.parse(htmlSelect(html, "div.thumb, div.g_item") || "[]");
    const seen = {};
    const items = [];
    for (const c of cards) {
        const links = JSON.parse(htmlSelect(c.html, "a[href*='/gallery/']") || "[]");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
        const caps = JSON.parse(htmlSelect(c.html, "h2.g_title, div.caption") || "[]");
        const title = ((caps.length > 0 ? caps[0].text : (imgs[0] && imgs[0].attrs.alt)) || "").trim();
        if (!title) continue;
        seen[href] = true;
        items.push({ id: href, title: title, coverURL: imgs.length > 0 ? pickSrc(imgs[0]) : null, status: "completed" });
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

function buildQuery(baseQuery, filters) {
    const parts = [];
    if (baseQuery && baseQuery.trim()) parts.push(baseQuery.trim());
    const f = filters || {};
    const lang = f.language || "English";
    if (lang && lang !== "All") parts.push(lang.toLowerCase());
    if (Array.isArray(f.genres)) for (const g of f.genres) parts.push(g.toLowerCase());
    if (Array.isArray(f.themes)) for (const t of f.themes) parts.push(t.toLowerCase());
    if (f.tags && f.tags.trim()) {
        for (const tok of f.tags.split(",")) {
            const s = tok.trim();
            if (s) parts.push(s.toLowerCase());
        }
    }
    if (f.excludeTags && f.excludeTags.trim()) {
        for (const tok of f.excludeTags.split(",")) {
            const s = tok.trim().replace(/^-+/, "");
            if (s) parts.push(`-${s.toLowerCase()}`);
        }
    }
    if (f.artist && f.artist.trim()) parts.push(f.artist.trim());
    if (f.group && f.group.trim()) parts.push(f.group.trim());
    return parts.join(" ").trim() || "english";
}

function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${page}`); }
function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&sort=latest&page=${page}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const sort = f.sort === "Latest" ? "latest" : "popular";
    return fetchCards(`${BASE}/search/?q=${encodeURIComponent(buildQuery("", f))}&sort=${sort}&page=${page}`);
}

function search(query, page, filtersJSON) {
    const f = JSON.parse(filtersJSON || "{}");
    const sort = f.sort === "Latest" ? "latest" : "popular";
    return fetchCards(`${BASE}/search/?q=${encodeURIComponent(buildQuery(query, f))}&sort=${sort}&page=${page}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "div.info h1, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "div.info h1, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.cover img") || "[]");
    const artists = JSON.parse(htmlSelect(html, "a[href*='/artist/']") || "[]");
    const tags = JSON.parse(htmlSelect(html, "a[href*='/tag/'], a.t_badge") || "[]");
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: artists.length > 0 ? artists[0].text.trim() : null,
        status: "completed",
        summary: "",
        genres: Array.from(new Set(tags.map(t => (t.text || "").replace(/\s*\d+$/, "").trim()).filter(Boolean)))
    });
}

function getChapters(mangaId) {
    return JSON.stringify([{
        id: absUrl(mangaId),
        title: "Full Gallery",
        chapterNumber: 1,
        scanlator: "HentaiFox",
        uploadedAt: null
    }]);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let thumbs = JSON.parse(htmlSelect(html, "div.gallery_thumb img, a.g_thumb img") || "[]");
    if (thumbs.length === 0) {
        html = webViewGet(url);
        thumbs = JSON.parse(htmlSelect(html, "div.gallery_thumb img, a.g_thumb img") || "[]");
    }
    const pages = [];
    let idx = 0;
    for (const img of thumbs) {
        const raw = pickSrc(img);
        if (!raw) continue;
        const full = raw.replace(/t\.(jpg|png|webp)$/i, ".$1");
        pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
