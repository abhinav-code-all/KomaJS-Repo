// @id org.imhentai.en
// @name IMHentai
// @version 1.0.0
// @language en
// @baseURL https://imhentai.xxx
// @iconURL https://imhentai.xxx/favicon.ico
// @nsfw true

const BASE = "https://imhentai.xxx";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Big Breasts", "Milf", "Incest", "Full Color", "Uncensored", "Schoolgirl Uniform", "Stockings", "Nakadashi", "Anal", "Blowjob", "Harem", "Romance", "Yuri", "Yaoi", "Netorare", "Femdom", "Bondage", "Ahegao", "Sole Female", "Sole Male"],
        themes: ["Isekai", "Fantasy", "Elf", "Demons", "Monster Girl", "Maid", "Cosplay", "Office Workers"],
        tags: ["big breasts", "sole female", "sole male", "full color", "uncensored", "milf", "stockings", "nakadashi", "schoolgirl uniform", "anal", "blowjob", "ahegao", "netorare", "yuri", "yaoi", "incest", "mind break", "paizuri", "femdom", "bondage", "glasses", "swimsuit", "dark skin"],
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
    const cards = JSON.parse(htmlSelect(html, "div.thumb, div.gallery") || "[]");
    const seen = {};
    const items = [];
    for (const c of cards) {
        const links = JSON.parse(htmlSelect(c.html, "a[href*='/gallery/']") || "[]");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
        const caps = JSON.parse(htmlSelect(c.html, "h2.gallery_title, div.caption") || "[]");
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

function buildSearchURL(query, filters, page) {
    const f = filters || {};
    const keyParts = [];
    if (query && query.trim()) keyParts.push(query.trim());
    if (Array.isArray(f.genres)) for (const g of f.genres) keyParts.push(g);
    if (Array.isArray(f.themes)) for (const t of f.themes) keyParts.push(t);
    if (f.tags && f.tags.trim()) keyParts.push(f.tags.trim());
    if (f.excludeTags && f.excludeTags.trim()) {
        for (const tok of f.excludeTags.split(",")) {
            const s = tok.trim().replace(/^-+/, "");
            if (s) keyParts.push(`-${s}`);
        }
    }
    if (f.artist && f.artist.trim()) keyParts.push(f.artist.trim());
    if (f.group && f.group.trim()) keyParts.push(f.group.trim());
    const lang = f.language || "English";
    const en = lang === "English" || lang === "All" ? 1 : 0;
    const jp = lang === "Japanese" || lang === "All" ? 1 : 0;
    const tr = lang === "Translated" ? 1 : 0;
    const sortParam = f.sort === "Latest" ? "lt=1" : "pp=1";
    return `${BASE}/search/?key=${encodeURIComponent(keyParts.join(" ").trim())}&en=${en}&jp=${jp}&tr=${tr}&${sortParam}&page=${page}`;
}

function getPopular(page) { return fetchCards(`${BASE}/search/?key=&en=1&pp=1&page=${page}`); }
function getLatest(page) { return fetchCards(`${BASE}/search/?key=&en=1&lt=1&page=${page}`); }
function getFiltered(filtersJSON, page) { return fetchCards(buildSearchURL("", JSON.parse(filtersJSON || "{}"), page)); }
function search(query, page, filtersJSON) { return fetchCards(buildSearchURL(query, JSON.parse(filtersJSON || "{}"), page)); }

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = JSON.parse(htmlSelect(html, "div.right_details h1, h1") || "[]");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = JSON.parse(htmlSelect(html, "div.right_details h1, h1") || "[]");
    }
    const covers = JSON.parse(htmlSelect(html, "div.left_cover img") || "[]");
    const artists = JSON.parse(htmlSelect(html, "a[href*='/artist/']") || "[]");
    const tags = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.tag_name, a[href*='/tag/']") || "[]");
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
        scanlator: "IMHentai",
        uploadedAt: null
    }]);
}

function getPages(chapterId) {
    const url = absUrl(chapterId);
    let html = httpGet(url, HEADERS);
    let thumbs = JSON.parse(htmlSelect(html, "div.gthumb img, a.thumb_img img") || "[]");
    if (thumbs.length === 0) {
        html = webViewGet(url);
        thumbs = JSON.parse(htmlSelect(html, "div.gthumb img, a.thumb_img img") || "[]");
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
