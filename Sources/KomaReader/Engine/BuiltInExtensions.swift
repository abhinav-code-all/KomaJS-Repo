import Foundation

/// Built-in JavaScript extensions for KomaReader so popular manga & manhwa sources work out of the box.
public enum BuiltInExtensions {
    public static let all: [ExtensionSource] = [
        mangaDex,
        asuraScans,
        mangaPill,
        mangaBuddy,
        weebCentral,
        mangaKakalot,
        comix,
        mangaKatana,
        hitomi,
        nhentai,
        hentai2Read,
        hentaiRead,
        threeHentai,
        nhentaiXXX,
        toonily,
        mangaFire,
        flameComics,
        webtoon,
        mgeko,
        asmHentai,
        imHentai,
        hentaiFox,
        eHentai,
        vortexScans,
        reaperScans
    ]

    public static let mangaDex = ExtensionSource(
        id: "org.mangadex.en",
        name: "MangaDex (Built-in)",
        version: "1.4.2",
        language: "en",
        baseURL: "https://api.mangadex.org",
        script: mangaDexScript,
        iconURL: "https://mangadex.org/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let asuraScans = ExtensionSource(
        id: "org.asurascans.en",
        name: "Asura Scans (Built-in)",
        version: "1.5.4",
        language: "en",
        baseURL: "https://asurascans.com",
        script: asuraScansScript,
        iconURL: "https://asurascans.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let mangaPill = ExtensionSource(
        id: "org.mangapill.en",
        name: "MangaPill (Built-in)",
        version: "1.3.2",
        language: "en",
        baseURL: "https://mangapill.com",
        script: mangaPillScript,
        iconURL: "https://mangapill.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let mangaBuddy = ExtensionSource(
        id: "org.mangabuddy.en",
        name: "MangaBuddy (Built-in)",
        version: "1.1.3",
        language: "en",
        baseURL: "https://mangabuddy.com",
        script: mangaBuddyScript,
        iconURL: "https://mangabuddy.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let weebCentral = ExtensionSource(
        id: "org.weebcentral.en",
        name: "WeebCentral (Built-in)",
        version: "1.1.3",
        language: "en",
        baseURL: "https://weebcentral.com",
        script: weebCentralScript,
        iconURL: "https://weebcentral.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let mangaKakalot = ExtensionSource(
        id: "org.mangakakalot.en",
        name: "MangaKakalot (Built-in)",
        version: "1.1.3",
        language: "en",
        baseURL: "https://www.mangakakalot.gg",
        script: mangaKakalotScript,
        iconURL: "https://www.mangakakalot.gg/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let comix = ExtensionSource(
        id: "org.comix.en",
        name: "Comix (Built-in)",
        version: "2.3.3",
        language: "en",
        baseURL: "https://comix.li",
        script: comixScript,
        iconURL: "https://comix.li/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let mangaKatana = ExtensionSource(
        id: "org.mangakatana.en",
        name: "MangaKatana (Built-in)",
        version: "1.3.2",
        language: "en",
        baseURL: "https://mangakatana.com",
        script: mangaKatanaScript,
        iconURL: "https://mangakatana.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let hitomi = ExtensionSource(
        id: "org.hitomi.en",
        name: "Hitomi (Built-in)",
        version: "1.2.1",
        language: "en",
        baseURL: "https://hitomi.la",
        script: hitomiScript,
        iconURL: "https://hitomi.la/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let nhentai = ExtensionSource(
        id: "org.nhentai.en",
        name: "NHentai (18+ Built-in)",
        version: "1.4.6",
        language: "en",
        baseURL: "https://nhentai.net",
        script: nhentaiScript,
        iconURL: "https://nhentai.net/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let hentai2Read = ExtensionSource(
        id: "org.hentai2read.en",
        name: "Hentai2Read (18+ Built-in)",
        version: "1.4.3",
        language: "en",
        baseURL: "https://hentai2read.com",
        script: hentai2ReadScript,
        iconURL: "https://hentai2read.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let hentaiRead = ExtensionSource(
        id: "org.hentairead.en",
        name: "HentaiRead (18+ Built-in)",
        version: "1.4.2",
        language: "en",
        baseURL: "https://hentairead.com",
        script: hentaiReadScript,
        iconURL: "https://hentairead.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let threeHentai = ExtensionSource(
        id: "org.threehentai.en",
        name: "3Hentai (18+ Built-in)",
        version: "1.1.1",
        language: "en",
        baseURL: "https://3hentai.net",
        script: threeHentaiScript,
        iconURL: "https://3hentai.net/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let nhentaiXXX = ExtensionSource(
        id: "org.nhentaixxx.en",
        name: "nhentai.xxx (18+ Built-in)",
        version: "1.2.3",
        language: "en",
        baseURL: "https://nhentai.xxx",
        script: nhentaiXXXScript,
        iconURL: "https://nhentai.xxx/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let toonily = ExtensionSource(
        id: "org.toonily.en",
        name: "Toonily (18+ Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://toonily.com",
        script: toonilyScript,
        iconURL: "https://toonily.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let mangaFire = ExtensionSource(
        id: "org.mangafire.en",
        name: "MangaFire (Built-in)",
        version: "1.0.0",
        language: "en",
        baseURL: "https://mangafire.to",
        script: mangaFireScript,
        iconURL: "https://mangafire.to/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let flameComics = ExtensionSource(
        id: "org.flamecomics.en",
        name: "FlameComics (Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://flamecomics.xyz",
        script: flameComicsScript,
        iconURL: "https://flamecomics.xyz/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let webtoon = ExtensionSource(
        id: "org.webtoon.en",
        name: "Webtoon (Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://www.webtoons.com",
        script: webtoonScript,
        iconURL: "https://www.webtoons.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let mgeko = ExtensionSource(
        id: "org.mgeko.en",
        name: "Mgeko (Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://www.mgeko.cc",
        script: mgekoScript,
        iconURL: "https://www.mgeko.cc/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let asmHentai = ExtensionSource(
        id: "org.asmhentai.en",
        name: "AsmHentai (18+ Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://asmhentai.com",
        script: asmHentaiScript,
        iconURL: "https://asmhentai.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let imHentai = ExtensionSource(
        id: "org.imhentai.en",
        name: "IMHentai (18+ Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://imhentai.xxx",
        script: imHentaiScript,
        iconURL: "https://imhentai.xxx/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let hentaiFox = ExtensionSource(
        id: "org.hentaifox.en",
        name: "HentaiFox (18+ Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://hentaifox.com",
        script: hentaiFoxScript,
        iconURL: "https://hentaifox.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let eHentai = ExtensionSource(
        id: "org.ehentai.en",
        name: "E-Hentai (18+ Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://e-hentai.org",
        script: eHentaiScript,
        iconURL: "https://e-hentai.org/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    public static let vortexScans = ExtensionSource(
        id: "org.vortexscans.en",
        name: "Vortex Scans (Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://vortexscans.org",
        script: vortexScansScript,
        iconURL: "https://vortexscans.org/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )

    public static let reaperScans = ExtensionSource(
        id: "org.reaperscans.en",
        name: "Reaper Scans (Built-in)",
        version: "1.0.1",
        language: "en",
        baseURL: "https://reaperscans.com",
        script: reaperScansScript,
        iconURL: "https://reaperscans.com/favicon.ico",
        isEnabled: true,
        isBuiltIn: true
    )


    // MARK: - 1. MangaDex (API v5)
    private static let mangaDexScript = #"""
    const API = "https://api.mangadex.org";
    const HEADERS = JSON.stringify({
        "Accept": "application/json",
        "User-Agent": "KomaReader/1.3 (iOS; SwiftPM)"
    });

    const GENRE_MAP = {
        "Action": "391b0423-d847-456f-aff0-8b0cfc03066b",
        "Adventure": "87cc87cd-a395-47af-b27a-93258283bbc6",
        "Comedy": "4d32cc48-9f00-4cca-9b5a-a39b831d803d",
        "Drama": "b9af3a63-f058-46de-a9a0-e0c13906197a",
        "Fantasy": "cdc58593-87dd-415e-bbc0-2627bf434d6f",
        "Horror": "cdad7e68-1419-41dd-bdce-27753074a640",
        "Isekai": "ace04997-f6bd-436e-b261-779182193d3d",
        "Mystery": "ee968100-4191-4968-93d3-f82d72be7e46",
        "Psychological": "3b60b75c-a2d7-4860-ab56-05f391bb889c",
        "Romance": "423e2eae-a7a2-4a8b-ac03-a8351462d71d",
        "Sci-Fi": "256c8bd9-4904-4360-bf4f-508a76d67183",
        "Slice of Life": "e5301a23-ebd9-49dd-a0cb-2add944c7fe9",
        "Sports": "69964a64-2f90-4d33-beeb-f3ed2875eb4c",
        "Supernatural": "eabc5b4c-6aff-42f3-b657-3e90cbd00b75",
        "Thriller": "07251805-a27e-4d59-b488-f0bfbec15168",
        "Tragedy": "f8f62932-27da-4fe4-8ee1-6779a8c5edba"
    };

    const THEME_MAP = {
        "Demons": "39730448-9a5f-48a2-85b0-a70db87b1233",
        "Harem": "aafb99c1-7f60-43fa-b75f-fc9502ce29c7",
        "Magic": "a1f53773-c69a-4ce5-8cab-fffcd90b1565",
        "Martial Arts": "799c202e-7daa-44eb-9cf7-8a3c0441531e",
        "Monsters": "36fd93ea-e8b8-445e-b836-358f02b3d33d",
        "Office Workers": "92d6d951-ca5e-429c-ac78-451071cbf064",
        "Reincarnation": "0bc90acb-ccc1-44ca-a34a-b9f3a73259d0",
        "School Life": "caaa44eb-cd40-4177-b930-79d3ef2afe87",
        "Time Travel": "292e862b-2d17-4062-90a2-0356caa4ae27",
        "Villainess": "d14322ac-4d6f-4e9b-afd9-629d5f4d8a41"
    };

    const EXTRA_TAG_MAP = {
        "Ecchi": "b29d6a3d-1569-4e7a-8caf-7557bc92cd5d",
        "Murim": "799c202e-7daa-44eb-9cf7-8a3c0441531e",
        "Regression": "292e862b-2d17-4062-90a2-0356caa4ae27",
        "Doujinshi": "b13b2a48-c720-44a9-9c77-39c9979373fb",
        "One-shot": "0234a31e-a729-4e28-9d6a-3f87c4966b9e",
        "Webtoon": "3e2b8dae-350e-4ab8-a8ce-016e844b9f0d",
        "Boys' Love": "5920b825-4181-4a17-beeb-9918b0ff7a30",
        "Girls' Love": "a3c67850-4684-404e-9b7f-c69850ee5da6",
        "Yaoi": "5920b825-4181-4a17-beeb-9918b0ff7a30",
        "Yuri": "a3c67850-4684-404e-9b7f-c69850ee5da6"
    };

    let dynamicTagLookup = null;

    function safeJSON(text, fallback) {
        if (!text || typeof text !== "string" || text.trim().length === 0) return fallback;
        try { return JSON.parse(text); } catch (_) { return fallback; }
    }

    function mdGet(url) {
        const meta = safeJSON(httpGetWithMeta(url, HEADERS), {});
        if (meta.statusCode === 429) {
            throw new Error("MangaDex rate limit (HTTP 429). Wait a moment and retry.");
        }
        const parsed = safeJSON(meta.body || "", {});
        if (parsed.result === "error" && Array.isArray(parsed.errors) && parsed.errors.length > 0) {
            throw new Error(parsed.errors[0].detail || parsed.errors[0].title || "MangaDex API error");
        }
        return parsed;
    }

    function getTagLookup() {
        if (dynamicTagLookup) return dynamicTagLookup;
        const map = {};
        const add = (name, id) => {
            if (name && id) map[String(name).trim().toLowerCase()] = id;
        };
        for (const k of Object.keys(GENRE_MAP)) add(k, GENRE_MAP[k]);
        for (const k of Object.keys(THEME_MAP)) add(k, THEME_MAP[k]);
        for (const k of Object.keys(EXTRA_TAG_MAP)) add(k, EXTRA_TAG_MAP[k]);

        try {
            const res = mdGet(`${API}/manga/tag`);
            if (res && Array.isArray(res.data)) {
                for (const tag of res.data) {
                    const name = tag && tag.attributes && tag.attributes.name && tag.attributes.name.en;
                    if (name && tag.id) add(name, tag.id);
                }
            }
        } catch (_) {
            // Keep static map if /manga/tag fails or is rate-limited
        }

        dynamicTagLookup = map;
        return map;
    }

    function extractUuid(id) {
        const raw = String(id || "").trim();
        const m = raw.match(/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/i);
        return m ? m[0] : raw;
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
            genres: Object.keys(GENRE_MAP),
            themes: Object.keys(THEME_MAP),
            types: ["All", "Manga", "Manhwa", "Manhua", "Doujinshi", "One-shot", "Webtoon"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Cancelled"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: true,
            supportsTagAutocomplete: false
        });
    }

    function pickTitle(attr) {
        if (!attr || !attr.title) return "Untitled";
        return attr.title.en || attr.title["ja-ro"] || Object.values(attr.title)[0] || "Untitled";
    }

    function pickCover(manga) {
        if (!manga || !Array.isArray(manga.relationships)) return null;
        for (const rel of manga.relationships) {
            if (rel.type === "cover_art" && rel.attributes && rel.attributes.fileName) {
                return `https://uploads.mangadex.org/covers/${manga.id}/${rel.attributes.fileName}.512.jpg`;
            }
        }
        return null;
    }

    function extractTagBuckets(attr) {
        const tagEntries = (attr && Array.isArray(attr.tags)) ? attr.tags : [];
        const tagName = (tag) => tag && tag.attributes && tag.attributes.name
            ? tag.attributes.name.en
            : null;
        const tags = Array.from(new Set(tagEntries.map(tagName).filter(Boolean)));
        const genres = Array.from(new Set(tagEntries
            .filter(tag => tag && tag.attributes && tag.attributes.group === "genre")
            .map(tagName).filter(Boolean)));
        const themes = Array.from(new Set(tagEntries
            .filter(tag => tag && tag.attributes && tag.attributes.group === "theme")
            .map(tagName).filter(Boolean)));
        return { tags: tags, genres: genres, themes: themes };
    }

    function mapMangaList(parsed) {
        if (!parsed || !Array.isArray(parsed.data)) return "[]";
        const results = parsed.data.map(m => {
            const buckets = extractTagBuckets(m.attributes);
            return {
                id: m.id,
                title: pickTitle(m.attributes),
                coverURL: pickCover(m),
                status: (m.attributes && m.attributes.status) || null,
                tags: buckets.tags,
                genres: buckets.genres,
                themes: buckets.themes
            };
        });
        return JSON.stringify(results);
    }

    function buildQueryURL(page, queryText, filters) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const offset = (p - 1) * 20;
        const parts = [
            "limit=20",
            `offset=${offset}`,
            "includes%5B%5D=cover_art",
            "availableTranslatedLanguage%5B%5D=en",
            "contentRating%5B%5D=safe",
            "contentRating%5B%5D=suggestive"
        ];
        if (typeof komaNSFWEnabled === "function" && komaNSFWEnabled()) {
            parts.push("contentRating%5B%5D=erotica");
            parts.push("contentRating%5B%5D=pornographic");
        }

        const q = String(queryText || "").trim();
        if (q.length > 0) {
            parts.push(`title=${encodeURIComponent(q)}`);
        }

        const f = filters || {};
        const sort = f.sort || "Popular";
        parts.push("hasAvailableChapters=true");
        if (sort === "Latest") {
            parts.push("order%5BlatestUploadedChapter%5D=desc");
        } else if (sort === "Top Rated") {
            parts.push("order%5Brating%5D=desc");
        } else if (sort === "A-Z") {
            parts.push("order%5Btitle%5D=asc");
        } else if (q.length > 0) {
            parts.push("order%5Brelevance%5D=desc");
        } else {
            parts.push("order%5BfollowedCount%5D=desc");
        }

        if (f.status && f.status !== "Any") {
            parts.push(`status%5B%5D=${encodeURIComponent(String(f.status).toLowerCase())}`);
        }

        const tagLookup = getTagLookup();
        const incUUIDs = new Set();
        const addInc = (name) => {
            if (!name) return;
            const u = tagLookup[String(name).trim().toLowerCase()];
            if (u) incUUIDs.add(u);
        };

        const selType = Array.isArray(f.types)
            ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
            : (f.type && f.type !== "All" ? f.type : null);
        if (selType === "Manga") {
            parts.push("originalLanguage%5B%5D=ja");
        } else if (selType === "Manhwa") {
            parts.push("originalLanguage%5B%5D=ko");
        } else if (selType === "Manhua") {
            parts.push("originalLanguage%5B%5D=zh");
            parts.push("originalLanguage%5B%5D=zh-hk");
        } else if (selType === "Doujinshi" || selType === "One-shot" || selType === "Webtoon") {
            addInc(selType);
        }

        splitTagInput(f.genres).forEach(addInc);
        splitTagInput(f.themes).forEach(addInc);
        splitTagInput(f.tags).forEach(addInc);
        for (const u of incUUIDs) parts.push(`includedTags%5B%5D=${u}`);
        if (incUUIDs.size > 1) parts.push("includedTagsMode=OR");

        const excUUIDs = new Set();
        const addExc = (name) => {
            if (!name) return;
            const u = tagLookup[String(name).trim().toLowerCase()];
            if (u) excUUIDs.add(u);
        };
        splitTagInput(f.excludedGenres).forEach(addExc);
        splitTagInput(f.excludedThemes).forEach(addExc);
        splitTagInput(f.excludeTags).forEach(addExc);
        for (const u of excUUIDs) parts.push(`excludedTags%5B%5D=${u}`);
        if (excUUIDs.size > 0) parts.push("excludedTagsMode=OR");

