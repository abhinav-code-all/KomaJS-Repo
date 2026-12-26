// @id org.hentaifox.en
// @name HentaiFox
// @version 1.0.1
// @language en
// @baseURL https://hentaifox.com
// @iconURL https://hentaifox.com/favicon.ico
// @nsfw true

const BASE = "https://hentaifox.com";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });
let lastDirectoryKey = "";
let lastDirectoryCount = 0;

function getFilterSchema() {
    return JSON.stringify({
        genres: ["Big Breasts", "Milf", "Incest", "Full Color", "Uncensored", "Schoolgirl Uniform", "Stockings", "Nakadashi", "Anal", "Blowjob", "Harem", "Romance", "Yuri", "Yaoi", "Netorare", "Femdom", "Bondage", "Ahegao", "Sole Female", "Sole Male"],
        themes: ["Isekai", "Fantasy", "Elf", "Demons", "Monster Girl", "Maid", "Cosplay", "Office Workers"],
        tags: ["big breasts", "sole female", "sole male", "full color", "uncensored", "milf", "stockings", "nakadashi", "schoolgirl uniform", "anal", "blowjob", "ahegao", "netorare", "yuri", "yaoi", "incest", "mind break", "paizuri", "femdom", "bondage", "defloration", "double penetration", "group", "glasses", "swimsuit", "cheating", "rape", "dark skin", "kemonomimi", "elf"],
        sorts: ["Popular", "Latest"],
        languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
        supportsExcludeTags: true,
        supportsArtistAutocomplete: true,
        supportsGroupAutocomplete: true,
        supportsParodies: true,
        supportsParodyAutocomplete: true,
        isDoujinshiSource: true
    });
}

