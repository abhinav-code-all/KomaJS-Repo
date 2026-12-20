
    const BASE = "https://hentairead.com";
    const FALLBACK_BASE = "https://hentairead.io";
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

    function getPopular(page) {
        const primary = fetchCards(`${BASE}/hentai-list/all/any/all/most-popular/${page}/`);
        if (primary !== "[]") return primary;
        const alt = fetchCards(`${BASE}/top-hentai/?page=${page}`);
        if (alt !== "[]") return alt;
        return fetchCards(`${FALLBACK_BASE}/manga/page/${page}/?m_orderby=views`);
    }
    function getLatest(page) {
        const primary = fetchCards(`${BASE}/hentai-list/all/any/all/last-updated/${page}/`);
        if (primary !== "[]") return primary;
        const alt = fetchCards(`${BASE}/hentai-list/?page=${page}&sort=new`);
        if (alt !== "[]") return alt;
        return fetchCards(`${FALLBACK_BASE}/manga/page/${page}/?m_orderby=latest`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const order = f.sort === "Latest" ? "latest" : "views";
        const q = [f.tags, f.artist, f.group].filter(Boolean).join(" ").trim();
        if (q) return fetchCards(`${BASE}/page/${page}/?s=${encodeURIComponent(q)}&post_type=wp-manga&m_orderby=${order}`);
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
            return fetchCards(`${BASE}/manga-genre/${slug}/page/${page}/?m_orderby=${order}`);
        }
        return fetchCards(`${BASE}/manga/page/${page}/?m_orderby=${order}`);
    }

    function search(query, page) {
        return fetchCards(`${BASE}/page/${page}/?s=${encodeURIComponent(query)}&post_type=wp-manga`);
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
        const artists = JSON.parse(htmlSelect(html, "a[href*='/artist/'], a[href*='/author/']") || "[]");
        const tags = JSON.parse(htmlSelect(html, "a[href*='/genre/'], a[href*='/tag/'], div.genres-content a") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.summary__content p, div.description-summary p") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0].text.trim() : null,
            status: null,
            summary: descs.map(d => d.text.trim()).filter(Boolean).join("\n"),
            genres: Array.from(new Set(tags.map(t => t.text.trim()).filter(Boolean)))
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