        return `${API}/manga?${parts.join("&")}`;
    }

    function getPopular(page) {
        return mapMangaList(mdGet(buildQueryURL(page, "", { sort: "Popular" })));
    }

    function getLatest(page) {
        return mapMangaList(mdGet(buildQueryURL(page, "", { sort: "Latest" })));
    }

    function getFiltered(filtersJSON, page) {
        return mapMangaList(mdGet(buildQueryURL(page, "", safeJSON(filtersJSON, {}))));
    }

    function search(query, page, filtersJSON) {
        return mapMangaList(mdGet(buildQueryURL(page, query, safeJSON(filtersJSON, {}))));
    }

    function getMangaDetails(id) {
        const uuid = extractUuid(id);
        const parsed = mdGet(`${API}/manga/${encodeURIComponent(uuid)}?includes%5B%5D=cover_art&includes%5B%5D=author&includes%5B%5D=artist`);
        const m = parsed.data;
        if (!m) {
            return JSON.stringify({ id: uuid, title: "Manga", coverURL: null, author: null, artists: [], status: null, summary: "", genres: [], themes: [], tags: [] });
        }

        const authorNames = [];
        const artistNames = [];
        if (Array.isArray(m.relationships)) {
            for (const rel of m.relationships) {
                if ((rel.type === "author" || rel.type === "artist") && rel.attributes && rel.attributes.name) {
                    const name = String(rel.attributes.name).trim();
                    if (!name) continue;
                    if (rel.type === "author" && !authorNames.includes(name)) authorNames.push(name);
                    if (rel.type === "artist" && !artistNames.includes(name)) artistNames.push(name);
                }
            }
        }
        const authors = authorNames.concat(artistNames.filter(name => !authorNames.includes(name)));

        const buckets = extractTagBuckets(m.attributes);
        const desc = (m.attributes && m.attributes.description && (m.attributes.description.en || Object.values(m.attributes.description)[0])) || "";

        return JSON.stringify({
            id: m.id,
            title: pickTitle(m.attributes),
            coverURL: pickCover(m),
            author: authors.length > 0 ? authors.join(", ") : null,
            artists: artistNames,
            status: (m.attributes && m.attributes.status) || null,
            summary: desc,
            genres: buckets.genres.length > 0 ? buckets.genres : buckets.tags,
            themes: buckets.themes,
            tags: buckets.tags
        });
    }

    function fetchMangaDexChapters(mangaId, langFilter) {
        const uuid = extractUuid(mangaId);
        const all = [];
        const seen = {};
        let offset = 0;
        let total = 3000;
        const ratingParams = [
            "contentRating%5B%5D=safe",
            "contentRating%5B%5D=suggestive"
        ];
        if (typeof komaNSFWEnabled === "function" && komaNSFWEnabled()) {
            ratingParams.push("contentRating%5B%5D=erotica");
            ratingParams.push("contentRating%5B%5D=pornographic");
        }

        while (offset < total && offset < 3000) {
            let url = `${API}/manga/${encodeURIComponent(uuid)}/feed?limit=100&offset=${offset}&includes%5B%5D=scanlation_group&order%5Bchapter%5D=desc&${ratingParams.join("&")}`;
            if (langFilter) url += `&translatedLanguage%5B%5D=${langFilter}`;
            const parsed = mdGet(url);
            if (typeof parsed.total === "number") total = parsed.total;
            if (!Array.isArray(parsed.data) || parsed.data.length === 0) break;

            for (const ch of parsed.data) {
                if (!ch || !ch.id || seen[ch.id]) continue;
                const attr = ch.attributes || {};
                if (attr.externalUrl && (!attr.pages || attr.pages === 0)) continue;
                seen[ch.id] = true;

                const parsedNum = parseFloat(attr.chapter);
                const num = isNaN(parsedNum) ? 0 : parsedNum;
                const chLabel = attr.chapter != null && attr.chapter !== "" ? attr.chapter : "?";
                const label = attr.title ? `Ch. ${chLabel} - ${attr.title}` : `Chapter ${chLabel}`;

                let group = null;
                if (Array.isArray(ch.relationships)) {
                    for (const rel of ch.relationships) {
                        if (rel.type === "scanlation_group" && rel.attributes && rel.attributes.name) {
                            group = rel.attributes.name;
                            break;
                        }
                    }
                }
                all.push({
                    id: ch.id,
                    title: label,
                    chapterNumber: num,
                    scanlator: group,
                    uploadedAt: attr.publishAt || null
                });
            }
            if (parsed.data.length < 100) break;
            offset += 100;
        }
        return all;
    }

    function getChapters(mangaId) {
        let all = fetchMangaDexChapters(mangaId, "en");
        if (all.length === 0) {
            all = fetchMangaDexChapters(mangaId, null);
        }
        return JSON.stringify(all);
    }

    function getPages(chapterId) {
        const uuid = extractUuid(chapterId);
        const parsed = mdGet(`${API}/at-home/server/${encodeURIComponent(uuid)}`);
        if (!parsed.baseUrl || !parsed.chapter || !parsed.chapter.hash) return "[]";
        const baseUrl = parsed.baseUrl;
        const hash = parsed.chapter.hash;
        const dataFiles = Array.isArray(parsed.chapter.data) ? parsed.chapter.data : [];
        const saverFiles = Array.isArray(parsed.chapter.dataSaver) ? parsed.chapter.dataSaver : [];
        const files = dataFiles.length > 0 ? dataFiles : saverFiles;
        const quality = dataFiles.length > 0 ? "data" : "data-saver";
        return JSON.stringify(files.map((file, idx) => ({
            index: idx,
            imageURL: `${baseUrl}/${quality}/${hash}/${file}`,
            headers: { "Referer": "https://mangadex.org/" }
        })));
    }
    """#

    // MARK: - 2. Asura Scans (Live asurascans.com /browse/comics)
    private static let asuraScansScript = ##"""
    const BASE = "https://asurascans.com";
    const BLOCKED_GENRES = [
        "bookmark", "follow", "share", "discord", "reddit", "weekly", "monthly",
        "all", "resources", "search", "login", "register", "home", "series",
        "comics", "novels", "ebooks", "guilds", "users", "announcements"
    ];

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function absUrl(u) {
        if (!u || typeof u !== "string") return null;
        const trimmed = u.trim();
        if (!trimmed) return null;
        if (trimmed.startsWith("//")) return "https:" + trimmed;
        if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
        return trimmed.startsWith("/") ? BASE + trimmed : BASE + "/" + trimmed;
    }

    function normalizeSiteUrl(u) {
        if (!u || typeof u !== "string") return BASE;
        const replaced = u
            .replace(/https?:\/\/(?:www\.)?asuracomic\.net/gi, BASE)
            .replace(/https?:\/\/(?:www\.)?asuratoon\.com/gi, BASE);
        const full = absUrl(replaced) || BASE;
        return full.split("#")[0].split("?")[0].replace(/\/+$/, "");
    }

    function slugifyFilter(value) {
        return String(value || "")
            .toLowerCase()
            .trim()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-+|-+$/g, "");
    }

    function escapeRegex(str) {
        return String(str || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("placeholder") ||
            low.includes("discord") ||
            low.includes("patreon") ||
            low.includes("banner") ||
            low.includes("promo");
    }

    function pickImageSrc(attrs) {
        if (!attrs) return null;
        const candidates = [
            attrs.src,
            attrs["data-src"],
            attrs["data-lazy-src"],
            attrs["data-original"]
        ];
        if (attrs.srcset) {
            const first = String(attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const c of candidates) {
            if (c && !isNoiseImage(c)) return absUrl(c);
        }
        return null;
    }

    function isBadTitle(t) {
        if (!t || t.length < 2) return true;
        const low = t.toLowerCase();
        return /^[\d.\s★☆]+$/.test(t) ||
            /^\d+\s*chapters?$/i.test(t) ||
            /^(ongoing|completed|hiatus|dropped|bookmark|new|hot|read the novel)$/i.test(t) ||
            low.includes("rating") ||
            low.includes("review") ||
            /^chapter\s*\d+/i.test(t);
    }

    function extractTitle(html) {
        const titles = safeSelect(
            html,
            "div.series-title h1, div.title h1, h1.manga-title, h1.title, main h1, h1, span.title, h2"
        );
        for (const el of titles) {
            const t = (el.text || "").trim();
            if (!isBadTitle(t)) return t;
        }
        return null;
    }

    function extractStatus(text) {
        if (!text) return null;
        const m = String(text).match(/\b(ongoing|completed|hiatus|dropped|season\s*end)\b/i);
        if (!m) return null;
        const raw = m[1].toLowerCase();
        if (raw.startsWith("season")) return "Hiatus";
        return raw.charAt(0).toUpperCase() + raw.slice(1);
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror",
                "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life",
                "Sports", "Supernatural", "Thriller", "Martial Arts", "Murim",
                "Isekai", "Reincarnation", "Regression", "System", "Tower",
                "Dungeon", "Academy", "Magic", "Monsters", "Demons", "Villainess",
                "Ecchi", "Harem", "Shounen", "Seinen", "Tragedy", "Time Travel"
            ],
            themes: [],
            types: [],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Dropped"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = normalizeSiteUrl(href).replace(BASE, "");
        if (!path || path.includes("/chapter") || path.includes("/novel") || path.includes("/ebook")) {
            return false;
        }
        return /^\/(?:series|comics)\/[a-zA-Z0-9\-_]+$/.test(path);
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = safeSelect(html, "a[href*='/series/'], a[href*='/comics/']");
        const seen = {};
        const items = [];

        for (const el of links) {
            const href = el.attrs && el.attrs.href;
            if (!isSeriesHref(href)) continue;
            const id = normalizeSiteUrl(href);
            if (seen[id]) continue;

            const imgs = safeSelect(el.html, "img");
            let cover = null;
            for (const img of imgs) {
                cover = pickImageSrc(img.attrs);
                if (cover) break;
            }
            if (!cover) continue;

            let title = ((el.attrs && el.attrs.title) || "").trim();
            if (isBadTitle(title)) title = "";

            if (!title) {
                const spans = safeSelect(el.html, "h3, h4, h2, span.font-bold, span.text-sm.font-bold, div.title, p.font-bold");
                for (const sp of spans) {
                    const t = (sp.text || "").trim();
                    if (!isBadTitle(t)) {
                        title = t;
                        break;
                    }
                }
            }
            if (!title && imgs.length > 0) {
                const alt = ((imgs[0].attrs && imgs[0].attrs.alt) || "").trim();
                if (!isBadTitle(alt)) title = alt;
            }
            if (!title) continue;

            seen[id] = true;
            items.push({
                id: id,
                title: title,
                coverURL: cover,
                status: extractStatus(el.text)
            });
        }
        return JSON.stringify(items);
    }

    function fetchAndParseCards(url) {
        const hdrs = JSON.stringify({
            "Referer": BASE + "/",
            "Accept": "text/html,application/xhtml+xml"
        });
        let html = httpGet(url, hdrs);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "a[href*='/series/'], a[href*='/comics/']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${p}&order=popular`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${p}&order=popular`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${p}&order=update`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${p}&order=update`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        let f = {};
        try { f = JSON.parse(filtersJSON || "{}"); } catch (_) { f = {}; }

        const orderMap = {
            "Popular": "popular",
            "Latest": "update",
            "Top Rated": "rating",
            "A-Z": "title"
        };
        let url = `${BASE}/browse/comics?page=${p}&order=${orderMap[f.sort] || "popular"}`;

        if (f.status && f.status !== "Any") {
            url += `&status=${encodeURIComponent(slugifyFilter(f.status))}`;
        }
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slugs = f.genres.map(slugifyFilter).filter(Boolean);
            if (slugs.length > 0) {
                url += `&genres=${encodeURIComponent(slugs.join(","))}`;
            }
        }

        const browse = fetchAndParseCards(url);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(url.replace("/browse/comics?", "/browse?"));
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);

        const enc = encodeURIComponent(q);
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${p}&name=${enc}`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${p}&name=${enc}`);
    }

    function getMangaDetails(id) {
        const url = normalizeSiteUrl(id);
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        let title = extractTitle(html);

        if (!title) {
            html = webViewGet(url, 10, "h1, main img");
            title = extractTitle(html);
        }

        const covers = safeSelect(html, "img[src*='covers'], img[alt*='poster'], div.cover img, main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickImageSrc(img.attrs);
            if (coverURL) break;
        }

        const descs = safeSelect(
            html,
            "span.font-medium.text-sm.text-\\[\\#A2A2A2\\], div.prose p, div.description, p.summary, main p"
        );
        const summary = descs
            .map(d => (d.text || "").trim())
            .filter(t => t.length > 15 && !/enable javascript|asura\+|subscribe/i.test(t))
            .slice(0, 3)
            .join("\n");

        const genreEls = safeSelect(
            html,
            "a[href*='genres='], a[href*='/genres/'], div.genres a, button[class*='bg-\\[#343434\\]']"
        );
        const genreSeen = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const key = t.toLowerCase();
            if (t.length > 1 && t.length < 28 && !BLOCKED_GENRES.includes(key) && !genreSeen[key]) {
                genreSeen[key] = true;
                genres.push(t);
            }
        }

        let author = null;
        let status = null;
        const metaBlocks = safeSelect(html, "div.grid div, dl div, main span, main p");
        for (const el of metaBlocks) {
            const txt = (el.text || "").replace(/\s+/g, " ").trim();
            if (!author && /^author\s*:?\s*(.+)$/i.test(txt)) {
                const val = txt.replace(/^author\s*:?\s*/i, "").trim();
                if (val && val !== "_" && val !== "-" && val.length < 80) author = val;
            }
            if (!status && /^status\s*:?\s*(.+)$/i.test(txt)) {
                status = extractStatus(txt);
            }
            if (author && status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Series",
            coverURL: coverURL,
            author: author,
            artists: author ? [author] : [],
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeSiteUrl(mangaId);
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        const slugMatch = url.match(/\/(?:series|comics)\/([^\/?#]+)/);
        const slug = slugMatch ? slugMatch[1] : "";
        const slugRegex = slug ? new RegExp(`/(?:series|comics)/${escapeRegex(slug)}/chapter`, "i") : null;

        let html = httpGet(url, hdrs);
        let links = safeSelect(html, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']");

        if (links.length <= 5) {
            const wvHtml = webViewGet(url, 10, "a[href*='/chapter']");
            const wvLinks = safeSelect(wvHtml, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']");
            if (wvLinks.length > links.length) {
                html = wvHtml;
                links = wvLinks;
            }
        }

        const byNum = {};
        const seenFallback = {};
        const fallback = [];
        const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|last\s+week|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

        for (const el of links) {
            const rawHref = el.attrs && el.attrs.href;
            if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
            const href = normalizeSiteUrl(rawHref);
            if (!href || href.includes("/novel")) continue;
            if (slugRegex && !slugRegex.test(href)) continue;

            const rawText = (el.text || "").replace(/\s+/g, " ").trim();
            const dateMatch = rawText.match(dateRegex);
            const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

            const urlNum = href.match(/\/chapter[\/-](\d+(?:\.\d+)?)(?:$|[\/?#])/i);
            const textNum = cleanedText.match(/Chapter\s*(\d+(?:\.\d+)?)/i);
            const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1]) : NaN);

            const isGeneric = !cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText);
            const title = isGeneric
                ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
                : cleanedText;

            const entry = {
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Asura Scans",
                uploadedAt: dateMatch ? dateMatch[0] : null
            };

            if (!isNaN(num)) {
                const key = String(num);
                const prev = byNum[key];
                if (!prev || (!prev.uploadedAt && entry.uploadedAt) || (prev.title === `Chapter ${num}` && entry.title !== prev.title)) {
                    byNum[key] = entry;
                }
            } else if (!seenFallback[href]) {
                seenFallback[href] = true;
                fallback.push(entry);
            }
        }

        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = normalizeSiteUrl(chapterId);
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        const selector = "img[src*='asura-images/chapters'], img[alt*='chapter page'], main img[src*='cdn'], div.reader-area img, div#reader img";
        let html = httpGet(url, hdrs);
        let imgs = safeSelect(html, selector);
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = safeSelect(html, selector);
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = pickImageSrc(img.attrs);
            if (!src || src.includes("cover") || src.includes("avatar") || src.includes("logo")) continue;
            pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
    """##

    // MARK: - 3. MangaPill
    private static let mangaPillScript = #"""

        const BASE = "https://mangapill.com";
        const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [
                    "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
                    "Historical", "Horror", "Isekai", "Josei", "Martial Arts", "Mature",
                    "Mecha", "Mystery", "Psychological", "Romance", "Sci-Fi", "Seinen",
                    "Shoujo", "Shounen", "Slice of Life", "Smut", "Sports",
                    "Supernatural", "Thriller", "Tragedy", "Yaoi", "Yuri"
                ],
                themes: [
                    "Academy", "Demons", "Harem", "Isekai", "Magic", "Monsters",
                    "Murim", "Office Workers", "Regression", "Reincarnation",
                    "School Life", "System", "Time Travel", "Tower/Dungeon"
                ],
                types: ["Any", "Manga", "Manhwa", "Manhua", "Doujinshi", "One-shot", "Webtoon"],
                statuses: ["Any", "Publishing", "Finished", "On Hiatus"],
                sorts: ["Popular", "Latest"],
                supportsExcludeTags: true,
                supportsTagAutocomplete: true
            });
        }

        function absUrl(u) {
            if (!u) return null;
            if (u.startsWith("http")) return u;
            return u.startsWith("/") ? BASE + u : BASE + "/" + u;
        }

        function pickImgSrc(img) {
            if (!img || !img.attrs) return null;
            const candidates = [img.attrs["data-src"], img.attrs["data-lazy-src"], img.attrs.src];
            for (const c of candidates) {
                if (c && !c.startsWith("data:") && c.trim().length > 0) return absUrl(c.trim());
            }
            if (img.attrs.srcset) {
                const first = img.attrs.srcset.split(",")[0].trim().split(" ")[0];
                if (first && !first.startsWith("data:")) return absUrl(first);
            }
            return null;
        }

        function parseList(html) {
            if (!html) return "[]";
            const links = JSON.parse(htmlSelect(html, "a[href*='/manga/']") || "[]");
            const seen = {};
            const items = [];
            for (const el of links) {
                const href = absUrl(el.attrs && el.attrs.href);
                if (!href || seen[href]) continue;
                const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
                if (imgs.length === 0) continue;
                seen[href] = true;
                let title = (imgs[0].attrs.alt || el.text || "").replace(/\s+cover$/i, "").trim();
                if (!title) continue;
                items.push({
                    id: href,
                    title: title,
                    coverURL: pickImgSrc(imgs[0]),
                    status: null
                });
            }
            return JSON.stringify(items);
        }

        function getPopular(page) {
            if (page > 1) return parseList(httpGet(`${BASE}/search?page=${page}`, HEADERS));
            return parseList(httpGet(`${BASE}/mangas/new`, HEADERS));
        }

        function getLatest(page) {
            const html = httpGet(`${BASE}/chapters?page=${page}`, HEADERS);
            const direct = parseList(html);
            if (direct !== "[]") return direct;
            const cards = JSON.parse(htmlSelect(html, "div.grid > div") || "[]");
            const seen = {};
            const items = [];
            for (const c of cards) {
                const mLinks = JSON.parse(htmlSelect(c.html, "a[href*='/manga/']") || "[]");
                if (mLinks.length === 0) continue;
                const href = absUrl(mLinks[0].attrs && mLinks[0].attrs.href);
                if (!href || seen[href]) continue;
                const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
                const title = (mLinks[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
                if (!title) continue;
                seen[href] = true;
                items.push({ id: href, title: title, coverURL: imgs.length > 0 ? pickImgSrc(imgs[0]) : null, status: null });
            }
            return JSON.stringify(items);
        }

        function getFiltered(filtersJSON, page) {
            const f = JSON.parse(filtersJSON || "{}");
            let url = `${BASE}/search?page=${page}`;
            const statusMap = {
                "Publishing": "publishing",
                "Ongoing": "publishing",
                "Finished": "finished",
                "Completed": "finished",
                "On Hiatus": "on hiatus",
                "Hiatus": "on hiatus"
            };
            if (f.status && statusMap[f.status]) {
                url += `&status=${encodeURIComponent(statusMap[f.status])}`;
            }
            if (f.types && Array.isArray(f.types) && f.types.length > 0) {
                const firstType = f.types.find(t => t && t !== "All" && !t.startsWith("Exclude:"));
                if (firstType) url += `&type=${encodeURIComponent(firstType.toLowerCase())}`;
            }
            if (Array.isArray(f.genres)) {
                f.genres.forEach(g => url += `&genre=${encodeURIComponent(g.trim().toLowerCase().replace(/\s+/g, "-"))}`);
            }
            if (Array.isArray(f.themes)) {
                f.themes.forEach(t => url += `&genre=${encodeURIComponent(t.trim().toLowerCase().replace(/\s+/g, "-"))}`);
            }
            return parseList(httpGet(url, HEADERS));
        }

        function search(query, page) {
            return parseList(httpGet(`${BASE}/search?q=${encodeURIComponent(query)}&page=${page}`, HEADERS));
        }

        function getMangaDetails(id) {
            const url = absUrl(id);
            const html = httpGet(url, HEADERS);
            const titles = JSON.parse(htmlSelect(html, "h1") || "[]");
            const covers = JSON.parse(htmlSelect(html, "div.flex-shrink-0 img, main img") || "[]");
            const descs = JSON.parse(htmlSelect(html, "p.text-sm.text--secondary") || "[]");
            const genreEls = JSON.parse(htmlSelect(html, "a[href*='/search?genre=']") || "[]");
            return JSON.stringify({
                id: url,
                title: titles.length > 0 ? titles[0].text.trim() : "Manga",
                coverURL: covers.length > 0 ? absUrl(covers[0].attrs["data-src"] || covers[0].attrs.src) : null,
                author: null,
                status: null,
                summary: descs.length > 0 ? descs[0].text.trim() : "",
                genres: genreEls.map(g => g.text.trim()).filter(Boolean)
            });
        }

        function getChapters(mangaId) {
            const html = httpGet(absUrl(mangaId), HEADERS);
            const links = JSON.parse(htmlSelect(html, "div#chapters a[href*='/chapters/']") || "[]");
            const chapters = [];
            for (const el of links) {
                const href = absUrl(el.attrs && el.attrs.href);
                if (!href) continue;
                const rawText = (el.text || "").trim();
                const titleAttr = (el.attrs && el.attrs.title) || "";
                const dateMatch = (rawText + " " + titleAttr).match(/(\d+\s+(?:min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|\d{4}-\d{2}-\d{2}|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i);
                const title = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim() || "Chapter";
                const m = title.match(/(\d+(?:\.\d+)?)/);
                chapters.push({
                    id: href,
                    title: title,
                    chapterNumber: m ? parseFloat(m[1]) : 0,
                    scanlator: "MangaPill",
                    uploadedAt: dateMatch ? dateMatch[0] : null
                });
            }
            return JSON.stringify(chapters);
        }

        function getPages(chapterId) {
            const html = httpGet(absUrl(chapterId), HEADERS);
            const imgs = JSON.parse(htmlSelect(html, "chapter-page img, picture img") || "[]");
            const pages = [];
            let idx = 0;
            for (const img of imgs) {
                const src = img.attrs && (img.attrs["data-src"] || img.attrs.src);
                if (!src) continue;
                pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 4. MangaBuddy
    private static let mangaBuddyScript = #"""
    const BASE = "https://mangabuddy.com";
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

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        const trimmed = text.trim();
        if (!trimmed || (trimmed[0] !== "{" && trimmed[0] !== "[")) return null;
        try {
            return JSON.parse(trimmed);
        } catch (_) {
            return null;
        }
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

    function slugify(value) {
        return String(value || "")
            .toLowerCase()
            .trim()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-+|-+$/g, "");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("placeholder") ||
            low.includes("banner") ||
            low.includes("discord");
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const c of candidates) {
            if (c && !isNoiseImage(c)) return absUrl(c);
        }
        return null;
    }

    function normalizeStatus(raw) {
        if (!raw) return null;
        const low = String(raw).toLowerCase();
        if (low.includes("ongoing")) return "Ongoing";
        if (low.includes("complet")) return "Completed";
        if (low.includes("hiatus")) return "Hiatus";
        return null;
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Doujinshi", "Drama", "Ecchi",
                "Fantasy", "Harem", "Historical", "Horror", "Isekai", "Josei",
                "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen",
                "Slice of Life", "Smut", "Sports", "Supernatural", "Thriller",
                "Tragedy", "Yaoi", "Yuri"
            ],
            themes: [],
            types: [],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function parseCards(html) {
        if (!html) return "[]";

        // 1. Handle JSON responses if returned by an API endpoint
        const parsed = safeJSON(html);
        if (parsed) {
            const rawList = Array.isArray(parsed)
                ? parsed
                : (parsed.data || parsed.items || parsed.results || (parsed.result && parsed.result.items) || []);
            if (Array.isArray(rawList) && rawList.length > 0) {
                const seenJson = {};
                const out = [];
                for (const m of rawList) {
                    if (!m || typeof m !== "object") continue;
                    const slug = m.slug || m.hash_id || m.id || "";
                    const title = String(m.title || m.name || "").trim();
                    if (!slug || !title) continue;
                    const id = String(slug).startsWith("http") ? normalizeUrl(slug) : `${BASE}/${String(slug).replace(/^\/+/, "")}`;
                    if (seenJson[id]) continue;
                    seenJson[id] = true;

                    const rawCover = m.cover || m.cover_url || m.poster || null;
                    let coverURL = null;
                    if (typeof rawCover === "string" && !isNoiseImage(rawCover)) {
                        coverURL = absUrl(rawCover);
                    } else if (rawCover && typeof rawCover === "object") {
                        const picked = rawCover.large || rawCover.medium || rawCover.small || rawCover.url || null;
                        if (picked && !isNoiseImage(picked)) coverURL = absUrl(picked);
                    }
                    out.push({
                        id: id,
                        title: title,
                        coverURL: coverURL,
                        status: normalizeStatus(m.status)
                    });
                }
                if (out.length > 0) return JSON.stringify(out);
            }
        }

        // 2. HTML card parsing
        const items = [];
        const seen = {};
        const blocked = [
            "/auth/", "/genres/", "/popular", "/latest", "/search", "/history",
            "/bookmark", "/home", "/top-", "/top/", "/status/", "/authors/", "/novel"
        ];
        const cards = safeSelect(html, "div.book-item, div.latest-item, div.comic-item, div.item");

        for (const c of cards) {
            const links = safeSelect(c.html, "div.title a, h3 a, a");
            if (links.length === 0) continue;
            const rawHref = (links[0].attrs && links[0].attrs.href) || "";
            const href = normalizeUrl(rawHref);
            const path = href.replace(BASE, "");
            if (!path || path === "/" || path.includes("/chapter") || blocked.some(b => path.startsWith(b))) continue;
            if (seen[href]) continue;

            const imgs = safeSelect(c.html, "img");
            let cover = null;
            let altTitle = "";
            for (const img of imgs) {
                cover = pickSrc(img);
                if (cover) {
                    altTitle = (img.attrs && img.attrs.alt) || "";
                    break;
                }
            }
            const linkAttrs = links[0].attrs || {};
            const title = (linkAttrs.title || links[0].text || altTitle || "").replace(/\s+/g, " ").trim();
            if (!title || !cover) continue;

            seen[href] = true;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }

        // 3. Fallback for root-level /<slug> card templates
        if (items.length === 0) {
            const allLinks = safeSelect(html, "a[href^='/']");
            for (const el of allLinks) {
                const rawHref = (el.attrs && el.attrs.href) || "";
                const cleanPath = rawHref.split("?")[0].split("#")[0];
                if (!cleanPath || cleanPath === "/" || cleanPath.includes("/chapter")) continue;
                if (blocked.some(b => cleanPath.startsWith(b))) continue;
                if (!/^\/[a-zA-Z0-9\-_]+\/?$/.test(cleanPath)) continue;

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

                const href = normalizeUrl(cleanPath);
                if (seen[href]) continue;
                const title = ((el.attrs && el.attrs.title) || altTitle || el.text || "").replace(/\s+/g, " ").trim();
                if (!title) continue;

                seen[href] = true;
                items.push({ id: href, title: title, coverURL: cover, status: null });
            }
        }

        return JSON.stringify(items);
    }

    function fetchAndParse(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "div.book-item, div.latest-item, a[href^='/'] img");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const main = fetchAndParse(`${BASE}/status/all?sort=views&page=${p}`);
        if (main !== "[]") return main;
        return fetchAndParse(`${BASE}/popular?page=${p}`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const main = fetchAndParse(`${BASE}/status/all?sort=updated_at&page=${p}`);
        if (main !== "[]") return main;
        return fetchAndParse(`${BASE}/latest?page=${p}`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const sortMap = { "Popular": "views", "Latest": "updated_at", "Top Rated": "rating" };
        const sort = sortMap[f.sort] || "views";

        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slug = slugify(f.genres[0]);
            if (slug) {
                return fetchAndParse(`${BASE}/genres/${encodeURIComponent(slug)}?sort=${sort}&page=${p}`);
            }
        }

        const statusSlug = (f.status && f.status !== "Any") ? slugify(f.status) : "all";
        return fetchAndParse(`${BASE}/status/${encodeURIComponent(statusSlug)}?sort=${sort}&page=${p}`);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        return fetchAndParse(`${BASE}/search?q=${encodeURIComponent(q)}&page=${p}`);
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "div.name.box h1, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "div.name.box h1, h1");
            titles = safeSelect(html, "div.name.box h1, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Manga";
        const covers = safeSelect(html, "div.img-cover img, main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "div.section-body.summary p, p.content");
        const summary = descs.map(d => (d.text || "").replace(/\s+/g, " ").trim()).filter(Boolean).join("\n");

        const genreEls = safeSelect(html, "div.meta-data a[href*='/genres/'], a[href*='/genres/']");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").replace(/,$/, "").trim();
            const k = t.toLowerCase();
            if (t.length > 1 && t.length < 32 && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        const authorEls = safeSelect(html, "div.meta-data a[href*='/authors/'], a[href*='/authors/']");
        const authors = Array.from(new Set(authorEls.map(a => (a.text || "").replace(/,$/, "").trim()).filter(Boolean)));

        const statusEls = safeSelect(html, "div.meta-data a[href*='/status/'], a[href*='/status/']");
        let status = null;
        for (const s of statusEls) {
            status = normalizeStatus(s.text);
            if (status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Manga",
            coverURL: coverURL,
            author: authors.length > 0 ? authors.join(", ") : null,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        const xhrHeaders = JSON.stringify({ "Referer": url, "X-Requested-With": "XMLHttpRequest" });
        const slug = url.replace(BASE, "").replace(/^\/+|\/+$/g, "").split("/")[0];
        let rows = [];

        const detailHtml = httpGet(url, HEADERS);
        const bookIdMatch = (detailHtml || "").match(/var\s+bookId\s*=\s*['"]?(\d+)['"]?/i)
            || (detailHtml || "").match(/book_id\s*[:=]\s*['"]?(\d+)['"]?/i);
        const apiKey = bookIdMatch ? bookIdMatch[1] : slug;

        if (apiKey) {
            const apiHtml = httpGet(`${BASE}/api/manga/${apiKey}/chapters?source=detail`, xhrHeaders);
            rows = safeSelect(apiHtml, "li, a[href*='/chapter']");
        }
        if (rows.length === 0 && slug && apiKey !== slug) {
            const apiHtml2 = httpGet(`${BASE}/api/manga/${slug}/chapters?source=detail`, xhrHeaders);
            rows = safeSelect(apiHtml2, "li, a[href*='/chapter']");
        }
        if (rows.length === 0 && detailHtml) {
            rows = safeSelect(detailHtml, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a");
        }
        if (rows.length === 0) {
            const wvHtml = webViewGet(url, 10, "ul#chapter-list li, div.chapter-list li, a[href*='/chapter']");
            rows = safeSelect(wvHtml, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a");
        }

        const seen = {};
        const chapters = [];
        const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

        for (const el of rows) {
            const links = (el.attrs && el.attrs.href) ? [el] : safeSelect(el.html, "a");
            if (links.length === 0) continue;
            const href = normalizeUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href] || !href.includes("chapter")) continue;
            seen[href] = true;

            const times = safeSelect(el.html, "time, span.chapter-update, span.time");
            let uploadedAt = times.length > 0 ? (times[0].text || "").trim() : null;

            const rawText = (links[0].text || "").replace(/\s+/g, " ").trim();
            const dateMatch = rawText.match(dateRegex);
            if (!uploadedAt && dateMatch) uploadedAt = dateMatch[0];
            const title = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim() || "Chapter";

            const urlNum = href.match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
            const textNum = title.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
            const rawNum = urlNum ? urlNum[1].replace("-", ".") : (textNum ? textNum[1] : null);
            const num = rawNum ? parseFloat(rawNum) : 0;

            chapters.push({
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "MangaBuddy",
                uploadedAt: uploadedAt || null
            });
        }

        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        if (!html) return [];
        const seen = {};
        const pages = [];
        let idx = 0;

        // 1. Fast path: MangaBuddy often embeds comma-separated URLs in `var chapImages = '...'`
        const varMatch = html.match(/var\s+chapImages\s*=\s*['"]([^'"]+)['"]/i);
        if (varMatch && varMatch[1]) {
            const rawUrls = varMatch[1].split(",");
            for (const raw of rawUrls) {
                const src = absUrl(raw.trim());
                if (!src || isNoiseImage(src) || seen[src]) continue;
                seen[src] = true;
                pages.push({
                    index: idx++,
                    imageURL: src,
                    headers: { "Referer": BASE + "/" }
                });
            }
            if (pages.length > 0) return pages;
        }

        // 2. DOM image path
        const imgs = safeSelect(html, "div#chapter-images img, div.chapter-image img");
        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = normalizeUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div#chapter-images img, div.chapter-image img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 5. WeebCentral
    private static let weebCentralScript = #"""
    const BASE = "https://weebcentral.com";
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

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        try {
            return JSON.parse(text);
        } catch (_) {
            return null;
        }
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

    function isNoiseImage(src, alt) {
        if (!src) return true;
        const low = src.toLowerCase();
        const lowAlt = String(alt || "").toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("brand") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            lowAlt.includes("logo");
    }

    function pickImgSrc(img) {
        if (!img || !img.attrs) return null;
        const alt = img.attrs.alt || "";
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const c of candidates) {
            if (c && !isNoiseImage(c, alt)) return absUrl(c);
        }
        return null;
    }

    function normalizeStatus(raw) {
        if (!raw) return null;
        const low = String(raw).toLowerCase();
        if (low.includes("ongoing")) return "Ongoing";
        if (low.includes("complet")) return "Completed";
        if (low.includes("hiatus")) return "Hiatus";
        if (low.includes("cancel") || low.includes("drop")) return "Canceled";
        return null;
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
            genres: [
                "Action", "Adventure", "Comedy", "Doujinshi", "Drama", "Ecchi",
                "Fantasy", "Harem", "Historical", "Horror", "Isekai", "Josei",
                "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen",
                "Slice of Life", "Smut", "Sports", "Supernatural", "Thriller",
                "Tragedy", "Yaoi", "Yuri"
            ],
            themes: [
                "Academy", "Demons", "Magic", "Monsters", "Murim",
                "Office Workers", "Regression", "Reincarnation", "School Life",
                "System", "Time Travel", "Tower/Dungeon"
            ],
            types: ["All", "Manga", "Manhwa", "Manhua", "OEL", "One-shot"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Canceled"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: true,
            supportsTagAutocomplete: false
        });
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = safeSelect(html, "a[href*='/series/']");
        const seen = {};
        const items = [];

        for (const el of links) {
            const rawHref = el.attrs && el.attrs.href;
            if (!rawHref) continue;
            const href = normalizeUrl(rawHref);
            if (!href || seen[href]) continue;

            const imgs = safeSelect(el.html, "img");
            let cover = null;
            let altTitle = "";
            for (const img of imgs) {
                cover = pickImgSrc(img);
                if (cover) {
                    altTitle = (img.attrs && img.attrs.alt) || "";
                    break;
                }
            }
            if (!cover) continue;

            const title = (altTitle || el.text || "").replace(/\s+cover$/i, "").replace(/\s+/g, " ").trim();
            if (!title) continue;

            seen[href] = true;
            items.push({
                id: href,
                title: title,
                coverURL: cover,
                status: null
            });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "a[href*='/series/']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/search/data?limit=24&offset=${(p - 1) * 24}&sort=Popularity&order=Descending`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/search/data?limit=24&offset=${(p - 1) * 24}&sort=Latest%20Updates&order=Descending`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const offset = (p - 1) * 24;
        const sortMap = {
            "Popular": "Popularity",
            "Latest": "Latest Updates",
            "Top Rated": "Subscribers",
            "A-Z": "Alphabet"
        };
        const parts = [
            "limit=24",
            `offset=${offset}`,
            `sort=${encodeURIComponent(sortMap[f.sort] || "Popularity")}`,
            `order=${f.sort === "A-Z" ? "Ascending" : "Descending"}`
        ];

        if (f.status && f.status !== "Any") {
            const st = f.status === "Completed" ? "Complete" : f.status;
            parts.push(`included_status=${encodeURIComponent(st)}`);
        }
        const selType = Array.isArray(f.types)
            ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
            : (f.type && f.type !== "All" ? f.type : null);
        if (selType) {
            parts.push(`included_type=${encodeURIComponent(selType)}`);
        }

        const incTags = []
            .concat(splitTagInput(f.genres))
            .concat(splitTagInput(f.themes))
            .concat(splitTagInput(f.tags));
        for (const t of Array.from(new Set(incTags))) {
            parts.push(`included_tag=${encodeURIComponent(t)}`);
        }

        const excTags = []
            .concat(splitTagInput(f.excludedGenres))
            .concat(splitTagInput(f.excludedThemes))
            .concat(splitTagInput(f.excludeTags));
        for (const t of Array.from(new Set(excTags))) {
            parts.push(`excluded_tag=${encodeURIComponent(t)}`);
        }

        return fetchCards(`${BASE}/search/data?${parts.join("&")}`);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        return fetchCards(`${BASE}/search/data?limit=24&offset=${(p - 1) * 24}&text=${encodeURIComponent(q)}`);
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1");
            titles = safeSelect(html, "h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").trim() : "Manga";
        const allImgs = safeSelect(html, "section picture img, img[src*='compsci88'], img[src*='leanbox'], img[alt*='cover'], main img");
        let coverURL = null;
        for (const img of allImgs) {
            coverURL = pickImgSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "p.whitespace-pre-line, section p");
        const summary = descs
            .map(d => (d.text || "").trim())
            .filter(t => t.length > 10)
            .slice(0, 3)
            .join("\n");

        const genreEls = safeSelect(html, "a[href*='included_tag=']");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const k = t.toLowerCase();
            if (t.length > 1 && t.length < 30 && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        const authorEls = safeSelect(html, "a[href*='author=']");
        const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

        const statusEls = safeSelect(html, "a[href*='included_status=']");
        let status = null;
        for (const s of statusEls) {
            status = normalizeStatus(s.text);
            if (status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Manga",
            coverURL: coverURL,
            author: authors.length > 0 ? authors.join(", ") : null,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        const idMatch = url.match(/\/series\/([^\/?#]+)/);
        const listUrl = idMatch
            ? `${BASE}/series/${idMatch[1]}/full-chapter-list`
            : `${url.replace(/\/[^\/]+$/, "")}/full-chapter-list`;

        let html = httpGet(listUrl, HEADERS);
        let links = safeSelect(html, "a[href*='/chapters/']");
        if (links.length === 0) {
            html = webViewGet(listUrl, 10, "a[href*='/chapters/']");
            links = safeSelect(html, "a[href*='/chapters/']");
        }

        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = normalizeUrl(el.attrs && el.attrs.href);
            if (!href || seen[href]) continue;
            seen[href] = true;

            const spans = safeSelect(el.html, "span.grow span, span");
            let rawTitle = "";
            for (const sp of spans) {
                const txt = (sp.text || "").trim();
                if (txt && !txt.includes("Last Read") && !/^\d{4}-\d{2}-\d{2}T/.test(txt)) {
                    rawTitle = txt;
                    break;
                }
            }
            if (!rawTitle) {
                rawTitle = (el.text || "")
                    .replace(/Last Read/gi, "")
                    .replace(/\d{4}-\d{2}-\d{2}T[\d:.]+Z?/g, "")
                    .replace(/\s+/g, " ")
                    .trim();
            }
            const title = rawTitle || "Chapter";
            const chMatch = title.match(/(?:Chapter|Ch\.?|Episode|Ep\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
            const times = safeSelect(el.html, "time");
            const uploadedAt = times.length > 0 ? ((times[0].attrs && times[0].attrs.datetime) || (times[0].text || "").trim() || null) : null;

            chapters.push({
                id: href,
                title: title,
                chapterNumber: chMatch ? parseFloat(chMatch[1]) : 0,
                scanlator: "WeebCentral",
                uploadedAt: uploadedAt
            });
        }

        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(html, "section img, main img, img");
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickImgSrc(img);
            if (!src || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const base = normalizeUrl(chapterId);
        const url = `${base}/images?is_prev=False&current_page=1&reading_style=long_strip`;
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 6. MangaKakalot (Replaces encrypted MangaFire - Live mangakakalot.gg)
    private static let mangaKakalotScript = #"""

        const BASE = "https://www.mangakakalot.gg";
        const MIRRORS = ["https://www.mangakakalot.gg", "https://www.natomanga.com", "https://www.nelomanga.net"];
        const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [
                    "Action", "Adventure", "Comedy", "Doujinshi", "Drama", "Ecchi",
                    "Fantasy", "Harem", "Historical", "Horror", "Isekai", "Josei",
                    "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological",
                    "Romance", "School Life", "Sci-Fi", "Seinen", "Shoujo",
                    "Shounen", "Slice of Life", "Smut", "Sports", "Supernatural",
                    "Thriller", "Tragedy", "Yaoi", "Yuri"
                ],
                themes: [
                    "Academy", "Demons", "Magic", "Monsters", "Murim",
                    "Office Workers", "Regression", "Reincarnation", "System",
                    "Time Travel", "Tower/Dungeon"
                ],
                types: ["All", "Manga", "Manhwa", "Manhua", "Webtoon", "Doujinshi", "One-shot"],
                statuses: ["Any", "Ongoing", "Completed"],
                sorts: ["Popular", "Latest", "Top Rated"],
                supportsExcludeTags: true,
                supportsTagAutocomplete: true
            });
        }

        function absUrl(u) {
            if (!u) return null;
            if (u.startsWith("http")) return u;
            return u.startsWith("/") ? BASE + u : BASE + "/" + u;
        }

        function parseList(html) {
            if (!html) return "[]";
            const seen = {};
            const items = [];
            // Broadened selectors for cards
            const cards = JSON.parse(htmlSelect(html, "div.list-truyen-item-wrap, div.story_item, div.itemupdate, div.item, div.list-item") || "[]");
            for (const c of cards) {
                const links = JSON.parse(htmlSelect(c.html, "h3 a, a[href*='/manga/'], div.title a") || "[]");
                if (links.length === 0) continue;
                const href = absUrl(links[0].attrs && links[0].attrs.href);
                if (!href || seen[href] || !href.includes("/manga/")) continue;
                
                const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
                const rawCover = imgs.length > 0 ? (imgs[0].attrs["data-src"] || imgs[0].attrs.src || "") : "";
                const cover = rawCover && !rawCover.startsWith("data:") ? absUrl(rawCover) : null;
                const title = (links[0].attrs.title || links[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
                if (!title) continue;
                
                seen[href] = true;
                items.push({ id: href, title: title, coverURL: cover, status: null });
            }
            // Fallback for direct links
            if (items.length === 0) {
                const allLinks = JSON.parse(htmlSelect(html, "a[href*='/manga/']") || "[]");
                for (const el of allLinks) {
                    const href = absUrl(el.attrs && el.attrs.href);
                    if (!href || seen[href]) continue;
                    const title = (el.text || "").trim();
                    if (!title || title.length < 2) continue;
                    seen[href] = true;
                    items.push({ id: href, title: title, coverURL: null, status: null });
                }
            }
            return JSON.stringify(items);
        }

        function fetchList(url) {
            // Fast pass: try HTTP GET on all mirrors first (avoids 3x 12s WebView hangs)
            for (const mirror of MIRRORS) {
                const candidate = url.replace(BASE, mirror);
                const hdrs = JSON.stringify({ "Referer": mirror + "/" });
                const html = httpGet(candidate, hdrs);
                const parsed = parseList(html);
                if (parsed !== "[]") return parsed;
            }
            // Single WebView fallback on primary mirror only
            const wvHtml = webViewGet(url, 8);
            return parseList(wvHtml);
        }

        function getPopular(page) {
            return fetchList(`${BASE}/manga-list/hot-manga?page=${page}`);
        }
        function getLatest(page) {
            return fetchList(`${BASE}/manga-list/latest-manga?page=${page}`);
        }

        function getFiltered(filtersJSON, page) {
            const f = JSON.parse(filtersJSON || "{}");
            const type = f.sort === "Latest" ? "latest" : "topview";
            let state = f.status === "Ongoing" ? "ongoing" : (f.status === "Completed" ? "completed" : "all");
            if (Array.isArray(f.types) && f.types.length > 0) {
                f.types.forEach(t => {
                    const stateMap = { "Ongoing": "ongoing", "Completed": "completed", "Hiatus": "hiatus" };
                    if (stateMap[t]) state = stateMap[t];
                });
            }
            if (Array.isArray(f.genres) && f.genres.length > 0) {
                const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
                return fetchList(`${BASE}/genre/${slug}?page=${page}&type=${type}&state=${state}`);
            }
            if (Array.isArray(f.themes) && f.themes.length > 0) {
                const themeSlug = f.themes[0].toLowerCase().replace(/\s+/g, "-");
                return fetchList(`${BASE}/genre/${themeSlug}?page=${page}&type=${type}&state=${state}`);
            }
            return f.sort === "Latest" ? getLatest(page) : getPopular(page);
        }

        function search(query, page) {
            const slug = encodeURIComponent(query.trim().replace(/\s+/g, "_"));
            return fetchList(`${BASE}/search/story/${slug}?page=${page}`);
        }

        function getMangaDetails(id) {
            const url = absUrl(id);
            let html = httpGet(url, HEADERS);
            let titles = JSON.parse(htmlSelect(html, "ul.manga-info-text h1, h1, div.story-info-right h1") || "[]");
            if (titles.length === 0) {
                html = webViewGet(url);
                titles = JSON.parse(htmlSelect(html, "ul.manga-info-text h1, h1, div.story-info-right h1") || "[]");
            }
            const covers = JSON.parse(htmlSelect(html, "div.manga-info-pic img, div.story-info-left img, span.info-image img") || "[]");
            const descs = JSON.parse(htmlSelect(html, "div#contentBox, div#noidungm, div.panel-story-info-description, div.story-info-full div.content") || "[]");
            const genreEls = JSON.parse(htmlSelect(html, "ul.manga-info-text a[href*='/genre/'], a.a-h[href*='/genre/'], div.story-info-right a[href*='/genre/']") || "[]");
            const authorEls = JSON.parse(htmlSelect(html, "ul.manga-info-text a[href*='/author/'], div.story-info-right a[href*='/author/']") || "[]");
            
            return JSON.stringify({
                id: url,
                title: titles.length > 0 ? titles[0].text.trim() : "Manga",
                coverURL: covers.length > 0 ? absUrl(covers[0].attrs["data-src"] || covers[0].attrs.src) : null,
                author: authorEls.length > 0 ? authorEls[0].text.trim() : null,
                status: null,
                summary: descs.length > 0 ? descs[0].text.replace(/^Description\s*:/i, "").trim() : "",
                genres: Array.from(new Set(genreEls.map(g => g.text.trim()).filter(Boolean)))
            });
        }

        function getChapters(mangaId) {
            const url = absUrl(mangaId);
            let html = httpGet(url, HEADERS);
            let rows = JSON.parse(htmlSelect(html, "div.chapter-list div.row, ul.row-content-chapter li, div.chapter-list a") || "[]");
            if (rows.length === 0) {
                html = webViewGet(url);
                rows = JSON.parse(htmlSelect(html, "div.chapter-list div.row, ul.row-content-chapter li, div.chapter-list a") || "[]");
            }
            const chapters = [];
            const seen = {};
            for (const row of rows) {
                let links = JSON.parse(htmlSelect(row.html, "a") || "[]");
                if (links.length === 0 && row.attrs && row.attrs.href) links = [row];
                if (links.length === 0) continue;
                
                const href = absUrl(links[0].attrs && links[0].attrs.href);
                if (!href || seen[href]) continue;
                seen[href] = true;
                
                const title = (links[0].text || "").trim() || "Chapter";
                const m = title.match(/Chapter\s*(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)/i);
                const spans = JSON.parse(htmlSelect(row.html, "span") || "[]");
                const dateText = spans.length > 0 ? (spans[spans.length - 1].text || "").trim() : null;
                
                chapters.push({
                    id: href,
                    title: title,
                    chapterNumber: m ? parseFloat(m[1] || m[2]) : 0,
                    scanlator: "MangaKakalot",
                    uploadedAt: dateText
                });
            }
            return JSON.stringify(chapters);
        }

        function getPages(chapterId) {
            const url = absUrl(chapterId);
            let html = httpGet(url, HEADERS);
            let imgs = JSON.parse(htmlSelect(html, "div.container-chapter-reader img, div.vung-doc img") || "[]");
            if (imgs.length === 0) {
                html = webViewGet(url);
                imgs = JSON.parse(htmlSelect(html, "div.container-chapter-reader img, div.vung-doc img") || "[]");
            }
            const pages = [];
            let idx = 0;
            for (const img of imgs) {
                const src = img.attrs && (img.attrs["data-src"] || img.attrs.src);
                if (!src || src.startsWith("data:")) continue;
                pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 7. Comix (comix.li / comix.name)
    private static let comixScript = #"""
    const BASES = ["https://comix.li", "https://comix.name"];
    const BASE = BASES[0];

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        const trimmed = text.trim();
        if (!trimmed || (trimmed[0] !== "{" && trimmed[0] !== "[")) return null;
        try {
            return JSON.parse(trimmed);
        } catch (_) {
            return null;
        }
    }

    function absUrl(u, base) {
        if (!u || typeof u !== "string") return null;
        const trimmed = u.trim();
        if (!trimmed) return null;
        if (trimmed.startsWith("//")) return "https:" + trimmed;
        if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
        const root = base || BASE;
        return trimmed.startsWith("/") ? root + trimmed : root + "/" + trimmed;
    }

    function normalizeUrl(u) {
        if (!u || typeof u !== "string") return BASE;
        const replaced = u.replace(/https?:\/\/(?:www\.)?comix\.name/gi, BASE);
        const full = absUrl(replaced) || BASE;
        return full.split("#")[0].split("?")[0].replace(/\/+$/, "");
    }

    function slugify(value) {
        return String(value || "")
            .toLowerCase()
            .trim()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-+|-+$/g, "");
    }

    function escapeRegex(str) {
        return String(str || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("placeholder") ||
            low.includes("banner") ||
            low.includes("discord");
    }

    function pickImgSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const c of candidates) {
            if (c && !isNoiseImage(c)) return absUrl(c);
        }
        return null;
    }

    function extractStatus(text) {
        if (!text) return null;
        const m = String(text).match(/\b(ongoing|completed|hiatus|dropped|releasing)\b/i);
        if (!m) return null;
        const raw = m[1].toLowerCase();
        if (raw === "releasing") return "Ongoing";
        return raw.charAt(0).toUpperCase() + raw.slice(1);
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
                "Historical", "Horror", "Isekai", "Josei", "Martial Arts", "Mature",
                "Mecha", "Mystery", "Psychological", "Romance", "Sci-Fi", "Seinen",
                "Shoujo", "Shounen", "Slice of Life", "Sports", "Supernatural",
                "Thriller", "Tragedy", "Villainess"
            ],
            themes: [
                "Academy", "Demons", "Harem", "Magic", "Monsters", "Murim",
                "Office Workers", "Regression", "Reincarnation", "School Life",
                "System", "Time Travel", "Tower/Dungeon", "Yaoi", "Yuri"
            ],
            types: [],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = normalizeUrl(href).replace(BASE, "");
        return /^\/(?:title|manga)\/[a-zA-Z0-9\-_]+$/.test(path) && !path.includes("/chapter");
    }

    function parseCards(html) {
        if (!html) return "[]";

        // 1. Handle JSON responses from /api/manga/* endpoints
        const parsed = safeJSON(html);
        if (parsed) {
            const rawList = Array.isArray(parsed)
                ? parsed
                : (parsed.data || parsed.items || parsed.results || (parsed.result && parsed.result.items) || []);
            if (Array.isArray(rawList) && rawList.length > 0) {
                const seenJson = {};
                const out = [];
                for (const m of rawList) {
                    if (!m || typeof m !== "object") continue;
                    const slug = m.hash_id || m.slug || m.id || "";
                    const title = String(m.title || m.name || "").trim();
                    if (!slug || !title) continue;
                    const id = String(slug).startsWith("http") ? normalizeUrl(slug) : `${BASE}/title/${slug}`;
                    if (seenJson[id]) continue;
                    seenJson[id] = true;

                    const rawCover = m.poster || m.cover || m.cover_url || null;
                    let coverURL = null;
                    if (typeof rawCover === "string") {
                        coverURL = isNoiseImage(rawCover) ? null : absUrl(rawCover);
                    } else if (rawCover && typeof rawCover === "object") {
                        const picked = rawCover.large || rawCover.medium || rawCover.small || rawCover.url || null;
                        coverURL = picked && !isNoiseImage(picked) ? absUrl(picked) : null;
                    }

                    out.push({
                        id: id,
                        title: title,
                        coverURL: coverURL,
                        status: extractStatus(m.status)
                    });
                }
                if (out.length > 0) return JSON.stringify(out);
            }
        }

        // 2. HTML card parsing
        const items = [];
        const seen = {};
        const cards = safeSelect(html, "div.comic-item, div.comic-card, div.item, article.comic-item, article");
        for (const c of cards) {
            const links = safeSelect(c.html, "a[href*='/title/'], a[href*='/manga/']");
            let href = null;
            let title = "";
            for (const a of links) {
                const h = a.attrs && a.attrs.href;
                if (!isSeriesHref(h)) continue;
                if (!href) href = normalizeUrl(h);
                const t = ((a.attrs && a.attrs.title) || a.text || "").trim();
                if (t && t.length > 1 && !/^ch(?:apter)?\.?\s*\d+/i.test(t)) {
                    title = t;
                }
            }
            if (!href || seen[href]) continue;

            const imgs = safeSelect(c.html, "img");
            let cover = null;
            for (const img of imgs) {
                cover = pickImgSrc(img);
                if (cover) {
                    if (!title && img.attrs && img.attrs.alt) title = img.attrs.alt.trim();
                    break;
                }
            }
            if (!title || !cover) continue;

            seen[href] = true;
            items.push({
                id: href,
                title: title,
                coverURL: cover,
                status: extractStatus(c.text)
            });
        }

        // 3. Fallback: scan all series links directly
        if (items.length === 0) {
            const allLinks = safeSelect(html, "a[href*='/title/'], a[href*='/manga/']");
            for (const el of allLinks) {
                const rawHref = el.attrs && el.attrs.href;
                if (!isSeriesHref(rawHref)) continue;
                const href = normalizeUrl(rawHref);
                if (seen[href]) continue;

                const imgs = safeSelect(el.html, "img");
                let cover = null;
                for (const img of imgs) {
                    cover = pickImgSrc(img);
                    if (cover) break;
                }
                const title = (
                    (el.attrs && el.attrs.title) ||
                    (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) ||
                    el.text || ""
                ).trim();
                if (!title || !cover) continue;

                seen[href] = true;
                items.push({ id: href, title: title, coverURL: cover, status: null });
            }
        }

        return JSON.stringify(items);
    }

    function fetchCards(apiPath, browsePath) {
        const hdrs = JSON.stringify({
            "Referer": BASE + "/",
            "Accept": "application/json,text/html,application/xhtml+xml"
        });

        if (apiPath) {
            const apiRes = httpGet(BASE + apiPath, hdrs);
            const parsedApi = parseCards(apiRes);
            if (parsedApi !== "[]") return parsedApi;
        }

        for (const root of BASES) {
            const html = httpGet(root + browsePath, JSON.stringify({ "Referer": root + "/" }));
            const parsed = parseCards(html);
            if (parsed !== "[]") return parsed;
        }

        const wvHtml = webViewGet(BASE + browsePath, 10, "a[href*='/title/'], a[href*='/manga/']");
        return parseCards(wvHtml);
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(
            `/api/manga/browse?sort=views_7d:desc&page=${p}`,
            `/browse?sort=views_7d:desc&page=${p}`
        );
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(
            `/api/manga/browse?sort=updated_at:desc&page=${p}`,
            `/browse?sort=updated_at:desc&page=${p}`
        );
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const sortMap = {
            "Popular": "views_7d:desc",
            "Latest": "updated_at:desc",
            "Top Rated": "rated_avg:desc",
            "A-Z": "title:asc"
        };
        const sort = sortMap[f.sort] || "views_7d:desc";
        const params = [`sort=${encodeURIComponent(sort)}`, `page=${p}`];

        if (f.status && f.status !== "Any") {
            params.push(`status=${encodeURIComponent(slugify(f.status))}`);
        }
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slugs = f.genres.map(slugify).filter(Boolean);
            if (slugs.length > 0) params.push(`genres=${encodeURIComponent(slugs.join(","))}`);
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            const slugs = f.themes.map(slugify).filter(Boolean);
            if (slugs.length > 0) params.push(`tags=${encodeURIComponent(slugs.join(","))}`);
        }

        const qs = params.join("&");
        return fetchCards(`/api/manga/filter?${qs}`, `/browse?${qs}`);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        const enc = encodeURIComponent(q);
        return fetchCards(
            `/api/manga/search?q=${enc}&page=${p}`,
            `/browse?keyword=${enc}&page=${p}`
        );
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        let titles = safeSelect(html, "div.comic-title h1, h1, h2.title");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1, div.comic-title h1");
            titles = safeSelect(html, "div.comic-title h1, h1, h2.title");
        }

        const title = titles.length > 0 ? (titles[0].text || "").trim() : "Series";
        const covers = safeSelect(html, "div.poster img, div.cover img, main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickImgSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "div.description, div.summary, p.synopsis, main p");
        const summary = descs
            .map(d => (d.text || "").replace(/\s+/g, " ").trim())
            .filter(t => t.length > 15)
            .slice(0, 3)
            .join("\n");

        const genreEls = safeSelect(html, "a[href*='genres='], a[href*='/genre/'], div.genres a");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const key = t.toLowerCase();
            if (t.length > 1 && t.length < 32 && !seenG[key]) {
                seenG[key] = true;
                genres.push(t);
            }
        }

        const authorEls = safeSelect(html, "a[href*='/author/'], a[href*='/artist/']");
        const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

        const metaEls = safeSelect(html, "div.status, span.status, div.meta span, div.meta div, main span");
        let status = null;
        for (const el of metaEls) {
            status = extractStatus(el.text);
            if (status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Series",
            coverURL: coverURL,
            author: authors.length > 0 ? authors.join(", ") : null,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        const slugMatch = url.match(/\/(?:title|manga)\/([^\/?#]+)/);
        const slug = slugMatch ? slugMatch[1] : "";
        const slugRegex = slug ? new RegExp(`/${escapeRegex(slug)}(?:/|$)`, "i") : null;
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });

        let html = httpGet(url, hdrs);
        let links = safeSelect(html, "div.chapter-list a, ul.chapter-list a, div.chapters a, a[href*='chapter']");
        if (links.length === 0) {
            html = webViewGet(url, 10, "div.chapter-list a, ul.chapter-list a, a[href*='chapter']");
            links = safeSelect(html, "div.chapter-list a, ul.chapter-list a, div.chapters a, a[href*='chapter']");
        }

        const byNum = {};
        const seenFallback = {};
        const fallback = [];
        const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

        for (const el of links) {
            const rawHref = el.attrs && el.attrs.href;
            if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
            const href = normalizeUrl(rawHref);
            if (!href || href.includes("?cm_id=") || href.includes("avatar") || href.includes("logo")) continue;
            if (slugRegex && !slugRegex.test(href) && !/\/chapter[\/-]/i.test(href)) continue;

            const rawText = (el.text || "").replace(/\s+/g, " ").trim();
            const dateMatch = rawText.match(dateRegex);
            const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

            const urlNum = href.match(/\/chapter[\/-](\d+(?:\.\d+)?)(?:$|[\/?#])/i);
            const textNum = cleanedText.match(/(?:Ch\.?|Chapter)\s*(\d+(?:\.\d+)?)/i);
            const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1]) : NaN);

            const isGeneric = !cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText);
            const title = isGeneric
                ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
                : cleanedText;

            const entry = {
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Comix",
                uploadedAt: dateMatch ? dateMatch[0] : null
            };

            if (!isNaN(num)) {
                const key = String(num);
                const prev = byNum[key];
                if (!prev || (!prev.uploadedAt && entry.uploadedAt)) byNum[key] = entry;
            } else if (!seenFallback[href]) {
                seenFallback[href] = true;
                fallback.push(entry);
            }
        }

        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(html, "div.read-container img, div.chapter-images img, .reading-content img, main img");
        const seen = {};
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = pickImgSrc(img);
            if (!src || src.includes("/cover") || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = normalizeUrl(chapterId);
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div.read-container img, div.chapter-images img, .reading-content img, main img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 8. MangaKatana
    private static let mangaKatanaScript = #"""

        const BASE = "https://mangakatana.com";
        const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [
                    "Action", "Adventure", "Comedy", "Doujinshi", "Drama", "Ecchi",
                    "Fantasy", "Harem", "Historical", "Horror", "Isekai", "Josei",
                    "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological",
                    "Romance", "School Life", "Sci-Fi", "Seinen", "Shoujo",
                    "Shounen", "Slice of Life", "Smut", "Sports", "Supernatural",
                    "Thriller", "Tragedy", "Yaoi", "Yuri"
                ],
                themes: [
                    "Academy", "Demons", "Magic", "Monsters", "Murim",
                    "Office Workers", "Regression", "Reincarnation", "System",
                    "Time Travel", "Tower/Dungeon"
                ],
                types: ["All", "Manga", "Manhwa", "Manhua", "Webtoon", "Doujinshi", "One-shot"],
                statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
                sorts: ["Popular", "Latest"],
                supportsExcludeTags: true,
                supportsTagAutocomplete: true
            });
        }

        function absUrl(u) {
            if (!u) return null;
            if (u.startsWith("http")) return u;
            return u.startsWith("/") ? BASE + u : BASE + "/" + u;
        }

        function parseList(html) {
            if (!html) return "[]";
            const items = [];
            const cards = JSON.parse(htmlSelect(html, "div#book_list div.item") || "[]");
            for (const c of cards) {
                const links = JSON.parse(htmlSelect(c.html, "h3.title a") || "[]");
                if (links.length === 0) continue;
                const href = absUrl(links[0].attrs && links[0].attrs.href);
                if (!href) continue;
                const imgs = JSON.parse(htmlSelect(c.html, "div.wrap_img img") || "[]");
                const cover = imgs.length > 0 ? absUrl(imgs[0].attrs["data-src"] || imgs[0].attrs.src) : null;
                items.push({ id: href, title: (links[0].text || "").trim(), coverURL: cover, status: null });
            }
            return JSON.stringify(items);
        }

        function fetchKatana(url) {
            let html = httpGet(url, HEADERS);
            let parsed = parseList(html);
            if (parsed === "[]") {
                html = webViewGet(url);
                parsed = parseList(html);
            }
            return parsed;
        }

        function getPopular(page) { return fetchKatana(`${BASE}/manga/page/${page}?filter=1&include_mode=and&status=0&chapters=1&order=numc`); }
        function getLatest(page) { return fetchKatana(`${BASE}/latest/page/${page}`); }
        function search(query, page) { return fetchKatana(`${BASE}/page/${page}?search=${encodeURIComponent(query)}&search_by=book_name`); }

        function getFiltered(filtersJSON, page) {
            const f = JSON.parse(filtersJSON || "{}");
            const orderMap = { "Popular": "numc", "Latest": "latest", "Top Rated": "new", "A-Z": "az" };
            const order = orderMap[f.sort] || "latest";
            const parts = ["filter=1", "include_mode=or", `order=${order}`];
            if (f.status === "Ongoing") parts.push("status=1");
            else if (f.status === "Completed") parts.push("status=2");
            if (f.minChapters && f.minChapters > 0) parts.push(`chapters=${f.minChapters}`);
            const inc = [];
            if (Array.isArray(f.genres)) inc.push(...f.genres);
            if (Array.isArray(f.themes)) inc.push(...f.themes);
            if (f.tags && f.tags.trim()) inc.push(...f.tags.split(",").map(s => s.trim()).filter(Boolean));
            if (inc.length > 0) {
                const slugs = Array.from(new Set(inc)).map(g => g.toLowerCase().replace(/\s+/g, "-"));
                parts.push(`include=${encodeURIComponent(slugs.join("_"))}`);
            }
            const exc = [];
            if (Array.isArray(f.excludedGenres)) exc.push(...f.excludedGenres);
            if (Array.isArray(f.excludedThemes)) exc.push(...f.excludedThemes);
            if (f.excludeTags && f.excludeTags.trim()) exc.push(...f.excludeTags.split(",").map(s => s.trim()).filter(Boolean));
            if (exc.length > 0) {
                const exSlugs = Array.from(new Set(exc)).map(g => g.toLowerCase().replace(/\s+/g, "-"));
                parts.push(`exclude=${encodeURIComponent(exSlugs.join("_"))}`);
            }
            return fetchKatana(`${BASE}/manga/page/${page}?${parts.join("&")}`);
        }

        function getMangaDetails(id) {
            const url = absUrl(id);
            let html = httpGet(url, HEADERS);
            let titles = JSON.parse(htmlSelect(html, "h1.heading") || "[]");
            if (titles.length === 0) {
                html = webViewGet(url);
                titles = JSON.parse(htmlSelect(html, "h1.heading") || "[]");
            }
            const covers = JSON.parse(htmlSelect(html, "div.cover img") || "[]");
            const descs = JSON.parse(htmlSelect(html, "div.summary p") || "[]");
            const genres = JSON.parse(htmlSelect(html, "div.genres a") || "[]");
            const authors = JSON.parse(htmlSelect(html, "div.authors a, a.author") || "[]");
            return JSON.stringify({
                id: url,
                title: titles.length > 0 ? titles[0].text.trim() : "Manga",
                coverURL: covers.length > 0 ? absUrl(covers[0].attrs.src) : null,
                author: authors.length > 0 ? authors[0].text.trim() : null,
                status: null,
                summary: descs.map(d => d.text.trim()).join("\n"),
                genres: genres.map(g => g.text.trim()).filter(Boolean)
            });
        }

        function getChapters(mangaId) {
            const url = absUrl(mangaId);
            let html = httpGet(url, HEADERS);
            // Broadened selectors for chapter list
            let rows = JSON.parse(htmlSelect(html, "div.chapters table tr, table.uk-table tr, div.chapter-list div.row, ul.chapters li") || "[]");
            if (rows.length === 0) {
                html = webViewGet(url);
                rows = JSON.parse(htmlSelect(html, "div.chapters table tr, table.uk-table tr, div.chapter-list div.row, ul.chapters li") || "[]");
            }
            const seen = {};
            const chapters = [];
            for (const row of rows) {
                // Find links inside cells or directly in row
                const links = JSON.parse(htmlSelect(row.html, "td.chapter a, a[href*='/manga/'], a") || "[]");
                if (links.length === 0) continue;
                
                // Look for the link that actually contains "chapter" in text or href
                let bestLink = links.find(l => (l.text || "").toLowerCase().includes("chapter") || (l.attrs.href || "").includes("/c"));
                if (!bestLink) bestLink = links[0];

                const href = absUrl(bestLink.attrs && bestLink.attrs.href);
                if (!href || seen[href] || href === url || !href.includes("/c")) continue;
                seen[href] = true;
                
                const title = (bestLink.text || "").trim() || "Chapter";
                const m = title.match(/(\d+(?:\.\d+)?)/);
                const dates = JSON.parse(htmlSelect(row.html, "td.update_time, div.update_time, span.update_time, i") || "[]");
                const uploadedAt = dates.length > 0 ? (dates[0].text || "").trim() : null;
                
                chapters.push({
                    id: href,
                    title: title,
                    chapterNumber: m ? parseFloat(m[1]) : 0,
                    scanlator: "MangaKatana",
                    uploadedAt: uploadedAt
                });
            }
            if (chapters.length === 0) {
                const fallbackLinks = JSON.parse(htmlSelect(html, "div.chapters a, div.chapter a, ul.chapters a") || "[]");
                for (const el of fallbackLinks) {
                    const href = absUrl(el.attrs && el.attrs.href);
                    if (!href || seen[href] || href === url || !href.includes("/c")) continue;
                    seen[href] = true;
                    const title = (el.text || "").trim() || "Chapter";
                    const m = title.match(/(\d+(?:\.\d+)?)/);
                    chapters.push({ id: href, title: title, chapterNumber: m ? parseFloat(m[1]) : 0, scanlator: "MangaKatana", uploadedAt: null });
                }
            }
            return JSON.stringify(chapters);
        }

        function getPages(chapterId) {
            const html = webViewGet(absUrl(chapterId));
            const imgs = JSON.parse(htmlSelect(html, "div#imgs img") || "[]");
            const pages = [];
            let idx = 0;
            for (const img of imgs) {
                const src = img.attrs && (img.attrs["data-src"] || img.attrs.src);
                if (!src || src.startsWith("data:")) continue;
                pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 9. Hitomi (18+ Built-in - Live hitomi.la / hitomi.bio)
    private static let hitomiScript = #"""
    // @id org.hitomi.en
    // @name Hitomi
    // @version 1.2.1
    // @language en
    // @baseURL https://hitomi.la
    // @iconURL https://hitomi.la/favicon.ico
    // @nsfw true
        const BASE = "https://hitomi.la";
        const LTN = "https://ltn.gold-usergeneratedcontent.net";
        const TN = "https://tn.gold-usergeneratedcontent.net";
        const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [],
                themes: [],
                parodies: [
                    "original",
                    "arknights",
                    "azur lane",
                    "bleach",
                    "blue archive",
                    "chainsaw man",
                    "dandadan",
                    "demon slayer",
                    "dragon ball z",
                    "evangelion",
                    "fate grand order",
                    "final fantasy vii",
                    "frieren",
                    "genshin impact",
                    "granblue fantasy",
                    "hololive",
                    "honkai star rail",
                    "idolmaster cinderella girls",
                    "jujutsu kaisen",
                    "kantai collection",
                    "love live",
                    "my hero academia",
                    "naruto",
                    "nikke",
                    "one piece",
                    "overwatch",
                    "persona 5",
                    "pokemon",
                    "re zero",
                    "spy x family",
                    "street fighter",
                    "sword art online",
                    "touhou project",
                    "zenless zone zero"
                ],
                tags: [
                    "ahegao",
                    "ai generated",
                    "anal",
                    "anal intercourse",
                    "anthology",
                    "bald",
                    "bbm",
                    "bbw",
                    "beauty mark",
                    "big areolae",
                    "big ass",
                    "big breasts",
                    "big penis",
                    "bikini",
                    "blackmail",
                    "blindfold",
                    "blowjob",
                    "bodystocking",
                    "bondage",
                    "bukkake",
                    "bunny girl",
                    "catgirl",
                    "cheating",
                    "collar",
                    "condom",
                    "crossdressing",
                    "cunnilingus",
                    "dark skin",
                    "defloration",
                    "demon girl",
                    "dilf",
                    "double penetration",
                    "drugs",
                    "elf",
                    "exhibitionism",
                    "fairy",
                    "females only",
                    "femdom",
                    "filming",
                    "fingering",
                    "footjob",
                    "full censorship",
                    "full color",
                    "futanari",
                    "gag",
                    "garter belt",
                    "gender bender",
                    "glasses",
                    "glory hole",
                    "gloves",
                    "gothic lolita",
                    "group",
                    "gyaru",
                    "hairy",
                    "handjob",
                    "harem",
                    "horns",
                    "huge breasts",
                    "impregnation",
                    "incest",
                    "kemonomimi",
                    "kimono",
                    "kissing",
                    "lactation",
                    "lingerie",
                    "maid",
                    "males only",
                    "masturbation",
                    "mermaid",
                    "milf",
                    "mind break",
                    "mind control",
                    "mosaic censorship",
                    "mother",
                    "multi-work series",
                    "muscle",
                    "nakadashi",
                    "netorare",
                    "no penetration",
                    "pantyhose",
                    "paizuri",
                    "piercing",
                    "ponytail",
                    "pregnant",
                    "prostitution",
                    "rough translation",
                    "saliva",
                    "schoolboy uniform",
                    "schoolgirl uniform",
                    "sex toys",
                    "sister",
                    "sleeping",
                    "slime girl",
                    "small breasts",
                    "sole female",
                    "sole male",
                    "squirting",
                    "stockings",
                    "stomach deformation",
                    "story arc",
                    "sweating",
                    "swimsuit",
                    "tail",
                    "tankoubon",
                    "tanlines",
                    "teacher",
                    "tentacles",
                    "tights",
                    "tomgirl",
                    "transparent clothing",
                    "twintails",
                    "uncensored",
                    "unusual pupils",
                    "urination",
                    "very long hair",
                    "virginity",
                    "whip",
                    "x-ray",
                    "yaoi",
                    "yuri",
                    "ffm threesome",
                    "mmf threesome"
                ],
                types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
                statuses: ["Any", "Completed"],
                sorts: ["Popular", "Latest"],
                languages: ["English", "Japanese", "Chinese", "Korean", "All"],
                popularWindows: ["All-Time", "Month", "Week", "Today"],
                isDoujinshiSource: true,
                supportsExcludeTags: true,
                supportsTagAutocomplete: true,
                supportsArtistAutocomplete: true,
                supportsGroupAutocomplete: true,
                supportsParodyAutocomplete: true
            });
        }

        function safeJSON(text, fallback) {
            if (!text || text.trim().length === 0) return fallback;
            try { return JSON.parse(text); } catch (e) { return fallback; }
        }

        function parseGalleryInfo(raw) {
            const jsonText = String(raw || "").replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
            return safeJSON(jsonText, null);
        }

        function coverURLFromHash(hash) {
            if (!hash || String(hash).length < 4) return null;
            const h = String(hash);
            return `${TN}/webpbigtn/${h.slice(-1)}/${h.slice(-3, -1)}/${h}.webp`;
        }

        function languageSlug(value) {
            const v = String(value || "English").toLowerCase();
            if (v === "all" || v === "japanese" || v === "chinese" || v === "korean") return v;
            return "english";
        }

        function popularKey(value) {
            const v = String(value || "").toLowerCase();
            if (v === "today" || v === "week" || v === "month") return v;
            return "year";
        }

        function typeSlug(value) {
            const map = {
                "doujinshi": "doujinshi",
                "manga": "manga",
                "artist cg": "artistcg",
                "game cg": "gamecg",
                "image set": "imageset",
                "anime": "anime"
            };
            return map[String(value || "").toLowerCase()] || "";
        }

        function parseListField(value) {
            if (Array.isArray(value)) {
                return value.map(v => String(v || "").trim()).filter(Boolean);
            }
            if (typeof value === "string") {
                return value.split(",").map(v => v.trim()).filter(Boolean);
            }
            return [];
        }

        function searchToken(value) {
            return String(value || "").trim().toLowerCase().replace(/\s+/g, "_");
        }

        function nozomiExists(path) {
            const meta = safeJSON(httpGetWithMeta(`${LTN}${path}`, JSON.stringify({ "Range": "bytes=0-3", "Referer": BASE + "/" })), null);
            return !!meta && (meta.statusCode === 200 || meta.statusCode === 206);
        }

        const TAG_SLUG_CACHE = {};

        function resolveTagSlug(tag, lang, sort, win) {
            const raw = String(tag || "").trim().toLowerCase();
            if (!raw) return "";
            if (raw.startsWith("female:") || raw.startsWith("male:")) return raw;
            const popular = String(sort || "").toLowerCase() === "popular";
            const cacheKey = `${raw}|${lang}|${popular ? win : "date"}`;
            const cached = TAG_SLUG_CACHE[cacheKey];
            if (cached) return cached;
            const candidates = [raw, "female:" + raw, "male:" + raw];
            const prefixes = ["/n/tag", "/tag"];
            let found = raw;
            outer: for (const candidate of candidates) {
                const encoded = encodeURIComponent(candidate);
                for (const prefix of prefixes) {
                    const path = popular
                        ? `${prefix}/popular/${win}/${encoded}-${lang}.nozomi`
                        : `${prefix}/${encoded}-${lang}.nozomi`;
                    if (nozomiExists(path)) {
                        found = candidate;
                        break outer;
                    }
                }
            }
            TAG_SLUG_CACHE[cacheKey] = found;
            return found;
        }

        function filteredListingURL(filters, page) {
            const f = filters && typeof filters === "object" ? filters : {};
            const p = Math.max(1, parseInt(page, 10) || 1);
            const lang = languageSlug(f.language);
            const popular = String(f.sort || "Popular").toLowerCase() !== "latest";
            const win = popularKey(f.popularWindow);
            const paging = `?page=${p}`;

            const parodies = parseListField(f.parodies);
            const artist = String(f.artist || "").trim();
            const group = String(f.group || "").trim();
            const types = parseListField(f.types).map(typeSlug).filter(Boolean);
            const tags = parseListField(f.tags);
            const excludeTags = parseListField(f.excludeTags);

            const totalFacets =
                parodies.length +
                (artist ? 1 : 0) +
                (group ? 1 : 0) +
                types.length +
                tags.length;

            // Multi-facet or exclude-tag queries route through Hitomi's search.html (hash pagination)
            if (totalFacets > 1 || excludeTags.length > 0) {
                const terms = [];
                for (const parody of parodies) {
                    terms.push(`series:${searchToken(parody)}`);
                }
                if (artist) terms.push(`artist:${searchToken(artist)}`);
                if (group) terms.push(`group:${searchToken(group)}`);
                for (const t of types) {
                    terms.push(`type:${searchToken(t)}`);
                }
                for (const tag of tags) {
                    const resolved = resolveTagSlug(tag, lang, "Latest", win);
                    terms.push(searchToken(resolved));
                }
                for (const ex of excludeTags) {
                    const resolved = resolveTagSlug(ex, lang, "Latest", win);
                    terms.push(`-${searchToken(resolved)}`);
                }
                if (lang && lang !== "all") {
                    terms.push(`language:${lang}`);
                }
                const hash = p > 1 ? `#${p}` : "";
                return `${BASE}/search.html?${encodeURIComponent(terms.join(" "))}${hash}`;
            }

            // Single-facet or unfiltered queries use direct Hitomi listing URLs (?page=N)
            let area = "";
            let facet = "";
            if (parodies.length === 1) { area = "series"; facet = parodies[0]; }
            else if (artist) { area = "artist"; facet = artist; }
            else if (group) { area = "group"; facet = group; }
            else if (types.length === 1) { area = "type"; facet = types[0]; }
            else if (tags.length === 1) {
                area = "tag";
                facet = resolveTagSlug(tags[0], lang, popular ? "Popular" : "Latest", win);
            }

            if (!area) {
                return popular
                    ? `${BASE}/popular/${win}-${lang}.html${paging}`
                    : `${BASE}/index-${lang}.html${paging}`;
            }
            const encodedFacet = encodeURIComponent(facet);
            if (popular) return `${BASE}/${area}/popular/${win}/${encodedFacet}-${lang}.html${paging}`;
            return `${BASE}/${area}/${encodedFacet}-${lang}.html${paging}`;
        }

        function normalizeImgSrc(src) {
            let s = String(src || "").trim();
            if (!s || s.startsWith("data:")) return null;
            if (s.includes(",")) s = s.split(",")[0].trim().split(/\s+/)[0];
            if (s.startsWith("//")) s = "https:" + s;
            return s || null;
        }

        function parseGalleryBlock(html, gid) {
            if (!html) return null;
            const titles = safeJSON(htmlSelect(html, "h1 a, h1"), []);
            const imgs = safeJSON(htmlSelect(html, "div.dj-img1 img, picture img, img"), []);
            let cover = null;
            if (imgs.length > 0 && imgs[0].attrs) {
                cover = normalizeImgSrc(imgs[0].attrs["data-src"] || imgs[0].attrs.src);
            }
            if (!cover) {
                const sources = safeJSON(htmlSelect(html, "div.dj-img1 source, picture source"), []);
                if (sources.length > 0 && sources[0].attrs) {
                    cover = normalizeImgSrc(sources[0].attrs["data-srcset"] || sources[0].attrs.srcset);
                }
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
            const html = webViewGet(url, 15, "div.gallery-content > div");
            if (!html) return "[]";
            const cards = safeJSON(htmlSelect(html, "div.gallery-content > div"), []);
            const items = [];
            const seen = {};
            for (const c of cards) {
                const links = safeJSON(htmlSelect(c.html, "a[href*='.html']"), []);
                if (links.length === 0) continue;
                const href = (links[0].attrs && links[0].attrs.href) || "";
                const m = href.match(/(?:-|\/)(\d+)\.html/);
                const gid = m ? m[1] : href;
                if (!gid || seen[gid]) continue;
                seen[gid] = true;
                const g = parseGalleryBlock(c.html, gid);
                if (g) items.push(g);
            }
            return JSON.stringify(items);
        }

        function getPopular(page) {
            const p = Math.max(1, parseInt(page, 10) || 1);
            return parseListing(`${BASE}/popular/year-english.html?page=${p}`);
        }

        function getLatest(page) {
            const p = Math.max(1, parseInt(page, 10) || 1);
            return parseListing(`${BASE}/index-english.html?page=${p}`);
        }

        function getFiltered(filtersJSON, page) {
            const f = safeJSON(filtersJSON, {});
            return parseListing(filteredListingURL(f, page));
        }

        function search(query, page) {
            const q = String(query || "").trim();
            if (!q) return "[]";
            const p = Math.max(1, parseInt(page, 10) || 1);
            const hash = p > 1 ? `#${p}` : "";
            return parseListing(`${BASE}/search.html?${encodeURIComponent(q)}${hash}`);
        }

        function getMangaDetails(id) {
            const gid = String(id).replace(/[^0-9]/g, "");
            const info = parseGalleryInfo(httpGet(`${LTN}/galleries/${gid}.js`, HEADERS));
            if (!info) {
                return JSON.stringify({ id: gid, title: `Gallery #${gid}`, coverURL: null, author: null, status: "completed", summary: "", genres: [], tags: [], parodies: [] });
            }
            const unique = arr => Array.from(new Set(arr));
            const tags = unique((info.tags || []).map(t => (t && t.tag || "").trim()).filter(Boolean));
            const artists = unique((info.artists || []).map(a => (a && a.artist || "").trim()).filter(Boolean));
            const groups = unique((info.groups || []).map(g => (g && g.group || "").trim()).filter(Boolean));
            const parodies = unique((info.parodys || []).map(p => (p && p.parody || "").trim()).filter(Boolean));
            const firstFile = Array.isArray(info.files) && info.files[0] ? info.files[0] : null;
            const metaParts = [];
            if (info.type) metaParts.push(`Type: ${info.type}`);
            if (Array.isArray(info.files)) metaParts.push(`${info.files.length} pages`);
            if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
            if (info.date) metaParts.push(String(info.date).split(" ")[0]);
            return JSON.stringify({
                id: gid,
                title: info.title || info.japanese_title || `Gallery #${gid}`,
                coverURL: coverURLFromHash(firstFile && firstFile.hash),
                author: artists.length > 0 ? artists[0] : null,
                artists: artists,
                groups: groups,
                parodies: parodies,
                status: "completed",
                summary: metaParts.join(" • "),
                genres: tags,
                tags: tags
            });
        }

        function getChapters(mangaId) {
            const gid = String(mangaId).replace(/[^0-9]/g, "");
            const info = parseGalleryInfo(httpGet(`${LTN}/galleries/${gid}.js`, HEADERS));
            const uploadedAt = info && info.date ? String(info.date).split(" ")[0] : null;
            const groupName = info && Array.isArray(info.groups) && info.groups[0] ? info.groups[0].group : null;
            return JSON.stringify([{
                id: gid,
                title: "Full Gallery",
                chapterNumber: 1,
                scanlator: groupName ? `Group: ${groupName}` : "Hitomi",
                uploadedAt: uploadedAt
            }]);
        }

        function loadGG() {
            const js = httpGet(`${LTN}/gg.js`, HEADERS);
            if (!js) return null;
            const bMatch = js.match(/b:\s*'([^']+)'/);
            const bVal = bMatch ? bMatch[1] : "";
            const oMatch = js.match(/var\s+o\s*=\s*(\d+)/);
            let defaultO = oMatch ? parseInt(oMatch[1], 10) : 0;
            const altOMatch = js.match(/o\s*=\s*(\d+)\s*;\s*break;/);
            const matchO = altOMatch ? parseInt(altOMatch[1], 10) : 1;
            const caseSet = {};
            const re = /case\s+(\d+)\s*:/g;
            let m;
            while ((m = re.exec(js)) !== null) {
                caseSet[parseInt(m[1], 10)] = true;
            }
            return {
                b: bVal,
                m: function(g) { return caseSet[g] ? matchO : defaultO; },
                s: function(h) {
                    const sm = /(..)(.)$/.exec(h);
                    return sm ? String(parseInt(sm[2] + sm[1], 16)) : "0";
                }
            };
        }

        function getPages(chapterId) {
            const gid = String(chapterId).replace(/[^0-9]/g, "");
            // Primary: resolve direct gold-usergeneratedcontent.net URLs via galleries/{id}.js + gg.js
            const info = parseGalleryInfo(httpGet(`${LTN}/galleries/${gid}.js`, HEADERS));
            const gg = loadGG();
            if (info && Array.isArray(info.files) && info.files.length > 0 && gg) {
                const pages = [];
                for (let i = 0; i < info.files.length; i++) {
                    const f = info.files[i];
                    if (!f || !f.hash) continue;
                    const hash = String(f.hash);
                    const subMatch = hash.match(/([0-9a-f]{2})([0-9a-f])$/i);
                    const g = subMatch ? parseInt(subMatch[2] + subMatch[1], 16) : 0;
                    const sub = "w" + (1 + gg.m(g));
                    // Live Hitomi serves page images as .webp (jpg/avif return 404)
                    const imageURL = `https://${sub}.gold-usergeneratedcontent.net/${gg.b}${gg.s(hash)}/${hash}.webp`;
                    pages.push({
                        index: pages.length,
                        imageURL: imageURL,
                        headers: { "Referer": BASE + "/" }
                    });
                }
                if (pages.length > 0) return JSON.stringify(pages);
            }
            // Fallback: WebView reader DOM (single-page fallback if gg.js/galleries API is unreachable)
            const html = webViewGet(`${BASE}/reader/${gid}.html`, 12, "img.lillie");
            const imgs = safeJSON(htmlSelect(html, "div#comicImages img, img.lillie"), []);
            const pages = [];
            let idx = 0;
            for (const img of imgs) {
                const src = normalizeImgSrc(img.attrs && (img.attrs["data-src"] || img.attrs.src));
                if (!src) continue;
                pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 10. NHentai (18+ Built-in - Live API v2 with Popular/Latest/Filters)
    private static let nhentaiScript = #"""
    // @id org.nhentai.en
    // @name NHentai
    // @version 1.4.6
    // @language en
    // @baseURL https://nhentai.net
    // @iconURL https://nhentai.net/favicon.ico
    // @nsfw true
        const BASE = "https://nhentai.net";
        const API = "https://nhentai.net/api/v2";
        const API_HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [],
                themes: [],
                tags: [
                    "ahegao",
                    "ai generated",
                    "anal",
                    "anal intercourse",
                    "anthology",
                    "bald",
                    "bbm",
                    "bbw",
                    "beauty mark",
                    "big areolae",
                    "big ass",
                    "big breasts",
                    "big penis",
                    "bikini",
                    "blackmail",
                    "blindfold",
                    "blowjob",
                    "bodystocking",
                    "bondage",
                    "bukkake",
                    "bunny girl",
                    "catgirl",
                    "cheating",
                    "collar",
                    "condom",
                    "crossdressing",
                    "cunnilingus",
                    "dark skin",
                    "defloration",
                    "demon girl",
                    "dilf",
                    "double penetration",
                    "drugs",
                    "elf",
                    "exhibitionism",
                    "fairy",
                    "females only",
                    "femdom",
                    "filming",
                    "fingering",
                    "footjob",
                    "full censorship",
                    "full color",
                    "futanari",
                    "gag",
                    "garter belt",
                    "gender bender",
                    "glasses",
                    "glory hole",
                    "gloves",
                    "gothic lolita",
                    "group",
                    "gyaru",
                    "hairy",
                    "handjob",
                    "harem",
                    "horns",
                    "huge breasts",
                    "impregnation",
                    "incest",
                    "kemonomimi",
                    "kimono",
                    "kissing",
                    "lactation",
                    "lingerie",
                    "maid",
                    "males only",
                    "masturbation",
                    "mermaid",
                    "milf",
                    "mind break",
                    "mind control",
                    "mosaic censorship",
                    "mother",
                    "multi-work series",
                    "muscle",
                    "nakadashi",
                    "netorare",
                    "no penetration",
                    "pantyhose",
                    "paizuri",
                    "piercing",
                    "ponytail",
                    "pregnant",
                    "prostitution",
                    "rough translation",
                    "saliva",
                    "schoolboy uniform",
                    "schoolgirl uniform",
                    "sex toys",
                    "sister",
                    "sleeping",
                    "slime girl",
                    "small breasts",
                    "sole female",
                    "sole male",
                    "squirting",
                    "stockings",
                    "stomach deformation",
                    "story arc",
                    "sweating",
                    "swimsuit",
                    "tail",
                    "tankoubon",
                    "tanlines",
                    "teacher",
                    "tentacles",
                    "tights",
                    "tomgirl",
                    "transparent clothing",
                    "twintails",
                    "uncensored",
                    "unusual pupils",
                    "urination",
                    "very long hair",
                    "virginity",
                    "whip",
                    "x-ray",
                    "yaoi",
                    "yuri",
                    "ffm threesome",
                    "mmf threesome"
                ],
                parodies: [
                    "original",
                    "touhou project",
                    "kantai collection",
                    "fate grand order",
                    "the idolmaster",
                    "blue archive",
                    "granblue fantasy",
                    "genshin impact",
                    "pokemon",
                    "azur lane",
                    "hololive",
                    "neon genesis evangelion",
                    "love live",
                    "girls und panzer",
                    "one piece",
                    "sailor moon",
                    "mahou shoujo lyrical nanoha",
                    "fate stay night",
                    "arknights",
                    "naruto",
                    "sword art online",
                    "to love-ru",
                    "my hero academia",
                    "nijisanji",
                    "street fighter",
                    "princess connect",
                    "puella magi madoka magica",
                    "zenless zone zero",
                    "touken ranbu",
                    "king of fighters",
                    "yu-gi-oh",
                    "vocaloid",
                    "code geass",
                    "final fantasy vii",
                    "bleach",
                    "k-on",
                    "love live sunshine",
                    "cardcaptor sakura",
                    "honkai star rail",
                    "dragon ball z",
                    "shingeki no kyojin",
                    "kono subarashii sekai ni syukufuku o",
                    "dead or alive",
                    "the melancholy of haruhi suzumiya",
                    "free",
                    "kimetsu no yaiba",
                    "toheart2",
                    "girls frontline",
                    "gochuumon wa usagi desu ka",
                    "fate kaleid liner prisma illya",
                    "bakemonogatari",
                    "jujutsu kaisen",
                    "goddess of victory nikke",
                    "monster hunter",
                    "ore no imouto ga konna ni kawaii wake ga nai",
                    "bang dream",
                    "ojamajo doremi",
                    "detective conan",
                    "dragon quest iii",
                    "toaru kagaku no railgun",
                    "haikyuu",
                    "ragnarok online",
                    "boku wa tomodachi ga sukunai",
                    "danganronpa",
                    "re zero kara hajimeru isekai seikatsu",
                    "ensemble stars",
                    "darkstalkers",
                    "love live nijigasaki high school idol club",
                    "queens blade",
                    "voiceroid",
                    "osomatsu-san",
                    "samurai spirits",
                    "ah my goddess",
                    "ranma 12",
                    "league of legends",
                    "persona 4",
                    "yu-gi-oh zexal",
                    "smile precure",
                    "sousou no frieren",
                    "guilty gear",
                    "persona 5",
                    "kuroko no basuke",
                    "infinite stratos",
                    "sakura taisen",
                    "senki zesshou symphogear",
                    "mahou sensei negima",
                    "gundam seed destiny",
                    "the legend of zelda",
                    "to heart",
                    "kemono friends",
                    "pretty cure",
                    "toaru majutsu no index",
                    "strike witches",
                    "saki",
                    "dragon ball",
                    "tenchi muyo",
                    "amagami",
                    "kanon",
                    "lucky star",
                    "pripara"
                ],
                types: ["All", "Doujinshi", "Manga", "Misc"],
                sorts: ["Popular", "Latest"],
                languages: ["English", "Japanese", "Chinese", "Translated", "Textless", "All"],
                popularWindows: ["All-Time", "Today", "Week", "Month"],
                isDoujinshiSource: true,
                supportsExcludeTags: true,
                supportsTagAutocomplete: true,
                supportsArtistAutocomplete: true,
                supportsGroupAutocomplete: true,
                supportsParodyAutocomplete: true,
                supportsMinPagesFilter: true
            });
        }

        function safeJSON(text, fallback) {
            if (!text || String(text).trim().length === 0) return fallback;
            try { return JSON.parse(text); } catch (e) { return fallback; }
        }

        function normalizePage(page) {
            const parsed = parseInt(page, 10);
            return Math.max(1, Number.isFinite(parsed) ? parsed : 1);
        }

        function stripTagCount(raw) {
            return String(raw == null ? "" : raw)
                .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
                .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
                .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
                .trim();
        }

        function parseTagCount(raw) {
            const s = String(raw == null ? "" : raw).trim().replace(/,/g, "");
            const m = s.match(/^([\d.]+)\s*([kKmM]?)$/);
            if (!m) return null;
            let n = parseFloat(m[1]);
            if (isNaN(n)) return null;
            const suffix = m[2].toLowerCase();
            if (suffix === "k") n *= 1000;
            else if (suffix === "m") n *= 1000000;
            return Math.round(n);
        }

        function toList(value) {
            if (Array.isArray(value)) return value.map(v => String(v == null ? "" : v).trim()).filter(Boolean);
            if (typeof value === "string") return value.split(",").map(v => v.trim()).filter(Boolean);
            return [];
        }

        function escapeQueryValue(raw) {
            return String(raw == null ? "" : raw).trim().toLowerCase().replace(/\\/g, "\\\\").replace(/"/g, '\\"');
        }

        function buildQuery(baseQuery, filters) {
            const parts = [];
            const f = filters || {};
            if (baseQuery && String(baseQuery).trim().length > 0) parts.push(String(baseQuery).trim());
            const lang = f.language == null ? "English" : String(f.language).trim();
            if (lang && lang.toLowerCase() !== "all") {
                parts.push(`language:${escapeQueryValue(lang)}`);
            }
            for (const rawType of toList(f.types)) {
                if (rawType.toLowerCase() === "all") continue;
                if (rawType.toLowerCase().startsWith("exclude:")) {
                    const slug = escapeQueryValue(rawType.slice(8)).replace(/\s+/g, "-");
                    if (slug) parts.push(`-category:${slug}`);
                } else {
                    const slug = escapeQueryValue(rawType).replace(/\s+/g, "-");
                    if (slug) parts.push(`category:${slug}`);
                }
            }
            for (const g of toList(f.genres)) parts.push(`tag:"${escapeQueryValue(g)}"`);
            for (const t of toList(f.themes)) parts.push(`tag:"${escapeQueryValue(t)}"`);
            for (const p of toList(f.parodies)) parts.push(`parody:"${escapeQueryValue(p)}"`);
            for (const g of toList(f.excludedGenres)) parts.push(`-tag:"${escapeQueryValue(g)}"`);
            for (const t of toList(f.excludedThemes)) parts.push(`-tag:"${escapeQueryValue(t)}"`);
            for (const p of toList(f.excludedParodies)) parts.push(`-parody:"${escapeQueryValue(p)}"`);
            const addRawToken = (raw, negated) => {
                const clean = String(raw || "").trim().replace(/^-+/, "").trim();
                if (!clean) return;
                const colon = clean.indexOf(":");
                if (colon > 0) {
                    const prefix = clean.slice(0, colon).trim();
                    let value = clean.slice(colon + 1).trim();
                    const unquoted = value.replace(/^"|"$/g, "");
                    if (!unquoted) return;
                    if (/\s/.test(unquoted)) value = `"${escapeQueryValue(unquoted)}"`;
                    parts.push(`${negated ? "-" : ""}${prefix}:${value}`);
                } else {
                    parts.push(`${negated ? "-" : ""}tag:"${escapeQueryValue(clean)}"`);
                }
            };
            for (const raw of toList(f.tags)) {
                const s = raw.trim();
                if (!s) continue;
                addRawToken(s, s.startsWith("-"));
            }
            for (const raw of toList(f.excludeTags)) {
                addRawToken(raw, true);
            }
            for (const raw of toList(f.artist)) {
                const name = raw.trim().toLowerCase().replace(/^"|"$/g, "");
                if (name) parts.push(`artist:"${escapeQueryValue(name)}"`);
            }
            for (const raw of toList(f.group)) {
                const name = raw.trim().toLowerCase().replace(/^"|"$/g, "");
                if (name) parts.push(`group:"${escapeQueryValue(name)}"`);
            }
            const minPages = parseInt(f.minPages, 10);
            if (Number.isFinite(minPages) && minPages > 0) {
                parts.push(`pages:>=${minPages}`);
            }
            const uniqueParts = Array.from(new Set(parts));
            return uniqueParts.length > 0 ? uniqueParts.join(" ") : "*";
        }

        function mapSort(filters) {
            const f = filters || {};
            if (f.sort === "Latest") return "date";
            if (f.sort && f.sort !== "Popular") return "popular";
            const win = String(f.popularWindow || "All-Time").trim().toLowerCase();
            if (win === "today") return "popular-today";
            if (win === "week") return "popular-week";
            if (win === "month") return "popular-month";
            return "popular";
        }

        let CDN_CACHE = null;

        function pickValidServer(list, fallback) {
            if (Array.isArray(list)) {
                for (const server of list) {
                    if (typeof server !== "string") continue;
                    const trimmed = server.trim();
                    const normalized = trimmed.startsWith("//") ? `https:${trimmed}` : trimmed;
                    if (/^https:\/\/[a-z0-9.-]+(?::[0-9]+)?\/?$/i.test(normalized)) {
                        return normalized.replace(/\/+$/, "");
                    }
                }
            }
            return fallback;
        }

        function getCDNConfig() {
            if (CDN_CACHE) return CDN_CACHE;
            const fallback = { imageBase: "https://i1.nhentai.net", thumbBase: "https://t1.nhentai.net" };
            const meta = safeJSON(httpGetWithMeta(`${API}/cdn`, API_HEADERS), {});
            if (meta.statusCode >= 200 && meta.statusCode < 300) {
                const cdn = safeJSON(meta.body || "", {});
                CDN_CACHE = {
                    imageBase: pickValidServer(cdn.image_servers || cdn.images, fallback.imageBase),
                    thumbBase: pickValidServer(cdn.thumb_servers || cdn.thumbs, fallback.thumbBase)
                };
                return CDN_CACHE;
            }
            return fallback;
        }

        function getCDNBase() {
            return getCDNConfig().imageBase;
        }

        function getThumbBase() {
            return getCDNConfig().thumbBase;
        }

        function normalizeThumbURL(raw) {
            const p = typeof raw === "string" ? raw.trim() : String((raw && raw.path) || "").trim();
            if (!p) return null;
            if (/^https?:\/\//i.test(p)) return p;
            if (p.startsWith("//")) return `https:${p}`;
            return `${getThumbBase()}/${p.replace(/^\/+/, "")}`;
        }

        function mapV2List(parsed) {
            const list = (parsed && Array.isArray(parsed.result)) ? parsed.result : [];
            return JSON.stringify(list.map(g => {
                let thumb = normalizeThumbURL(g && g.thumbnail);
                if (!thumb && g && g.media_id) {
                    thumb = `${getThumbBase()}/galleries/${g.media_id}/thumb.jpg`;
                }
                const rawTitle = (g && (g.english_title || g.japanese_title)) || "";
                const title = String(rawTitle).trim() || `Gallery #${(g && g.id) || ""}`;
                const tags = Array.isArray(g && g.tags) ? Array.from(new Set(g.tags.map(tag => {
                    const name = typeof tag === "string" ? tag : (tag && tag.name) || "";
                    return stripTagCount(name);
                }).filter(Boolean))) : [];
                return {
                    id: String((g && g.id != null) ? g.id : ""),
                    title: title,
                    coverURL: thumb,
                    status: (g && g.num_pages) ? `${g.num_pages}p` : "completed",
                    tags: tags,
                    genres: tags
                };
            }).filter(m => m.id.length > 0));
        }

        function fetchTagDirectory(page) {
            const currentPage = normalizePage(page);
            const url = `${API}/tags/tag?sort=popular&page=${currentPage}&per_page=120`;
            const parsed = safeJSON(httpGet(url, API_HEADERS), {});
            const list = Array.isArray(parsed.result) ? parsed.result : [];
            const entries = [];
            for (const t of list) {
                const name = stripTagCount((t && t.name) || "");
                if (!name) continue;
                const rawCount = t && t.count;
                const count = typeof rawCount === "number" ? rawCount : parseTagCount(rawCount);
                if (count !== null && count <= 10) break;
                entries.push({ name: name, count: count });
            }
            return JSON.stringify(entries);
        }

        function suggestFilterOptions(kind, query) {
            const rawKind = String(kind || "").toLowerCase();
            const q = String(query || "").trim();
            if (!q) return "[]";
            const typeMap = {
                tag: "tag",
                genre: "tag",
                theme: "tag",
                artist: "artist",
                group: "group",
                parody: "parody",
                parodies: "parody"
            };
            const apiType = typeMap[rawKind];
            if (!apiType) return "[]";
            const body = JSON.stringify({ type: apiType, query: q, limit: 15 });
            const headers = JSON.stringify({ "Content-Type": "application/json", "Referer": BASE + "/", "Accept": "application/json" });
            const raw = httpPost(`${API}/tags/search`, body, headers);
            const list = safeJSON(raw, []);
            if (!Array.isArray(list)) return "[]";
            const outKind = rawKind === "parodies" ? "parody" : rawKind;
            const out = [];
            for (const t of list) {
                if (!t || !t.name) continue;
                const name = String(t.name).trim();
                if (!name) continue;
                const slug = String(t.slug || name.toLowerCase().replace(/[^a-z0-9]+/g, "-")).trim();
                const count = typeof t.count === "number" ? t.count : parseTagCount(t.count);
                out.push({
                    id: `${slug}::${outKind}`,
                    name: name,
                    slug: slug,
                    kind: outKind,
                    count: count,
                    isFuzzyMatch: false
                });
            }
            return JSON.stringify(out);
        }

        function getPopular(page) {
            const p = normalizePage(page);
            const url = `${API}/search?query=${encodeURIComponent("language:english")}&sort=popular&page=${p}`;
            return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
        }

        function getLatest(page) {
            const p = normalizePage(page);
            const url = `${API}/search?query=${encodeURIComponent("language:english")}&sort=date&page=${p}`;
            return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
        }

        function getFiltered(filtersJSON, page) {
            const f = safeJSON(filtersJSON, {});
            const q = buildQuery("", f);
            const sort = mapSort(f);
            const p = normalizePage(page);
            const url = `${API}/search?query=${encodeURIComponent(q)}&sort=${encodeURIComponent(sort)}&page=${p}`;
            return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
        }

        function search(query, page, filtersJSON) {
            const f = safeJSON(filtersJSON, {});
            const q = buildQuery(query, f);
            const sort = mapSort(f);
            const p = normalizePage(page);
            const url = `${API}/search?query=${encodeURIComponent(q)}&sort=${encodeURIComponent(sort)}&page=${p}`;
            return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
        }

        function extractEmbeddedGallery(html) {
            const text = String(html || "");
            const match = text.match(/<script[^>]*data-url="\/api\/v2\/galleries\/[^"]*"[^>]*>([\s\S]*?)<\/script>/i);
            if (!match) return null;
            const payload = safeJSON(match[1], null);
            if (!payload) return null;
            if (typeof payload.body === "string") {
                const body = safeJSON(payload.body, null);
                if (body && body.id) return body;
            }
            if (payload.id) return payload;
            return null;
        }

        function collectTagNames(tags, type) {
            return Array.from(new Set((Array.isArray(tags) ? tags : [])
                .filter(t => t && String(t.type || "").toLowerCase() === type)
                .map(t => stripTagCount((t && t.name) || ""))
                .filter(Boolean)));
        }

        function extractImageSource(el) {
            if (!el || !el.attrs) return "";
            const attrs = el.attrs;
            const candidates = [attrs["data-src"], attrs["data-srcset"], attrs["data-lazy-src"], attrs.srcset, attrs.src];
            for (const candidate of candidates) {
                if (!candidate) continue;
                const first = String(candidate).split(",")[0].trim().split(/\s+/)[0];
                if (first && !first.startsWith("data:")) return first;
            }
            return "";
        }

        function buildPagesFromGallery(g) {
            if (!g || !Array.isArray(g.pages) || g.pages.length === 0) return null;
            const cdnBase = getCDNBase();
            const pages = [];
            for (const p of g.pages) {
                const rawPath = typeof p === "string" ? p : (p && p.path) || "";
                const path = String(rawPath || "").trim();
                if (!path) continue;
                let url;
                if (/^https?:\/\//i.test(path)) url = path;
                else if (path.startsWith("//")) url = `https:${path}`;
                else url = `${cdnBase}/${path.replace(/^\/+/, "")}`;
                pages.push({ index: pages.length, imageURL: url, headers: { "Referer": BASE + "/" } });
            }
            return pages.length > 0 ? pages : null;
        }

        function getMangaDetails(id) {
            const gid = String(id == null ? "" : id).replace(/[^0-9]/g, "");
            let g = safeJSON(httpGet(`${API}/galleries/${gid}`, API_HEADERS), {});
            if (!g || (!g.id && !g.title && !g.english_title)) {
                // Fallback: HTML page embeds the API gallery payload even behind the 18+ age gate.
                const html = webViewGet(`${BASE}/g/${gid}/`);
                const embedded = extractEmbeddedGallery(html);
                if (embedded) {
                    g = embedded;
                } else {
                    const h1s = safeJSON(htmlSelect(html, "h1.title, h1") || "[]", []).filter(h => !/^are you 18/i.test(String((h && h.text) || "").trim()));
                    const covers = safeJSON(htmlSelect(html, "div#cover img, img[data-src*='cover'], img[src*='cover'], picture source") || "[]", []);
                    const tagEls = safeJSON(htmlSelect(html, "a[href*='/tag/'] span.name, a[href*='/tag/']") || "[]", []);
                    const parodyEls = safeJSON(htmlSelect(html, "a[href*='/parody/'] span.name, a[href*='/parody/']") || "[]", []);
                    const artistEls = safeJSON(htmlSelect(html, "a[href*='/artist/'] span.name, a[href*='/artist/']") || "[]", []);
                    const groupEls = safeJSON(htmlSelect(html, "a[href*='/group/'] span.name, a[href*='/group/']") || "[]", []);
                    const rawCover = covers.length > 0 ? extractImageSource(covers[0]) : "";
                    const artists = Array.from(new Set(artistEls.map(a => stripTagCount(a.text)).filter(Boolean)));
                    const groups = Array.from(new Set(groupEls.map(gr => stripTagCount(gr.text)).filter(Boolean)));
                    const tags = Array.from(new Set(tagEls.map(t => stripTagCount(t.text)).filter(Boolean)));
                    const parodies = Array.from(new Set(parodyEls.map(p => stripTagCount(p.text)).filter(Boolean)));
                    const summaryParts = [];
                    if (groups.length > 0) summaryParts.push(`Group: ${groups.join(", ")}`);
                    return JSON.stringify({
                        id: gid || id,
                        title: h1s.length > 0 ? String(h1s[0].text || "").trim() : `Gallery #${gid}`,
                        coverURL: normalizeThumbURL(rawCover),
                        author: artists.length > 0 ? artists[0] : null,
                        artists: artists,
                        groups: groups,
                        status: "completed",
                        summary: summaryParts.join(" • "),
                        genres: tags,
                        tags: tags,
                        parodies: parodies
                    });
                }
            }
            const tags = collectTagNames(g.tags, "tag");
            const parodies = collectTagNames(g.tags, "parody");
            const artists = collectTagNames(g.tags, "artist");
            const groups = collectTagNames(g.tags, "group");
            const thumb = normalizeThumbURL(g.thumbnail) || normalizeThumbURL(g.cover);
            let title = "";
            if (g.title && typeof g.title === "object") {
                title = g.title.english || g.title.pretty || g.title.japanese || "";
            } else if (typeof g.title === "string") {
                title = g.title;
            }
            if (!String(title || "").trim()) {
                title = g.english_title || g.japanese_title || `Gallery #${gid}`;
            }
            const metaParts = [];
            if (g.num_pages) metaParts.push(`${g.num_pages} pages`);
            if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
            if (g.num_favorites) metaParts.push(`♥ ${g.num_favorites}`);
            return JSON.stringify({
                id: String((g.id != null) ? g.id : (gid || id)),
                title: String(title).trim(),
                coverURL: thumb,
                author: artists.length > 0 ? artists[0] : null,
                artists: artists,
                groups: groups,
                status: "completed",
                summary: metaParts.join(" • "),
                genres: tags,
                tags: tags,
                parodies: parodies
            });
        }

        function getChapters(mangaId) {
            const gid = String(mangaId == null ? "" : mangaId).replace(/[^0-9]/g, "");
            let g = safeJSON(httpGet(`${API}/galleries/${gid}`, API_HEADERS), {});
            if (!g || !g.id) {
                const embedded = extractEmbeddedGallery(webViewGet(`${BASE}/g/${gid}/`));
                if (embedded) g = embedded;
            }
            let uploadedAt = null;
            if (typeof g.upload_date === "number" && Number.isFinite(g.upload_date)) {
                const d = new Date(g.upload_date * 1000);
                if (!isNaN(d.getTime())) uploadedAt = d.toISOString().split("T")[0];
            } else if (typeof g.upload_date === "string" && g.upload_date.trim().length > 0) {
                uploadedAt = g.upload_date.trim();
            }
            const tags = Array.isArray(g.tags) ? g.tags : [];
            const groupTag = tags.find(t => t && String(t.type || "").toLowerCase() === "group");
            return JSON.stringify([{
                id: gid || String(mangaId == null ? "" : mangaId),
                title: "Full Gallery",
                chapterNumber: 1,
                scanlator: (groupTag && groupTag.name) ? `Group: ${stripTagCount(groupTag.name)}` : "NHentai",
                uploadedAt: uploadedAt
            }]);
        }

        function getPages(chapterId) {
            const gid = String(chapterId == null ? "" : chapterId).replace(/[^0-9]/g, "");
            let g = safeJSON(httpGet(`${API}/galleries/${gid}`, API_HEADERS), {});
            let pages = buildPagesFromGallery(g);
            if (!pages) {
                const html = webViewGet(`${BASE}/g/${gid}/`);
                const embedded = extractEmbeddedGallery(html);
                if (embedded) {
                    g = embedded;
                    pages = buildPagesFromGallery(g);
                }
                if (!pages) {
                    const imgs = safeJSON(htmlSelect(html, "div.thumb-container img, a.gallerythumb img, div.gallerythumb img, picture source, img[data-src], img[data-srcset]") || "[]", []);
                    const imageServerHost = getCDNBase().replace(/^https?:\/\//i, "");
                    const seen = new Set();
                    pages = [];
                    for (const img of imgs) {
                        let full = extractImageSource(img);
                        if (!full) continue;
                        if (full.startsWith("//")) full = `https:${full}`;
                        full = full
                            .replace(/\/\/t\d*\.nhentai\.net\//i, `//${imageServerHost}/`)
                            .replace(/t\.(jpg|png|webp|jpeg)(\?.*)?$/i, ".$1$2");
                        if (!/^https?:\/\//i.test(full) || seen.has(full)) continue;
                        seen.add(full);
                        pages.push({ index: pages.length, imageURL: full, headers: { "Referer": BASE + "/" } });
                    }
                }
            }
            return JSON.stringify(pages || []);
        }
    """#

    // MARK: - 10. Hentai2Read (18+ Built-in)
    private static let hentai2ReadScript = #"""
        const BASE = "https://hentai2read.com";
        const CDN = "https://static.hentaicdn.com/hentai";
        const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [],
                themes: [],
                parodies: [
                    "original",
                    "azur lane",
                    "bleach",
                    "blue archive",
                    "dragon ball z",
                    "evangelion",
                    "fate grand order",
                    "final fantasy vii",
                    "genshin impact",
                    "granblue fantasy",
                    "idolmaster cinderella girls",
                    "kantai collection",
                    "love live",
                    "my hero academia",
                    "naruto",
                    "one piece",
                    "overwatch",
                    "persona 5",
                    "pokemon",
                    "street fighter",
                    "sword art online",
                    "touhou project"
                ],
                tags: [
                    "Adult", "Anal", "Big Breasts", "Comedy", "Compilation",
                    "Doujinshi", "Ecchi", "Full Color", "Futanari", "Gender Bender",
                    "Harem", "Incest", "Lactation", "Licensed", "Masturbation",
                    "Netorare", "Oneshot", "Rape", "Robotics", "Romance",
                    "School Life", "Serialized", "Tentacles", "Tragedy",
                    "Un-censored", "Yaoi", "Yuri"
                ],
                types: ["All", "Doujinshi", "Original", "Tankoubon"],
                statuses: ["Any", "Ongoing", "Completed"],
                sorts: ["Popular", "Latest", "Trending", "Top Rated", "A-Z"],
                languages: ["English"],
                popularWindows: ["All-Time"],
                isDoujinshiSource: true,
                supportsExcludeTags: false,
                supportsTagAutocomplete: true,
                supportsArtistAutocomplete: true,
                supportsGroupAutocomplete: false,
                supportsParodyAutocomplete: true
            });
        }

        function safeJSON(text, fallback) {
            if (!text || String(text).trim().length === 0) return fallback;
            try { return JSON.parse(text); } catch (e) { return fallback; }
        }

        function parseListField(value) {
            if (Array.isArray(value)) {
                return value.map(v => String(v || "").trim()).filter(Boolean);
            }
            if (typeof value === "string") {
                return value.split(",").map(v => v.trim()).filter(Boolean);
            }
            return [];
        }

        function absUrl(u) {
            if (!u) return null;
            const s = String(u).trim();
            if (!s || s.startsWith("data:")) return null;
            if (s.startsWith("//")) return "https:" + s;
            if (s.startsWith("http://") || s.startsWith("https://")) return s;
            return s.startsWith("/") ? BASE + s : BASE + "/" + s;
        }

        function pickSrc(img) {
            if (!img || !img.attrs) return null;
            const candidates = [
                img.attrs["data-src"],
                img.attrs["data-lazy-src"],
                img.attrs["data-original"],
                img.attrs.src,
                img.attrs["data-srcset"],
                img.attrs.srcset
            ];
            for (let x of candidates) {
                if (!x) continue;
                x = String(x).trim();
                if (!x || x.startsWith("data:")) continue;
                if (x.includes(",")) x = x.split(",")[0].trim().split(/\s+/)[0];
                const resolved = absUrl(x);
                if (resolved) return resolved;
            }
            return null;
        }

        function isSeriesUrl(href) {
            if (!href) return false;
            const clean = href.split("?")[0].split("#")[0];
            if (!clean.startsWith(BASE + "/")) return false;
            const path = clean.slice(BASE.length).replace(/^\/+|\/+$/g, "");
            if (!path || path.includes("/")) return false;
            const blocked = {
                "hentai-list": true,
                "search": true,
                "login": true,
                "register": true,
                "user": true,
                "users": true,
                "forum": true,
                "contact": true,
                "dmca": true,
                "privacy": true,
                "terms": true,
                "rss": true
            };
            return !blocked[path.toLowerCase()];
        }

        function parseCards(html) {
            if (!html) return "[]";
            // Scope to main directory cards so sidebar popular widgets never pollute listings
            const gridCards = safeJSON(htmlSelect(html, "div.book-grid-item, div.js-book-grid > div"), []);
            const seen = {};
            const items = [];

            if (gridCards.length > 0) {
                for (const card of gridCards) {
                    const cardHtml = card.html || "";
                    const titleLinks = safeJSON(htmlSelect(cardHtml, "a.title, div.overlay-title a, h2 a, h3 a"), []);
                    const allLinks = titleLinks.length > 0 ? titleLinks : safeJSON(htmlSelect(cardHtml, "a[href]"), []);

                    let cleanHref = null;
                    let title = "";
                    for (const el of allLinks) {
                        const rawHref = (el.attrs && el.attrs.href) || "";
                        const resolved = absUrl(rawHref.split("?")[0].split("#")[0]);
                        if (!resolved || !isSeriesUrl(resolved)) continue;
                        cleanHref = resolved.replace(/\/+$/, "") + "/";
                        title = ((el.attrs && el.attrs.title) || el.text || "").trim();
                        if (title) break;
                    }
                    if (!cleanHref || seen[cleanHref]) continue;

                    const imgs = safeJSON(htmlSelect(cardHtml, "div.img-container img, img.img-responsive, picture img, img"), []);
                    let cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
                    if (!cover) {
                        const sources = safeJSON(htmlSelect(cardHtml, "picture source"), []);
                        if (sources.length > 0) cover = pickSrc(sources[0]);
                    }
                    if (!title && imgs.length > 0 && imgs[0].attrs && imgs[0].attrs.alt) {
                        title = String(imgs[0].attrs.alt).trim();
                    }
                    if (!title || title.length < 2) continue;

                    seen[cleanHref] = true;
                    items.push({ id: cleanHref, title: title, coverURL: cover, status: null });
                }
                if (items.length > 0) return JSON.stringify(items);
            }

            // Fallback if layout omits book-grid-item wrappers
            const fallbackLinks = safeJSON(htmlSelect(html, "a.title, div.img-container a[href]"), []);
            for (const el of fallbackLinks) {
                const rawHref = (el.attrs && el.attrs.href) || "";
                const resolved = absUrl(rawHref.split("?")[0].split("#")[0]);
                if (!resolved || !isSeriesUrl(resolved)) continue;
                const cleanHref = resolved.replace(/\/+$/, "") + "/";
                if (seen[cleanHref]) continue;
                const imgs = safeJSON(htmlSelect(el.html || "", "img"), []);
                const title = ((el.attrs && el.attrs.title) || (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) || el.text || "").trim();
                if (!title || title.length < 2) continue;
                seen[cleanHref] = true;
                items.push({ id: cleanHref, title: title, coverURL: imgs.length > 0 ? pickSrc(imgs[0]) : null, status: null });
            }
            return JSON.stringify(items);
        }

        function fetchCards(url) {
            let html = httpGet(url, HEADERS);
            let parsed = parseCards(html);
            if (parsed === "[]") {
                html = webViewGet(url, 15, "div.book-grid-item");
                parsed = parseCards(html);
            }
            return parsed;
        }

        function fetchTagDirectory(page) {
            const p = Math.max(1, parseInt(page, 10) || 1);
            const url = `${BASE}/hentai-list/all/any/all/most-popular/${p}`;
            const html = httpGet(url, HEADERS);
            const els = safeJSON(htmlSelect(html, "a[href*='/hentai-list/category/']"), []);
            const tags = Array.from(new Set(
                els.map(e => stripTagCount(e && e.text))
                   .filter(t => t.length > 1 && t.length < 40)
            ));
            return JSON.stringify(tags);
        }

        function sortSlug(sort) {
            const s = String(sort || "Popular").toLowerCase();
            if (s === "latest") return "last-updated";
            if (s === "trending") return "trending";
            if (s === "top rated") return "top-rating";
            if (s === "a-z") return "name-az";
            return "most-popular";
        }

        function slugify(s) {
            return String(s || "").trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
        }

        function stripTagCount(raw) {
            return String(raw == null ? "" : raw)
                .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
                .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
                .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
                .trim();
        }

        function getPopular(page) {
            const p = Math.max(1, parseInt(page, 10) || 1);
            return fetchCards(`${BASE}/hentai-list/all/any/all/most-popular/${p}`);
        }

        function getLatest(page) {
            const p = Math.max(1, parseInt(page, 10) || 1);
            return fetchCards(`${BASE}/hentai-list/all/any/all/last-updated/${p}`);
        }

        function getFiltered(filtersJSON, page) {
            const f = safeJSON(filtersJSON, {});
            const p = Math.max(1, parseInt(page, 10) || 1);
            const sortPath = sortSlug(f.sort);

            const parodies = parseListField(f.parodies);
            const artist = String(f.artist || "").trim();
            const types = parseListField(f.types).filter(t => t.toLowerCase() !== "all");
            const statuses = parseListField(f.statuses || f.status).filter(s => s.toLowerCase() !== "any");
            const rawTags = [
                ...parseListField(f.tags),
                ...parseListField(f.genres),
                ...parseListField(f.themes)
            ];

            if (parodies.length > 0) {
                const slug = slugify(parodies[0]);
                if (slug) return fetchCards(`${BASE}/hentai-list/parody/${slug}/all/${sortPath}/${p}`);
            }
            if (artist) {
                const slug = slugify(artist.split(",")[0]);
                if (slug) return fetchCards(`${BASE}/hentai-list/artist/${slug}/all/${sortPath}/${p}`);
            }
            if (rawTags.length > 0) {
                const slug = slugify(rawTags[0]);
                if (slug) return fetchCards(`${BASE}/hentai-list/category/${slug}/all/${sortPath}/${p}`);
            }
            if (types.length > 0) {
                const slug = slugify(types[0]);
                if (slug) return fetchCards(`${BASE}/hentai-list/category/${slug}/all/${sortPath}/${p}`);
            }
            if (statuses.length > 0) {
                const slug = slugify(statuses[0]);
                if (slug) return fetchCards(`${BASE}/hentai-list/all/${slug}/all/${sortPath}/${p}`);
            }
            return fetchCards(`${BASE}/hentai-list/all/any/all/${sortPath}/${p}`);
        }

        function search(query, page, filtersJSON) {
            const f = safeJSON(filtersJSON, {});
            const p = Math.max(1, parseInt(page, 10) || 1);
            const q = String(query || "").trim();
            if (!q) return getFiltered(filtersJSON, p);
            const sortPath = sortSlug(f.sort);
            return fetchCards(`${BASE}/hentai-list/search/${encodeURIComponent(q)}/all/${sortPath}/${p}`);
        }

        function getMangaDetails(id) {
            const url = absUrl(id);
            let html = httpGet(url, HEADERS);
            let titles = safeJSON(htmlSelect(html, "h3.block-title a, h1"), []);
            if (titles.length === 0) {
                html = webViewGet(url, 15, "h3.block-title a, h1");
                titles = safeJSON(htmlSelect(html, "h3.block-title a, h1"), []);
            }
            const covers = safeJSON(htmlSelect(html, "img[src*='hentaicdn.com/hentai/cover'], div.img-container img, img#arf-reader"), []);
            const artistEls = safeJSON(htmlSelect(html, "a[href*='/hentai-list/artist/'], a[href*='/hentai-list/author/'], a[href*='/artist/']"), []);
            const parodyEls = safeJSON(htmlSelect(html, "a[href*='/hentai-list/parody/'], a[href*='/parody/']"), []);
            const tagEls = safeJSON(htmlSelect(html, "a[href*='/hentai-list/category/'], a[href*='/tag/']"), []);
            const descs = safeJSON(htmlSelect(html, "li.text-primary p, div.description, p.text-muted"), []);

            const unique = arr => Array.from(new Set(arr));
            const cleanText = el => String((el && el.text) || "").trim();
            const cleanTag = el => stripTagCount((el && el.text) || "");
            const artists = unique(artistEls.map(cleanTag).filter(t => t && t !== "-"));
            const parodies = unique(parodyEls.map(cleanTag).filter(t => t && t !== "-"));
            const tags = unique(tagEls.map(cleanTag).filter(t => t.length > 1 && t.length < 32 && t !== "-"));

            let status = "completed";
            const statusEls = safeJSON(htmlSelect(html, "ul.list-simple-mini li, li.text-primary"), []);
            for (const li of statusEls) {
                const txt = cleanText(li).toLowerCase();
                if (txt.includes("status")) {
                    if (txt.includes("ongoing")) status = "ongoing";
                    else if (txt.includes("completed")) status = "completed";
                    break;
                }
            }

            const title = titles.length > 0 ? cleanText(titles[0]) : "Series";
            return JSON.stringify({
                id: url,
                title: title,
                coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
                author: artists.length > 0 ? artists[0] : null,
                artists: artists,
                parodies: parodies,
                status: status,
                summary: descs.map(cleanText).filter(Boolean).join("\n"),
                genres: tags,
                tags: tags
            });
        }

        function getChapters(mangaId) {
            const url = absUrl(mangaId);
            const normUrl = url ? url.replace(/\/+$/, "") : "";
            let html = httpGet(url, HEADERS);
            let links = safeJSON(htmlSelect(html, "ul.nav-chapters a, div.media-body a.font-w600"), []);
            if (links.length === 0) {
                html = webViewGet(url, 15, "ul.nav-chapters a, div.media-body a.font-w600");
                links = safeJSON(htmlSelect(html, "ul.nav-chapters a, div.media-body a.font-w600"), []);
            }
            const seen = {};
            const chapters = [];
            for (const el of links) {
                const href = absUrl(el.attrs && el.attrs.href);
                if (!href) continue;
                const normHref = href.replace(/\/+$/, "");
                if (seen[normHref] || normHref === normUrl) continue;
                seen[normHref] = true;
                const title = String((el.text || "").replace(/\s+/g, " ")).trim() || "Chapter";
                const m = title.match(/(?:chapter|ch\.?|#)?\s*(\d+(?:\.\d+)?)/i);
                chapters.push({
                    id: href,
                    title: title,
                    chapterNumber: m ? parseFloat(m[1]) : 1,
                    scanlator: "Hentai2Read",
                    uploadedAt: null
                });
            }
            if (chapters.length === 0 && normUrl) {
                chapters.push({
                    id: normUrl + "/1/",
                    title: "Chapter 1",
                    chapterNumber: 1,
                    scanlator: "Hentai2Read",
                    uploadedAt: null
                });
            }
            return JSON.stringify(chapters);
        }

        function getPages(chapterId) {
            const url = absUrl(chapterId);
            let html = httpGet(url, HEADERS);

            // Hentai2Read stores the full chapter page list inside `var gData = { ... "images": [...] }`
            const extractFromGData = (sourceHtml) => {
                if (!sourceHtml) return [];
                const m = sourceHtml.match(/"images"\s*:\s*(\[[^\]]+\])/);
                if (!m) return [];
                const arr = safeJSON(m[1], []);
                if (!Array.isArray(arr)) return [];
                return arr.map((rel, i) => {
                    const path = String(rel || "").replace(/\\\//g, "/").trim();
                    if (!path) return null;
                    let imgUrl;
                    if (path.startsWith("http://") || path.startsWith("https://")) {
                        imgUrl = path;
                    } else if (path.startsWith("//")) {
                        imgUrl = "https:" + path;
                    } else {
                        imgUrl = `${CDN}/${path.replace(/^\/+/, "")}`;
                    }
                    return { index: i, imageURL: imgUrl, headers: { "Referer": BASE + "/" } };
                }).filter(Boolean);
            };

            let extracted = extractFromGData(html);
            if (extracted.length > 0) return JSON.stringify(extracted);

            const wvHtml = webViewGet(url, 15, "img#arf-reader");
            extracted = extractFromGData(wvHtml);
            if (extracted.length > 0) return JSON.stringify(extracted);

            let imgs = safeJSON(htmlSelect(html, "img#arf-reader, div.reader-content img, img[src*='hentaicdn.com/hentai/']"), []);
            if (imgs.length === 0) {
                imgs = safeJSON(htmlSelect(wvHtml, "img#arf-reader, div.reader-content img, img[src*='hentaicdn.com/hentai/']"), []);
            }
            const pages = [];
            let idx = 0;
            for (const img of imgs) {
                const src = pickSrc(img);
                if (!src || src.includes("/cover/")) continue;
                pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 11. HentaiRead (18+ Built-in - Live hentairead.com)
    private static let hentaiReadScript = #"""
        const BASE = "https://hentairead.com";
        const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Origin": BASE });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [],
                themes: [],
                parodies: [
                    "original",
                    "arknights",
                    "azur lane",
                    "bleach",
                    "blue archive",
                    "chainsaw man",
                    "demon slayer",
                    "dragon ball",
                    "dragon ball z",
                    "fate grand order",
                    "fate stay night",
                    "final fantasy vii",
                    "genshin impact",
                    "girls und panzer",
                    "granblue fantasy",
                    "hololive",
                    "honkai star rail",
                    "jujutsu kaisen",
                    "kantai collection",
                    "love live",
                    "love live sunshine",
                    "mahou shoujo lyrical nanoha",
                    "my hero academia",
                    "naruto",
                    "neon genesis evangelion",
                    "one piece",
                    "overwatch",
                    "persona 5",
                    "pokemon",
                    "sailor moon",
                    "street fighter",
                    "sword art online",
                    "the idolmaster",
                    "touhou project",
                    "zenless zone zero"
                ],
                tags: [
                    "ahegao",
                    "ai generated",
                    "anal",
                    "anal intercourse",
                    "anthology",
                    "bald",
                    "bbm",
                    "bbw",
                    "beauty mark",
                    "big areolae",
                    "big ass",
                    "big breasts",
                    "big penis",
                    "bikini",
                    "blackmail",
                    "blindfold",
                    "blowjob",
                    "bodystocking",
                    "bondage",
                    "bukkake",
                    "bunny girl",
                    "catgirl",
                    "cheating",
                    "collar",
                    "condom",
                    "crossdressing",
                    "cunnilingus",
                    "dark skin",
                    "defloration",
                    "demon girl",
                    "dilf",
                    "double penetration",
                    "drugs",
                    "elf",
                    "exhibitionism",
                    "fairy",
                    "females only",
                    "femdom",
                    "filming",
                    "fingering",
                    "footjob",
                    "full censorship",
                    "full color",
                    "futanari",
                    "gag",
                    "garter belt",
                    "gender bender",
                    "glasses",
                    "glory hole",
                    "gloves",
                    "gothic lolita",
                    "group",
                    "gyaru",
                    "hairy",
                    "handjob",
                    "harem",
                    "horns",
                    "huge breasts",
                    "impregnation",
                    "incest",
                    "kemonomimi",
                    "kimono",
                    "kissing",
                    "lactation",
                    "lingerie",
                    "maid",
                    "males only",
                    "masturbation",
                    "mermaid",
                    "milf",
                    "mind break",
                    "mind control",
                    "mosaic censorship",
                    "mother",
                    "multi-work series",
                    "muscle",
                    "nakadashi",
                    "netorare",
                    "no penetration",
                    "pantyhose",
                    "paizuri",
                    "piercing",
                    "ponytail",
                    "pregnant",
                    "prostitution",
                    "rough translation",
                    "saliva",
                    "schoolboy uniform",
                    "schoolgirl uniform",
                    "sex toys",
                    "sister",
                    "sleeping",
                    "slime girl",
                    "small breasts",
                    "sole female",
                    "sole male",
                    "squirting",
                    "stockings",
                    "stomach deformation",
                    "story arc",
                    "sweating",
                    "swimsuit",
                    "tail",
                    "tankoubon",
                    "tanlines",
                    "teacher",
                    "tentacles",
                    "tights",
                    "tomgirl",
                    "transparent clothing",
                    "twintails",
                    "uncensored",
                    "unusual pupils",
                    "urination",
                    "very long hair",
                    "virginity",
                    "whip",
                    "x-ray",
                    "yaoi",
                    "yuri",
                    "ffm threesome",
                    "mmf threesome"
                ],
                types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
                statuses: ["Any", "Completed"],
                sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
                languages: ["English"],
                popularWindows: ["All-Time", "Today", "Week", "Month"],
                isDoujinshiSource: true,
                supportsExcludeTags: false,
                supportsTagAutocomplete: true,
                supportsArtistAutocomplete: true,
                supportsGroupAutocomplete: true,
                supportsParodyAutocomplete: true
            });
        }

        function safeJSON(text, fallback) {
            if (!text || String(text).trim().length === 0) return fallback;
            try { return JSON.parse(text); } catch (e) { return fallback; }
        }

        function normalizePage(page) {
            const parsed = parseInt(page, 10);
            return Math.max(1, Number.isFinite(parsed) ? parsed : 1);
        }

        function parseListField(value) {
            if (Array.isArray(value)) {
                return value.map(v => String(v == null ? "" : v).trim()).filter(Boolean);
            }
            if (typeof value === "string") {
                return value.split(",").map(v => v.trim()).filter(Boolean);
            }
            return [];
        }

        function slugify(value) {
            return String(value || "").trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
        }

        function stripTagCount(raw) {
            return String(raw == null ? "" : raw)
                .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
                .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
                .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
                .trim();
        }

        function extractTrailingCount(raw) {
            const s = String(raw == null ? "" : raw).trim();
            const m = s.match(/(?:\(\s*([\d,.]+)\s*([kKmM]?)\s*\)|\s+([\d,.]+)\s*([kKmM])|\s+(\d{1,3}(?:,\d{3})+))\s*$/);
            if (!m) return null;
            const numStr = (m[1] || m[3] || m[5] || "").replace(/,/g, "");
            const suffix = (m[2] || m[4] || "").toLowerCase();
            let n = parseFloat(numStr);
            if (isNaN(n)) return null;
            if (suffix === "k") n *= 1000;
            else if (suffix === "m") n *= 1000000;
            return Math.round(n);
        }

        function absUrl(u) {
            if (!u) return null;
            const s = String(u).trim();
            if (!s || s.startsWith("data:")) return null;
            if (s.startsWith("//")) return "https:" + s;
            if (/^https?:\/\//i.test(s)) return s;
            return s.startsWith("/") ? BASE + s : BASE + "/" + s;
        }

        function pickSrc(img) {
            if (!img || !img.attrs) return null;
            const candidates = [
                img.attrs["data-src"],
                img.attrs["data-lazy-src"],
                img.attrs["data-original"],
                img.attrs.src,
                img.attrs["data-srcset"],
                img.attrs.srcset
            ];
            for (let x of candidates) {
                if (!x) continue;
                x = String(x).trim();
                if (!x || x.startsWith("data:")) continue;
                if (x.includes(",")) x = x.split(",")[0].trim().split(/\s+/)[0];
                const resolved = absUrl(x);
                if (resolved) return resolved;
            }
            return null;
        }

        function isGalleryUrl(href) {
            if (!href) return false;
            const lower = href.toLowerCase();
            if (
                lower.includes("/page/") ||
                lower.includes("/tag/") ||
                lower.includes("/genre/") ||
                lower.includes("/parody/") ||
                lower.includes("/artist/") ||
                lower.includes("/circle/") ||
                lower.includes("/group/") ||
                lower.includes("/chapter") ||
                lower.includes("/top-hentai/") ||
                lower.includes("/login")
            ) {
                return false;
            }
            return /\/(?:hentai|manga)\/[^/?#]+\/?$/i.test(href);
        }

        function parseCards(html) {
            if (!html) return "[]";
            const links = safeJSON(htmlSelect(html, "a[href*='/hentai/'], a[href*='/manga/'], div.item a"), []);
            const seen = {};
            const items = [];
            for (const el of links) {
                const rawHref = (el.attrs && el.attrs.href) || "";
                const resolved = absUrl(rawHref.split("?")[0].split("#")[0]);
                if (!resolved || !isGalleryUrl(resolved)) continue;
                const cleanHref = resolved.replace(/\/+$/, "") + "/";
                if (seen[cleanHref]) continue;

                const imgs = safeJSON(htmlSelect(el.html || "", "picture img, img"), []);
                let cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
                if (!cover) {
                    const sources = safeJSON(htmlSelect(el.html || "", "picture source"), []);
                    if (sources.length > 0) cover = pickSrc(sources[0]);
                }
                if (!cover || cover.toLowerCase().includes("logo")) continue;

                const title = String(
                    (el.attrs && el.attrs.title) ||
                    (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) ||
                    el.text ||
                    ""
                ).trim();
                if (!title) continue;

                seen[cleanHref] = true;
                items.push({ id: cleanHref, title: title, coverURL: cover, status: "completed" });
            }
            return JSON.stringify(items);
        }

        function fetchCards(url) {
            let html = httpGet(url, HEADERS);
            let parsed = parseCards(html);
            if (parsed === "[]") {
                html = webViewGet(url, 15, "a[href*='/hentai/'] img, div.item img");
                parsed = parseCards(html);
            }
            return parsed;
        }

        function mapSort(filters) {
            const f = filters || {};
            const sort = String(f.sort || "Popular").trim().toLowerCase();
            if (sort === "latest") return { sortby: "new", order: "desc" };
            if (sort === "top rated") return { sortby: "rating", order: "desc" };
            if (sort === "a-z") return { sortby: "alphabet", order: "asc" };
            const win = String(f.popularWindow || "All-Time").trim().toLowerCase();
            if (win === "today") return { sortby: "daily_top", order: "desc" };
            if (win === "week") return { sortby: "weekly_top", order: "desc" };
            if (win === "month") return { sortby: "monthly_top", order: "desc" };
            return { sortby: "all_time_views", order: "desc" };
        }

        function fetchTagDirectory(page) {
            const p = normalizePage(page);
            const url = `${BASE}/hentai/page/${p}/?sortby=all_time_views&order=desc`;
            const html = httpGet(url, HEADERS);
            const els = safeJSON(htmlSelect(html, "a[href*='/tag/'], a[href*='/hentai/tag/']"), []);
            const seen = {};
            const entries = [];
            for (const e of els) {
                const rawText = (e && e.text) || "";
                const name = stripTagCount(rawText);
                if (!name || name.length < 2 || name.length >= 40) continue;
                const key = name.toLowerCase();
                if (seen[key]) continue;
                const count = extractTrailingCount(rawText);
                if (count !== null && count <= 10) break;
                seen[key] = true;
                entries.push(count !== null ? { name: name, count: count } : name);
            }
            return JSON.stringify(entries);
        }

        function getPopular(page) {
            const p = normalizePage(page);
            const primary = fetchCards(`${BASE}/hentai/page/${p}/?sortby=all_time_views&order=desc`);
            if (primary !== "[]") return primary;
            const daily = fetchCards(`${BASE}/hentai/page/${p}/?sortby=daily_top&order=desc`);
            if (daily !== "[]") return daily;
            return fetchCards(`${BASE}/manga/page/${p}/?m_orderby=views`);
        }

        function getLatest(page) {
            const p = normalizePage(page);
            const primary = fetchCards(`${BASE}/hentai/page/${p}/?sortby=new&order=desc`);
            if (primary !== "[]") return primary;
            return fetchCards(`${BASE}/manga/page/${p}/?m_orderby=latest`);
        }

        function getFiltered(filtersJSON, page) {
            const f = safeJSON(filtersJSON, {});
            const p = normalizePage(page);
            const { sortby, order } = mapSort(f);
            const qs = `?sortby=${sortby}&order=${order}`;

            const parodies = parseListField(f.parodies);
            const artists = parseListField(f.artist);
            const groups = parseListField(f.group);
            const types = parseListField(f.types).filter(t => t.toLowerCase() !== "all");
            const tags = [
                ...parseListField(f.tags),
                ...parseListField(f.genres),
                ...parseListField(f.themes)
            ];

            const activeCount = parodies.length + artists.length + groups.length + types.length + tags.length;

            // Single-facet queries route to live-verified taxonomy pages
            if (activeCount === 1) {
                if (parodies.length === 1) {
                    const slug = slugify(parodies[0]);
                    if (slug) return fetchCards(`${BASE}/parody/${slug}/page/${p}/${qs}`);
                }
                if (artists.length === 1) {
                    const slug = slugify(artists[0]);
                    if (slug) return fetchCards(`${BASE}/artist/${slug}/page/${p}/${qs}`);
                }
                if (groups.length === 1) {
                    const slug = slugify(groups[0]);
                    if (slug) return fetchCards(`${BASE}/circle/${slug}/page/${p}/${qs}`);
                }
                if (types.length === 1) {
                    const slug = slugify(types[0]);
                    if (slug) return fetchCards(`${BASE}/genre/${slug}/page/${p}/${qs}`);
                }
                if (tags.length === 1) {
                    const slug = slugify(tags[0]);
                    if (slug) return fetchCards(`${BASE}/tag/${slug}/page/${p}/${qs}`);
                }
            }

            // Combined facets fall back to search query
            if (activeCount > 1) {
                const q = [...parodies, ...artists, ...groups, ...types, ...tags].join(" ").trim();
                if (q) return fetchCards(`${BASE}/hentai/page/${p}/?s=${encodeURIComponent(q)}&sortby=${sortby}&order=${order}`);
            }

            return fetchCards(`${BASE}/hentai/page/${p}/${qs}`);
        }

        function search(query, page, filtersJSON) {
            const p = normalizePage(page);
            const q = String(query || "").trim();
            if (!q) return getFiltered(filtersJSON, p);
            const f = safeJSON(filtersJSON, {});
            const { sortby, order } = mapSort(f);
            return fetchCards(`${BASE}/hentai/page/${p}/?s=${encodeURIComponent(q)}&sortby=${sortby}&order=${order}`);
        }

        function getMangaDetails(id) {
            const url = absUrl(id);
            let html = httpGet(url, HEADERS);
            let titles = safeJSON(htmlSelect(html, "h1"), []);
            if (titles.length === 0) {
                html = webViewGet(url, 15, "h1");
                titles = safeJSON(htmlSelect(html, "h1"), []);
            }
            const covers = safeJSON(htmlSelect(html, "div.summary_image img, main picture img, main img"), []);
            const artistEls = safeJSON(htmlSelect(html, "a[href*='/artist/'], a[href*='/author/']"), []);
            const groupEls = safeJSON(htmlSelect(html, "a[href*='/circle/'], a[href*='/group/']"), []);
            const parodyEls = safeJSON(htmlSelect(html, "a[href*='/parody/']"), []);
            const tagEls = safeJSON(htmlSelect(html, "a[href*='/tag/'], a[href*='/genre/'], div.genres-content a"), []);
            const descs = safeJSON(htmlSelect(html, "div.summary__content p, div.description-summary p"), []);

            const uniqueClean = els => Array.from(new Set(els.map(e => stripTagCount(e && e.text)).filter(Boolean)));
            const artists = uniqueClean(artistEls);
            const groups = uniqueClean(groupEls);
            const parodies = uniqueClean(parodyEls);
            const tags = uniqueClean(tagEls);

            let coverURL = covers.length > 0 ? pickSrc(covers[0]) : null;
            if (!coverURL) {
                const sources = safeJSON(htmlSelect(html, "div.summary_image source, main picture source"), []);
                if (sources.length > 0) coverURL = pickSrc(sources[0]);
            }

            const summaryParts = descs.map(d => String((d && d.text) || "").trim()).filter(Boolean);
            if (summaryParts.length === 0 && groups.length > 0) {
                summaryParts.push(`Circle: ${groups.join(", ")}`);
            }

            return JSON.stringify({
                id: url,
                title: titles.length > 0 ? String(titles[0].text || "").trim() : "Series",
                coverURL: coverURL,
                author: artists.length > 0 ? artists[0] : null,
                artists: artists,
                groups: groups,
                parodies: parodies,
                status: "completed",
                summary: summaryParts.join("\n"),
                genres: tags,
                tags: tags
            });
        }

        function getChapters(mangaId) {
            const url = absUrl(mangaId);
            const normUrl = url ? url.replace(/\/+$/, "") : "";
            let html = httpGet(url, HEADERS);
            let rows = safeJSON(htmlSelect(html, "li.wp-manga-chapter, div.chapter-item"), []);
            if (rows.length === 0) {
                const readLinks = safeJSON(htmlSelect(html, "a[href*='/english/'], a.btn-read-now, a[href$='/read/']"), []);
                if (readLinks.length === 0) {
                    html = webViewGet(url, 15, "li.wp-manga-chapter, a[href*='/english/'], h1");
                    rows = safeJSON(htmlSelect(html, "li.wp-manga-chapter, div.chapter-item"), []);
                }
            }

            const seen = {};
            const chapters = [];
            for (const row of rows) {
                const links = safeJSON(htmlSelect(row.html || "", "a"), []);
                if (links.length === 0) continue;
                const href = absUrl(links[0].attrs && links[0].attrs.href);
                if (!href) continue;
                const normHref = href.replace(/\/+$/, "");
                if (seen[normHref]) continue;
                seen[normHref] = true;
                const title = String(links[0].text || "").trim() || "Chapter";
                const m = title.match(/(?:chapter|ch\.?|#)?\s*(\d+(?:\.\d+)?)/i);
                const dates = safeJSON(htmlSelect(row.html || "", "span.chapter-release-date, time"), []);
                chapters.push({
                    id: href,
                    title: title,
                    chapterNumber: m ? parseFloat(m[1]) : 1,
                    scanlator: "HentaiRead",
                    uploadedAt: dates.length > 0 ? String(dates[0].text || "").trim() : null
                });
            }

            if (chapters.length === 0) {
                const readLinks = safeJSON(htmlSelect(html, "a[href*='/english/'], a.btn-read-now, a[href$='/read/']"), []);
                let readerHref = normUrl ? `${normUrl}/english/` : url;
                for (const el of readLinks) {
                    const candidate = absUrl(el.attrs && el.attrs.href);
                    if (candidate && candidate.includes("/hentai/")) {
                        readerHref = candidate;
                        break;
                    }
                }
                chapters.push({
                    id: readerHref,
                    title: "Full Gallery",
                    chapterNumber: 1,
                    scanlator: "HentaiRead",
                    uploadedAt: null
                });
            }

            return JSON.stringify(chapters);
        }

        function extractPreloadedImages(sourceHtml) {
            if (!sourceHtml) return [];
            const match = sourceHtml.match(/(?:chapter_preloaded_images|hentai_images)\s*=\s*(\[[\s\S]*?\])\s*;/);
            if (!match) return [];
            const arr = safeJSON(match[1], []);
            if (!Array.isArray(arr)) return [];
            const seen = {};
            const pages = [];
            for (const entry of arr) {
                let raw = "";
                if (typeof entry === "string") raw = entry;
                else if (entry && typeof entry === "object") raw = entry.src || entry.url || entry.image || "";
                const resolved = absUrl(String(raw || "").replace(/\\\//g, "/"));
                if (!resolved || seen[resolved]) continue;
                seen[resolved] = true;
                pages.push({ index: pages.length, imageURL: resolved, headers: { "Referer": BASE + "/" } });
            }
            return pages;
        }

        function getPages(chapterId) {
            const url = absUrl(chapterId);
            let html = httpGet(url, HEADERS);

            // Primary: HentaiRead embeds full gallery image list in chapter_preloaded_images
            let preloaded = extractPreloadedImages(html);
            if (preloaded.length > 0) return JSON.stringify(preloaded);

            let imgs = safeJSON(htmlSelect(html, "div.reading-content img, img.wp-manga-chapter-img, div.reader-images img"), []);
            if (imgs.length === 0) {
                const wvHtml = webViewGet(url, 15, "div.reading-content img, img.wp-manga-chapter-img, div.reader-images img");
                preloaded = extractPreloadedImages(wvHtml);
                if (preloaded.length > 0) return JSON.stringify(preloaded);
                imgs = safeJSON(htmlSelect(wvHtml, "div.reading-content img, img.wp-manga-chapter-img, div.reader-images img"), []);
            }

            const seen = {};
            const pages = [];
            for (const img of imgs) {
                const src = pickSrc(img);
                if (!src || src.toLowerCase().includes("logo") || seen[src]) continue;
                seen[src] = true;
                pages.push({ index: pages.length, imageURL: src, headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 12. 3Hentai (Replaces blocked HentaiHand - Live 3hentai.net)
    private static let threeHentaiScript = #"""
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
    """#

    // MARK: - 13. nhentai.xxx (18+ Built-in)
    private static let nhentaiXXXScript = #"""

        const BASE = "https://nhentai.xxx";
        const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

        function getFilterSchema() {
            return JSON.stringify({
                genres: [],
                themes: [],
                tags: [
                    "ahegao",
                    "ai generated",
                    "anal",
                    "anal intercourse",
                    "anthology",
                    "bald",
                    "bbm",
                    "bbw",
                    "beauty mark",
                    "big areolae",
                    "big ass",
                    "big breasts",
                    "big penis",
                    "bikini",
                    "blackmail",
                    "blindfold",
                    "blowjob",
                    "bodystocking",
                    "bondage",
                    "bukkake",
                    "bunny girl",
                    "catgirl",
                    "cheating",
                    "collar",
                    "condom",
                    "crossdressing",
                    "cunnilingus",
                    "dark skin",
                    "defloration",
                    "demon girl",
                    "dilf",
                    "double penetration",
                    "drugs",
                    "elf",
                    "exhibitionism",
                    "fairy",
                    "females only",
                    "femdom",
                    "filming",
                    "fingering",
                    "footjob",
                    "full censorship",
                    "full color",
                    "futanari",
                    "gag",
                    "garter belt",
                    "gender bender",
                    "glasses",
                    "glory hole",
                    "gloves",
                    "gothic lolita",
                    "group",
                    "gyaru",
                    "hairy",
                    "handjob",
                    "harem",
                    "horns",
                    "huge breasts",
                    "impregnation",
                    "incest",
                    "kemonomimi",
                    "kimono",
                    "kissing",
                    "lactation",
                    "lingerie",
                    "maid",
                    "males only",
                    "masturbation",
                    "mermaid",
                    "milf",
                    "mind break",
                    "mind control",
                    "mosaic censorship",
                    "mother",
                    "multi-work series",
                    "muscle",
                    "nakadashi",
                    "netorare",
                    "no penetration",
                    "pantyhose",
                    "paizuri",
                    "piercing",
                    "ponytail",
                    "pregnant",
                    "prostitution",
                    "rough translation",
                    "saliva",
                    "schoolboy uniform",
                    "schoolgirl uniform",
                    "sex toys",
                    "sister",
                    "sleeping",
                    "slime girl",
                    "small breasts",
                    "sole female",
                    "sole male",
                    "squirting",
                    "stockings",
                    "stomach deformation",
                    "story arc",
                    "sweating",
                    "swimsuit",
                    "tail",
                    "tankoubon",
                    "tanlines",
                    "teacher",
                    "tentacles",
                    "tights",
                    "tomgirl",
                    "transparent clothing",
                    "twintails",
                    "uncensored",
                    "unusual pupils",
                    "urination",
                    "very long hair",
                    "virginity",
                    "whip",
                    "x-ray",
                    "yaoi",
                    "yuri",
                    "ffm threesome",
                    "mmf threesome"
                ],
                types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
                statuses: ["Any", "Completed"],
                sorts: ["Popular", "Latest"],
                languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
                popularWindows: ["All-Time", "Today", "Week"],
                isDoujinshiSource: true,
                supportsExcludeTags: true,
                supportsTagAutocomplete: true,
                supportsArtistAutocomplete: true,
                supportsGroupAutocomplete: true
            });
        }

        function absUrl(u) {
            if (!u) return null;
            if (u.startsWith("http")) return u;
            return u.startsWith("/") ? BASE + u : BASE + "/" + u;
        }

        function stripTagCount(raw) {
            return String(raw == null ? "" : raw)
                .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
                .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
                .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
                .trim();
        }

        function toList(value) {
            if (Array.isArray(value)) return value.map(v => String(v == null ? "" : v).trim()).filter(Boolean);
            if (typeof value === "string") return value.split(",").map(v => v.trim()).filter(Boolean);
            return [];
        }

        function parseTagCount(raw) {
            const s = String(raw == null ? "" : raw).trim().replace(/,/g, "");
            const m = s.match(/^([\d.]+)\s*([kKmM]?)$/);
            if (!m) return null;
            let n = parseFloat(m[1]);
            if (isNaN(n)) return null;
            const suffix = m[2].toLowerCase();
            if (suffix === "k") n *= 1000;
            else if (suffix === "m") n *= 1000000;
            return Math.round(n);
        }

        function pickRealSrc(img) {
            if (!img || !img.attrs) return null;
            const c = [img.attrs["data-src"], img.attrs["data-original"], img.attrs.src];
            for (const x of c) {
                if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
            }
            return null;
        }

        function parseCards(html) {
            if (!html) return "[]";
            const cards = JSON.parse(htmlSelect(html, "div.gallery_item, div.gallery") || "[]");
            const seen = {};
            const items = [];
            for (const c of cards) {
                const links = JSON.parse(htmlSelect(c.html, "a[href*='/g/']") || "[]");
                if (links.length === 0) continue;
                const href = absUrl(links[0].attrs && links[0].attrs.href);
                if (!href || seen[href]) continue;
                const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
                const caps = JSON.parse(htmlSelect(c.html, "div.caption") || "[]");
                const title = (caps.length > 0 ? caps[0].text : (imgs[0] && imgs[0].attrs.alt) || "").trim();
                if (!title) continue;
                const cover = imgs.length > 0 ? pickRealSrc(imgs[0]) : null;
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

        function buildQuery(baseQuery, filters) {
            const parts = [];
            if (baseQuery && baseQuery.trim()) parts.push(baseQuery.trim());
            const f = filters || {};
            const lang = f.language || "English";
            if (lang && lang !== "All") parts.push(`language:"${lang.toLowerCase()}"`);
            if (Array.isArray(f.types)) {
                for (const t of f.types) {
                    if (!t || t === "All") continue;
                    if (t.startsWith("Exclude:")) parts.push(`-category:"${t.slice(8).toLowerCase()}"`);
                    else parts.push(`category:"${t.toLowerCase()}"`);
                }
            }
            for (const raw of toList(f.tags)) {
                const negated = raw.startsWith("-");
                const s = raw.replace(/^-+/, "").trim();
                if (!s) continue;
                const clause = s.includes(":") ? s : `tag:"${s.toLowerCase()}"`;
                parts.push(negated ? `-${clause}` : clause);
            }
            for (const raw of toList(f.excludeTags)) {
                const s = raw.trim().replace(/^-+/, "");
                if (s) parts.push(s.includes(":") ? `-${s}` : `-tag:"${s.toLowerCase()}"`);
            }
            for (const raw of toList(f.artist)) {
                const s = raw.trim().toLowerCase().replace(/^"|"$/g, "");
                if (s) parts.push(`artist:"${s}"`);
            }
            for (const raw of toList(f.group)) {
                const s = raw.trim().toLowerCase().replace(/^"|"$/g, "");
                if (s) parts.push(`group:"${s}"`);
            }
            for (const raw of toList(f.genres)) {
                const s = raw.trim().toLowerCase();
                if (s) parts.push(`tag:"${s}"`);
            }
            for (const raw of toList(f.themes)) {
                const s = raw.trim().toLowerCase();
                if (s) parts.push(`tag:"${s}"`);
            }
            for (const raw of toList(f.excludedGenres)) {
                const s = raw.trim().toLowerCase();
                if (s) parts.push(`-tag:"${s}"`);
            }
            for (const raw of toList(f.excludedThemes)) {
                const s = raw.trim().toLowerCase();
                if (s) parts.push(`-tag:"${s}"`);
            }
            for (const raw of toList(f.parodies)) {
                const name = raw.trim().toLowerCase().replace(/"/g, '\\"');
                if (name) parts.push(`parody:"${name}"`);
            }
            for (const raw of toList(f.excludedParodies)) {
                const name = raw.trim().toLowerCase().replace(/"/g, '\\"');
                if (name) parts.push(`-parody:"${name}"`);
            }
            return parts.join(" ").trim() || "english";
        }

        function fetchTagDirectory(page) {
            const url = `${BASE}/parodies/popular/?page=${page || 1}`;
            let html = httpGet(url, HEADERS);
            let cards = JSON.parse(htmlSelect(html, "div.tags_box div.thumb, div.tags_thumbs div.thumb") || "[]");
            if (cards.length === 0) {
                html = webViewGet(url);
                cards = JSON.parse(htmlSelect(html, "div.tags_box div.thumb, div.tags_thumbs div.thumb") || "[]");
            }
            const entries = [];
            for (const card of cards) {
                const caps = JSON.parse(htmlSelect(card.html, "div.caption") || "[]");
                const counts = JSON.parse(htmlSelect(card.html, "span.c_num, span.tag_count") || "[]");
                const name = stripTagCount(caps.length > 0 ? caps[0].text : "");
                if (!name) continue;
                const count = counts.length > 0 ? parseTagCount(counts[0].text) : null;
                entries.push({ name: name, count: count });
                if (count !== null && count <= 10) break;
            }
            return JSON.stringify(entries);
        }

        function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${page}`); }
        function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&sort=date&page=${page}`); }

        function mapSort(f) {
            const sort = String((f && f.sort) || "Popular").trim().toLowerCase();
            if (sort === "latest") return "date";
            const win = String((f && f.popularWindow) || "All-Time").trim().toLowerCase();
            if (win === "today") return "popular-today";
            if (win === "week") return "popular-week";
            if (win === "month") return "popular-month";
            return "popular";
        }

        function getFiltered(filtersJSON, page) {
            const f = JSON.parse(filtersJSON || "{}");
            const q = buildQuery("", f);
            // nhentai.xxx v2 API: Popular uses "popular", Latest uses "date"
            const sort = mapSort(f);
            return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}&sort=${sort}&page=${page}`);
        }

        function search(query, page, filtersJSON) {
            const f = JSON.parse(filtersJSON || "{}");
            const q = buildQuery(query, f);
            const sortParam = f.sort === "Latest" ? "" : "&sort=popular";
            return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}${sortParam}&page=${page}`);
        }

        function extractParodies(html) {
            const out = [];
            const sections = JSON.parse(htmlSelect(html, "li.tags, li.parodies") || "[]");
            for (const sec of sections) {
                const labels = JSON.parse(htmlSelect(sec.html, "span.text") || "[]");
                if (!labels.some(l => /^parodies$/i.test((l.text || "").trim()))) continue;
                const nameEls = JSON.parse(htmlSelect(sec.html, "span.tag_name") || "[]");
                for (const n of nameEls) {
                    const name = stripTagCount(n.text || "").split("|")[0].trim();
                    if (name) out.push(name);
                }
            }
            if (out.length === 0) {
                const anchors = JSON.parse(htmlSelect(html, "a[href*='/parody/']") || "[]");
                for (const a of anchors) {
                    const nameEls = JSON.parse(htmlSelect(a.html || "", "span.tag_name") || "[]");
                    const name = stripTagCount(nameEls.length > 0 ? nameEls[0].text : a.text).split("|")[0].trim();
                    if (name) out.push(name);
                }
            }
            return Array.from(new Set(out));
        }

        function getMangaDetails(id) {
            const url = absUrl(id);
            let html = httpGet(url, HEADERS);
            let titles = JSON.parse(htmlSelect(html, "h1, div.info h1") || "[]");
            if (titles.length === 0) {
                html = webViewGet(url);
                titles = JSON.parse(htmlSelect(html, "h1, div.info h1") || "[]");
            }
            const covers = JSON.parse(htmlSelect(html, "div.cover img, div.left_cover img") || "[]");
            const tagEls = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.tag_name, a[href*='/tag/']") || "[]");
            const artistEls = JSON.parse(htmlSelect(html, "a[href*='/artist/'] span.tag_name, a[href*='/artist/']") || "[]");
            const groupEls = JSON.parse(htmlSelect(html, "a[href*='/group/'] span.tag_name, a[href*='/group/']") || "[]");
            const cleanTag = el => stripTagCount(el && el.text).split("|")[0].trim();
            const uniqueClean = els => Array.from(new Set(els.map(cleanTag).filter(Boolean)));
            const tags = uniqueClean(tagEls);
            const artists = uniqueClean(artistEls);
            const groups = uniqueClean(groupEls);
            return JSON.stringify({
                id: url,
                title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
                coverURL: covers.length > 0 ? pickRealSrc(covers[0]) : null,
                author: artists.length > 0 ? artists[0] : null,
                artists: artists,
                groups: groups,
                status: "completed",
                summary: "",
                genres: tags,
                tags: tags,
                parodies: extractParodies(html)
            });
        }

        function getChapters(mangaId) {
            return JSON.stringify([{
                id: absUrl(mangaId),
                title: "Full Gallery",
                chapterNumber: 1,
                scanlator: "nhentai.xxx",
                uploadedAt: null
            }]);
        }

        function getPages(chapterId) {
            const url = absUrl(chapterId);
            const sel = "div.gallery_thumb img, a.thumb_img img, div.g_thumb img, div.thumbs img, img.lazyload";
            let html = httpGet(url, HEADERS);
            let thumbs = JSON.parse(htmlSelect(html, sel) || "[]");
            if (thumbs.length === 0) {
                html = webViewGet(url);
                thumbs = JSON.parse(htmlSelect(html, sel) || "[]");
            }
            const pages = [];
            const seen = {};
            let idx = 0;
            for (const img of thumbs) {
                const raw = pickRealSrc(img);
                if (!raw || raw.includes("cover") || raw.includes("thumb.")) continue;
                // Convert thumbnail host (t1.nhentai.xxx -> i1.nhentai.xxx) and suffix (1t.jpg -> 1.jpg)
                let full = raw
                    .replace(/\/\/t(\d*)\.nhentai\.xxx\//i, "//i$1.nhentai.xxx/")
                    .replace(/t\.(jpg|png|webp|jpeg)$/i, ".$1");
                if (seen[full]) continue;
                seen[full] = true;
                pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 14. Toonily (18+ Built-in)
    private static let toonilyScript = #"""
    // @id org.toonily.en
    // @name Toonily
    // @version 1.0.1
    // @language en
    // @baseURL https://toonily.com
    // @iconURL https://toonily.com/favicon.ico
    // @nsfw true

    const BASE = "https://toonily.com";
    const HEADERS = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml",
        "Cookie": "toonily-mature=1"
    });

    const STATUS_MAP = {
        "Ongoing": "on-going",
        "Completed": "end",
        "Hiatus": "on-hold"
    };

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        try {
            return JSON.parse(text);
        } catch (_) {
            return null;
        }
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

    function slugify(value) {
        return String(value || "")
            .toLowerCase()
            .trim()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-+|-+$/g, "");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("discord") ||
            low.includes("banner") ||
            low.includes("placeholder");
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const x of candidates) {
            if (x && !isNoiseImage(x)) return absUrl(x);
        }
        return null;
    }

    function normalizeStatus(raw) {
        if (!raw) return null;
        const low = String(raw).toLowerCase();
        if (low.includes("ongoing") || low.includes("on-going")) return "Ongoing";
        if (low.includes("complet") || low === "end") return "Completed";
        if (low.includes("hiatus") || low.includes("on hold") || low.includes("on-hold")) return "Hiatus";
        return null;
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Harem",
                "Historical", "Horror", "Mature", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Slice of Life", "Smut", "Sports",
                "Supernatural", "Yaoi", "Yuri"
            ],
            themes: [],
            types: [],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const cards = safeSelect(html, "div.page-item-detail, div.c-tabs-item__content, div.row.c-tabs-item__content");

        for (const c of cards) {
            const links = safeSelect(c.html, "div.post-title a, h3 a, a");
            if (links.length === 0) continue;
            const rawHref = (links[0].attrs && links[0].attrs.href) || "";
            if (!rawHref || rawHref.includes("/chapter")) continue;
            const href = normalizeUrl(rawHref);
            if (!href || seen[href]) continue;

            const imgs = safeSelect(c.html, "img");
            let cover = null;
            let altTitle = "";
            for (const img of imgs) {
                cover = pickSrc(img);
                if (cover) {
                    altTitle = (img.attrs && img.attrs.alt) || "";
                    break;
                }
            }

            const linkAttrs = links[0].attrs || {};
            const title = (links[0].text || linkAttrs.title || altTitle || "").replace(/\s+/g, " ").trim();
            if (!title) continue;

            seen[href] = true;
            items.push({
                id: href,
                title: title,
                coverURL: cover,
                status: null
            });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "div.page-item-detail, div.c-tabs-item__content");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const path = p === 1 ? "/webtoon/?m_orderby=views" : `/webtoon/page/${p}/?m_orderby=views`;
        return fetchCards(BASE + path);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const path = p === 1 ? "/webtoon/?m_orderby=latest" : `/webtoon/page/${p}/?m_orderby=latest`;
        return fetchCards(BASE + path);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const orderMap = {
            "Popular": "views",
            "Latest": "latest",
            "Top Rated": "rating",
            "A-Z": "alphabet"
        };
        const order = orderMap[f.sort] || "views";
        const genres = Array.isArray(f.genres) ? f.genres.map(slugify).filter(Boolean) : [];
        const statusParam = (f.status && f.status !== "Any") ? STATUS_MAP[f.status] : null;

        if (genres.length === 1 && !statusParam) {
            const path = p === 1
                ? `/webtoon-genre/${encodeURIComponent(genres[0])}/?m_orderby=${order}`
                : `/webtoon-genre/${encodeURIComponent(genres[0])}/page/${p}/?m_orderby=${order}`;
            return fetchCards(BASE + path);
        }

        if (genres.length > 0 || statusParam) {
            const params = ["s=", "post_type=wp-manga", `m_orderby=${order}`];
            for (const g of genres) params.push(`genre[]=${encodeURIComponent(g)}`);
            if (statusParam) params.push(`status[]=${encodeURIComponent(statusParam)}`);
            const prefix = p === 1 ? "/" : `/page/${p}/`;
            return fetchCards(`${BASE}${prefix}?${params.join("&")}`);
        }

        const path = p === 1 ? `/webtoon/?m_orderby=${order}` : `/webtoon/page/${p}/?m_orderby=${order}`;
        return fetchCards(BASE + path);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        const prefix = p === 1 ? "/" : `/page/${p}/`;
        return fetchCards(`${BASE}${prefix}?s=${encodeURIComponent(q)}&post_type=wp-manga`);
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "div.post-title h1, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "div.post-title h1, h1");
            titles = safeSelect(html, "div.post-title h1, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Webtoon";
        const covers = safeSelect(html, "div.summary_image img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "div.summary__content p, div.description-summary p");
        const summary = descs
            .map(d => (d.text || "").replace(/\s+/g, " ").trim())
            .filter(Boolean)
            .join("\n");

        const genreEls = safeSelect(html, "div.genres-content a");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const k = t.toLowerCase();
            if (t && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        const authorEls = safeSelect(html, "div.author-content a, div.artist-content a");
        const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

        const statusEls = safeSelect(html, "div.post-status div.summary-content");
        let status = null;
        for (const el of statusEls) {
            status = normalizeStatus(el.text);
            if (status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Webtoon",
            coverURL: coverURL,
            author: authors.length > 0 ? authors.join(", ") : null,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        let html = httpGet(url, HEADERS);
        let rows = safeSelect(html, "li.wp-manga-chapter");
        if (rows.length === 0) {
            html = webViewGet(url, 10, "li.wp-manga-chapter");
            rows = safeSelect(html, "li.wp-manga-chapter");
        }

        const seen = {};
        const chapters = [];
        for (const row of rows) {
            const links = safeSelect(row.html, "a");
            if (links.length === 0) continue;
            const href = normalizeUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href]) continue;
            seen[href] = true;

            const title = (links[0].text || "").replace(/\s+/g, " ").trim() || "Chapter";
            const urlMatch = href.match(/chapter-(\d+(?:[-.]\d+)?)/i);
            const titleMatch = title.match(/(?:Chapter|Ch\.?|Ep\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
            const rawNum = urlMatch ? urlMatch[1].replace("-", ".") : (titleMatch ? titleMatch[1] : null);
            const num = rawNum ? parseFloat(rawNum) : 0;

            const dates = safeSelect(row.html, "span.chapter-release-date");
            chapters.push({
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Toonily",
                uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
            });
        }

        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(html, "div.reading-content img, img.wp-manga-chapter-img");
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = normalizeUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div.reading-content img, img.wp-manga-chapter-img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 15. MangaFire (Built-in)
    private static let mangaFireScript = #"""
    const BASE = "https://mangafire.to";
    const DEFAULT_LANG = "en";

    const GENRE_IDS = {
        "Action": "1",
        "Adventure": "78",
        "Avant Garde": "3",
        "Boys Love": "4",
        "Comedy": "5",
        "Demons": "77",
        "Drama": "6",
        "Ecchi": "7",
        "Fantasy": "79",
        "Girls Love": "9",
        "Gourmet": "10",
        "Harem": "11",
        "Horror": "530",
        "Isekai": "13",
        "Iyashikei": "531",
        "Magic": "539",
        "Mahou Shoujo": "533",
        "Martial Arts": "534",
        "Mecha": "19",
        "Reverse Harem": "25",
        "Romance": "26",
        "School": "73",
        "Sci-Fi": "28",
        "Seinen": "537",
        "Shoujo": "30",
        "Shounen": "31",
        "Slice of Life": "538",
        "Space": "33",
        "Sports": "34",
        "SuperPower": "75",
        "Supernatural": "76",
        "Suspense": "37",
        "Thriller": "38",
        "Vampire": "39"
    };

    const TYPE_MAP = {
        "Manga": "manga",
        "One-Shot": "one_shot",
        "Doujinshi": "doujinshi",
        "Novel": "novel",
        "Manhwa": "manhwa",
        "Manhua": "manhua"
    };

    const STATUS_MAP = {
        "Ongoing": "releasing",
        "Completed": "completed",
        "Hiatus": "on_hiatus",
        "Discontinued": "discontinued"
    };

    const SORT_MAP = {
        "Popular": "trending",
        "Latest": "recently_updated",
        "Top Rated": "scores",
        "Newest": "recently_added",
        "A-Z": "title_az"
    };

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        const trimmed = text.trim();
        if (!trimmed || (trimmed[0] !== "{" && trimmed[0] !== "[")) return null;
        try {
            return JSON.parse(trimmed);
        } catch (_) {
            return null;
        }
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
        return full ? full.split("#")[0].replace(/\/+$/, "") : BASE;
    }

    function extractMangaId(url) {
        if (!url) return "";
        // New format: /title/<id>-<slug>
        const titleMatch = url.match(/\/title\/([a-zA-Z0-9]+)(?:-|$|\/|\?)/);
        if (titleMatch) return titleMatch[1];
        // Legacy format: /manga/<slug>.<id>
        const legacyMatch = url.match(/\/manga\/[^\/?#]+\.([a-zA-Z0-9]+)(?:$|\/|\?)/);
        if (legacyMatch) return legacyMatch[1];
        return "";
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("placeholder") ||
            low.includes("banner");
    }

    function pickImageSrc(attrs) {
        if (!attrs) return null;
        const candidates = [
            attrs.src,
            attrs["data-src"],
            attrs["data-lazy-src"],
            attrs["data-original"]
        ];
        if (attrs.srcset) {
            const first = String(attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const c of candidates) {
            if (c && !isNoiseImage(c)) return absUrl(c);
        }
        return null;
    }

    function normalizeStatus(raw) {
        if (!raw) return null;
        const low = String(raw).toLowerCase();
        if (low.includes("releas") || low.includes("ongoing")) return "Ongoing";
        if (low.includes("complet")) return "Completed";
        if (low.includes("hiatus")) return "Hiatus";
        if (low.includes("discontinu") || low.includes("drop")) return "Discontinued";
        return null;
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: Object.keys(GENRE_IDS),
            themes: [],
            types: ["All", "Manga", "Manhwa", "Manhua", "One-Shot", "Doujinshi", "Novel"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Discontinued"],
            sorts: ["Popular", "Latest", "Top Rated", "Newest", "A-Z"],
            supportsExcludeTags: true,
            supportsTagAutocomplete: false
        });
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = normalizeUrl(href).replace(BASE, "");
        return /^\/(?:title|manga)\/[^\/?#]+$/.test(path);
    }

    function parseCards(html) {
        if (!html) return "[]";
        const cards = safeSelect(html, "div.original.card-lg div.unit, div.unit, div.manga-card, article");
        const seen = {};
        const items = [];

        for (const card of cards) {
            const links = safeSelect(card.html, "a[href*='/title/'], a[href*='/manga/']");
            let href = null;
            let title = "";
            for (const a of links) {
                const h = a.attrs && a.attrs.href;
                if (!isSeriesHref(h)) continue;
                if (!href) href = h;
                const t = ((a.attrs && a.attrs.title) || a.text || "").trim();
                if (t && t.length > 1 && !/^ch\.?\s*\d+/i.test(t) && !/^vol\.?\s*\d+/i.test(t)) {
                    title = t;
                }
            }
            if (!href) continue;
            const id = normalizeUrl(href);
            if (seen[id]) continue;

            const imgs = safeSelect(card.html, "img");
            let cover = null;
            for (const img of imgs) {
                cover = pickImageSrc(img.attrs);
                if (cover) {
                    if (!title && img.attrs && img.attrs.alt) title = img.attrs.alt.trim();
                    break;
                }
            }
            if (!title || !cover) continue;

            seen[id] = true;
            items.push({
                id: id,
                title: title,
                coverURL: cover,
                status: normalizeStatus(card.text)
            });
        }

        // Fallback: direct link scan if card container classes changed
        if (items.length === 0) {
            const links = safeSelect(html, "a[href*='/title/'], a[href*='/manga/']");
            for (const el of links) {
                const href = el.attrs && el.attrs.href;
                if (!isSeriesHref(href)) continue;
                const id = normalizeUrl(href);
                if (seen[id]) continue;
                const imgs = safeSelect(el.html, "img");
                let cover = null;
                for (const img of imgs) {
                    cover = pickImageSrc(img.attrs);
                    if (cover) break;
                }
                if (!cover) continue;
                const title = (
                    (el.attrs && el.attrs.title) ||
                    (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) ||
                    el.text || ""
                ).trim();
                if (!title || title.length < 2) continue;
                seen[id] = true;
                items.push({ id: id, title: title, coverURL: cover, status: null });
            }
        }

        return JSON.stringify(items);
    }

    function fetchCards(url) {
        const hdrs = JSON.stringify({
            "Referer": BASE + "/",
            "Accept": "text/html,application/xhtml+xml"
        });
        let html = httpGet(url, hdrs);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "a[href*='/title/'], a[href*='/manga/']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function buildFilterUrl(params) {
        const parts = [];
        if (params.keyword) parts.push("keyword=" + encodeURIComponent(params.keyword));
        if (params.sort) parts.push("sort=" + encodeURIComponent(params.sort));
        if (params.type) parts.push("type[]=" + encodeURIComponent(params.type));
        if (params.status) parts.push("status[]=" + encodeURIComponent(params.status));
        if (Array.isArray(params.genres)) {
            for (const g of params.genres) parts.push("genre[]=" + encodeURIComponent(g));
        }
        parts.push("language[]=" + DEFAULT_LANG);
        parts.push("page=" + Math.max(1, parseInt(params.page, 10) || 1));
        return `${BASE}/filter?${parts.join("&")}`;
    }

    function getPopular(page) {
        return fetchCards(buildFilterUrl({ sort: "trending", page: page }));
    }

    function getLatest(page) {
        return fetchCards(buildFilterUrl({ sort: "recently_updated", page: page }));
    }

    function search(query, page) {
        const q = String(query || "").trim();
        if (!q) return getPopular(page);
        return fetchCards(buildFilterUrl({ keyword: q, sort: "most_relevance", page: page }));
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON) || {};
        const genreParams = [];

        if (Array.isArray(f.genres)) {
            for (const name of f.genres) {
                const id = GENRE_IDS[name];
                if (id) genreParams.push(id);
            }
        }
        if (Array.isArray(f.excludeTags)) {
            for (const name of f.excludeTags) {
                const id = GENRE_IDS[name];
                if (id) genreParams.push("-" + id);
            }
        }

        return fetchCards(buildFilterUrl({
            sort: SORT_MAP[f.sort] || "trending",
            type: (f.type && f.type !== "All") ? TYPE_MAP[f.type] : null,
            status: (f.status && f.status !== "Any") ? STATUS_MAP[f.status] : null,
            genres: genreParams,
            page: page
        }));
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        const mangaId = extractMangaId(url);
        const hdrs = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

        // 1. Try JSON API first if available
        if (mangaId) {
            const apiJson = safeJSON(httpGet(`${BASE}/api/titles/${mangaId}`, hdrs));
            const d = apiJson && apiJson.data;
            if (d && d.title) {
                const genres = Array.isArray(d.genres)
                    ? d.genres.map(g => (typeof g === "string" ? g : g.title || g.name || "")).filter(Boolean)
                    : [];
                const authors = Array.isArray(d.authors)
                    ? d.authors.map(a => (typeof a === "string" ? a : a.title || a.name || "")).filter(Boolean)
                    : [];
                const summary = (d.synopsis || d.description || "")
                    .replace(/<[^>]+>/g, " ")
                    .replace(/\s+/g, " ")
                    .trim();
                return JSON.stringify({
                    id: url,
                    title: String(d.title).trim(),
                    coverURL: absUrl((d.poster && (d.poster.large || d.poster.medium)) || d.cover),
                    author: authors.length > 0 ? authors.join(", ") : null,
                    status: normalizeStatus(d.status),
                    summary: summary,
                    genres: Array.from(new Set(genres))
                });
            }
        }

        // 2. HTML + WebView fallback
        let html = httpGet(url, hdrs);
        let titles = safeSelect(html, "h1[itemprop='name'], div.info h1, main h1, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1");
            titles = safeSelect(html, "h1[itemprop='name'], div.info h1, main h1, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").trim() : "Manga";
        const imgs = safeSelect(html, "div.poster img, img[itemprop='image'], main img");
        let coverURL = null;
        for (const img of imgs) {
            coverURL = pickImageSrc(img.attrs);
            if (coverURL) break;
        }

        const descEls = safeSelect(html, "div.description, div#synopsis, div.synopsis, p[itemprop='description']");
        const summary = descEls
            .map(el => (el.text || "").replace(/\s+/g, " ").trim())
            .filter(t => t.length > 10)
            .slice(0, 3)
            .join("\n");

        const authorEls = safeSelect(html, "a[href*='/author/'], span[itemprop='author']");
        const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(Boolean)));

        const genreEls = safeSelect(html, "a[href*='/genre/'], a[href*='genre[]=']");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const k = t.toLowerCase();
            if (t.length > 1 && t.length < 30 && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        const statusEls = safeSelect(html, "div.info p, div.meta span, div.meta div");
        let status = null;
        for (const el of statusEls) {
            status = normalizeStatus(el.text);
            if (status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Manga",
            coverURL: coverURL,
            author: authors.length > 0 ? authors.join(", ") : null,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        const id = extractMangaId(url);
        const hdrs = JSON.stringify({ "Referer": url, "Accept": "application/json,text/html" });

        // 1. Try MangaFire JSON chapters API first
        if (id) {
            const chapters = [];
            const seen = {};
            for (let page = 1; page <= 20; page++) {
                const apiUrl = `${BASE}/api/titles/${id}/chapters?language=${DEFAULT_LANG}&sort=number&order=desc&limit=200&page=${page}`;
                const json = safeJSON(httpGet(apiUrl, hdrs));
                const list = json && json.data && (Array.isArray(json.data.items) ? json.data.items : Array.isArray(json.data) ? json.data : null);
                if (!list || list.length === 0) break;

                for (const ch of list) {
                    const num = parseFloat(ch.number);
                    const chId = ch.id ? `${BASE}/api/chapters/${ch.id}` : absUrl(ch.url);
                    if (!chId || seen[chId]) continue;
                    seen[chId] = true;
                    const label = ch.title ? `Chapter ${ch.number}: ${ch.title}` : `Chapter ${ch.number}`;
                    chapters.push({
                        id: chId,
                        title: label.trim(),
                        chapterNumber: isNaN(num) ? 0 : num,
                        scanlator: ch.group || "MangaFire",
                        uploadedAt: ch.created_at || ch.updated_at || null
                    });
                }
                if (list.length < 200) break;
            }
            if (chapters.length > 0) {
                chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
                return JSON.stringify(chapters);
            }
        }

        // 2. HTML + WebView fallback for chapter links
        let html = httpGet(url, hdrs);
        let links = safeSelect(html, "ul.scroll-sm li.item a, div.list-body a[href*='/read/'], a[href*='/chapter-']");
        if (links.length === 0) {
            html = webViewGet(url, 10, "a[href*='/read/'], a[href*='/chapter-']");
            links = safeSelect(html, "ul.scroll-sm li.item a, div.list-body a[href*='/read/'], a[href*='/chapter-']");
        }

        const byKey = {};
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            // Prefer English chapters if language segment exists in URL
            if (/\/read\/[^\/]+\/(?!en\/)[a-z]{2}(?:-[a-z]{2})?\//i.test(href)) continue;

            const numAttr = el.attrs && el.attrs["data-number"];
            const urlNum = href.match(/chapter-(\d+(?:\.\d+)?)/i);
            const text = (el.text || "").replace(/\s+/g, " ").trim();
            const textNum = text.match(/(?:Ch\.?|Chapter)\s*(\d+(?:\.\d+)?)/i);
            const num = numAttr ? parseFloat(numAttr)
                : urlNum ? parseFloat(urlNum[1])
                : textNum ? parseFloat(textNum[1]) : NaN;

            const key = isNaN(num) ? href : String(num);
            if (byKey[key]) continue;

            const dateMatch = text.match(/((?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4}|\d+\s+(?:min|hour|day|week|month|year)s?\s+ago)/i);
            const cleanTitle = text.replace(dateMatch ? dateMatch[0] : "", "").trim();

            byKey[key] = {
                id: href,
                title: cleanTitle || (isNaN(num) ? "Chapter" : `Chapter ${num}`),
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "MangaFire",
                uploadedAt: dateMatch ? dateMatch[0] : null
            };
        }

        const chapters = Object.values(byKey);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractReaderPages(html) {
        const imgs = safeSelect(html, "div.pages img, div#pages img, div.page img, main img");
        const seen = {};
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = pickImageSrc(img.attrs);
            if (!src || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        if (!url) return "[]";
        const hdrs = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

        // 1. Direct JSON chapter pages if chapterId came from /api/chapters/<id>
        if (url.includes("/api/chapters/")) {
            const json = safeJSON(httpGet(url, hdrs));
            const rawPages = json && json.data && Array.isArray(json.data.pages) ? json.data.pages : [];
            const pages = [];
            for (let i = 0; i < rawPages.length; i++) {
                const p = rawPages[i];
                const imgUrl = absUrl(typeof p === "string" ? p : (p.url || p.src || p.image));
                if (imgUrl) {
                    pages.push({
                        index: pages.length,
                        imageURL: imgUrl,
                        headers: { "Referer": BASE + "/" }
                    });
                }
            }
            if (pages.length > 0) return JSON.stringify(pages);
        }

        // 2. WebView reader DOM fallback
        let html = httpGet(url, hdrs);
        let pages = extractReaderPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 12, "div.pages img, div#pages img, div.page img, main img");
            pages = extractReaderPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 16. FlameComics (Built-in)
    private static let flameComicsScript = #"""
    // @id org.flamecomics.en
    // @name FlameComics
    // @version 1.0.1
    // @language en
    // @baseURL https://flamecomics.xyz
    // @iconURL https://flamecomics.xyz/favicon.ico
    // @nsfw false

    const BASE = "https://flamecomics.xyz";
    const HEADERS = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml"
    });
    const BLOCKED_GENRES = [
        "home", "browse", "series", "comics", "bookmarks", "discord", "login",
        "register", "search", "all", "latest", "popular", "genres"
    ];

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        try {
            return JSON.parse(text);
        } catch (_) {
            return null;
        }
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
        if (!u || typeof u !== "string") return BASE;
        const replaced = u
            .replace(/https?:\/\/(?:www\.)?flamecomics\.(?:com|me)/gi, BASE)
            .replace(/https?:\/\/(?:www\.)?flamescans\.org/gi, BASE);
        const full = absUrl(replaced) || BASE;
        return full.split("#")[0].split("?")[0].replace(/\/+$/, "");
    }

    function slugify(value) {
        return String(value || "")
            .toLowerCase()
            .trim()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-+|-+$/g, "");
    }

    function escapeRegex(str) {
        return String(str || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("placeholder") ||
            low.includes("discord") ||
            low.includes("patreon") ||
            low.includes("banner") ||
            low.includes("promo");
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const c of candidates) {
            if (c && !isNoiseImage(c)) return absUrl(c);
        }
        return null;
    }

    function extractStatus(text) {
        if (!text) return null;
        const m = String(text).match(/\b(ongoing|completed|hiatus|dropped|season\s*end)\b/i);
        if (!m) return null;
        const raw = m[1].toLowerCase();
        if (raw.startsWith("season")) return "Hiatus";
        return raw.charAt(0).toUpperCase() + raw.slice(1);
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror",
                "Martial Arts", "Mystery", "Psychological", "Romance", "Sci-Fi",
                "Slice of Life", "Supernatural", "Tragedy"
            ],
            themes: [],
            types: ["All", "Manhwa", "Manga", "Manhua"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = normalizeUrl(href).replace(BASE, "");
        return /^\/series\/[a-zA-Z0-9\-_]+$/.test(path) && !path.includes("/chapter");
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const links = safeSelect(html, "a[href*='/series/'], div.bsx a, div.listupd a");

        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            if (!isSeriesHref(rawHref)) continue;
            const href = normalizeUrl(rawHref);
            if (!href || seen[href]) continue;

            const imgs = safeSelect(el.html, "img");
            let cover = null;
            for (const img of imgs) {
                cover = pickSrc(img);
                if (cover) break;
            }
            if (!cover) continue;

            let title = ((el.attrs && el.attrs.title) || "").trim();
            if (!title) {
                const ts = safeSelect(el.html, "div.tt, h3, h4, h2, span.title, p");
                for (const tEl of ts) {
                    const t = (tEl.text || "").trim();
                    if (t && t.length > 1 && !/^ch(?:apter)?\.?\s*\d+/i.test(t)) {
                        title = t;
                        break;
                    }
                }
            }
            if (!title && imgs[0] && imgs[0].attrs) title = (imgs[0].attrs.alt || "").trim();
            if (!title) continue;

            seen[href] = true;
            items.push({
                id: href,
                title: title,
                coverURL: cover,
                status: extractStatus(el.text)
            });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "a[href*='/series/']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/browse?order=popular&page=${p}`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/browse?order=update&page=${p}`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const orderMap = {
            "Popular": "popular",
            "Latest": "update",
            "Top Rated": "rating",
            "A-Z": "title"
        };
        let url = `${BASE}/browse?order=${orderMap[f.sort] || "popular"}&page=${p}`;

        if (f.status && f.status !== "Any") {
            url += `&status=${encodeURIComponent(slugify(f.status))}`;
        }
        const selType = Array.isArray(f.types)
            ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
            : (f.type && f.type !== "All" ? f.type : null);
        if (selType) {
            url += `&type=${encodeURIComponent(slugify(selType))}`;
        }
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slugs = f.genres.map(slugify).filter(Boolean);
            if (slugs.length > 0) {
                url += `&genre=${encodeURIComponent(slugs.join(","))}`;
            }
        }
        return fetchCards(url);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        return fetchCards(`${BASE}/browse?search=${encodeURIComponent(q)}&page=${p}`);
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "h1.entry-title, div.infox h1, main h1, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1");
            titles = safeSelect(html, "h1.entry-title, div.infox h1, main h1, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").trim() : "Series";
        const covers = safeSelect(html, "div.thumb img, img[alt*='cover'], main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "div.entry-content p, div.desc p, div[class*='description'] p, main p");
        const summary = descs
            .map(d => (d.text || "").replace(/\s+/g, " ").trim())
            .filter(t => t.length > 15)
            .slice(0, 3)
            .join("\n");

        const genreEls = safeSelect(html, "div.mgen a, a[href*='genre='], a[href*='/genre/']");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const key = t.toLowerCase();
            if (t.length > 1 && t.length < 30 && !BLOCKED_GENRES.includes(key) && !seenG[key]) {
                seenG[key] = true;
                genres.push(t);
            }
        }

        let author = null;
        let status = null;
        const metaBlocks = safeSelect(html, "div.fmed, div.imptdt, div.tsinfo div, main span, main p");
        for (const el of metaBlocks) {
            const txt = (el.text || "").replace(/\s+/g, " ").trim();
            if (!author && /^(?:author|artist)\s*:?\s*(.+)$/i.test(txt)) {
                const val = txt.replace(/^(?:author|artist)\s*:?\s*/i, "").trim();
                if (val && val !== "-" && val !== "_" && val.length < 80) author = val;
            }
            if (!status && /^status\s*:?\s*(.+)$/i.test(txt)) {
                status = extractStatus(txt);
            }
            if (author && status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Series",
            coverURL: coverURL,
            author: author,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        const slugMatch = url.match(/\/series\/([^\/?#]+)/);
        const slug = slugMatch ? slugMatch[1] : "";
        const childChapterRegex = slug ? new RegExp(`/series/${escapeRegex(slug)}/[^/?#]+`, "i") : null;

        let html = httpGet(url, HEADERS);
        const selector = slug
            ? `div#chapterlist li, a[href*='/series/${slug}/'], a[href*='/chapter']`
            : "div#chapterlist li, a[href*='/chapter']";
        let rows = safeSelect(html, selector);
        if (rows.length === 0) {
            html = webViewGet(url, 10, selector);
            rows = safeSelect(html, selector);
        }

        const byNum = {};
        const seenFallback = {};
        const fallback = [];
        const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

        for (const row of rows) {
            let links = safeSelect(row.html, "a");
            if (links.length === 0 && row.attrs && row.attrs.href) links = [row];
            if (links.length === 0) continue;

            const rawHref = links[0].attrs && links[0].attrs.href;
            if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
            const href = normalizeUrl(rawHref);
            if (!href) continue;

            const isValidChapter = href.includes("chapter") || (childChapterRegex && childChapterRegex.test(href));
            if (!isValidChapter) continue;

            const dateEls = safeSelect(row.html, "span.chapterdate, time");
            let uploadedAt = dateEls.length > 0 ? (dateEls[0].text || "").trim() : null;

            const rawText = (links[0].text || "").replace(/\s+/g, " ").trim();
            const dateMatch = rawText.match(dateRegex);
            if (!uploadedAt && dateMatch) uploadedAt = dateMatch[0];
            const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

            const urlNum = href.match(/chapter[\/-](\d+(?:\.\d+)?)/i);
            const textNum = cleanedText.match(/(?:Ch\.?|Chapter)\s*(\d+(?:\.\d+)?)/i);
            const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1]) : NaN);

            const isGeneric = !cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText);
            const title = isGeneric
                ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
                : cleanedText;

            const entry = {
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "FlameComics",
                uploadedAt: uploadedAt || null
            };

            if (!isNaN(num)) {
                const key = String(num);
                const prev = byNum[key];
                if (!prev || (!prev.uploadedAt && entry.uploadedAt)) byNum[key] = entry;
            } else if (!seenFallback[href]) {
                seenFallback[href] = true;
                fallback.push(entry);
            }
        }

        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(
            html,
            "div#readerarea img, img[src*='cdn.flamecomics'], img[src*='flamecomics'], main img"
        );
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || src.includes("/cover") || src.includes("thumbnail") || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = normalizeUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div#readerarea img, main img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 17. Webtoon (Built-in)
    private static let webtoonScript = #"""
    // @id org.webtoon.en
    // @name Webtoon
    // @version 1.0.1
    // @language en
    // @baseURL https://www.webtoons.com
    // @iconURL https://www.webtoons.com/favicon.ico
    // @nsfw false

    const BASE = "https://www.webtoons.com";
    const HEADERS = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml"
    });

    const GENRE_SLUGS = {
        "Action": "action",
        "Comedy": "comedy",
        "Drama": "drama",
        "Fantasy": "fantasy",
        "Heartwarming": "heartwarming",
        "Historical": "historical",
        "Horror": "horror",
        "Mystery": "mystery",
        "Romance": "romance",
        "Sci-Fi": "sf",
        "Slice of Life": "slice_of_life",
        "Sports": "sports",
        "Superhero": "super_hero",
        "Supernatural": "supernatural",
        "Thriller": "thriller"
    };

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        try {
            return JSON.parse(text);
        } catch (_) {
            return null;
        }
    }

    function absUrl(u) {
        if (!u || typeof u !== "string") return null;
        const trimmed = u.trim();
        if (!trimmed) return null;
        if (trimmed.startsWith("//")) return "https:" + trimmed;
        if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
        return trimmed.startsWith("/") ? BASE + trimmed : BASE + "/" + trimmed;
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("bg_transparency") ||
            low.includes("blank") ||
            low.includes("placeholder");
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-url"],
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs.src
        ];
        for (const x of candidates) {
            if (x && !isNoiseImage(x)) return absUrl(x);
        }
        return null;
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: Object.keys(GENRE_SLUGS),
            themes: [],
            types: [],
            statuses: [],
            sorts: ["Popular", "Latest", "Top Rated"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const links = safeSelect(html, "ul.card_lst li a, ul.daily_card li a, a[href*='title_no=']");

        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href || !href.includes("title_no=")) continue;
            const idMatch = href.match(/title_no=(\d+)/);
            const dedupeKey = idMatch ? idMatch[1] : href.split("#")[0];
            if (seen[dedupeKey]) continue;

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

            const subj = safeSelect(el.html, "p.subj, span.subj, strong.title");
            const title = ((subj.length > 0 ? subj[0].text : altTitle || el.text) || "").replace(/\s+/g, " ").trim();
            if (!title) continue;

            seen[dedupeKey] = true;
            items.push({
                id: href.split("#")[0],
                title: title,
                coverURL: cover,
                status: null
            });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "a[href*='title_no=']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/en/originals?sortOrder=MANA&page=${p}`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/en/originals?sortOrder=UPDATE&page=${p}`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const sortMap = { "Popular": "MANA", "Latest": "UPDATE", "Top Rated": "LIKEIT" };
        const sort = sortMap[f.sort] || "MANA";

        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const chosen = f.genres[0];
            const slug = GENRE_SLUGS[chosen] || String(chosen).toLowerCase().trim().replace(/\s+/g, "_");
            return fetchCards(`${BASE}/en/genres/${encodeURIComponent(slug)}?sortOrder=${sort}&page=${p}`);
        }
        return fetchCards(`${BASE}/en/originals?sortOrder=${sort}&page=${p}`);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        return fetchCards(`${BASE}/en/search?keyword=${encodeURIComponent(q)}&page=${p}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "h1.subj, h3.subj, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1.subj, h3.subj, h1");
            titles = safeSelect(html, "h1.subj, h3.subj, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Webtoon";
        const covers = safeSelect(html, "span.thmb img, div.detail_body img, main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "p.summary");
        const summary = descs.map(d => (d.text || "").replace(/\s+/g, " ").trim()).filter(Boolean).join("\n");

        const authorEls = safeSelect(html, "div.author_area a.author, div.author_area");
        let author = null;
        if (authorEls.length > 0) {
            const rawAuthor = (authorEls[0].text || "")
                .replace(/author\s*info/gi, "")
                .replace(/\s+/g, " ")
                .trim();
            if (rawAuthor) author = rawAuthor;
        }

        const dayInfo = safeSelect(html, "p.day_info");
        let status = null;
        if (dayInfo.length > 0) {
            const txt = (dayInfo[0].text || "").toLowerCase();
            if (txt.includes("completed")) status = "Completed";
            else if (txt.includes("hiatus")) status = "Hiatus";
            else if (txt.includes("every") || txt.includes("up")) status = "Ongoing";
        }

        const genreEls = safeSelect(html, "h2.genre");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const k = t.toLowerCase();
            if (t && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        return JSON.stringify({
            id: url,
            title: title || "Webtoon",
            coverURL: coverURL,
            author: author,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const baseUrl = (absUrl(mangaId) || "").split("#")[0].replace(/[&?]page=\d+/gi, "");
        const byNum = {};
        const seenHref = {};
        const fallback = [];
        const maxPages = 25;

        for (let p = 1; p <= maxPages; p++) {
            const sep = baseUrl.includes("?") ? "&" : "?";
            const pageUrl = p === 1 ? baseUrl : `${baseUrl}${sep}page=${p}`;
            let html = httpGet(pageUrl, HEADERS);
            let rows = safeSelect(html, "ul#_listUl li");
            if (p === 1 && rows.length === 0) {
                html = webViewGet(pageUrl, 10, "ul#_listUl li");
                rows = safeSelect(html, "ul#_listUl li");
            }
            if (rows.length === 0) break;

            let addedOnPage = 0;
            for (const row of rows) {
                const links = safeSelect(row.html, "a");
                if (links.length === 0) continue;
                const href = absUrl(links[0].attrs && links[0].attrs.href);
                if (!href || seenHref[href]) continue;
                seenHref[href] = true;

                const subj = safeSelect(row.html, "span.subj span, span.subj");
                const title = ((subj.length > 0 ? subj[0].text : links[0].text) || "").replace(/\s+/g, " ").trim() || "Episode";
                const dates = safeSelect(row.html, "span.date");
                const tx = safeSelect(row.html, "span.tx");

                const dataEp = row.attrs && row.attrs["data-episode-no"];
                const urlEp = href.match(/episode_no=(\d+)/i);
                const txEp = tx.length > 0 ? (tx[0].text || "").match(/#?(\d+(?:\.\d+)?)/) : null;
                const titleEp = title.match(/(?:Ep\.?|Episode|#)\s*(\d+(?:\.\d+)?)/i);

                const num = dataEp ? parseFloat(dataEp)
                    : urlEp ? parseFloat(urlEp[1])
                    : txEp ? parseFloat(txEp[1])
                    : titleEp ? parseFloat(titleEp[1]) : NaN;

                const entry = {
                    id: href,
                    title: title,
                    chapterNumber: isNaN(num) ? 0 : num,
                    scanlator: "Webtoon",
                    uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
                };

                if (!isNaN(num)) {
                    const key = String(num);
                    if (!byNum[key]) {
                        byNum[key] = entry;
                        addedOnPage++;
                    }
                } else {
                    fallback.push(entry);
                    addedOnPage++;
                }
            }

            const hasNext = safeSelect(html, "div.paginate a.pg_next, div.paginate a[href*='page=" + (p + 1) + "']").length > 0;
            if (addedOnPage === 0 || !hasNext) break;
        }

        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractReaderPages(html) {
        const imgs = safeSelect(html, "div#_imageList img");
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let pages = extractReaderPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div#_imageList img");
            pages = extractReaderPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 18. Mgeko (Built-in)
    private static let mgekoScript = #"""
    // @id org.mgeko.en
    // @name Mgeko
    // @version 1.0.1
    // @language en
    // @baseURL https://www.mgeko.cc
    // @iconURL https://www.mgeko.cc/favicon.ico
    // @nsfw false

    const BASE = "https://www.mgeko.cc";
    const HEADERS = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml"
    });
    const BLOCKED_GENRES = [
        "home", "browse", "genres", "all", "latest", "popular", "search",
        "login", "register", "bookmark", "bookmarks", "comics", "manga"
    ];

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
            low.includes("icon") ||
            low.includes("banner") ||
            low.includes("discord") ||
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
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) c.push(first);
        }
        for (const x of c) {
            if (x && !isNoiseImage(x)) return absUrl(x);
        }
        return null;
    }

    function normalizeStatus(raw) {
        if (!raw) return null;
        const low = String(raw).toLowerCase();
        if (low.includes("ongoing")) return "Ongoing";
        if (low.includes("complet")) return "Completed";
        if (low.includes("hiatus")) return "Hiatus";
        return null;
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
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Harem",
                "Historical", "Horror", "Martial Arts", "Mature", "Mystery",
                "Psychological", "Romance", "Sci-Fi", "Slice of Life", "Sports",
                "Supernatural"
            ],
            themes: [],
            types: [],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated"],
            supportsExcludeTags: true,
            supportsTagAutocomplete: false
        });
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const cards = safeSelect(html, "li.novel-item, div.manga-item, article");

        for (const c of cards) {
            const links = safeSelect(c.html, "a[href*='/manga/']");
            if (links.length === 0) continue;
            const rawHref = (links[0].attrs && links[0].attrs.href) || "";
            if (!rawHref || rawHref.includes("/chapter")) continue;
            const href = normalizeUrl(rawHref);
            if (!href || seen[href]) continue;

            const imgs = safeSelect(c.html, "img");
            let cover = null;
            let altTitle = "";
            for (const img of imgs) {
                cover = pickSrc(img);
                if (cover) {
                    altTitle = (img.attrs && img.attrs.alt) || "";
                    break;
                }
            }

            const titleEl = safeSelect(c.html, "h4.novel-title, h3, h4");
            const linkTitle = (links[0].attrs && links[0].attrs.title) || "";
            const title = ((titleEl.length > 0 ? titleEl[0].text : linkTitle || altTitle) || "").replace(/\s+/g, " ").trim();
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
            html = webViewGet(url, 10, "li.novel-item, div.manga-item, a[href*='/manga/']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/browse-comics/?results=${p}&filter=Views`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/browse-comics/?results=${p}&filter=Updated`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON, {});
        const sortMap = { "Popular": "Views", "Latest": "Updated", "Top Rated": "Rating" };
        let url = `${BASE}/browse-comics/?results=${p}&filter=${sortMap[f.sort] || "Views"}`;

        if (f.status && f.status !== "Any") {
            url += `&status=${encodeURIComponent(f.status)}`;
        }
        const inc = splitTagInput(f.genres);
        if (inc.length > 0) {
            url += `&genre_included=${encodeURIComponent(inc.join(","))}`;
        }
        const exc = Array.from(new Set(splitTagInput(f.excludedGenres).concat(splitTagInput(f.excludeTags))));
        if (exc.length > 0) {
            url += `&genre_excluded=${encodeURIComponent(exc.join(","))}`;
        }
        return fetchCards(url);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        return fetchCards(`${BASE}/search/?search=${encodeURIComponent(q)}&page=${p}`);
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "h1.novel-title, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1.novel-title, h1");
            titles = safeSelect(html, "h1.novel-title, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Series";
        const covers = safeSelect(html, "div.fixed-img img, figure.cover img, main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "p.description, div.summary .content");
        const summary = descs.map(d => (d.text || "").replace(/\s+/g, " ").trim()).filter(Boolean).join("\n");

        const genreEls = safeSelect(html, "div.categories a, a[href*='genre_included='], a[href*='/genre/']");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const k = t.toLowerCase();
            if (t.length > 1 && t.length < 32 && !BLOCKED_GENRES.includes(k) && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        const authorEls = safeSelect(html, "div.author a, span[itemprop='author'], a[href*='author']");
        const authors = Array.from(new Set(authorEls.map(a => (a.text || "").trim()).filter(t => t && t.toLowerCase() !== "updating")));

        const statusEls = safeSelect(html, "div.header-stats strong, span.status, strong.ongoing, strong.completed");
        let status = null;
        for (const s of statusEls) {
            status = normalizeStatus(s.text);
            if (status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Series",
            coverURL: coverURL,
            author: authors.length > 0 ? authors.join(", ") : null,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const base = normalizeUrl(mangaId);
        const url = base.endsWith("/all-chapters") ? `${base}/` : `${base}/all-chapters/`;
        let html = httpGet(url, HEADERS);
        let rows = safeSelect(html, "ul.chapter-list li");
        if (rows.length === 0) {
            html = httpGet(base, HEADERS);
            rows = safeSelect(html, "ul.chapter-list li");
        }
        if (rows.length === 0) {
            html = webViewGet(url, 10, "ul.chapter-list li");
            rows = safeSelect(html, "ul.chapter-list li");
        }

        const seen = {};
        const chapters = [];
        for (const row of rows) {
            const links = safeSelect(row.html, "a");
            if (links.length === 0) continue;
            const href = normalizeUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href]) continue;
            seen[href] = true;

            const titleEl = safeSelect(row.html, "strong.chapter-title, span.chapter-title");
            const title = ((titleEl.length > 0 ? titleEl[0].text : links[0].text) || "").replace(/\s+/g, " ").trim() || "Chapter";
            const urlNum = href.match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
            const textNum = title.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i) || title.match(/(\d+(?:\.\d+)?)/);
            const rawNum = urlNum ? urlNum[1].replace("-", ".") : (textNum ? textNum[1] : null);
            const num = rawNum ? parseFloat(rawNum) : 0;

            const dates = safeSelect(row.html, "time.chapter-update, time");
            chapters.push({
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Mgeko",
                uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
            });
        }

        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(html, "div#chapter-reader img, section.page-in img");
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = normalizeUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div#chapter-reader img, section.page-in img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 19. AsmHentai (18+ Built-in)
    private static let asmHentaiScript = #"""
    // @id org.asmhentai.en
    // @name AsmHentai
    // @version 1.0.1
    // @language en
    // @baseURL https://asmhentai.com
    // @iconURL https://asmhentai.com/favicon.ico
    // @nsfw true

    const BASE = "https://asmhentai.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Big Breasts", "Milf", "Incest", "Full Color", "Uncensored", "Schoolgirl Uniform", "Stockings", "Nakadashi", "Anal", "Blowjob", "Harem", "Romance", "Yuri", "Yaoi", "Netorare", "Femdom", "Bondage", "Ahegao", "Sole Female", "Sole Male"],
            themes: ["Isekai", "Fantasy", "Elf", "Demons", "Monster Girl", "Maid", "Cosplay", "Office Workers"],
            tags: ["big breasts", "sole female", "sole male", "full color", "uncensored", "milf", "stockings", "nakadashi", "schoolgirl uniform", "anal", "blowjob", "ahegao", "netorare", "yuri", "yaoi", "incest", "mind break", "paizuri", "femdom", "bondage"],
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
        const cards = selectAll(html, "div.preview_item, div.thumb");
        const seen = {};
        const items = [];
        for (const c of cards) {
            const links = selectAll(c.html, "a[href*='/g/']");
            if (links.length === 0) continue;
            const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
            if (!href || seen[href]) continue;
            const imgs = cleanImgs(selectAll(c.html, "img"));
            const caps = selectAll(c.html, "h2.caption, div.caption");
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
        if (Array.isArray(f.genres)) for (const g of f.genres) { const s = String(g || "").trim(); if (s) parts.push(s); }
        if (Array.isArray(f.excludedGenres)) for (const g of f.excludedGenres) { const s = String(g || "").trim().replace(/^-+/, ""); if (s) parts.push(`-${s}`); }
        if (Array.isArray(f.themes)) for (const t of f.themes) { const s = String(t || "").trim(); if (s) parts.push(s); }
        if (Array.isArray(f.excludedThemes)) for (const t of f.excludedThemes) { const s = String(t || "").trim().replace(/^-+/, ""); if (s) parts.push(`-${s}`); }
        if (Array.isArray(f.parodies)) for (const p of f.parodies) { const s = String(p || "").trim(); if (s) parts.push(s); }
        if (f.tags && f.tags.trim()) parts.push(f.tags.trim());
        if (f.excludeTags && f.excludeTags.trim()) {
            for (const tok of f.excludeTags.split(",")) {
                const s = tok.trim().replace(/^-+/, "");
                if (s) parts.push(`-${s}`);
            }
        }
        if (f.artist && f.artist.trim()) parts.push(f.artist.trim());
        if (f.group && f.group.trim()) parts.push(f.group.trim());
        return parts.join(" ").trim();
    }

    function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${Math.max(1, Number(page) || 1)}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&sort=newest&page=${Math.max(1, Number(page) || 1)}`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const sort = f.sort === "Latest" ? "newest" : "popular";
        const safePage = Math.max(1, Number(page) || 1);
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(buildQuery("", f))}&sort=${sort}&page=${safePage}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        const sort = f.sort === "Latest" ? "newest" : "popular";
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
        const parodies = uniqueStrings(selectAll(html, "a[href*='/parody/']").map(anchorName));
        const tagNames = uniqueStrings(selectAll(html, "a[href*='/tag/']").map(anchorName));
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
            parodies: parodies
        });
    }

    function getChapters(mangaId) {
        return JSON.stringify([{
            id: absUrl(mangaId),
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: "AsmHentai",
            uploadedAt: null
        }]);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let thumbs = cleanImgs(selectAll(html, "div.preview_thumb img, a.thumb_img img"));
        if (thumbs.length === 0) {
            html = webViewGet(url);
            thumbs = cleanImgs(selectAll(html, "div.preview_thumb img, a.thumb_img img"));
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
    """#

    // MARK: - 20. IMHentai (18+ Built-in)
    private static let imHentaiScript = #"""
    // @id org.imhentai.en
    // @name IMHentai
    // @version 1.0.1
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
            sorts: ["Popular", "Latest"],
            languages: ["English", "Japanese", "Translated", "All"],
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
        const cards = selectAll(html, "div.thumb, div.gallery");
        const seen = {};
        const items = [];
        for (const c of cards) {
            const links = selectAll(c.html, "a[href*='/gallery/']");
            if (links.length === 0) continue;
            const href = absUrl((links[0].attrs && links[0].attrs.href) || "");
            if (!href || seen[href]) continue;
            const imgs = cleanImgs(selectAll(c.html, "img"));
            const caps = selectAll(c.html, "h2.gallery_title, div.caption");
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
        if (Array.isArray(f.genres)) for (const g of f.genres) { const s = String(g || "").trim(); if (s) keyParts.push(s); }
        if (Array.isArray(f.excludedGenres)) for (const g of f.excludedGenres) { const s = String(g || "").trim().replace(/^-+/, ""); if (s) keyParts.push(`-${s}`); }
        if (Array.isArray(f.themes)) for (const t of f.themes) { const s = String(t || "").trim(); if (s) keyParts.push(s); }
        if (Array.isArray(f.excludedThemes)) for (const t of f.excludedThemes) { const s = String(t || "").trim().replace(/^-+/, ""); if (s) keyParts.push(`-${s}`); }
        if (Array.isArray(f.parodies)) for (const p of f.parodies) { const s = String(p || "").trim(); if (s) keyParts.push(s); }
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
        const tr = lang === "Translated" || lang === "All" ? 1 : 0;
        const sortParam = f.sort === "Latest" ? "lt=1" : "pp=1";
        const safePage = Math.max(1, Number(page) || 1);
        return `${BASE}/search/?key=${encodeURIComponent(keyParts.join(" ").trim())}&en=${en}&jp=${jp}&tr=${tr}&${sortParam}&page=${safePage}`;
    }

    function getPopular(page) { return fetchCards(`${BASE}/search/?key=&en=1&pp=1&page=${Math.max(1, Number(page) || 1)}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search/?key=&en=1&lt=1&page=${Math.max(1, Number(page) || 1)}`); }
    function getFiltered(filtersJSON, page) { return fetchCards(buildSearchURL("", JSON.parse(filtersJSON || "{}"), page)); }
    function search(query, page, filtersJSON) { return fetchCards(buildSearchURL(query, JSON.parse(filtersJSON || "{}"), page)); }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = selectAll(html, "div.right_details h1, h1");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = selectAll(html, "div.right_details h1, h1");
        }
        const covers = cleanImgs(selectAll(html, "div.left_cover img"));
        const artists = uniqueStrings(selectAll(html, "a[href*='/artist/']").map(anchorName));
        const groups = uniqueStrings(selectAll(html, "a[href*='/group/'], a[href*='/circle/']").map(anchorName));
        const parodies = uniqueStrings(selectAll(html, "a[href*='/parody/']").map(anchorName));
        const tagNames = uniqueStrings(selectAll(html, "a[href*='/tag/']").map(anchorName));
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
            parodies: parodies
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
        let thumbs = cleanImgs(selectAll(html, "div.gthumb img, a.thumb_img img"));
        if (thumbs.length === 0) {
            html = webViewGet(url);
            thumbs = cleanImgs(selectAll(html, "div.gthumb img, a.thumb_img img"));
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
    """#

    // MARK: - 21. HentaiFox (18+ Built-in)
    private static let hentaiFoxScript = #"""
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
    """#

    // MARK: - 22. E-Hentai (18+ Built-in)
    private static let eHentaiScript = #"""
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
    """#

    // MARK: - 23. Vortex Scans (Built-in)
    private static let vortexScansScript = #"""
    // @id org.vortexscans.en
    // @name Vortex Scans
    // @version 1.0.1
    // @language en
    // @baseURL https://vortexscans.org
    // @iconURL https://vortexscans.org/favicon.ico
    // @nsfw false

    const BASE = "https://vortexscans.org";
    const HEADERS = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "text/html,application/xhtml+xml"
    });
    const BLOCKED_GENRES = [
        "home", "browse", "series", "comics", "bookmarks", "discord", "login",
        "register", "search", "all", "latest", "popular", "genres"
    ];

    function safeSelect(html, selector) {
        if (!html) return [];
        try {
            const res = JSON.parse(htmlSelect(html, selector) || "[]");
            return Array.isArray(res) ? res : [];
        } catch (_) {
            return [];
        }
    }

    function safeJSON(text) {
        if (!text || typeof text !== "string") return null;
        try {
            return JSON.parse(text);
        } catch (_) {
            return null;
        }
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

    function slugify(value) {
        return String(value || "")
            .toLowerCase()
            .trim()
            .replace(/[^a-z0-9]+/g, "-")
            .replace(/^-+|-+$/g, "");
    }

    function escapeRegex(str) {
        return String(str || "").replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("placeholder") ||
            low.includes("discord") ||
            low.includes("banner") ||
            low.includes("promo");
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        if (img.attrs.srcset) {
            const first = String(img.attrs.srcset).split(",")[0].trim().split(/\s+/)[0];
            if (first) candidates.push(first);
        }
        for (const x of candidates) {
            if (x && !isNoiseImage(x)) return absUrl(x);
        }
        return null;
    }

    function extractStatus(text) {
        if (!text) return null;
        const m = String(text).match(/\b(ongoing|completed|hiatus|dropped|season\s*end)\b/i);
        if (!m) return null;
        const raw = m[1].toLowerCase();
        if (raw.startsWith("season")) return "Hiatus";
        return raw.charAt(0).toUpperCase() + raw.slice(1);
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy",
                "Martial Arts", "Mystery", "Romance", "Sci-Fi", "Supernatural"
            ],
            themes: [],
            types: ["All", "Manhwa", "Manhua", "Manga"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
            sorts: ["Popular", "Latest", "Top Rated"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = normalizeUrl(href).replace(BASE, "");
        return /^\/series\/[a-zA-Z0-9\-_]+$/.test(path) && !path.includes("/chapter");
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const links = safeSelect(html, "a[href*='/series/'], div.bsx a, article a");

        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            if (!isSeriesHref(rawHref)) continue;
            const href = normalizeUrl(rawHref);
            if (!href || seen[href]) continue;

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

            let title = ((el.attrs && el.attrs.title) || "").trim();
            if (!title) {
                const ts = safeSelect(el.html, "h3, h4, h2, div.tt, span.title, span");
                for (const t of ts) {
                    const s = (t.text || "").replace(/\s+/g, " ").trim();
                    if (s && s.length > 1 && !/^ch(?:apter)?\.?\s*\d+/i.test(s) && !/^[\d.\s★☆]+$/.test(s)) {
                        title = s;
                        break;
                    }
                }
            }
            if (!title) title = altTitle.trim();
            if (!title) continue;

            seen[href] = true;
            items.push({
                id: href,
                title: title,
                coverURL: cover,
                status: extractStatus(el.text)
            });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 10, "a[href*='/series/']");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/series?order=popular&page=${p}`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/series?order=update&page=${p}`);
    }

    function getFiltered(filtersJSON, page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const f = safeJSON(filtersJSON) || {};
        const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating" };
        let url = `${BASE}/series?order=${orderMap[f.sort] || "popular"}&page=${p}`;

        if (f.status && f.status !== "Any") {
            url += `&status=${encodeURIComponent(slugify(f.status))}`;
        }
        const selType = Array.isArray(f.types)
            ? f.types.find(t => t && t !== "All" && !String(t).startsWith("Exclude:"))
            : (f.type && f.type !== "All" ? f.type : null);
        if (selType) {
            url += `&type=${encodeURIComponent(slugify(selType))}`;
        }
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slugs = f.genres.map(slugify).filter(Boolean);
            if (slugs.length > 0) {
                url += `&genre=${encodeURIComponent(slugs.join(","))}`;
            }
        }
        return fetchCards(url);
    }

    function search(query, page) {
        const q = String(query || "").trim();
        const p = Math.max(1, parseInt(page, 10) || 1);
        if (!q) return getPopular(p);
        return fetchCards(`${BASE}/series?search=${encodeURIComponent(q)}&page=${p}`);
    }

    function getMangaDetails(id) {
        const url = normalizeUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeSelect(html, "h1.entry-title, div.infox h1, main h1, h1");
        if (titles.length === 0) {
            html = webViewGet(url, 10, "h1");
            titles = safeSelect(html, "h1.entry-title, div.infox h1, main h1, h1");
        }

        const title = titles.length > 0 ? (titles[0].text || "").replace(/\s+/g, " ").trim() : "Series";
        const covers = safeSelect(html, "div.thumb img, img[alt*='cover'], main img");
        let coverURL = null;
        for (const img of covers) {
            coverURL = pickSrc(img);
            if (coverURL) break;
        }

        const descs = safeSelect(html, "div.entry-content p, div[class*='description'] p, main p");
        const summary = descs
            .map(d => (d.text || "").replace(/\s+/g, " ").trim())
            .filter(t => t.length > 15)
            .slice(0, 3)
            .join("\n");

        const genreEls = safeSelect(html, "div.mgen a, a[href*='genre='], a[href*='/genre/']");
        const seenG = {};
        const genres = [];
        for (const g of genreEls) {
            const t = (g.text || "").trim();
            const k = t.toLowerCase();
            if (t.length > 1 && t.length < 30 && !BLOCKED_GENRES.includes(k) && !seenG[k]) {
                seenG[k] = true;
                genres.push(t);
            }
        }

        let author = null;
        let status = null;
        const metaBlocks = safeSelect(html, "div.fmed, div.imptdt, div.tsinfo div, main span, main p");
        for (const el of metaBlocks) {
            const txt = (el.text || "").replace(/\s+/g, " ").trim();
            if (!author && /^(?:author|artist)\s*:?\s*(.+)$/i.test(txt)) {
                const val = txt.replace(/^(?:author|artist)\s*:?\s*/i, "").trim();
                if (val && val !== "-" && val !== "_" && val.length < 80) author = val;
            }
            if (!status && /^status\s*:?\s*(.+)$/i.test(txt)) {
                status = extractStatus(txt);
            }
            if (author && status) break;
        }

        return JSON.stringify({
            id: url,
            title: title || "Series",
            coverURL: coverURL,
            author: author,
            status: status,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const url = normalizeUrl(mangaId);
        const slugMatch = url.match(/\/series\/([^\/?#]+)/);
        const slug = slugMatch ? slugMatch[1] : "";
        const slugRegex = slug ? new RegExp(`/series/${escapeRegex(slug)}/`, "i") : null;

        let html = httpGet(url, HEADERS);
        const selector = slug
            ? `div#chapterlist li, a[href*='/series/${slug}/'], a[href*='/chapter']`
            : "div#chapterlist li, a[href*='/chapter']";
        let rows = safeSelect(html, selector);
        if (rows.length === 0) {
            html = webViewGet(url, 10, selector);
            rows = safeSelect(html, selector);
        }

        const byNum = {};
        const seenFallback = {};
        const fallback = [];
        const dateRegex = /(just\s+now|(?:an?|\d+)\s+(?:sec|second|min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i;

        for (const row of rows) {
            let links = safeSelect(row.html, "a");
            if (links.length === 0 && row.attrs && row.attrs.href) links = [row];
            if (links.length === 0) continue;

            const rawHref = links[0].attrs && links[0].attrs.href;
            if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("javascript:")) continue;
            const href = normalizeUrl(rawHref);
            if (!href) continue;

            const isValid = (slugRegex && slugRegex.test(href)) || href.includes("/chapter");
            if (!isValid) continue;

            const dates = safeSelect(row.html, "span.chapterdate, time");
            let uploadedAt = dates.length > 0 ? (dates[0].text || "").trim() : null;

            const rawText = (links[0].text || "").replace(/\s+/g, " ").trim();
            const dateMatch = rawText.match(dateRegex);
            if (!uploadedAt && dateMatch) uploadedAt = dateMatch[0];
            const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();

            const urlNum = href.match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
            const textNum = cleanedText.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i);
            const rawNum = urlNum ? urlNum[1].replace("-", ".") : (textNum ? textNum[1] : null);
            const num = rawNum ? parseFloat(rawNum) : NaN;

            const title = (!cleanedText || /^(first|latest)\s+chapter$/i.test(cleanedText))
                ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
                : cleanedText;

            const entry = {
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Vortex Scans",
                uploadedAt: uploadedAt || null
            };

            if (!isNaN(num)) {
                const key = String(num);
                const prev = byNum[key];
                if (!prev || (!prev.uploadedAt && entry.uploadedAt)) byNum[key] = entry;
            } else if (!seenFallback[href]) {
                seenFallback[href] = true;
                fallback.push(entry);
            }
        }

        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(html, "div#readerarea img, main img");
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || src.includes("/cover") || src.includes("thumbnail") || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = normalizeUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "div#readerarea img, main img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 24. Reaper Scans (Built-in)
    private static let reaperScansScript = #"""
    // @id org.reaperscans.en
    // @name Reaper Scans
    // @version 1.0.1
    // @language en
    // @baseURL https://reaperscans.com
    // @iconURL https://reaperscans.com/favicon.ico
    // @nsfw false

    const BASE = "https://reaperscans.com";
    const API = "https://api.reaperscans.com";
    const HEADERS = JSON.stringify({
        "Referer": BASE + "/",
        "Accept": "application/json,text/html"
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
        try {
            return JSON.parse(text);
        } catch (_) {
            return fallback;
        }
    }

    function absUrl(u) {
        if (!u || typeof u !== "string") return null;
        const trimmed = u.trim();
        if (!trimmed) return null;
        if (trimmed.startsWith("//")) return "https:" + trimmed;
        if (trimmed.startsWith("http://") || trimmed.startsWith("https://")) return trimmed;
        return trimmed.startsWith("/") ? BASE + trimmed : BASE + "/" + trimmed;
    }

    function extractSlug(id) {
        return String(id || "")
            .replace(/https?:\/\/(?:www\.)?reaperscans\.com\/series\//i, "")
            .split("?")[0]
            .split("#")[0]
            .replace(/^\/+|\/+$/g, "");
    }

    function isNoiseImage(src) {
        if (!src) return true;
        const low = src.toLowerCase();
        return low.startsWith("data:") ||
            low.endsWith(".svg") ||
            low.includes("logo") ||
            low.includes("favicon") ||
            low.includes("avatar") ||
            low.includes("icon") ||
            low.includes("discord") ||
            low.includes("banner") ||
            low.includes("placeholder");
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src
        ];
        for (const c of candidates) {
            if (c && !isNoiseImage(c)) return absUrl(c);
        }
        return null;
    }

    function getFilterSchema() {
        return JSON.stringify({
            genres: [],
            themes: [],
            types: [],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus", "Dropped"],
            sorts: ["Popular", "Latest", "A-Z"],
            supportsExcludeTags: false,
            supportsTagAutocomplete: false
        });
    }

    function mapAPIList(data) {
        const arr = (data && Array.isArray(data.data)) ? data.data : (Array.isArray(data) ? data : []);
        const seen = {};
        const items = [];
        for (const s of arr) {
            if (!s || typeof s !== "object") continue;
            const id = s.series_slug || (s.id != null ? String(s.id) : "");
            const title = String(s.title || "").trim();
            if (!id || !title || seen[id]) continue;
            seen[id] = true;
            items.push({
                id: id,
                title: title,
                coverURL: s.thumbnail ? absUrl(s.thumbnail) : null,
                status: s.status || null
            });
        }
        return JSON.stringify(items);
    }

    function fetchQuery(page, orderBy, order, query, status) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        let url = `${API}/query?page=${p}&perPage=20&series_type=Comic&order=${order || "desc"}&orderBy=${encodeURIComponent(orderBy || "total_views")}`;
        if (query) url += `&query_string=${encodeURIComponent(query)}`;
        if (status && status !== "Any") url += `&status=${encodeURIComponent(status)}`;
        const body = httpGet(url, HEADERS);
        const parsed = safeJSON(body, null);
        if (parsed && (Array.isArray(parsed.data) || Array.isArray(parsed))) {
            return mapAPIList(parsed);
        }
        return "[]";
    }

    function getPopular(page) {
        return fetchQuery(page, "total_views", "desc", "", "");
    }

    function getLatest(page) {
        return fetchQuery(page, "latest", "desc", "", "");
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        const isAZ = f.sort === "A-Z";
        const orderBy = f.sort === "Latest" ? "latest" : (isAZ ? "title" : "total_views");
        const order = isAZ ? "asc" : "desc";
        return fetchQuery(page, orderBy, order, "", f.status || "");
    }

    function search(query, page) {
        const q = String(query || "").trim();
        if (!q) return getPopular(page);
        return fetchQuery(page, "total_views", "desc", q, "");
    }

    function getMangaDetails(id) {
        const slug = extractSlug(id);
        const parsed = safeJSON(httpGet(`${API}/series/${encodeURIComponent(slug)}`, HEADERS), {});
        const rawTags = Array.isArray(parsed.tags) ? parsed.tags : [];
        const seenG = {};
        const genres = [];
        for (const t of rawTags) {
            const label = String((t && typeof t === "object" ? t.name : t) || "").trim();
            const key = label.toLowerCase();
            if (label && !seenG[key]) {
                seenG[key] = true;
                genres.push(label);
            }
        }

        const summary = String(parsed.description || "")
            .replace(/<[^>]+>/g, " ")
            .replace(/\s+/g, " ")
            .trim();

        return JSON.stringify({
            id: slug,
            title: (parsed.title || slug || "Series").trim(),
            coverURL: parsed.thumbnail ? absUrl(parsed.thumbnail) : null,
            author: parsed.author || null,
            status: parsed.status || null,
            summary: summary,
            genres: genres
        });
    }

    function getChapters(mangaId) {
        const slug = extractSlug(mangaId);
        const parsed = safeJSON(httpGet(`${API}/series/${encodeURIComponent(slug)}`, HEADERS), {});
        const rawChapters = Array.isArray(parsed.seasons)
            ? parsed.seasons.reduce((acc, s) => acc.concat(Array.isArray(s.chapters) ? s.chapters : []), [])
            : (Array.isArray(parsed.chapters) ? parsed.chapters : []);

        const seen = {};
        const chapters = [];
        for (const ch of rawChapters) {
            if (!ch || !ch.chapter_slug) continue;
            const chId = `${slug}/${ch.chapter_slug}`;
            if (seen[chId]) continue;
            seen[chId] = true;

            const name = String(ch.chapter_name || "").trim();
            const title = ch.chapter_title ? `${name} - ${ch.chapter_title}`.trim() : (name || "Chapter");
            const slugNum = String(ch.chapter_slug).match(/chapter[\/-](\d+(?:[-.]\d+)?)/i);
            const nameNum = name.match(/(?:Chapter|Ch\.?)\s*(\d+(?:\.\d+)?)/i) || name.match(/(\d+(?:\.\d+)?)/);
            const rawNum = slugNum ? slugNum[1].replace("-", ".") : (nameNum ? nameNum[1] : null);
            const num = rawNum ? parseFloat(rawNum) : 0;

            chapters.push({
                id: chId,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Reaper Scans",
                uploadedAt: ch.created_at || null
            });
        }

        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function extractChapterPages(html) {
        const imgs = safeSelect(html, "img[src*='media.reaperscans'], div.container img, main img");
        const seen = {};
        const pages = [];
        let idx = 0;

        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || src.includes("/cover") || src.includes("thumbnail") || seen[src]) continue;
            seen[src] = true;
            pages.push({
                index: idx++,
                imageURL: src,
                headers: { "Referer": BASE + "/" }
            });
        }
        return pages;
    }

    function getPages(chapterId) {
        const cleanId = extractSlug(chapterId);

        // 1. Try JSON chapter API first
        const apiData = safeJSON(httpGet(`${API}/chapter/${cleanId}`, HEADERS), null);
        const rawImages = apiData && (
            (apiData.chapter && apiData.chapter.chapter_data && apiData.chapter.chapter_data.images) ||
            (apiData.chapter_data && apiData.chapter_data.images) ||
            apiData.images
        );
        if (Array.isArray(rawImages) && rawImages.length > 0) {
            const seen = {};
            const apiPages = [];
            let idx = 0;
            for (const raw of rawImages) {
                const src = absUrl(typeof raw === "string" ? raw : (raw && (raw.url || raw.src)));
                if (!src || isNoiseImage(src) || seen[src]) continue;
                seen[src] = true;
                apiPages.push({
                    index: idx++,
                    imageURL: src,
                    headers: { "Referer": BASE + "/" }
                });
            }
            if (apiPages.length > 0) return JSON.stringify(apiPages);
        }

        // 2. HTML + WebView fallback
        const url = absUrl(`/series/${cleanId}`);
        let html = httpGet(url, HEADERS);
        let pages = extractChapterPages(html);
        if (pages.length === 0) {
            html = webViewGet(url, 10, "img[src*='media.reaperscans'], div.container img, main img");
            pages = extractChapterPages(html);
        }
        return JSON.stringify(pages);
    }
    """#
}
