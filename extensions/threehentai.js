const BASE = "https://3hentai.net";
const HEADERS = JSON.stringify({
    "Referer": BASE + "/",
    "Accept": "text/html,application/xhtml+xml"
});

function safeSelect(html, selector) {
    if (!html) return [];
    try {
        const res = JSON.parse(htmlSelect(html, selector) || "[]");
        return Array.isArray(res) ? res : [];
    } catch (_) {
        return [];
    }
}

function safeJSON(text, fallback) {
    if (!text || typeof text !== "string" || text.trim().length === 0) return fallback;
    try { return JSON.parse(text); } catch (_) { return fallback; }
}

function absUrl(u) {
    if (!u || typeof u !== "string") return null;
    const trimmed = u.trim();
    if (!trimmed) return null;
    if (trimmed.startsWith("//")) return "https:" + trimmed;
    if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
    return trimmed.startsWith("/") ? BASE + trimmed : BASE + "/" + trimmed;
}

function normalizeUrl(u) {
    const full = absUrl(u);
    return full ? full.split("#")[0].split("?")[0].replace(/\/+$/, "") : BASE;
}

function isNoiseImage(src) {
    if (!src) return true;
    const low = src.toLowerCase();
    return low.startsWith("data:") ||
        low.endsWith(".svg") ||
        low.includes("logo") ||
        low.includes("favicon") ||
        low.includes("avatar") ||
        low.includes("flag") ||
        low.includes("blank") ||
        low.includes("loading") ||
        low.includes("placeholder");
}

function pickSrc(img) {
    if (!img || !img.attrs) return null;
    const c = [
        img.attrs["data-src"],
        img.attrs["data-lazy-src"],
        img.attrs["data-original"],
        img.attrs.src
    ];
    for (const x of c) {
        if (x && !isNoiseImage(x)) return absUrl(x);
    }
    return null;
}

// Strip trailing badge counts like "big breasts (12.4K)" or "sole female 4,321"
// while preserving real trailing numbers like "Persona 5", "ToHeart2", "Street Fighter 6"
function cleanTagLabel(raw) {
    if (!raw) return "";
    let s = String(raw).replace(/\s+/g, " ").trim();
    s = s.replace(/\s*\(\s*\d[\d,.]*\s*[kKmM]?\s*\)\s*$/, "").trim();
    s = s.replace(/\s+(?:\d{1,3}(?:,\d{3})+|\d+(?:\.\d+)?[kKmM]|\d{3,})\s*$/, "").trim();
    return s;
}

function splitTagInput(val) {
    if (Array.isArray(val)) return val.map(v => String(v || "").trim()).filter(Boolean);
    if (typeof val === "string" && val.trim()) {
        return val.split(",").map(s => s.trim()).filter(Boolean);
    }
    return [];
}

function getFilterSchema() {
    return JSON.stringify({
        genres: [],
        themes: [],
        tags: [
            "ahegao", "ai generated", "anal", "anal intercourse", "anthology",
            "bald", "bbm", "bbw", "beauty mark", "big areolae", "big ass",
            "big breasts", "big penis", "bikini", "blackmail", "blindfold",
            "blowjob", "bodystocking", "bondage", "bukkake", "bunny girl",
            "catgirl", "cheating", "collar", "condom", "crossdressing",
            "cunnilingus", "dark skin", "defloration", "demon girl", "dilf",
            "double penetration", "drugs", "elf", "exhibitionism", "fairy",
            "females only", "femdom", "filming", "fingering", "footjob",
            "full censorship", "full color", "futanari", "gag", "garter belt",
            "gender bender", "glasses", "glory hole", "gloves", "gothic lolita",
            "group", "gyaru", "hairy", "handjob", "harem", "horns",
            "huge breasts", "impregnation", "incest", "kemonomimi", "kimono",
            "kissing", "lactation", "lingerie", "maid", "males only",
            "masturbation", "mermaid", "milf", "mind break", "mind control",
            "mosaic censorship", "mother", "multi-work series", "muscle",
            "nakadashi", "netorare", "no penetration", "pantyhose", "paizuri",
            "piercing", "ponytail", "pregnant", "prostitution",
            "rough translation", "saliva", "schoolboy uniform",
            "schoolgirl uniform", "sex toys", "sister", "sleeping",
            "slime girl", "small breasts", "sole female", "sole male",
            "squirting", "stockings", "stomach deformation", "story arc",
            "sweating", "swimsuit", "tail", "tankoubon", "tanlines", "teacher",
            "tentacles", "tights", "tomgirl", "transparent clothing",
            "twintails", "uncensored", "unusual pupils", "urination",
            "very long hair", "virginity", "whip", "x-ray", "yaoi", "yuri",
            "ffm threesome", "mmf threesome"
        ],
        types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
        statuses: [],
        sorts: ["Popular", "Latest"],
        languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
        popularWindows: ["All-Time", "Today", "Week"],
        isDoujinshiSource: true,
        supportsParodies: true,
        supportsExcludeTags: true,
        supportsTagAutocomplete: false,
        supportsArtistAutocomplete: false,
        supportsGroupAutocomplete: false
    });
}

