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
        nhentaiXXX
    ]

    public static let mangaDex = ExtensionSource(
        id: "org.mangadex.en",
        name: "MangaDex (Built-in)",
        version: "1.4.1",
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
        version: "1.5.3",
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
        version: "1.1.2",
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
        version: "1.1.2",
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
        version: "2.3.2",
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
        version: "1.1.2",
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
        version: "1.4.4",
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
        version: "1.4.2",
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
        version: "1.4.1",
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
        version: "1.1.0",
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
        version: "1.2.2",
        language: "en",
        baseURL: "https://nhentai.xxx",
        script: nhentaiXXXScript,
        iconURL: "https://nhentai.xxx/favicon.ico",
        isEnabled: true,
        isBuiltIn: true,
        isNSFW: true
    )

    // MARK: - 1. MangaDex (API v5)
    private static let mangaDexScript = #"""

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
    """#

    // MARK: - 2. Asura Scans (Live asurascans.com /browse/comics)
    private static let asuraScansScript = ##"""

    const BASE = "https://asurascans.com";
    const BLOCKED_GENRES = ["bookmark", "follow", "share", "discord", "reddit", "weekly", "monthly", "all", "resources", "search", "login", "register", "home", "series", "comics", "novels", "ebooks", "guilds"];

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror",
                "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life",
                "Sports", "Supernatural", "Thriller", "Martial Arts", "Murim",
                "Isekai", "Reincarnation", "Regression", "System", "Tower/Dungeon",
                "Academy", "Magic", "Monsters", "Demons", "Villainess", "Ecchi",
                "Harem", "Yuri", "Yaoi", "Tragedy", "Office Workers"
            ],
            themes: [
                "Academy", "Demons", "Magic", "Monsters", "Murim",
                "Office Workers", "Regression", "Reincarnation", "System",
                "Time Travel", "Tower/Dungeon"
            ],
            types: ["All", "Manhwa", "Manga", "Manhua", "Comic"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            supportsExcludeTags: true,
            supportsTagAutocomplete: true
        });
    }

    function absUrl(u) {
        if (!u) return null;
        if (u.startsWith("http")) return u;
        return u.startsWith("/") ? BASE + u : BASE + "/" + u;
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = href.replace(BASE, "").replace("https://asuracomic.net", "").split("?")[0];
        return (/^\/series\/[a-zA-Z0-9\-_]+\/?$/.test(path) || /^\/comics\/[a-zA-Z0-9\-_]+\/?$/.test(path))
            && !path.includes("/chapter");
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/series/'], a[href*='/comics/']") || "[]");
        const seen = {};
        const items = [];
        for (const el of links) {
            const href = el.attrs && el.attrs.href;
            if (!isSeriesHref(href)) continue;
            const id = absUrl(href.split("?")[0]);
            if (seen[id]) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            if (imgs.length === 0) continue;
            const rawCover = imgs[0].attrs && (imgs[0].attrs.src || imgs[0].attrs["data-src"]);
            if (!rawCover || rawCover.startsWith("data:") || rawCover.includes("logo")) continue;
            const cover = absUrl(rawCover);
            // Skip rating badges and numeric-only titles
            let title = (el.attrs && el.attrs.title) || "";
            if (!title || /^[0-9.]+$/.test(title) || title.toLowerCase().includes("rating") || title.toLowerCase().includes("review")) {
                title = "";
            }
            if (!title) {
                const spans = JSON.parse(htmlSelect(el.html, "h3, h4, span.font-bold, span.text-sm.font-bold, h2, div.title") || "[]");
                for (const sp of spans) {
                    const t = (sp.text || "").trim();
                    // Filter out numeric values, rating badges, and chapter labels
                    if (t && t.length > 1 && !t.toLowerCase().includes("chapter") && !/^[0-9.]+$/.test(t) && !/^\d+\.\d+$/.test(t)) {
                        title = t;
                        break;
                    }
                }
            }
            if (!title) title = (imgs[0].attrs && imgs[0].attrs.alt) || "";
            title = (title || "").trim();
            if (!title || /^[0-9.]+$/.test(title)) continue;
            seen[id] = true;
            items.push({ id: id, title: title, coverURL: cover, status: null });
        }
        return JSON.stringify(items);
    }

    function fetchAndParseCards(url) {
        const hdrs = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });
        let html = httpGet(url, hdrs);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url);
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        if (page === 1) {
            const ranked = fetchAndParseCards(`${BASE}/series-ranking`);
            if (ranked !== "[]") return ranked;
        }
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${page}&order=popular`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${page}&order=popular`);
    }
    function getLatest(page) {
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${page}&order=update`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${page}&order=update`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating", "A-Z": "title" };
        let url = `${BASE}/browse/comics?page=${page}&order=${orderMap[f.sort] || "popular"}`;
        if (f.status && f.status !== "Any") url += `&status=${f.status.toLowerCase()}`;
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            url += `&genres=${encodeURIComponent(f.genres.map(g => g.toLowerCase()).join(","))}`;
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            url += `&themes=${encodeURIComponent(f.themes.map(t => t.toLowerCase()).join(","))}`;
        }
        return fetchAndParseCards(url);
    }

    function search(query, page) { return fetchAndParseCards(`${BASE}/browse/comics?page=${page}&name=${encodeURIComponent(query)}`); }

    function getMangaDetails(id) {
        const url = absUrl(id.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        // Try multiple title selectors, prioritizing actual title elements over rating badges
        let titles = JSON.parse(htmlSelect(html, "div.title h1, h1, h1.title, h2, span.title, div.series-title h1, h1.manga-title") || "[]");
        // Filter out numeric-only titles and rating badges
        const ratingPattern = /^[0-9]+\.?[0-9]*$/;
        for (let i = 0; i < titles.length; i++) {
            const t = titles[i].text ? titles[i].text.trim() : "";
            if (t && t.length > 1 && !ratingPattern.test(t) && !t.toLowerCase().includes("rating") && !t.toLowerCase().includes("review") && !t.toLowerCase().includes("chapter")) {
                titles[i].text = t;
            } else {
                titles.splice(i, 1);
                i--;
            }
        }
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "div.title h1, h1, h1.title, h2, span.title, div.series-title h1, h1.manga-title") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "img[src*='covers'], img[alt*='poster'], main img, div.cover img") || "[]");
        let coverURL = null;
        for (const img of covers) {
            const s = (img.attrs && (img.attrs.src || img.attrs["data-src"])) || "";
            if (!s || s.startsWith("data:") || s.includes("logo")) continue;
            coverURL = absUrl(s);
            break;
        }
        const descs = JSON.parse(htmlSelect(html, "span.font-medium.text-sm.text-\\[\\#A2A2A2\\], div.prose p, main p, div.description, p.summary") || "[]");
        const genreEls = JSON.parse(htmlSelect(html, "a[href*='genres='], a[href*='/browse?'], button[class*='bg-\\[#343434\\]'], div.genres a, a[href*='/genres/']") || "[]");
        const genres = genreEls
            .map(g => (g.text || "").trim())
            .filter(t => t.length > 1 && t.length < 24 && !BLOCKED_GENRES.includes(t.toLowerCase()));

        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: coverURL,
            author: null,
            status: null,
            summary: descs.map(d => d.text.trim()).filter(Boolean).slice(0, 3).join("\n"),
            genres: Array.from(new Set(genres))
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        const slugMatch = url.match(/\/(?:series|comics)\/([^\/?#]+)/);
        const slug = slugMatch ? slugMatch[1] : "";
        let html = httpGet(url, hdrs);
        let links = JSON.parse(htmlSelect(html, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']") || "[]");
        // Asura hydrates the full chapter list client-side; SSR often includes only First + Latest preview links
        if (links.length <= 5) {
            const wvHtml = webViewGet(url, 10, "a[href*='/chapter/']");
            const wvLinks = JSON.parse(htmlSelect(wvHtml, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']") || "[]");
            if (wvLinks.length > links.length) {
                html = wvHtml;
                links = wvLinks;
            }
        }
        const byNum = {};
        const fallback = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            if (slug && !href.includes(slug)) continue;
            const rawText = (el.text || "").trim();
            const dateMatch = rawText.match(/(\d+\s+(?:min|minute|hour|day|week|month|year)s?\s+ago|last\s+week|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i);
            const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();
            // Prefer chapter number from URL path (/chapter/48) over link text
            const urlNum = href.match(/\/chapter[\/-](\d+(?:\.\d+)?)/i);
            const textNum = cleanedText.match(/Chapter\s*(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)/i);
            const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1] || textNum[2]) : NaN);
            const title = (!cleanedText || cleanedText.toLowerCase() === "first chapter" || cleanedText.toLowerCase() === "latest chapter")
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
                if (!prev || (!prev.uploadedAt && entry.uploadedAt)) {
                    byNum[key] = entry;
                }
            } else {
                fallback.push(entry);
            }
        }
        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        let imgs = JSON.parse(htmlSelect(html, "img[src*='asura-images/chapters'], img[alt*='chapter page'], main img[src*='cdn'], div.reader-area img, div#reader img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = JSON.parse(htmlSelect(html, "img[src*='asura-images/chapters'], img[alt*='chapter page'], main img[src*='cdn'], div.reader-area img, div#reader img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs.src || img.attrs["data-src"]);
            if (!src || src.startsWith("data:") || src.includes("logo") || src.includes("avatar") || src.includes("cover")) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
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
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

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

    function parseCards(html) {
        if (!html) return "[]";
        // Handle JSON responses from /api/manga/* endpoints first
        const trimmed = html.trim();
        if (trimmed.startsWith("{") || trimmed.startsWith("[")) {
            try {
                const parsed = JSON.parse(trimmed);
                const rawList = Array.isArray(parsed) ? parsed : (parsed.data || parsed.items || parsed.results || (parsed.result && parsed.result.items) || []);
                if (Array.isArray(rawList) && rawList.length > 0) {
                    return JSON.stringify(rawList.map(m => {
                        const slug = m.hash_id || m.slug || m.id || "";
                        const title = (m.title || m.name || "").trim();
                        const cover = m.poster || m.cover || m.cover_url || (m.poster && (m.poster.large || m.poster.medium || m.poster.small)) || null;
                        const coverURL = typeof cover === "string" ? absUrl(cover) : (cover && (cover.large || cover.medium || cover.small) ? absUrl(cover.large || cover.medium || cover.small) : null);
                        if (!slug || !title) return null;
                        return { id: String(slug).startsWith("http") ? slug : `${BASE}/title/${slug}`, title: title, coverURL: coverURL, status: m.status || null };
                    }).filter(Boolean));
                }
            } catch (e) {}
        }
        const items = [];
        const seen = {};
        const blocked = ["/auth/", "/genres/", "/popular", "/latest", "/search", "/history", "/bookmark", "/home", "/top-", "/status/"];
        const cards = JSON.parse(htmlSelect(html, "div.book-item, div.latest-item, div.comic-item, div.item") || "[]");
        for (const c of cards) {
            const links = JSON.parse(htmlSelect(c.html, "div.title a, h3 a, a") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href] || blocked.some(b => href.includes(b))) continue;
            const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
            const title = (links[0].attrs.title || links[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
            if (!title) continue;
            const cover = imgs.length > 0 ? absUrl(imgs[0].attrs["data-src"] || imgs[0].attrs.src) : null;
            seen[href] = true;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }
        if (items.length === 0) {
            // Fallback for Comizy/MangaBuddy updated template using root-level /<slug> links
            const allLinks = JSON.parse(htmlSelect(html, "a[href^='/']") || "[]");
            for (const el of allLinks) {
                const rawHref = (el.attrs && el.attrs.href) || "";
                if (!rawHref || rawHref === "/" || rawHref.includes("/chapter")) continue;
                if (blocked.some(b => rawHref.startsWith(b))) continue;
                if (!/^\/[a-zA-Z0-9\-_]+\/?$/.test(rawHref)) continue;
                const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
                if (imgs.length === 0) continue;
                const href = absUrl(rawHref);
                if (seen[href]) continue;
                const title = (el.attrs.title || imgs[0].attrs.alt || el.text || "").trim();
                if (!title) continue;
                const cover = absUrl(imgs[0].attrs["data-src"] || imgs[0].attrs.src);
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
            html = webViewGet(url);
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) {
        const main = fetchAndParse(`${BASE}/status/all?sort=views&page=${page}`);
        if (main !== "[]") return main;
        const top = fetchAndParse(`${BASE}/top/week?page=${page}`);
        if (top !== "[]") return top;
        return fetchAndParse(`${BASE}/popular?page=${page}`);
    }
    function getLatest(page) {
        const main = fetchAndParse(`${BASE}/status/all?sort=updated_at&page=${page}`);
        if (main !== "[]") return main;
        const alt = fetchAndParse(`${BASE}/latest-updates?page=${page}`);
        if (alt !== "[]") return alt;
        return fetchAndParse(`${BASE}/latest?page=${page}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
            return fetchAndParse(`${BASE}/genres/${slug}?page=${page}`);
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            const themeSlug = f.themes[0].toLowerCase().replace(/\s+/g, "-");
            return fetchAndParse(`${BASE}/themes/${themeSlug}?page=${page}`);
        }
        return f.sort === "Latest" ? getLatest(page) : getPopular(page);
    }

    function search(query, page) {
        return fetchAndParse(`${BASE}/search?q=${encodeURIComponent(query)}&page=${page}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "div.name.box h1, h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "div.name.box h1, h1") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div.img-cover img") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.section-body.summary p, p.content") || "[]");
        const genreEls = JSON.parse(htmlSelect(html, "div.meta-data a[href*='/genres/']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Manga",
            coverURL: covers.length > 0 ? absUrl(covers[0].attrs["data-src"] || covers[0].attrs.src) : null,
            author: null,
            status: null,
            summary: descs.map(d => d.text.trim()).join("\n"),
            genres: genreEls.map(g => g.text.trim()).filter(Boolean)
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        const xhrHeaders = JSON.stringify({ "Referer": url, "X-Requested-With": "XMLHttpRequest" });
        const slug = url.replace(BASE, "").replace(/^\/+|\/+$/g, "").split("/")[0];
        let html = "";
        let rows = [];

        // Fetch manga detail page first to extract numeric bookId (required by many MangaBuddy titles)
        const detailHtml = httpGet(url, HEADERS);
        const bookIdMatch = (detailHtml || "").match(/var\s+bookId\s*=\s*['"]?(\d+)['"]?/i)
            || (detailHtml || "").match(/book_id\s*[:=]\s*['"]?(\d+)['"]?/i);
        const apiKey = bookIdMatch ? bookIdMatch[1] : slug;

        if (apiKey) {
            html = httpGet(`${BASE}/api/manga/${apiKey}/chapters?source=detail`, xhrHeaders);
            rows = JSON.parse(htmlSelect(html, "li, a[href*='/chapter']") || "[]");
        }
        if (rows.length === 0 && slug && apiKey !== slug) {
            html = httpGet(`${BASE}/api/manga/${slug}/chapters?source=detail`, xhrHeaders);
            rows = JSON.parse(htmlSelect(html, "li, a[href*='/chapter']") || "[]");
        }
        if (rows.length === 0 && detailHtml) {
            html = detailHtml;
            rows = JSON.parse(htmlSelect(html, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a") || "[]");
        }
        if (rows.length === 0) {
            html = webViewGet(url);
            rows = JSON.parse(htmlSelect(html, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of rows) {
            const links = (el.attrs && el.attrs.href) ? [el] : JSON.parse(htmlSelect(el.html, "a") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href] || !href.includes("chapter")) continue;
            seen[href] = true;
            const title = (links[0].text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/) || href.match(/chapter[\/-](\d+(?:\.\d+)?)/i);
            const times = JSON.parse(htmlSelect(el.html, "time, span.chapter-update, span.time") || "[]");
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "MangaBuddy",
                uploadedAt: times.length > 0 ? (times[0].text || "").trim() : null
            });
        }
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        let html = httpGet(absUrl(chapterId), HEADERS);
        let imgs = JSON.parse(htmlSelect(html, "div#chapter-images img, div.chapter-image img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(absUrl(chapterId));
            imgs = JSON.parse(htmlSelect(html, "div#chapter-images img, div.chapter-image img") || "[]");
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

    // MARK: - 5. WeebCentral
    private static let weebCentralScript = #"""

    const BASE = "https://weebcentral.com";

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

    function parseCards(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/series/']") || "[]");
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
                coverURL: absUrl(imgs[0].attrs.src || imgs[0].attrs["data-src"]),
                status: null
            });
        }
        return JSON.stringify(items);
    }

    function getPopular(page) { return parseCards(httpGet(`${BASE}/search/data?limit=24&offset=${(page-1)*24}&sort=Popularity&order=Descending`, null)); }
    function getLatest(page) { return parseCards(httpGet(`${BASE}/search/data?limit=24&offset=${(page-1)*24}&sort=Latest%20Updates&order=Descending`, null)); }
    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const offset = Math.max(0, (page - 1) * 24);
        const sortMap = { "Popular": "Popularity", "Latest": "Latest Updates", "Top Rated": "Subscribers", "A-Z": "Alphabet" };
        const parts = [
            "limit=24",
            `offset=${offset}`,
            `sort=${encodeURIComponent(sortMap[f.sort] || "Popularity")}`,
            `order=${f.sort === "A-Z" ? "Ascending" : "Descending"}`
        ];
        if (f.status && f.status !== "Any") {
            const st = f.status === "Completed" ? "Complete" : f.status;
            parts.push(`series_status=${encodeURIComponent(st)}`);
        }
        if (Array.isArray(f.types)) {
            const incType = f.types.find(t => t && t !== "All" && !t.startsWith("Exclude:"));
            if (incType) parts.push(`series_type=${encodeURIComponent(incType)}`);
        }
        const incTags = [];
        if (Array.isArray(f.genres)) incTags.push(...f.genres);
        if (Array.isArray(f.themes)) incTags.push(...f.themes);
        if (f.tags && f.tags.trim()) incTags.push(...f.tags.split(",").map(s => s.trim()).filter(Boolean));
        for (const t of Array.from(new Set(incTags))) {
            parts.push(`included_tag=${encodeURIComponent(t)}`);
        }
        const excTags = [];
        if (Array.isArray(f.excludedGenres)) excTags.push(...f.excludedGenres);
        if (Array.isArray(f.excludedThemes)) excTags.push(...f.excludedThemes);
        if (f.excludeTags && f.excludeTags.trim()) excTags.push(...f.excludeTags.split(",").map(s => s.trim()).filter(Boolean));
        for (const t of Array.from(new Set(excTags))) {
            parts.push(`excluded_tag=${encodeURIComponent(t)}`);
        }
        return parseCards(httpGet(`${BASE}/search/data?${parts.join("&")}`, null));
    }
    function search(query, page) { return parseCards(httpGet(`${BASE}/search/data?limit=24&offset=${(page-1)*24}&text=${encodeURIComponent(query)}`, null)); }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let titles = JSON.parse(htmlSelect(html, "h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1") || "[]");
        }
        const allImgs = JSON.parse(htmlSelect(html, "section picture img, img[src*='compsci88'], img[src*='leanbox'], img[alt*='cover'], main img") || "[]");
        let coverURL = null;
        for (const img of allImgs) {
            const src = (img.attrs && (img.attrs["data-src"] || img.attrs.src)) || "";
            const alt = ((img.attrs && img.attrs.alt) || "").toLowerCase();
            if (!src || src.startsWith("data:") || src.includes(".svg") || src.includes("brand") || src.includes("logo") || src.includes("favicon") || alt.includes("logo")) continue;
            coverURL = absUrl(src);
            break;
        }
        const descs = JSON.parse(htmlSelect(html, "p.whitespace-pre-line, section p") || "[]");
        const genreEls = JSON.parse(htmlSelect(html, "a[href*='included_tag='], a[href*='/search?']") || "[]");
        const genres = genreEls.map(g => (g.text || "").trim()).filter(t => t.length > 1 && t.length < 24);
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Manga",
            coverURL: coverURL,
            author: null,
            status: null,
            summary: descs.length > 0 ? descs[0].text.trim() : "",
            genres: Array.from(new Set(genres))
        });
    }

    function getChapters(mangaId) {
        const base = absUrl(mangaId).replace(/\/[^\/]+$/, "");
        const html = httpGet(`${base}/full-chapter-list`, null);
        const links = JSON.parse(htmlSelect(html, "a[href*='/chapters/']") || "[]");
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            const spans = JSON.parse(htmlSelect(el.html, "span.grow span, span") || "[]");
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
                    .trim();
            }
            const title = rawTitle || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            const times = JSON.parse(htmlSelect(el.html, "time") || "[]");
            const uploadedAt = times.length > 0 ? (times[0].attrs && times[0].attrs.datetime) || null : null;
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "WeebCentral",
                uploadedAt: uploadedAt
            });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const html = httpGet(`${absUrl(chapterId)}/images?is_prev=False&current_page=1&reading_style=long_strip`, null);
        const imgs = JSON.parse(htmlSelect(html, "img") || "[]");
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs.src || img.attrs["data-src"]);
            if (!src || src.includes("logo")) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 6. MangaKakalot (Replaces encrypted MangaFire — Live mangakakalot.gg)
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
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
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

    function parseCards(html) {
        if (!html) return "[]";
        // Handle JSON responses from /api/manga/* endpoints first
        const trimmed = html.trim();
        if (trimmed.startsWith("{") || trimmed.startsWith("[")) {
            try {
                const parsed = JSON.parse(trimmed);
                const rawList = Array.isArray(parsed) ? parsed : (parsed.data || parsed.items || parsed.results || (parsed.result && parsed.result.items) || []);
                if (Array.isArray(rawList) && rawList.length > 0) {
                    return JSON.stringify(rawList.map(m => {
                        const slug = m.hash_id || m.slug || m.id || "";
                        const title = (m.title || m.name || "").trim();
                        const cover = m.poster || m.cover || m.cover_url || (m.poster && (m.poster.large || m.poster.medium || m.poster.small)) || null;
                        const coverURL = typeof cover === "string" ? absUrl(cover) : (cover && (cover.large || cover.medium || cover.small) ? absUrl(cover.large || cover.medium || cover.small) : null);
                        if (!slug || !title) return null;
                        return { id: String(slug).startsWith("http") ? slug : `${BASE}/title/${slug}`, title: title, coverURL: coverURL, status: m.status || null };
                    }).filter(Boolean));
                }
            } catch (e) {}
        }
        const items = [];
        const seen = {};
        // Use community API endpoints for faster loading
        const cards = JSON.parse(htmlSelect(html, "div.comic-item, div.comic-card, div.item, article.comic-item") || "[]");
        for (const c of cards) {
            const links = JSON.parse(htmlSelect(c.html, "a[href*='/title/'], a[href*='/manga/']") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href]) continue;
            seen[href] = true;
            const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
            const title = (links[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
            if (!title) continue;
            const cover = imgs.length > 0 ? pickImgSrc(imgs[0]) : null;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }
        // Fallback: parse all title links
        if (items.length === 0) {
            const allLinks = JSON.parse(htmlSelect(html, "a[href*='/title/'], a[href*='/manga/']") || "[]");
            for (const el of allLinks) {
                const href = absUrl(el.attrs && el.attrs.href);
                if (!href || seen[href]) continue;
                seen[href] = true;
                const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
                const title = (el.text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
                if (!title) continue;
                items.push({ id: href, title: title, coverURL: imgs.length > 0 ? pickImgSrc(imgs[0]) : null, status: null });
            }
        }
        return JSON.stringify(items);
    }

    function httpGetFast(url, headers) {
        const html = httpGet(url, headers);
        if (html && html.length > 400) return html;
        return null;
    }

    function getPopular(page) { 
        // Use community API for faster response
        const apiHtml = httpGet(BASE + "/api/manga/browse?sort=views_7d:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        // Fallback to regular browse
        const html = httpGet(BASE + "/browse?sort=views_7d:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }
    function getLatest(page) { 
        // Use community API for faster response
        const apiHtml = httpGet(BASE + "/api/manga/browse?sort=updated_at:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        // Fallback to regular browse
        const html = httpGet(BASE + "/browse?sort=updated_at:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }
    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const sortMap = { "Popular": "views_7d:desc", "Latest": "updated_at:desc", "Top Rated": "rated_avg:desc", "A-Z": "title:asc" };
        const sort = sortMap[f.sort] || "views_7d:desc";
        // Build genre filter if present
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const genreSlugs = f.genres.map(g => g.toLowerCase().replace(/\s+/g, "-")).join(",");
            const url = BASE + "/api/manga/filter?genres=" + genreSlugs + "&sort=" + sort + "&page=" + page;
            const apiHtml = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
            if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            const themeSlugs = f.themes.map(t => t.toLowerCase().replace(/\s+/g, "-")).join(",");
            const url = BASE + "/api/manga/filter?tags=" + themeSlugs + "&sort=" + sort + "&page=" + page;
            const apiHtml = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
            if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        }
        const path = "/browse?sort=" + sort + "&page=" + page;
        const html = httpGet(BASE + path, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }
    function search(query, page) { 
        const url = BASE + "/api/manga/search?q=" + encodeURIComponent(query) + "&page=" + page;
        const apiHtml = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        const html = httpGet(BASE + "/browse?keyword=" + encodeURIComponent(query) + "&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let titles = JSON.parse(htmlSelect(html, "h1, div.comic-title h1, h2.title") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, div.comic-title h1, h2.title") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div.poster img, div.cover img, main img") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.description, div.summary, p.synopsis, main p") || "[]");
        const genres = JSON.parse(htmlSelect(html, "a[href*='genres='], a[href*='/genre/'], div.genres a") || "[]");
        const authors = JSON.parse(htmlSelect(html, "a[href*='/author/'], a[href*='/artist/']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: covers.length > 0 ? pickImgSrc(covers[0]) : null,
            author: authors.length > 0 ? authors[0].text.trim() : null,
            status: null,
            summary: descs.map(d => (d.text || "").trim()).filter(Boolean).slice(0, 3).join("\n"),
            genres: Array.from(new Set(genres.map(g => (g.text || "").trim()).filter(t => t.length > 1 && t.length < 32)))
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let links = JSON.parse(htmlSelect(html, "a[href*='chapter'], div.chapter-list a, ul.chapter-list a, div.chapters a") || "[]");
        if (links.length === 0) {
            html = webViewGet(url);
            links = JSON.parse(htmlSelect(html, "a[href*='chapter'], div.chapter-list a, ul.chapter-list a, div.chapters a") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href || seen[href] || href.includes("?cm_id=") || href.includes("avatar") || href.includes("logo")) continue;
            seen[href] = true;
            const title = (el.text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "Comix",
                uploadedAt: null
            });
        }
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let imgs = JSON.parse(htmlSelect(html, "div.read-container img, div.chapter-images img, main img, .reading-content img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = JSON.parse(htmlSelect(html, "div.read-container img, div.chapter-images img, main img, .reading-content img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs.src || img.attrs["data-src"]);
            if (!src || src.includes("logo") || src.includes("avatar") || src.includes("cover")) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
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

    // MARK: - 9. Hitomi (18+ Built-in — Live hitomi.la / hitomi.bio)
    private static let hitomiScript = #"""
    // @id org.hitomi.en
    // @name Hitomi
    // @version 1.1.2
    // @language en
    // @baseURL https://hitomi.la
    // @iconURL https://hitomi.la/favicon.ico
    // @nsfw true
    const BASE = "https://hitomi.la";
    const LTN = "https://ltn.gold-usergeneratedcontent.net";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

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
        const html = webViewGet(url, 10, "div.gallery-content > div");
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

    function getPopular(page) { 
        return parseListing(`${BASE}/popular-english.html?page=${page}`);
    }
    function getLatest(page) { 
        return parseListing(`${BASE}/index-english.html?page=${page}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        const lang = (f.language || "English").toLowerCase();
        const langSlug = lang === "all" ? "all" : lang;
        // Return distinct results based on sort
        if (f.sort === "Latest") return parseListing(`${BASE}/index-${langSlug}.html?page=${page}`);
        return parseListing(`${BASE}/popular-${langSlug}.html?page=${page}`);
    }

    function search(query, page) {
        return parseListing(`${BASE}/search.html?${encodeURIComponent(query)}&page=${page}`);
    }

    function getMangaDetails(id) {
        const gid = String(id).replace(/[^0-9]/g, "");
        const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
        const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        const info = safeJSON(jsonText, null);
        if (!info) {
            return JSON.stringify({ id: gid, title: `Gallery #${gid}`, coverURL: null, author: null, status: "completed", summary: "", genres: [] });
        }
        const tags = (info.tags || []).map(t => (t.tag || "").trim()).filter(Boolean);
        const artists = (info.artists || []).map(a => (a.artist || "").trim()).filter(Boolean);
        const groups = (info.groups || []).map(g => (g.group || "").trim()).filter(Boolean);
        const metaParts = [];
        if (info.type) metaParts.push(`Type: ${info.type}`);
        if (Array.isArray(info.files)) metaParts.push(`${info.files.length} pages`);
        if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
        if (info.date) metaParts.push(String(info.date).split(" ")[0]);
        return JSON.stringify({
            id: gid,
            title: info.title || info.japanese_title || `Gallery #${gid}`,
            coverURL: null,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            status: "completed",
            summary: metaParts.join(" • "),
            genres: tags,
            tags: tags
        });
    }

    function getChapters(mangaId) {
        const gid = String(mangaId).replace(/[^0-9]/g, "");
        const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
        const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        const info = safeJSON(jsonText, null);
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
        const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
        const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        const info = safeJSON(jsonText, null);
        const gg = loadGG();
        if (info && Array.isArray(info.files) && info.files.length > 0 && gg) {
            const pages = [];
            for (let i = 0; i < info.files.length; i++) {
                const f = info.files[i];
                if (!f || !f.hash) continue;
                const hash = String(f.hash);
                const ext = f.haswebp ? "webp" : ((f.name && f.name.split(".").pop()) || "jpg");
                const subMatch = hash.match(/([0-9a-f]{2})([0-9a-f])$/i);
                const g = subMatch ? parseInt(subMatch[2] + subMatch[1], 16) : 0;
                const sub = "w" + (1 + gg.m(g));
                const path = gg.b + gg.s(hash) + "/" + hash + "." + ext;
                pages.push({
                    index: pages.length,
                    imageURL: `https://${sub}.gold-usergeneratedcontent.net/${path}`,
                    headers: { "Referer": BASE + "/" }
                });
            }
            if (pages.length > 0) return JSON.stringify(pages);
        }
        // Fallback: WebView reader DOM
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
    """#

    // MARK: - 10. NHentai (18+ Built-in — Live API v2 with Popular/Latest/Filters)
    private static let nhentaiScript = #"""

        const BASE = "https://nhentai.net";
        const API = "https://nhentai.net/api/v2";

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

        function safeJSON(text, fallback) {
            if (!text || text.trim().length === 0) return fallback;
            try { return JSON.parse(text); } catch (e) { return fallback; }
        }

        function buildQuery(baseQuery, filters) {
            const parts = [];
            if (baseQuery && baseQuery.trim().length > 0) parts.push(baseQuery.trim());
            const f = filters || {};
            const lang = f.language || "English";
            if (lang && lang !== "All") {
                parts.push(`language:${lang.toLowerCase()}`);
            }
            if (Array.isArray(f.types) && f.types.length > 0) {
                const incTypes = f.types.filter(t => t !== "All" && !t.startsWith("Exclude:"));
                for (const t of incTypes) parts.push(`category:"${t.toLowerCase()}"`);
                const excTypes = f.types.filter(t => t.startsWith("Exclude:")).map(t => t.slice(8));
                for (const t of excTypes) parts.push(`-category:"${t.toLowerCase()}"`);
            }
            if (Array.isArray(f.genres)) {
                for (const g of f.genres) parts.push(`tag:"${g.toLowerCase()}"`);
            }
            if (Array.isArray(f.themes)) {
                for (const t of f.themes) parts.push(`tag:"${t.toLowerCase()}"`);
            }
            if (Array.isArray(f.excludedGenres)) {
                for (const g of f.excludedGenres) parts.push(`-tag:"${g.toLowerCase()}"`);
            }
            if (Array.isArray(f.excludedThemes)) {
                for (const t of f.excludedThemes) parts.push(`-tag:"${t.toLowerCase()}"`);
            }
            if (f.tags && f.tags.trim().length > 0) {
                for (const tok of f.tags.split(",")) {
                    const s = tok.trim();
                    if (s) parts.push(s.includes(":") ? s : `tag:"${s.toLowerCase()}"`);
                }
            }
            if (f.excludeTags && f.excludeTags.trim().length > 0) {
                for (const tok of f.excludeTags.split(",")) {
                    const s = tok.trim().replace(/^-+/, "");
                    if (s) parts.push(s.includes(":") ? `-${s}` : `-tag:"${s.toLowerCase()}"`);
                }
            }
            if (f.artist && f.artist.trim().length > 0) {
                for (const a of f.artist.split(",")) {
                    const name = a.trim().toLowerCase().replace(/^"|"$/g, "");
                    if (name) parts.push(`artist:"${name}"`);
                }
            }
            if (f.group && f.group.trim().length > 0) {
                for (const gr of f.group.split(",")) {
                    const name = gr.trim().toLowerCase().replace(/^"|"$/g, "");
                    if (name) parts.push(`group:"${name}"`);
                }
            }
            if (f.minPages && f.minPages > 0) {
                parts.push(`pages:>=${f.minPages}`);
            }
            const uniqueParts = Array.from(new Set(parts));
            return uniqueParts.length > 0 ? uniqueParts.join(" ") : "*";
        }

        function mapSort(filters) {
            const f = filters || {};
            if (f.sort === "Latest") return "date";
            const win = f.popularWindow || "All-Time";
            if (win === "Today") return "popular-today";
            if (win === "Week") return "popular-week";
            return "popular";
        }

        function mapV2List(parsed) {
            const list = (parsed && parsed.result) || [];
            return JSON.stringify(list.map(g => {
                let thumb = null;
                if (g.thumbnail) {
                    thumb = g.thumbnail.startsWith("http") ? g.thumbnail : `https://t.nhentai.net/${String(g.thumbnail).replace(/^\/+/, "")}`;
                } else if (g.media_id) {
                    thumb = `https://t.nhentai.net/galleries/${g.media_id}/thumb.jpg`;
                }
                const title = (g.english_title || g.japanese_title || `Gallery #${g.id}`).trim();
                const tags = Array.isArray(g.tags) ? Array.from(new Set(g.tags.map(tag => {
                    const name = typeof tag === "string" ? tag : (tag && tag.name) || "";
                    return String(name).replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "").trim();
                }).filter(Boolean))) : [];
                return {
                    id: String(g.id),
                    title: title,
                    coverURL: thumb,
                    status: g.num_pages ? `${g.num_pages}p` : "completed",
                    tags: tags,
                    genres: tags
                };
            }));
        }

        function fetchTagDirectory(page) {
            const url = `${BASE}/tags/popular?page=${page || 1}`;
            const html = httpGet(url, null);
            const els = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.name, a[href*='/tag/']") || "[]");
            const tags = Array.from(new Set(els.map(e => (e.text || "").replace(/\s*\d+[kKmM]?$/, "").trim()).filter(t => t.length > 1 && t.length < 40)));
            return JSON.stringify(tags);
        }

        function getPopular(page) {
            const url = `${API}/search?query=${encodeURIComponent("language:english")}&sort=popular&page=${page}`;
            return mapV2List(safeJSON(httpGet(url, null), {}));
        }

        function getLatest(page) {
            const url = `${API}/search?query=${encodeURIComponent("language:english")}&sort=date&page=${page}`;
            return mapV2List(safeJSON(httpGet(url, null), {}));
        }

        function getFiltered(filtersJSON, page) {
            const f = safeJSON(filtersJSON, {});
            const q = buildQuery("", f);
            const sort = mapSort(f);
            const url = `${API}/search?query=${encodeURIComponent(q)}&sort=${sort}&page=${page}`;
            return mapV2List(safeJSON(httpGet(url, null), {}));
        }

        function search(query, page, filtersJSON) {
            const f = safeJSON(filtersJSON, {});
            const q = buildQuery(query, f);
            const sort = mapSort(f);
            const url = `${API}/search?query=${encodeURIComponent(q)}&sort=${sort}&page=${page}`;
            return mapV2List(safeJSON(httpGet(url, null), {}));
        }

        function getCDNBase() {
            const meta = safeJSON(httpGetWithMeta(`${API}/cdn`, null), {});
            if (meta.statusCode >= 200 && meta.statusCode < 300) {
                const cdn = safeJSON(meta.body || "", {});
                const imgs = cdn.image_servers || cdn.images || [];
                if (Array.isArray(imgs)) {
                    const validServer = imgs.find(server => typeof server === "string"
                        && /^https:\/\/[a-z0-9.-]+(?::[0-9]+)?\/?$/i.test(server.trim()));
                    if (validServer) return validServer.trim().replace(/\/+$/, "");
                }
            }
            // Keep a stable fallback for temporary config endpoint failures.
            return "https://i.nhentai.net";
        }

        function getMangaDetails(id) {
            const gid = String(id).replace(/[^0-9]/g, "");
            let g = safeJSON(httpGet(`${API}/galleries/${gid}`, null), {});
            if (!g || (!g.id && !g.title && !g.english_title)) {
                // Fallback to scraping HTML via WebView if API v2 rate-limits
                const html = webViewGet(`${BASE}/g/${gid}/`);
                const h1s = JSON.parse(htmlSelect(html, "h1.title, h1") || "[]");
                const covers = JSON.parse(htmlSelect(html, "div#cover img, img[data-src*='cover']") || "[]");
                const tagEls = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.name, a[href*='/tag/']") || "[]");
                const artistEls = JSON.parse(htmlSelect(html, "a[href*='/artist/'] span.name, a[href*='/artist/']") || "[]");
                const groupEls = JSON.parse(htmlSelect(html, "a[href*='/group/'] span.name, a[href*='/group/']") || "[]");
                const rawCover = covers.length > 0 ? (covers[0].attrs["data-src"] || covers[0].attrs.src || null) : null;
                const summaryParts = [];
                if (groupEls.length > 0) summaryParts.push(`Group: ${groupEls[0].text.trim()}`);
                return JSON.stringify({
                    id: gid || id,
                    title: h1s.length > 0 ? h1s[0].text.trim() : `Gallery #${gid}`,
                    coverURL: rawCover,
                    author: artistEls.length > 0 ? artistEls[0].text.trim() : null,
                    status: "completed",
                    summary: summaryParts.join(" • "),
                    genres: Array.from(new Set(tagEls.map(t => t.text.trim()).filter(Boolean)))
                });
            }
            const tags = (g.tags || []).map(t => (t.name || "").replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "").trim()).filter(Boolean);
            const artists = (g.tags || []).filter(t => t.type === "artist").map(t => (t.name || "").trim()).filter(Boolean);
            const groups = (g.tags || []).filter(t => t.type === "group").map(t => (t.name || "").trim()).filter(Boolean);
            const thumb = g.thumbnail
                ? (g.thumbnail.startsWith("http") ? g.thumbnail : `https://t.nhentai.net/${String(g.thumbnail).replace(/^\/+/, "")}`)
                : (g.cover && g.cover.path ? `https://t.nhentai.net/${String(g.cover.path).replace(/^\/+/, "")}` : null);
            const metaParts = [];
            if (g.num_pages) metaParts.push(`${g.num_pages} pages`);
            if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
            if (g.num_favorites) metaParts.push(`♥ ${g.num_favorites}`);
            return JSON.stringify({
                id: gid || id,
                title: (g.title && (g.title.english || g.title.pretty || g.title.japanese)) || g.english_title || `Gallery #${gid}`,
                coverURL: thumb,
                author: artists.length > 0 ? artists[0] : null,
                artists: artists,
                groups: groups,
                status: "completed",
                summary: metaParts.join(" • "),
                genres: tags,
                tags: tags
            });
        }

        function getChapters(mangaId) {
            const gid = String(mangaId).replace(/[^0-9]/g, "");
            const g = safeJSON(httpGet(`${API}/galleries/${gid}`, null), {});
            let uploadedAt = null;
            if (g.upload_date && typeof g.upload_date === "number") {
                const d = new Date(g.upload_date * 1000);
                uploadedAt = d.toISOString().split("T")[0];
            } else if (typeof g.upload_date === "string" && g.upload_date.trim().length > 0) {
                uploadedAt = g.upload_date.trim();
            }
            const groupTag = (g.tags || []).find(t => t.type === "group");
            return JSON.stringify([{
                id: gid,
                title: "Full Gallery",
                chapterNumber: 1,
                scanlator: (groupTag && groupTag.name) ? `Group: ${groupTag.name}` : "NHentai",
                uploadedAt: uploadedAt
            }]);
        }

        function getPages(chapterId) {
            const gid = String(chapterId).replace(/[^0-9]/g, "");
            const g = safeJSON(httpGet(`${API}/galleries/${gid}`, null), {});
            const pagesArr = g.pages || [];
            if (pagesArr.length > 0) {
                const cdnBase = getCDNBase();
                return JSON.stringify(pagesArr.map((p, idx) => {
                    const path = String(p.path || "").replace(/^\/+/, "");
                    const url = path.startsWith("http") ? path : `${cdnBase}/${path}`;
                    return { index: idx, imageURL: url, headers: { "Referer": BASE + "/" } };
                }).filter(p => p.imageURL.length > 22));
            }
            // Fallback: scrape gallery page thumbnails via WebView
            const html = webViewGet(`${BASE}/g/${gid}/`);
            const imgs = JSON.parse(htmlSelect(html, "div.thumb-container img, a.gallerythumb img") || "[]");
            const imageServerHost = getCDNBase().replace(/^https?:\/\//i, "");
            const pages = [];
            let idx = 0;
            for (const img of imgs) {
                const raw = (img.attrs && (img.attrs["data-src"] || img.attrs.src)) || "";
                if (!raw || raw.startsWith("data:")) continue;
                const full = raw
                    .replace(/^\/\//, "https://")
                    .replace(/\/\/t\d*\.nhentai\.net\//i, `//${imageServerHost}/`)
                    .replace(/t\.(jpg|png|webp|jpeg)$/i, ".$1");
                pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
            }
            return JSON.stringify(pages);
        }
    """#

    // MARK: - 10. Hentai2Read (18+ Built-in)
    private static let hentai2ReadScript = #"""

    const BASE = "https://hentai2read.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [],
            themes: [],
            tags: [
                "Adult", "Anal", "Big Breasts", "Comedy", "Compilation",
                "Doujinshi", "Ecchi", "Futanari", "Gender Bender", "Harem",
                "Incest", "Lactation", "Licensed", "Masturbation", "Oneshot",
                "Rape", "Robotics", "Romance", "School Life", "Serialized",
                "Tentacles", "Tragedy", "Un-censored", "Yaoi", "Yuri"
            ],
            types: ["All", "Doujinshi", "Original", "Tankoubon"],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Trending", "Top Rated", "A-Z"],
            languages: ["English", "All"],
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

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const c = [img.attrs["data-src"], img.attrs["data-lazy-src"], img.attrs.src];
        for (const x of c) {
            if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
        }
        return null;
    }

    function parseCards(html) {
        if (!html) return "[]";
        // Scope to main directory cards first so sidebar popular widgets never pollute Latest
        const gridCards = JSON.parse(htmlSelect(html, "div.book-grid-item, div.img-container, div.block-content div.js-book-grid > div") || "[]");
        const links = gridCards.length > 0
            ? gridCards.flatMap(c => JSON.parse(htmlSelect(c.html, "a[href*='/original/'], a[href*='/doujinshi/'], a[href*='/manga/'], a[href*='/imageset/'], a.title") || "[]"))
            : JSON.parse(htmlSelect(html, "a[href*='/original/'], a[href*='/doujinshi/'], a[href*='/manga/'], a[href*='/imageset/']") || "[]");
        const seen = {};
        const items = [];
        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            if (!rawHref || rawHref.includes("/artist/") || rawHref.includes("/tag/") || rawHref.includes("/login")) continue;
            const cleanHref = absUrl(rawHref.split("?")[0]);
            if (!cleanHref || seen[cleanHref]) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            let title = (el.attrs && el.attrs.title) || (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) || (el.text || "");
            title = title.trim();
            if (!title || title.length < 2) continue;
            const cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
            if (!cover && imgs.length === 0) continue;
            seen[cleanHref] = true;
            items.push({ id: cleanHref, title: title, coverURL: cover, status: null });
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

    function fetchTagDirectory(page) {
        const url = `${BASE}/hentai-list/all/any/all/most-popular/${page || 1}`;
        const html = httpGet(url, HEADERS);
        const els = JSON.parse(htmlSelect(html, "a[href*='/hentai-list/category/']") || "[]");
        const tags = Array.from(new Set(els.map(e => (e.text || "").replace(/\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]?)\s*$/, "").trim()).filter(t => t.length > 1 && t.length < 40)));
        return JSON.stringify(tags);
    }

    function getPopular(page) {
        return fetchCards(`${BASE}/hentai-list/all/any/all/most-popular/${page}`);
    }

    function getLatest(page) {
        return fetchCards(`${BASE}/hentai-list/all/any/all/last-updated/${page}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        let sortPath = "most-popular";
        if (f.sort === "Latest") sortPath = "last-updated";
        else if (f.sort === "Trending") sortPath = "trending";
        else if (f.sort === "Top Rated") sortPath = "top-rating";
        else if (f.sort === "A-Z") sortPath = "alphabetical";
        else if (f.popularWindow === "Today") sortPath = "most-popular-daily";
        else if (f.popularWindow === "Week") sortPath = "most-popular-weekly";

        const slugify = (s) => String(s || "").trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
        if (f.artist && f.artist.trim()) {
            const slug = slugify(f.artist.split(",")[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/artist/${slug}/all/${sortPath}/${page}`);
        }
        const rawTags = [];
        if (f.tags && f.tags.trim()) rawTags.push(...f.tags.split(",").map(s => s.trim()).filter(Boolean));
        if (Array.isArray(f.genres)) rawTags.push(...f.genres);
        if (Array.isArray(f.themes)) rawTags.push(...f.themes);
        if (rawTags.length > 0) {
            const slug = slugify(rawTags[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/category/${slug}/all/${sortPath}/${page}`);
        }
        return fetchCards(`${BASE}/hentai-list/all/any/all/${sortPath}/${page}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        let q = query || "";
        if (f.artist && f.artist.trim()) q += ` artist:"${f.artist.trim().toLowerCase()}"`;
        return fetchCards(`${BASE}/search?q=${encodeURIComponent(q.trim())}&page=${page}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "h1, h3.block-title a") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, h3.block-title a") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "img[src*='hentaicdn.com/hentai/cover'], img#arf-reader, div.img-container img") || "[]");
        const artists = JSON.parse(htmlSelect(html, "a[href*='/artist/']") || "[]");
        const tagEls = JSON.parse(htmlSelect(html, "a[href*='/tag/'], a.label") || "[]");
        const descs = JSON.parse(htmlSelect(html, "li.text-primary p, div.description, p.text-muted") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0].text.trim() : null,
            status: "completed",
            summary: descs.map(d => d.text.trim()).filter(Boolean).join("\n"),
            genres: Array.from(new Set(tagEls.map(t => t.text.trim()).filter(t => t.length > 1 && t.length < 28)))
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        let html = httpGet(url, HEADERS);
        let links = JSON.parse(htmlSelect(html, "ul.nav-chapters a, a[href*='/1/'], div.media-body a.font-w600") || "[]");
        if (links.length === 0) {
            html = webViewGet(url);
            links = JSON.parse(htmlSelect(html, "ul.nav-chapters a, div.media-body a.font-w600") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href || seen[href] || href === url) continue;
            seen[href] = true;
            const title = (el.text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 1,
                scanlator: "Hentai2Read",
                uploadedAt: null
            });
        }
        if (chapters.length === 0) {
            chapters.push({ id: url.replace(/\/$/, "") + "/1/", title: "Chapter 1", chapterNumber: 1, scanlator: "Hentai2Read", uploadedAt: null });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        const pages = [];
        // Hentai2Read stores the full chapter page list inside `var gData = { ... "images": [...] }`
        const extractFromGData = (sourceHtml) => {
            if (!sourceHtml) return [];
            const m = sourceHtml.match(/"images"\s*:\s*(\[[^\]]+\])/);
            if (!m) return [];
            try {
                const arr = JSON.parse(m[1]);
                return arr.map((rel, i) => {
                    const path = String(rel || "").replace(/\\\//g, "/").replace(/^\/+/, "");
                    if (!path) return null;
                    const imgUrl = path.startsWith("http") ? path : `https://static.hentaicdn.com/hentai/${path}`;
                    return { index: i, imageURL: imgUrl, headers: { "Referer": BASE + "/" } };
                }).filter(Boolean);
            } catch (e) {
                return [];
            }
        };
        let extracted = extractFromGData(html);
        if (extracted.length > 0) return JSON.stringify(extracted);
        let wvHtml = webViewGet(url);
        extracted = extractFromGData(wvHtml);
        if (extracted.length > 0) return JSON.stringify(extracted);
        let imgs = JSON.parse(htmlSelect(html, "img#arf-reader, div.reader-content img, img[src*='hentaicdn.com/hentai/']") || "[]");
        if (imgs.length === 0) {
            imgs = JSON.parse(htmlSelect(wvHtml, "img#arf-reader, div.reader-content img, img[src*='hentaicdn.com/hentai/']") || "[]");
        }
        let idx = 0;
        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || src.includes("/cover/")) continue;
            pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 11. HentaiRead (18+ Built-in — Live hentairead.com)
    private static let hentaiReadScript = #"""

    const BASE = "https://hentairead.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Origin": BASE });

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

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const c = [img.attrs["data-src"], img.attrs["data-lazy-src"], img.attrs.src];
        for (const x of c) {
            if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
        }
        return null;
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/manga/'], a[href*='/hentai/'], div.item a") || "[]");
        const seen = {};
        const items = [];
        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            if (!rawHref || rawHref.includes("/page/") || rawHref.includes("/tag/") || rawHref.includes("/genre/") || rawHref.includes("/chapter")) continue;
            const cleanHref = absUrl(rawHref.split("?")[0]);
            if (!cleanHref || seen[cleanHref]) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            if (imgs.length === 0) continue;
            const cover = pickSrc(imgs[0]);
            if (!cover || cover.includes("logo")) continue;
            const title = (el.attrs.title || imgs[0].attrs.alt || el.text || "").trim();
            if (!title) continue;
            seen[cleanHref] = true;
            items.push({ id: cleanHref, title: title, coverURL: cover, status: null });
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

    function stripTagCount(raw) {
        return String(raw || "").replace(/\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]?)\s*$/, "").trim();
    }

    function fetchTagDirectory(page) {
        const url = `${BASE}/hentai/page/${page || 1}/`;
        const html = httpGet(url, HEADERS);
        const els = JSON.parse(htmlSelect(html, "a[href*='/hentai/tag/'], a[href*='/tag/']") || "[]");
        const tags = Array.from(new Set(els.map(e => stripTagCount(e.text)).filter(t => t.length > 1 && t.length < 40)));
        return JSON.stringify(tags);
    }

    function getPopular(page) {
        const primary = fetchCards(`${BASE}/hentai/page/${page}/?sortby=all_time_views&order=desc`);
        if (primary !== "[]") return primary;
        const daily = fetchCards(`${BASE}/hentai/page/${page}/?sortby=daily_top&order=desc`);
        if (daily !== "[]") return daily;
        return fetchCards(`${BASE}/manga/page/${page}/?m_orderby=views`);
    }
    function getLatest(page) {
        const primary = fetchCards(`${BASE}/hentai/page/${page}/?sortby=new&order=desc`);
        if (primary !== "[]") return primary;
        return fetchCards(`${BASE}/manga/page/${page}/?m_orderby=latest`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        let sortby = "all_time_views";
        if (f.sort === "Latest") sortby = "new";
        else if (f.popularWindow === "Today") sortby = "daily_top";
        else if (f.popularWindow === "Week") sortby = "weekly_top";
        const order = f.sort === "Latest" ? "latest" : "views";
        const q = [f.tags, f.artist, f.group].filter(Boolean).join(" ").trim();
        if (q) return fetchCards(`${BASE}/hentai/page/${page}/?s=${encodeURIComponent(q)}&sortby=${sortby}&order=desc`);
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
            return fetchCards(`${BASE}/hentai/tag/${slug}/page/${page}/?sortby=${sortby}&order=desc`);
        }
        return fetchCards(`${BASE}/hentai/page/${page}/?sortby=${sortby}&order=desc`);
    }

    function search(query, page) {
        return fetchCards(`${BASE}/hentai/page/${page}/?s=${encodeURIComponent(query)}&post_type=wp-manga`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div.summary_image img, main img") || "[]");
        const artistEls = JSON.parse(htmlSelect(html, "a[href*='/artist/'], a[href*='/author/']") || "[]");
        const groupEls = JSON.parse(htmlSelect(html, "a[href*='/group/'], a[href*='/circle/']") || "[]");
        const tagEls = JSON.parse(htmlSelect(html, "a[href*='/genre/'], a[href*='/tag/'], div.genres-content a") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.summary__content p, div.description-summary p") || "[]");
        const artists = Array.from(new Set(artistEls.map(a => stripTagCount(a.text)).filter(Boolean)));
        const groups = Array.from(new Set(groupEls.map(g => stripTagCount(g.text)).filter(Boolean)));
        const tags = Array.from(new Set(tagEls.map(t => stripTagCount(t.text)).filter(Boolean)));
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            status: null,
            summary: descs.map(d => d.text.trim()).filter(Boolean).join("\n"),
            genres: tags,
            tags: tags
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        let html = httpGet(url, HEADERS);
        let rows = JSON.parse(htmlSelect(html, "li.wp-manga-chapter, div.chapter-item") || "[]");
        if (rows.length === 0) {
            html = webViewGet(url);
            rows = JSON.parse(htmlSelect(html, "li.wp-manga-chapter, div.chapter-item") || "[]");
        }
        const chapters = [];
        for (const row of rows) {
            const links = JSON.parse(htmlSelect(row.html, "a") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href) continue;
            const title = (links[0].text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            const dates = JSON.parse(htmlSelect(row.html, "span.chapter-release-date, time") || "[]");
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 1,
                scanlator: "HentaiRead",
                uploadedAt: dates.length > 0 ? (dates[0].text || "").trim() : null
            });
        }
        if (chapters.length === 0) {
            chapters.push({ id: url, title: "Full Gallery", chapterNumber: 1, scanlator: "HentaiRead", uploadedAt: null });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let imgs = JSON.parse(htmlSelect(html, "div.reading-content img, img.wp-manga-chapter-img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = JSON.parse(htmlSelect(html, "div.reading-content img, img.wp-manga-chapter-img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src) continue;
            pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
    """#

    // MARK: - 12. 3Hentai (Replaces blocked HentaiHand — Live 3hentai.net)
    private static let threeHentaiScript = #"""

    const BASE = "https://3hentai.net";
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

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const c = [img.attrs["data-src"], img.attrs["data-lazy-src"], img.attrs.src];
        for (const x of c) {
            if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
        }
        return null;
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/d/'], a[href*='gallery/']") || "[]");
        const seen = {};
        const items = [];
        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            // Match /d/12345 or gallery/12345 patterns
            const m = rawHref.match(/(?:\/d\/|gallery\/)(\d+)/);
            if (!m) continue;
            const id = `${BASE}/d/${m[1]}`;
            if (seen[id]) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            if (imgs.length === 0) continue;
            const cover = pickSrc(imgs[0]);
            const title = (imgs[0].attrs.alt || el.attrs.title || el.text || `Gallery #${m[1]}`).trim();
            if (!title) continue;
            seen[id] = true;
            items.push({ id: id, title: title, coverURL: cover, status: "completed" });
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
        if (lang && lang !== "All") parts.push(`language:${lang.toLowerCase()}`);
        if (Array.isArray(f.genres)) {
            for (const g of f.genres) parts.push(`tag:"${g.toLowerCase()}"`);
        }
        if (Array.isArray(f.themes)) {
            for (const t of f.themes) parts.push(`tag:"${t.toLowerCase()}"`);
        }
        if (Array.isArray(f.excludedGenres)) {
            for (const g of f.excludedGenres) parts.push(`-tag:"${g.toLowerCase()}"`);
        }
        if (Array.isArray(f.excludedThemes)) {
            for (const t of f.excludedThemes) parts.push(`-tag:"${t.toLowerCase()}"`);
        }
        if (f.tags && f.tags.trim()) {
            for (const tok of f.tags.split(",")) {
                const s = tok.trim();
                if (s) parts.push(s.includes(":") ? s : `tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.excludeTags && f.excludeTags.trim()) {
            for (const tok of f.excludeTags.split(",")) {
                const s = tok.trim().replace(/^-+/, "");
                if (s) parts.push(s.includes(":") ? `-${s}` : `-tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.artist && f.artist.trim()) parts.push(`artist:"${f.artist.trim().toLowerCase()}"`);
        if (f.group && f.group.trim()) parts.push(`group:"${f.group.trim().toLowerCase()}"`);
        return parts.join(" ").trim() || "language:english";
    }

    function mapSort(f) {
        if (f && f.sort === "Latest") return "recent";
        if (f && f.popularWindow === "Today") return "popular-24h";
        if (f && f.popularWindow === "Week") return "popular-7d";
        return "popular";
    }

    function getPopular(page) { return fetchCards(`${BASE}/search?q=${encodeURIComponent("language:english")}&sort=popular&page=${page}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search?q=${encodeURIComponent("language:english")}&sort=recent&page=${page}`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        return fetchCards(`${BASE}/search?q=${encodeURIComponent(buildQuery("", f))}&sort=${mapSort(f)}&page=${page}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        return fetchCards(`${BASE}/search?q=${encodeURIComponent(buildQuery(query, f))}&sort=${mapSort(f)}&page=${page}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "h1, div#main-info h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, div#main-info h1") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div#main-cover img, div.cover img") || "[]");
        const artists = JSON.parse(htmlSelect(html, "a[href*='/artists/'], a[href*='/artist/']") || "[]");
        const tags = JSON.parse(htmlSelect(html, "a[href*='/tags/'] span.name, a[href*='/tags/']") || "[]");
        const times = JSON.parse(htmlSelect(html, "time") || "[]");
        const uploaded = times.length > 0 ? (times[0].attrs.datetime || times[0].text || "") : "";
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Doujinshi",
            coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0].text.trim() : null,
            status: "completed",
            summary: uploaded ? `Uploaded: ${uploaded}` : "",
            genres: Array.from(new Set(tags.map(t => t.text.trim()).filter(t => t.length > 1 && t.length < 30)))
        });
    }

    function getChapters(mangaId) {
        return JSON.stringify([{
            id: absUrl(mangaId),
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: "3Hentai",
            uploadedAt: null
        }]);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let thumbs = JSON.parse(htmlSelect(html, "div.doujin-col img, a[href*='/d/'] img, div.thumbs img, img.thumb") || "[]");
        if (thumbs.length === 0) {
            html = webViewGet(url);
            thumbs = JSON.parse(htmlSelect(html, "div.doujin-col img, a[href*='/d/'] img, div.thumbs img, img.thumb") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of thumbs) {
            const raw = pickSrc(img);
            if (!raw) continue;
            // Convert thumbnail URL to full page URL (t.jpg -> .jpg)
            const full = raw.replace(/t\.(jpg|png|webp)$/i, ".$1");
            pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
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
        if (f.tags && f.tags.trim()) {
            for (const tok of f.tags.split(",")) {
                const s = tok.trim();
                if (s) parts.push(s.includes(":") ? s : `tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.excludeTags && f.excludeTags.trim()) {
            for (const tok of f.excludeTags.split(",")) {
                const s = tok.trim().replace(/^-+/, "");
                if (s) parts.push(s.includes(":") ? `-${s}` : `-tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.artist && f.artist.trim()) {
            for (const a of f.artist.split(",")) {
                const s = a.trim().toLowerCase().replace(/^"|"$/g, "");
                if (s) parts.push(`artist:"${s}"`);
            }
        }
        if (f.group && f.group.trim()) {
            for (const gr of f.group.split(",")) {
                const s = gr.trim().toLowerCase().replace(/^"|"$/g, "");
                if (s) parts.push(`group:"${s}"`);
            }
        }
        if (Array.isArray(f.genres)) {
            for (const g of f.genres) parts.push(`tag:"${g.toLowerCase()}"`);
        }
        return parts.join(" ").trim() || "english";
    }

    function fetchTagDirectory(page) {
        const url = `${BASE}/tags/popular/?page=${page || 1}`;
        const html = httpGet(url, HEADERS);
        const els = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.name, a[href*='/tag/']") || "[]");
        const tags = Array.from(new Set(els.map(e => (e.text || "").replace(/\s*(?:\(\s*[\d,.]+\s*[kKmM]?\s*\)|[\d,.]+\s*[kKmM]?)\s*$/, "").trim()).filter(t => t.length > 1 && t.length < 40)));
        return JSON.stringify(tags);
    }

    function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${page}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&sort=date&page=${page}`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const q = buildQuery("", f);
        // nhentai.xxx v2 API: Popular uses "popular", Latest uses "date"
        const sort = f.sort === "Latest" ? "date" : "popular";
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}&sort=${sort}&page=${page}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        const q = buildQuery(query, f);
        const sortParam = f.sort === "Latest" ? "" : "&sort=popular";
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}${sortParam}&page=${page}`);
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
        const tags = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.tag_name, a[href*='/tag/']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
            coverURL: covers.length > 0 ? pickRealSrc(covers[0]) : null,
            author: null,
            status: "completed",
            summary: "",
            genres: Array.from(new Set(tags.map(t => t.text.trim()).filter(Boolean)))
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
}
