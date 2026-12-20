
    const BASE = "https://mangakatana.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
                "Horror", "Isekai", "Martial Arts", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Slice of Life", "Sports", "Supernatural",
                "Tragedy", "Thriller", "Action", "Adventure", "Comedy", "Drama",
                "Historical", "Josei", "Mature", "Mecha", "Seinen", "Shoujo",
                "Shounen", "Smut", "Yaoi", "Yuri", "Harem", "Doujinshi",
                "School Life", "Academy", "Monsters", "Demons", "Magic",
                "Time Travel", "Reincarnation", "Regeneration", "System"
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
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Manga",
            coverURL: covers.length > 0 ? absUrl(covers[0].attrs.src) : null,
            author: null,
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