function parseCards(html) {
    if (!html) return "[]";
    const links = safeSelect(html, "a[href*='/d/'], a[href*='gallery/']");
    const seen = {};
    const items = [];

    for (const el of links) {
        const rawHref = (el.attrs && el.attrs.href) || "";
        const m = rawHref.match(/(?:\/d\/|gallery\/)(\d+)/);
        if (!m) continue;
        const id = `${BASE}/d/${m[1]}`;
        if (seen[id]) continue;

        const imgs = safeSelect(el.html, "img");
        let cover = null;
        let altTitle = "";
        for (const img of imgs) {
            cover = pickSrc(img);
            if (cover) {
                altTitle = (img.attrs && img.attrs.alt) || "";
                break;
            }
        }
        if (!cover) continue;

        const title = (altTitle || (el.attrs && el.attrs.title) || el.text || `Gallery #${m[1]}`).replace(/\s+/g, " ").trim();
        if (!title) continue;

        seen[id] = true;
        items.push({ id: id, title: title, coverURL: cover, status: "Completed" });
    }
    return JSON.stringify(items);
}

function fetchCards(url) {
    let html = httpGet(url, HEADERS);
    let parsed = parseCards(html);
    if (parsed === "[]") {
        html = webViewGet(url, 10, "a[href*='/d/']");
        parsed = parseCards(html);
    }
    return parsed;
}

function buildQuery(baseQuery, filters) {
    const parts = [];
    if (baseQuery && String(baseQuery).trim()) parts.push(String(baseQuery).trim());
    const f = filters || {};

    const lang = f.language || "English";
    if (lang && lang !== "All") parts.push(`language:${String(lang).toLowerCase()}`);

    const selType = Array.isArray(f.types)
        ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
        : (f.type && f.type !== "All" ? f.type : null);
    if (selType) parts.push(`category:"${String(selType).toLowerCase()}"`);

    for (const g of splitTagInput(f.genres).concat(splitTagInput(f.themes))) {
        const clean = cleanTagLabel(g);
        if (clean) parts.push(`tag:"${clean.toLowerCase()}"`);
    }
    for (const tok of splitTagInput(f.tags)) {
        const clean = cleanTagLabel(tok);
        if (clean) parts.push(clean.includes(":") ? clean : `tag:"${clean.toLowerCase()}"`);
    }
    for (const p of splitTagInput(f.parodies)) {
        const clean = cleanTagLabel(p);
        if (clean) parts.push(`series:"${clean.toLowerCase()}"`);
    }

    for (const g of splitTagInput(f.excludedGenres).concat(splitTagInput(f.excludedThemes))) {
        const clean = cleanTagLabel(g);
        if (clean) parts.push(`-tag:"${clean.toLowerCase()}"`);
    }
    for (const tok of splitTagInput(f.excludeTags)) {
        const clean = cleanTagLabel(tok).replace(/^-+/, "");
        if (clean) parts.push(clean.includes(":") ? `-${clean}` : `-tag:"${clean.toLowerCase()}"`);
    }
    for (const p of splitTagInput(f.excludedParodies)) {
        const clean = cleanTagLabel(p);
        if (clean) parts.push(`-series:"${clean.toLowerCase()}"`);
    }

    if (f.artist && String(f.artist).trim()) parts.push(`artist:"${String(f.artist).trim().toLowerCase()}"`);
    if (f.group && String(f.group).trim()) parts.push(`group:"${String(f.group).trim().toLowerCase()}"`);

    return parts.join(" ").trim() || "language:english";
}

function mapSort(f) {
    if (f && f.sort === "Latest") return "recent";
    if (f && f.popularWindow === "Today") return "popular-24h";
    if (f && f.popularWindow === "Week") return "popular-7d";
    return "popular";
}

