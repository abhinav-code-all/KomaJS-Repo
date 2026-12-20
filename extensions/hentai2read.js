
    const BASE = "https://hentai2read.com";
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

    function getPopular(page) {
        return fetchCards(`${BASE}/hentai-list/all/any/all/most-popular/${page}`);
    }

    function getLatest(page) {
        return fetchCards(`${BASE}/hentai-list/all/any/all/last-updated/${page}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const sortPath = f.sort === "Latest" ? "last-updated" : "most-popular";
        
        const qParts = [];
        if (Array.isArray(f.genres)) {
            for (const g of f.genres) qParts.push(`tag:"${g.toLowerCase()}"`);
        }
        if (Array.isArray(f.themes)) {
            for (const t of f.themes) qParts.push(`tag:"${t.toLowerCase()}"`);
        }
        if (f.tags && f.tags.trim()) {
            for (const tok of f.tags.split(",")) {
                const s = tok.trim();
                if (s) qParts.push(s.includes(":") ? s : `tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.artist && f.artist.trim()) qParts.push(`artist:"${f.artist.trim().toLowerCase()}"`);
        
        if (qParts.length > 0) {
            // Hentai2Read uses /browse with q and sort parameters
            return fetchCards(`${BASE}/browse?q=${encodeURIComponent(qParts.join(" "))}&sort=${sortPath}&page=${page}`);
        }
        // Fix: A-Z sort needs different implementation
        if (f.sort === "A-Z") {
            return fetchCards(`${BASE}/browse?sort=name&page=${page}`);
        }
        // Return distinct results based on sort
        return f.sort === "Latest" ? getLatest(page) : getPopular(page);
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
