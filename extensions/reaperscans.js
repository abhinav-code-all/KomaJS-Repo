// @id org.reaperscans.en
// @name Reaper Scans
// @version 1.0.0
// @language en
// @baseURL https://reaperscans.com
// @iconURL https://reaperscans.com/favicon.ico
// @nsfw false

const BASE = "https://reaperscans.com";
const API = "https://api.reaperscans.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Martial Arts", "Mystery", "Romance", "Sci-Fi", "Supernatural"],
        themes: ["Isekai", "Murim", "Regression", "Reincarnation", "System", "Tower/Dungeon", "Magic"],
        types: ["All", "Comic", "Novel"],
        statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
        sorts: ["Popular", "Latest", "A-Z"]
    });
}

function absUrl(u) {
    if (!u) return null;
    if (u.startsWith("http")) return u;
    return u.startsWith("/") ? BASE + u : BASE + "/" + u;
}

function safeJSON(text, fallback) {
    if (!text || text.trim().length === 0) return fallback;
    try { return JSON.parse(text); } catch (e) { return fallback; }
}

function mapAPIList(data) {
    const arr = (data && data.data) || (Array.isArray(data) ? data : []);
    return JSON.stringify(arr.map(s => ({
        id: s.series_slug || String(s.id),
        title: s.title || "Series",
        coverURL: s.thumbnail || null,
        status: s.status || null
    })));
}

function fetchQuery(page, orderBy, query, status) {
    let url = `${API}/query?page=${page}&perPage=20&series_type=Comic&order=desc&orderBy=${orderBy}`;
    if (query) url += `&query_string=${encodeURIComponent(query)}`;
    if (status && status !== "Any") url += `&status=${encodeURIComponent(status)}`;
    const body = httpGet(url, HEADERS);
    const parsed = safeJSON(body, null);
    if (parsed && parsed.data) return mapAPIList(parsed);
    return "[]";
}

function getPopular(page) { return fetchQuery(page, "total_views", "", ""); }
function getLatest(page) { return fetchQuery(page, "latest", "", ""); }

function getFiltered(filtersJSON, page) {
    const f = safeJSON(filtersJSON, {});
    const orderBy = f.sort === "Latest" ? "latest" : (f.sort === "A-Z" ? "title" : "total_views");
    return fetchQuery(page, orderBy, "", f.status || "");
}

function search(query, page) { return fetchQuery(page, "total_views", query, ""); }

function getMangaDetails(id) {
    const slug = String(id).replace(BASE + "/series/", "").replace(/^\/+/, "");
    const parsed = safeJSON(httpGet(`${API}/series/${slug}`, HEADERS), {});
    const tags = (parsed.tags || []).map(t => t.name || t).filter(Boolean);
    return JSON.stringify({
        id: slug,
        title: parsed.title || slug,
        coverURL: parsed.thumbnail || null,
        author: parsed.author || null,
        status: parsed.status || null,
        summary: (parsed.description || "").replace(/<[^>]+>/g, "").trim(),
        genres: tags
    });
}

function getChapters(mangaId) {
    const slug = String(mangaId).replace(BASE + "/series/", "").replace(/^\/+/, "");
    const parsed = safeJSON(httpGet(`${API}/series/${slug}`, HEADERS), {});
    const chs = parsed.seasons ? parsed.seasons.reduce((acc, s) => acc.concat(s.chapters || []), []) : (parsed.chapters || []);
    return JSON.stringify(chs.map(ch => {
        const title = ch.chapter_title ? `${ch.chapter_name} - ${ch.chapter_title}` : (ch.chapter_name || "Chapter");
        const m = String(ch.chapter_name || "").match(/(\d+(?:\.\d+)?)/);
        return {
            id: `${slug}/${ch.chapter_slug}`,
            title: title,
            chapterNumber: m ? parseFloat(m[1]) : 0,
            scanlator: "Reaper Scans",
            uploadedAt: ch.created_at || null
        };
    }));
}

function getPages(chapterId) {
    const url = absUrl(`/series/${chapterId}`);
    let html = httpGet(url, HEADERS);
    let imgs = JSON.parse(htmlSelect(html, "img[src*='media.reaperscans'], div.container img, main img") || "[]");
    if (imgs.length === 0) {
        html = webViewGet(url);
        imgs = JSON.parse(htmlSelect(html, "img[src*='media.reaperscans'], div.container img, main img") || "[]");
    }
    const pages = [];
    let idx = 0;
    for (const img of imgs) {
        const src = img.attrs && (img.attrs["data-src"] || img.attrs.src);
        if (!src || src.startsWith("data:") || src.includes("logo") || src.includes("avatar")) continue;
        pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}
