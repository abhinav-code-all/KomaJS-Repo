
    const API = "https://api.mangadex.org";
    const HEADERS = JSON.stringify({
        "Accept": "application/json",
        "User-Agent": "KomaReader/1.3 (iOS; SwiftPM)"
    });
    const TAG_MAP = {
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
        "Martial Arts": "799c202e-7daa-44eb-9cf7-8a3c0441531e",
        "Murim": "799c202e-7daa-44eb-9cf7-8a3c0441531e",
        "Regression": "292e862b-2d17-4062-90a2-0356caa4ae27",
        "Villainess": "d14322ac-4d6f-4e9b-afd9-629d5f4d8a41",
        "Ecchi": "b29d6a3d-1569-4e7a-8caf-7557bc92cd5d",
        "Harem": "aafb99c1-7f60-43fa-b75f-fc9502ce29c7"
    };

    function getFilterSchema() {
        return JSON.stringify({
            genres: Object.keys(TAG_MAP),
            themes: [
                "Isekai", "Murim", "Regression", "Reincarnation", "System",
                "Tower/Dungeon", "Academy", "Magic", "Monsters", "Demons",
                "Time Travel", "Office Workers", "Sports", "Tragedy", "Yuri",
                "Yaoi", "Ecchi", "Harem", "Psychological", "Mystery",
                "Adventure", "Horror", "Slice of Life", "Romance", "Sci-Fi",
                "Supernatural", "Thriller", "Martial Arts", "Comedy", "Drama",
                "Action", "Adventure", "Fantasy", "Mystery", "Psychological"
            ],
            types: ["All", "Manga", "Manhwa", "Manhua", "Doujinshi", "One-shot", "Webtoon"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"]
        });
    }

    function safeJSON(text, fallback) {
        if (!text || text.trim().length === 0) return fallback;
        try { return JSON.parse(text); } catch (e) { return fallback; }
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

    function pickTitle(attr) {
        if (!attr || !attr.title) return "Untitled";
        return attr.title.en || attr.title["ja-ro"] || Object.values(attr.title)[0] || "Untitled";
    }

    function pickCover(manga) {
        if (!manga.relationships) return null;
        for (const rel of manga.relationships) {
            if (rel.type === "cover_art" && rel.attributes && rel.attributes.fileName) {
                return `https://uploads.mangadex.org/covers/${manga.id}/${rel.attributes.fileName}.512.jpg`;
            }
        }
        return null;
    }

    function mapMangaList(parsed) {
        if (!parsed || !parsed.data) return "[]";
        const results = parsed.data.map(m => {
            const tagEntries = (m.attributes && Array.isArray(m.attributes.tags)) ? m.attributes.tags : [];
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
            return {
                id: m.id,
                title: pickTitle(m.attributes),
                coverURL: pickCover(m),
                status: m.attributes.status || null,
                tags: tags,
                genres: genres,
                themes: themes
            };
        });
        return JSON.stringify(results);
    }

    function buildQueryURL(page, queryText, filters) {
        const offset = Math.max(0, (page - 1) * 20);
        let parts = [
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
        if (queryText && queryText.trim().length > 0) {
            parts.push(`title=${encodeURIComponent(queryText.trim())}`);
        }
        const sort = (filters && filters.sort) || "Popular";
        parts.push("hasAvailableChapters=true");
        if (sort === "Latest") {
            parts.push("order%5BlatestUploadedChapter%5D=desc");
        } else if (sort === "Top Rated") {
            parts.push("order%5Brating%5D=desc");
        } else if (sort === "A-Z") {
            parts.push("order%5Btitle%5D=asc");
        } else if (queryText && queryText.trim().length > 0) {
            parts.push("order%5Brelevance%5D=desc");
        } else {
            parts.push("order%5BfollowedCount%5D=desc");
        }
        if (filters && filters.status && filters.status !== "Any") {
            parts.push(`status%5B%5D=${filters.status.toLowerCase()}`);
        }
        // Case-insensitive lookup helper so lowercase chips/search tokens always resolve to UUIDs
        const lowerMap = {};
        for (const k of Object.keys(TAG_MAP)) lowerMap[k.toLowerCase()] = TAG_MAP[k];
        const incUUIDs = new Set();
        const addInc = (name) => {
            if (!name) return;
            const u = TAG_MAP[name] || lowerMap[String(name).trim().toLowerCase()];
            if (u) incUUIDs.add(u);
        };
        if (filters && Array.isArray(filters.genres)) filters.genres.forEach(addInc);
        if (filters && Array.isArray(filters.themes)) filters.themes.forEach(addInc);
        if (filters && typeof filters.tags === "string" && filters.tags.trim()) {
            filters.tags.split(",").forEach(t => addInc(t.trim()));
        }
        for (const u of incUUIDs) parts.push(`includedTags%5B%5D=${u}`);
        if (incUUIDs.size > 1) parts.push("includedTagsMode=OR");

        const excUUIDs = new Set();
        const addExc = (name) => {
            if (!name) return;
            const u = TAG_MAP[name] || lowerMap[String(name).trim().toLowerCase()];
            if (u) excUUIDs.add(u);
        };
        if (filters && Array.isArray(filters.excludedGenres)) filters.excludedGenres.forEach(addExc);
        if (filters && Array.isArray(filters.excludedThemes)) filters.excludedThemes.forEach(addExc);
        if (filters && typeof filters.excludeTags === "string" && filters.excludeTags.trim()) {
            filters.excludeTags.split(",").forEach(t => addExc(t.trim()));
        }
        for (const u of excUUIDs) parts.push(`excludedTags%5B%5D=${u}`);
        if (excUUIDs.size > 0) parts.push("excludedTagsMode=OR");
        return `${API}/manga?${parts.join("&")}`;
    }

    function getPopular(page) { return mapMangaList(mdGet(buildQueryURL(page, "", { sort: "Popular" }))); }
    function getLatest(page) { return mapMangaList(mdGet(buildQueryURL(page, "", { sort: "Latest" }))); }
    function getFiltered(filtersJSON, page) { return mapMangaList(mdGet(buildQueryURL(page, "", safeJSON(filtersJSON, {})))); }
    function search(query, page, filtersJSON) { return mapMangaList(mdGet(buildQueryURL(page, query, safeJSON(filtersJSON, {})))); }

    function getMangaDetails(id) {
        const parsed = mdGet(`${API}/manga/${id}?includes%5B%5D=cover_art&includes%5B%5D=author`);
        const m = parsed.data;
        if (!m) return JSON.stringify({ id: id, title: "Manga", coverURL: null, author: null, status: null, summary: "", genres: [] });
        let author = null;
        if (m.relationships) {
            for (const rel of m.relationships) {
                if (rel.type === "author" && rel.attributes && rel.attributes.name) {
                    author = rel.attributes.name;
                    break;
                }
            }
        }
        const genres = (m.attributes.tags || []).map(t => t.attributes && t.attributes.name && t.attributes.name.en).filter(Boolean);
        const desc = (m.attributes.description && (m.attributes.description.en || Object.values(m.attributes.description)[0])) || "";
        return JSON.stringify({
            id: m.id,
            title: pickTitle(m.attributes),
            coverURL: pickCover(m),
            author: author,
            status: m.attributes.status || null,
            summary: desc,
            genres: genres
        });
    }

    function fetchMangaDexChapters(mangaId, langFilter) {
        const all = [];
        let offset = 0;
        let total = 3000;
        while (offset < total && offset < 3000) {
            let url = `${API}/manga/${mangaId}/feed?limit=100&offset=${offset}&includes%5B%5D=scanlation_group&order%5Bchapter%5D=desc`;
            if (langFilter) url += `&translatedLanguage%5B%5D=${langFilter}`;
            const parsed = mdGet(url);
            if (typeof parsed.total === "number") total = parsed.total;
            if (!parsed.data || parsed.data.length === 0) break;
            for (const ch of parsed.data) {
                const attr = ch.attributes || {};
                if (attr.externalUrl && (!attr.pages || attr.pages === 0)) continue;
                const num = parseFloat(attr.chapter || "0") || 0;
                const label = attr.title ? `Ch. ${attr.chapter || "?"} - ${attr.title}` : `Chapter ${attr.chapter || "?"}`;
                let group = null;
                if (ch.relationships) {
                    for (const rel of ch.relationships) {
                        if (rel.type === "scanlation_group" && rel.attributes) {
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
        const parsed = mdGet(`${API}/at-home/server/${chapterId}`);
        if (!parsed.baseUrl || !parsed.chapter) return "[]";
        const baseUrl = parsed.baseUrl;
        const hash = parsed.chapter.hash;
        const dataFiles = parsed.chapter.data || [];
        const saverFiles = parsed.chapter.dataSaver || [];
        const files = dataFiles.length > 0 ? dataFiles : saverFiles;
        const quality = dataFiles.length > 0 ? "data" : "data-saver";
        return JSON.stringify(files.map((file, idx) => ({
            index: idx,
            imageURL: `${baseUrl}/${quality}/${hash}/${file}`,
            headers: { "Referer": "https://mangadex.org/" }
        })));
    }
