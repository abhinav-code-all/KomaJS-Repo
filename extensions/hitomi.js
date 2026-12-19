// @id org.hitomi.en
// @name Hitomi
// @version 1.0.0
// @language en
// @baseURL https://hitomi.la
// @iconURL https://hitomi.la/favicon.ico
// @nsfw true

const BASE = "https://hitomi.la";
const LTN = "https://ltn.hitomi.la";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Big Breasts", "Milf", "Incest", "Full Color", "Uncensored", "Schoolgirl Uniform", "Stockings", "Nakadashi", "Anal", "Blowjob", "Harem", "Romance", "Yuri", "Yaoi", "Netorare", "Femdom", "Bondage", "Ahegao"],
        types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
        statuses: ["Any", "Completed"],
        sorts: ["Latest", "Popular"],
        languages: ["English", "Japanese", "Chinese", "Korean", "All"],
        isDoujinshiSource: true
    });
}

function safeJSON(text, fallback) {
    if (!text || text.trim().length === 0) return fallback;
    try { return JSON.parse(text); } catch (e) { return fallback; }
}

function parseGalleryBlock(html, gid) {
    if (!html) return null;
    const titles = safeJSON(htmlSelect(html, "h1 a, h1"), []);
    const imgs = safeJSON(htmlSelect(html, "div.dj-img1 img, img"), []);
    let cover = null;
    if (imgs.length > 0 && imgs[0].attrs) {
        let src = imgs[0].attrs["data-src"] || imgs[0].attrs.src || "";
        if (src.startsWith("//")) src = "https:" + src;
        if (src) cover = src;
    }
    const title = titles.length > 0 ? titles[0].text.trim() : `Gallery #${gid}`;
    return {
        id: String(gid),
        title: title,
        coverURL: cover,
        status: "completed"
    };
}

function parseListing(url) {
    const html = webViewGet(url, 10);
    if (!html) return "[]";
    const cards = safeJSON(htmlSelect(html, "div.gallery-content > div"), []);
    const items = [];
    const seen = {};
    for (const c of cards) {
        const links = safeJSON(htmlSelect(c.html, "a[href*='.html']"), []);
        if (links.length === 0) continue;
        const href = (links[0].attrs && links[0].attrs.href) || "";
        const m = href.match(/-(\d+)\.html/);
        const gid = m ? m[1] : href;
        if (seen[gid]) continue;
        seen[gid] = true;
        const g = parseGalleryBlock(c.html, gid);
        if (g) items.push(g);
    }
    return JSON.stringify(items);
}

function getPopular(page) { return parseListing(`${BASE}/popular-english.html?page=${page}`); }
function getLatest(page) { return parseListing(`${BASE}/index-english.html?page=${page}`); }

function getFiltered(filtersJSON, page) {
    const f = safeJSON(filtersJSON, {});
    const lang = (f.language || "English").toLowerCase();
    const langSlug = lang === "all" ? "all" : lang;
    if (f.sort === "Latest") return parseListing(`${BASE}/index-${langSlug}.html?page=${page}`);
    return parseListing(`${BASE}/popular-${langSlug}.html?page=${page}`);
}

function search(query, page) {
    return parseListing(`${BASE}/search.html?${encodeURIComponent(query)}`);
}

function getMangaDetails(id) {
    const gid = String(id).replace(/[^0-9]/g, "");
    const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
    const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
    const info = safeJSON(jsonText, null);
    if (!info) {
        return JSON.stringify({ id: gid, title: `Gallery #${gid}`, coverURL: null, author: null, status: "completed", summary: "", genres: [] });
    }
    const tags = (info.tags || []).map(t => t.tag).filter(Boolean);
    const artist = info.artists && info.artists[0] ? info.artists[0].artist : null;
    return JSON.stringify({
        id: gid,
        title: info.title || info.japanese_title || `Gallery #${gid}`,
        coverURL: null,
        author: artist,
        status: "completed",
        summary: info.type ? `Type: ${info.type} • ${(info.files || []).length} pages` : "",
        genres: tags
    });
}

function getChapters(mangaId) {
    return JSON.stringify([{
        id: String(mangaId).replace(/[^0-9]/g, ""),
        title: "Full Gallery",
        chapterNumber: 1,
        scanlator: "Hitomi",
        uploadedAt: null
    }]);
}

function getPages(chapterId) {
    const gid = String(chapterId).replace(/[^0-9]/g, "");
    const html = webViewGet(`${BASE}/reader/${gid}.html`, 10);
    const imgs = safeJSON(htmlSelect(html, "div#comicImages img, img.lillie"), []);
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        let src = (img.attrs && (img.attrs["data-src"] || img.attrs.src)) || "";
        if (src.startsWith("//")) src = "https:" + src;
        if (!src || src.startsWith("data:")) continue;
        pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
