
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
