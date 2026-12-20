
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
