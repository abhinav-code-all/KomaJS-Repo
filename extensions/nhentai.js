
    const BASE = "https://nhentai.net";
    const API = "https://nhentai.net/api/v2";

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Big Breasts", "Sole Female", "Sole Male", "Full Color", "Uncensored", "Milf",
                "Stockings", "Nakadashi", "Schoolgirl Uniform", "Anal", "Blowjob", "Ahegao",
                "Netorare", "Yuri", "Yaoi", "Incest", "Mind Break", "Paizuri", "Femdom",
                "Bondage", "Paizuri", "Creampies", "Squirting", "Orgasm", "Vaginal", "Anal",
                "Oral", "Manual", "Futomari", "Tentacles", "Gape", "Gore", "Violence",
                "Horror", "Comedy", "Sadistic", "Masochistic", "Group", "Shotacon", "Lolicon",
                "Tsundere", "Yandere", "Blonde", "Redhead", "Blue Eyes", "Black Hair",
                "Green Eyes", "Long Hair", "Short Hair", "Horns", "Tail", "Wings", "Furry",
                "Monster", "Alien", "Robot", "Cyborg", "Demon", "Angel", "Succubus",
                "Vampire", "Witch", "Nekodama", "Blood", "Scar", "Tattoo", "Piercing",
                "Barefoot", "Bandages", "Boots", "Gloves", "Handcuffs", "Chains", "Rope"
            ],
            themes: [
                "Isekai", "Fantasy", "Monster Girl", "Demon", "Elf", "Academy", "Office Workers",
                "Time Stop", "Time Travel", "Time Loop", "Reincarnation", "Regression",
                "Alternate World", "Parallel World", "Game World", "VR", "Virtual Reality",
                "School Life", "Club Activities", "Sports", "Music", "Idol", "Idol Group",
                "Historical", "Medieval", "Modern", "Sci-Fi", "Cyberpunk", "Dystopia",
                "Post-Apocalyptic", "Magic", "Summoning", "Battle", "War", "Conquest",
                "Adventure", "Exploration", "Treasure Hunt", "Treasure", "Gold", "Jewels",
                "Comedy", "Parody", "Parody", "Parody", "Parody", "Parody"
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
        if (g.num_favorites) metaParts.push(`♥ ${g.num_favorites}`);
        return JSON.stringify({
            id: gid || id,
            title: (g.title && (g.title.english || g.title.japanese)) || g.english_title || `Gallery #${gid}`,
            coverURL: thumb,
            author: artistTag ? artistTag.name : null,
            status: "completed",
            summary: metaParts.join(" • "),
            genres: tags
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
        return JSON.stringify(pagesArr.map((p, idx) => {
            const path = p.path || "";
            const url = path.startsWith("http") ? path : `https://i.nhentai.net/${path}`;
            return { index: idx, imageURL: url, headers: { "Referer": BASE + "/" } };
        }).filter(p => p.imageURL.length > 22));
    }
