
    const BASE = "https://weebcentral.com";

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
                "Horror", "Isekai", "Martial Arts", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Slice of Life", "Sports", "Supernatural",
                "Tragedy", "Thriller", "Action", "Adventure", "Comedy", "Drama",
                "Historical", "Josei", "Mature", "Mecha", "Seinen", "Shoujo",
                "Shounen", "Smut", "Yaoi", "Yuri", "Harem", "Doujinshi"
            ],
            themes: [
                "Isekai", "Murim", "Regression", "Reincarnation", "System",
                "Tower/Dungeon", "Academy", "Magic", "Monsters", "Demons",
                "Time Travel", "Office Workers", "Sports", "Tragedy", "Yuri",
                "Yaoi", "Ecchi", "Harem", "Psychological", "Mystery",
                "Adventure", "Horror", "Slice of Life", "Romance", "Sci-Fi",
                "Supernatural", "Thriller", "Martial Arts", "Comedy", "Drama",
                "Action", "Adventure", "Fantasy", "School Life", "Mystery"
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