function absUrl(u) {
    if (!u) return null;
    const s = String(u).trim();
    if (!s || /^data:/i.test(s)) return null;
    if (s.startsWith("//")) return "https:" + s;
    if (/^https?:\/\//i.test(s)) return s;
    if (s.startsWith("/")) return BASE + s;
    return BASE + "/" + s;
}

function safeSelect(html, selector) {
    try {
        const raw = htmlSelect(html, selector);
        return raw && typeof raw === "string" ? raw : "[]";
    } catch (e) {
        return "[]";
    }
}

function selectAll(html, selector) {
    try {
        const parsed = JSON.parse(safeSelect(html, selector));
        return Array.isArray(parsed) ? parsed : [];
    } catch (e) {
        return [];
    }
}

function stripTagCount(raw) {
    return String(raw || "")
        .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
        .replace(/\s+[\d,.]+\s*[kKmM]\s*$/, "")
        .replace(/\s+\d[\d,.]*\d\s*$/, "")
        .trim();
}

function uniqueStrings(arr) {
    const seen = {};
    const out = [];
    for (const x of arr || []) {
        const s = String(x || "").trim();
        if (!s) continue;
        const key = s.toLowerCase();
        if (seen[key]) continue;
        seen[key] = true;
        out.push(s);
    }
    return out;
}

function cleanTagAnchor(el) {
    if (!el) return "";
    let text = String(el.text || "").trim();
    const badges = selectAll(el.html || "", "span.t_badge, span.badge, span.tag_count, span.count");
    for (const badge of badges) {
        const bt = String(badge.text || "").trim();
        if (bt && text.length > bt.length && text.endsWith(bt)) {
            const prefix = text.slice(0, -bt.length);
            if (/[\s(]$/.test(prefix) && (bt.length > 1 || /\D/.test(bt))) text = prefix.trim();
        }
    }
    return stripTagCount(text);
}

function anchorName(el) {
    const cleaned = cleanTagAnchor(el);
    if (cleaned) return cleaned;
    const href = String((el && el.attrs && el.attrs.href) || "");
    const m = href.match(/\/(?:tag|artist|group|circle|parody)\/([^\/?#]+)/i);
    if (!m) return "";
    let s = m[1].replace(/[-_]+/g, " ");
    try { s = decodeURIComponent(s); } catch (e) {}
    return stripTagCount(s);
}

function slugify(value) {
    return String(value || "").trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
}

function rawSrc(img) {
    if (!img || !img.attrs) return null;
    const candidates = [img.attrs["data-src"], img.attrs["data-original"], img.attrs.src];
    for (const x of candidates) {
        const s = String(x || "").trim();
        if (s && !/^data:/i.test(s)) return s;
    }
    return null;
}

function isNoiseImage(img) {
    if (!img || !img.attrs) return true;
    const src = rawSrc(img);
    if (!src) return true;
    if (/(?:^|[\/_-])(?:spacer|blank|pixel|transparent|placeholder|loading|1x1)(?:[._-][^\/?#]*)?\.(?:gif|png|jpe?g|webp|svg)(?:[?#]|$)/i.test(src)) return true;
    const cls = String(img.attrs.class || "").toLowerCase();
    if (/(?:^|\s)(?:spacer|blank|pixel|placeholder|avatar|logo|flag)(?:\s|$|-)/.test(cls)) return true;
    return false;
}

function pickSrc(img) {
    if (isNoiseImage(img)) return null;
    return absUrl(rawSrc(img));
}

function cleanImgs(imgs) {
    return (imgs || []).filter(img => !isNoiseImage(img));
}

function toFullImage(raw) {
    let u = absUrl(raw);
    if (!u) return null;
    u = u.replace(/^(https?:\/\/)t\.([^\/]+)/i, "$1i.$2");
    u = u.replace(/\/(?:thumbs?|small)\/([^\/?#]+)$/i, "/$1");
    u = u.replace(/([^\/?#])[_-](?:t|thumb|small)\.(jpe?g|png|webp)(?=$|[?#])/i, "$1.$2");
    u = u.replace(/([0-9])t\.(jpe?g|png|webp)(?=$|[?#])/i, "$1.$2");
    u = u.replace(/\/(?:t|thumb|small)\.(jpe?g|png|webp)(?=$|[?#])/i, "/1.$1");
    return u;
}

function parseCards(html) {
    if (!html) return "[]";
    const cards = selectAll(html, "div.thumb, div.g_item");
    const seen = {};
    const items = [];
    for (const c of cards) {
        const links = selectAll(c.html, "a[href*='/gallery/']");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = cleanImgs(selectAll(c.html, "img"));
        const caps = selectAll(c.html, "h2.g_title, div.caption");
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
    if (Array.isArray(f.genres)) for (const g of f.genres) { const s = String(g || "").trim(); if (s) parts.push(s.toLowerCase()); }
    if (Array.isArray(f.excludedGenres)) for (const g of f.excludedGenres) { const s = String(g || "").trim().replace(/^-+/, ""); if (s) parts.push(`-${s.toLowerCase()}`); }
    if (Array.isArray(f.themes)) for (const t of f.themes) { const s = String(t || "").trim(); if (s) parts.push(s.toLowerCase()); }
    if (Array.isArray(f.excludedThemes)) for (const t of f.excludedThemes) { const s = String(t || "").trim().replace(/^-+/, ""); if (s) parts.push(`-${s.toLowerCase()}`); }
    if (Array.isArray(f.parodies)) for (const p of f.parodies) { const s = String(p || "").trim(); if (s) parts.push(s.toLowerCase()); }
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
    return parts.join(" ").trim();
}

function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${Math.max(1, Number(page) || 1)}`); }
function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&sort=latest&page=${Math.max(1, Number(page) || 1)}`); }

function getFiltered(filtersJSON, page) {
    const f = JSON.parse(filtersJSON || "{}");
    const sort = f.sort === "Latest" ? "latest" : "popular";
    const safePage = Math.max(1, Number(page) || 1);
    const parodySlug = Array.isArray(f.parodies) && f.parodies.length > 0 ? slugify(f.parodies[0]) : "";
    if (parodySlug) {
        const dirKey = `${parodySlug}|${sort}`;
        if (safePage > 1 && lastDirectoryKey === dirKey && lastDirectoryCount <= 10) return "[]";
        const sortSegment = sort === "popular" ? "popular/" : "";
        const pageSegment = safePage > 1 ? `pag/${safePage}/` : "";
        const res = fetchCards(`${BASE}/parody/${parodySlug}/${sortSegment}${pageSegment}`);
        try {
            const parsed = JSON.parse(res);
            const count = Array.isArray(parsed) ? parsed.length : 0;
            lastDirectoryKey = dirKey;
            lastDirectoryCount = count;
        } catch (e) {
            lastDirectoryKey = "";
            lastDirectoryCount = 0;
        }
        return res;
    }
    return fetchCards(`${BASE}/search/?q=${encodeURIComponent(buildQuery("", f))}&sort=${sort}&page=${safePage}`);
}

function search(query, page, filtersJSON) {
    const f = JSON.parse(filtersJSON || "{}");
    const sort = f.sort === "Latest" ? "latest" : "popular";
    const safePage = Math.max(1, Number(page) || 1);
    return fetchCards(`${BASE}/search/?q=${encodeURIComponent(buildQuery(query, f))}&sort=${sort}&page=${safePage}`);
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = selectAll(html, "div.info h1, h1");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = selectAll(html, "div.info h1, h1");
    }
    const covers = cleanImgs(selectAll(html, "div.cover img, div.info img.cover"));
    const artists = uniqueStrings(selectAll(html, "a[href*='/artist/']").map(anchorName));
    const groups = uniqueStrings(selectAll(html, "a[href*='/group/'], a[href*='/circle/']").map(anchorName));
    const tags = selectAll(html, "a[href*='/tag/'], a.t_badge");
    const parodies = selectAll(html, "ul.parodies a[href*='/parody/'], ul.parodies a.t_badge, div.info a[href*='/parody/']");
    const tagNames = uniqueStrings(tags.map(anchorName));
    const parodyNames = uniqueStrings(parodies.map(anchorName));
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? String(titles[0].text || "Gallery").trim() : "Gallery",
        coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
        author: artists.length > 0 ? artists[0] : null,
        status: "completed",
        summary: "",
        genres: tagNames,
        tags: tagNames,
        artists: artists,
        groups: groups,
        parodies: parodyNames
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
    let thumbs = cleanImgs(selectAll(html, "div.gallery_thumb img, a.g_thumb img"));
    if (thumbs.length === 0) {
        html = webViewGet(url);
        thumbs = cleanImgs(selectAll(html, "div.gallery_thumb img, a.g_thumb img"));
    }
    const pages = [];
    let idx = 0;
    for (const img of thumbs) {
        const raw = pickSrc(img);
        if (!raw) continue;
        const full = toFullImage(raw);
        if (!full) continue;
        pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
    }
    return JSON.stringify(pages);
}