function getPopular(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/search?q=${encodeURIComponent("language:english")}&sort=popular&page=${p}`);
}

function getLatest(page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    return fetchCards(`${BASE}/search?q=${encodeURIComponent("language:english")}&sort=recent&page=${p}`);
}

function getFiltered(filtersJSON, page) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON, {});
    return fetchCards(`${BASE}/search?q=${encodeURIComponent(buildQuery("", f))}&sort=${mapSort(f)}&page=${p}`);
}

function search(query, page, filtersJSON) {
    const p = Math.max(1, parseInt(page, 10) || 1);
    const f = safeJSON(filtersJSON, {});
    return fetchCards(`${BASE}/search?q=${encodeURIComponent(buildQuery(query, f))}&sort=${mapSort(f)}&page=${p}`);
}

function collectLabels(html, selector) {
    const els = safeSelect(html, selector);
    const seen = {};
    const out = [];
    for (const el of els) {
        const label = cleanTagLabel(el.text);
        const key = label.toLowerCase();
        if (label.length > 1 && label.length < 60 && !seen[key]) {
            seen[key] = true;
            out.push(label);
        }
    }
    return out;
}

function getMangaDetails(id) {
    const url = normalizeUrl(id);
    let html = httpGet(url, HEADERS);
    let titles = safeSelect(html, "div#main-info h1, h1");
    if (titles.length === 0) {
        html = webViewGet(url, 10, "h1");
        titles = safeSelect(html, "div#main-info h1, h1");
    }

    const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Doujinshi";
    const covers = safeSelect(html, "div#main-cover img, div.cover img");
    let coverURL = null;
    for (const img of covers) {
        coverURL = pickSrc(img);
        if (coverURL) break;
    }

    const artists = collectLabels(html, "a[href*='/artists/'] span.name, a[href*='/artists/'], a[href*='/artist/']");
    const groups = collectLabels(html, "a[href*='/groups/'] span.name, a[href*='/groups/']");
    const parodies = collectLabels(html, "a[href*='/series/'] span.name, a[href*='/series/']");
    const tags = collectLabels(html, "a[href*='/tags/'] span.name, a[href*='/tags/']");
    const times = safeSelect(html, "time");
    const uploaded = times.length > 0 ? ((times[0].attrs && times[0].attrs.datetime) || times[0].text || "").trim() : "";

    const summaryParts = [];
    if (parodies.length > 0) summaryParts.push("Parodies: " + parodies.join(", "));
    if (groups.length > 0) summaryParts.push("Group: " + groups.join(", "));
    if (uploaded) summaryParts.push("Uploaded: " + uploaded);

    return JSON.stringify({
        id: url,
        title: title || "Doujinshi",
        coverURL: coverURL,
        author: artists.length > 0 ? artists.join(", ") : (groups.length > 0 ? groups.join(", ") : null),
        status: "Completed",
        summary: summaryParts.join("\n"),
        genres: tags,
        tags: tags,
        parodies: parodies,
        artists: artists,
        groups: groups
    });
}

function getChapters(mangaId) {
    const url = normalizeUrl(mangaId);
    const html = httpGet(url, HEADERS);
    const countMatch = (html || "").match(/Pages\s*:?\s*(\d+)/i);
    const pageCount = countMatch ? parseInt(countMatch[1], 10) : null;
    const times = safeSelect(html, "time");
    const uploadedAt = times.length > 0 ? ((times[0].attrs && times[0].attrs.datetime) || times[0].text || "").trim() || null : null;

    return JSON.stringify([{
        id: url,
        title: pageCount ? `Full Gallery (${pageCount} pages)` : "Full Gallery",
        chapterNumber: 1,
        scanlator: "3Hentai",
        uploadedAt: uploadedAt
    }]);
}

function extractGalleryPages(html, galleryId) {
    const thumbs = safeSelect(
        html,
        "div.single-thumb img, div.double-col img, div#thumbnail-gallery img, div.thumbs img"
    );
    const seen = {};
    const pages = [];
    let idx = 0;

    for (const img of thumbs) {
        const raw = pickSrc(img);
        if (!raw) continue;
        if (/\/(?:cover|thumb)\.(jpe?g|png|webp|gif)(\?.*)?$/i.test(raw)) continue;
        if (galleryId && !raw.includes("/" + galleryId + "/") && !/\/\d+t?\.(jpe?g|png|webp|gif)(\?.*)?$/i.test(raw)) {
            continue;
        }
        const full = raw.replace(/\/(\d+)t\.(jpe?g|png|webp|gif)(\?.*)?$/i, "/$1.$2");
        if (!full || seen[full]) continue;
        seen[full] = true;
        pages.push({
            index: idx++,
            imageURL: full,
            headers: { "Referer": BASE + "/" }
        });
    }
    return pages;
}

function getPages(chapterId) {
    const url = normalizeUrl(chapterId);
    const idMatch = url.match(/\/d\/(\d+)/);
    const galleryId = idMatch ? idMatch[1] : "";
    let html = httpGet(url, HEADERS);
    let pages = extractGalleryPages(html, galleryId);
    if (pages.length === 0) {
        html = webViewGet(url, 10, "div.single-thumb img, div.double-col img, div#thumbnail-gallery img");
        pages = extractGalleryPages(html, galleryId);
    }
    return JSON.stringify(pages);
}