
    const BASE = "https://www.mangakakalot.gg";
    const MIRRORS = ["https://www.mangakakalot.gg", "https://www.natomanga.com", "https://www.nelomanga.net"];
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
                "Romance", "School Life", "Academy", "Monsters", "Demons",
                "Magic", "Time Travel", "Reincarnation", "Regeneration"
            ],
            themes: [
                "Isekai", "Reincarnation", "Regression", "System",
                "Academy", "Magic", "Monsters", "Demons", "Time Travel",
                "School Life", "Fantasy", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Adventure", "Tragedy", "Horror",
                "Thriller", "Supernatural", "Action", "Comedy", "Drama",
                "Historical", "Office Workers", "Sports", "Murim"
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
        for (const mirror of MIRRORS) {
            const candidate = url.replace(BASE, mirror);
            const hdrs = JSON.stringify({ "Referer": mirror + "/" });
            let html = httpGet(candidate, hdrs);
            let parsed = parseList(html);
            if (parsed !== "[]") return parsed;
            html = webViewGet(candidate);
            parsed = parseList(html);
            if (parsed !== "[]") return parsed;
        }
        return "[]";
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
