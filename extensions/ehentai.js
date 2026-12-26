// @id org.ehentai.en
// @name E-Hentai
// @version 1.0.1
// @language en
// @baseURL https://e-hentai.org
// @iconURL https://e-hentai.org/favicon.ico
// @nsfw true

const BASE = "https://e-hentai.org";
const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Cookie": "nw=1", "Accept": "text/html,application/xhtml+xml" });

function getFilterSchema() {
    return JSON.stringify({
        themes: ["Full Color", "Uncensored", "Schoolgirl Uniform", "Milf", "Big Breasts", "Stockings", "Nakadashi", "Anal", "Yuri", "Yaoi"],
        tags: ["female:big breasts", "female:sole female", "male:sole male", "female:milf", "female:stockings", "female:nakadashi", "female:schoolgirl uniform", "other:full color", "other:uncensored", "language:english", "language:japanese", "language:translated"],
        sorts: ["Latest", "Popular"],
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

function parseCards(html) {
    if (!html) return "[]";
    const rows = selectAll(html, "table.itg tr, div.gl1t");
    const seen = {};
    const items = [];
    for (const r of rows) {
        const links = selectAll(r.html, "a[href*='/g/']");
        if (links.length === 0) continue;
        const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
        if (!href || seen[href]) continue;
        const imgs = cleanImgs(selectAll(r.html, "img"));
        const titleEl = selectAll(r.html, "div.glink, div.gl4t");
        const title = ((titleEl.length > 0 ? titleEl[0].text : (imgs[0] && imgs[0].attrs.alt)) || "").trim();
        if (!title) continue;
        const cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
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
    if (Array.isArray(f.themes)) for (const t of f.themes) { const s = String(t || "").trim(); if (s) parts.push(`"${s.toLowerCase()}"`); }
    if (Array.isArray(f.excludedThemes)) for (const t of f.excludedThemes) { const s = String(t || "").trim(); if (s) parts.push(`-"${s.toLowerCase()}"`); }
    if (Array.isArray(f.parodies)) {
        for (const p of f.parodies) {
            const s = String(p || "").trim().toLowerCase();
            if (s) parts.push(`parody:"${s}"`);
        }
    }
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

function getPopular(page) { return fetchCards(`${BASE}/popular?page=${Math.max(0, (page || 1) - 1)}`); }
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

function parseEhTagAnchor(el) {
    const rawText = stripTagCount(String((el && el.text) || "").trim());
    const href = String((el && el.attrs && el.attrs.href) || "");
    let ns = "";
    let name = rawText;
    const textMatch = rawText.match(/^([a-z][a-z0-9 _-]*):\s*(.+)$/i);
    if (textMatch) {
        ns = textMatch[1].toLowerCase().trim();
        name = textMatch[2];
    }
    if (!ns) {
        const hrefMatch = href.match(/\/tag\/([a-z][a-z0-9 _-]*):([^"'?#]+)/i);
        if (hrefMatch) {
            ns = hrefMatch[1].toLowerCase().trim();
            name = hrefMatch[2].replace(/_/g, " ");
            try { name = decodeURIComponent(name); } catch (e) {}
        }
    }
    name = stripTagCount(String(name || "").replace(/_/g, " ").trim());
    if (!name) return null;
    return { ns: ns, name: name };
}

function getMangaDetails(id) {
    const url = absUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = selectAll(html, "h1#gn, h1#gj, h1");
    if (titles.length === 0) {
        html = webViewGet(url);
        titles = selectAll(html, "h1#gn, h1#gj, h1");
    }
    const covers = cleanImgs(selectAll(html, "div#gd1 img"));
    let coverURL = null;
    const coverStyles = selectAll(html, "div#gd1 div");
    if (coverStyles.length > 0 && coverStyles[0].attrs && coverStyles[0].attrs.style) {
        const m = coverStyles[0].attrs.style.match(/url\(([^)]+)\)/);
        if (m) coverURL = absUrl(m[1].replace(/['"]/g, "").trim());
    }
    if (!coverURL && covers.length > 0) coverURL = pickSrc(covers[0]);
    const tagEls = selectAll(html, "div#taglist a");
    const parsedTags = tagEls.map(parseEhTagAnchor).filter(Boolean);
    const metaNamespaces = { artist: true, group: true, parody: true, language: true };
    const tagItems = parsedTags.filter(t => !metaNamespaces[t.ns]);
    const genres = Array.from(new Set(tagItems.map(t => t.name).filter(Boolean)));
    const tags = Array.from(new Set(tagItems.map(t => t.ns ? `${t.ns}:${t.name}` : t.name).filter(Boolean)));
    const artists = Array.from(new Set(parsedTags.filter(t => t.ns === "artist").map(t => t.name).filter(Boolean)));
    const groups = Array.from(new Set(parsedTags.filter(t => t.ns === "group").map(t => t.name).filter(Boolean)));
    const parodies = Array.from(new Set(parsedTags.filter(t => t.ns === "parody").map(t => t.name).filter(Boolean)));
    return JSON.stringify({
        id: url,
        title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
        coverURL: coverURL,
        author: artists.length > 0 ? artists[0] : null,
        status: "completed",
        summary: "",
        genres: genres,
        tags: tags,
        artists: artists,
        groups: groups,
        parodies: parodies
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
    let links = selectAll(html, "div#gdt a[href*='/s/']");
    if (links.length === 0) {
        html = webViewGet(url);
        links = selectAll(html, "div#gdt a[href*='/s/']");
    }
    const pages = [];
    const maxPages = Math.min(links.length, 40);
    for (let i = 0; i < maxPages; i++) {
        const sUrl = absUrl(links[i].attrs && links[i].attrs.href);
        if (!sUrl) continue;
        const pHtml = httpGet(sUrl, HEADERS);
        const imgs = cleanImgs(selectAll(pHtml, "img#img"));
        if (imgs.length > 0) {
            const imageURL = pickSrc(imgs[0]);
            if (imageURL) pages.push({ index: i, imageURL: imageURL, headers: { "Referer": BASE + "/" } });
        }
    }
    return JSON.stringify(pages);
}