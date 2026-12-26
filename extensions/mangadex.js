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