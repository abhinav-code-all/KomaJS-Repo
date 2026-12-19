// @id org.nhentai.en
// @name NHentai
// @version 1.2.0
// @language en
// @baseURL https://nhentai.net
// @iconURL https://nhentai.net/favicon.ico
// @nsfw true
    const BASE = "https://nhentai.net";
    const API = "https://nhentai.net/api/v2";

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Big Breasts", "Sole Female", "Sole Male", "Full Color", "Uncensored", "Milf", "Stockings", "Nakadashi", "Schoolgirl Uniform", "Anal", "Blowjob", "Ahegao", "Netorare", "Yuri", "Yaoi", "Incest", "Mind Break", "Paizuri", "Femdom", "Bondage"],
            themes: ["Isekai", "Fantasy", "Monster Girl", "Demon", "Elf", "Academy", "Office Workers", "Time Stop", "Cosplay", "Maid"],
            types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
            statuses: ["Any", "Completed"],
            sorts: ["Popular", "Latest"],
            languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
            popularWindows: ["All-Time", "Today", "Week"],
            isDoujinshiSource: true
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
        if (f.type && f.type !== "All") {
            parts.push(`category:"${f.type.toLowerCase()}"`);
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
            parts.push(`artist:"${f.artist.trim().toLowerCase()}"`);
        }
        if (f.group && f.group.trim().length > 0) {
            parts.push(`group:"${f.group.trim().toLowerCase()}"`);
        }
        if (f.minPages && f.minPages > 0) {
            parts.push(`pages:>=${f.minPages}`);
        }
        return parts.length > 0 ? parts.join(" ") : "*";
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
                thumb = g.thumbnail.startsWith("http") ? g.thumbnail : `https://t.nhentai.net/${g.thumbnail}`;
            } else if (g.media_id) {
                thumb = `https://t.nhentai.net/galleries/${g.media_id}/thumb.jpg`;
            }
            const title = (g.english_title || g.japanese_title || `Gallery #${g.id}`).trim();
            return {
                id: String(g.id),
                title: title,
                coverURL: thumb,
                status: g.num_pages ? `${g.num_pages}p` : "completed"
            };
        }));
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

    function getMangaDetails(id) {
        const gid = String(id).replace(/[^0-9]/g, "");
        const g = safeJSON(httpGet(`${API}/galleries/${gid}`, null), {});
        const tags = (g.tags || []).map(t => t.name).filter(Boolean);
        const artistTag = (g.tags || []).find(t => t.type === "artist");
        const groupTag = (g.tags || []).find(t => t.type === "group");
        const thumb = g.thumbnail
            ? (g.thumbnail.startsWith("http") ? g.thumbnail : `https://t.nhentai.net/${g.thumbnail}`)
            : (g.cover && g.cover.path ? `https://t.nhentai.net/${g.cover.path}` : null);
        const metaParts = [];
        if (g.num_pages) metaParts.push(`${g.num_pages} pages`);
        if (groupTag && groupTag.name) metaParts.push(`Group: ${groupTag.name}`);
        if (g.num_favorites) metaParts.push(`â™¥ ${g.num_favorites}`);
        return JSON.stringify({
            id: gid || id,
            title: (g.title && (g.title.english || g.title.japanese)) || g.english_title || `Gallery #${gid}`,
            coverURL: thumb,
            author: artistTag ? artistTag.name : null,
            status: "completed",
            summary: metaParts.join(" â€¢ "),
            genres: tags
        });
    }

    function getChapters(mangaId) {
        return JSON.stringify([{
            id: String(mangaId).replace(/[^0-9]/g, ""),
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: "NHentai",
            uploadedAt: null
        }]);
    }

    function getPages(chapterId) {
        const gid = String(chapterId).replace(/[^0-9]/g, "");
        const g = safeJSON(httpGet(`${API}/galleries/${gid}`, null), {});
        const pagesArr = g.pages || [];
        return JSON.stringify(pagesArr.map((p, idx) => {
            const path = p.path || "";
            const url = path.startsWith("http") ? path : `https://i.nhentai.net/${path}`;
            return { index: idx, imageURL: url, headers: { "Referer": BASE + "/" } };
        }).filter(p => p.imageURL.length > 22));
    }
