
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
