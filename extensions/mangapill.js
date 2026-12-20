
    const BASE = "https://mangapill.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
                "Horror", "Isekai", "Martial Arts", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Slice of Life", "Sports", "Supernatural",
                "Tragedy", "Thriller", "Action", "Adventure", "Comedy", "Drama",
                "Historical", "Josei", "Mature", "Mecha", "Seinen", "Shoujo",
                "Shounen", "Smut", "Yaoi", "Yuri"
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
            types: ["Any", "Manga", "Manhwa", "Manhua", "Doujinshi", "One-shot", "Webtoon"],
            statuses: ["Any", "Publishing", "Finished", "On Hiatus"],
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

    function pickImgSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [img.attrs["data-src"], img.attrs["data-lazy-src"], img.attrs.src];
        for (const c of candidates) {
            if (c && !c.startsWith("data:") && c.trim().length > 0) return absUrl(c.trim());
        }
        if (img.attrs.srcset) {
            const first = img.attrs.srcset.split(",")[0].trim().split(" ")[0];
            if (first && !first.startsWith("data:")) return absUrl(first);
        }
        return null;
    }

    function parseList(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/manga/']") || "[]");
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
                coverURL: pickImgSrc(imgs[0]),
                status: null
            });
        }
        return JSON.stringify(items);
    }

    function getPopular(page) {
        if (page > 1) return parseList(httpGet(`${BASE}/search?page=${page}`, HEADERS));
        return parseList(httpGet(`${BASE}/mangas/new`, HEADERS));
    }

    function getLatest(page) {
        const html = httpGet(`${BASE}/chapters?page=${page}`, HEADERS);
        const direct = parseList(html);
        if (direct !== "[]") return direct;
        const cards = JSON.parse(htmlSelect(html, "div.grid > div") || "[]");
        const seen = {};
        const items = [];
        for (const c of cards) {
            const mLinks = JSON.parse(htmlSelect(c.html, "a[href*='/manga/']") || "[]");
            if (mLinks.length === 0) continue;
            const href = absUrl(mLinks[0].attrs && mLinks[0].attrs.href);
            if (!href || seen[href]) continue;
            const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
            const title = (mLinks[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
            if (!title) continue;
            seen[href] = true;
            items.push({ id: href, title: title, coverURL: imgs.length > 0 ? pickImgSrc(imgs[0]) : null, status: null });
        }
        return JSON.stringify(items);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        let url = `${BASE}/search?page=${page}`;
        const statusMap = { "Ongoing": "publishing", "Completed": "finished", "Hiatus": "on hiatus" };
        if (f.status && statusMap[f.status]) {
            url += `&status=${encodeURIComponent(statusMap[f.status])}`;
        }
        if (f.types && Array.isArray(f.types) && f.types.length > 0) {
            const firstType = f.types.find(t => t && t !== "All" && !t.startsWith("Exclude:"));
            if (firstType) url += `&type=${encodeURIComponent(firstType.toLowerCase())}`;
        }
        if (Array.isArray(f.genres)) {
            f.genres.forEach(g => url += `&genre=${encodeURIComponent(g.trim().toLowerCase().replace(/\s+/g, "-"))}`);
        }
        if (Array.isArray(f.themes)) {
            f.themes.forEach(t => url += `&genre=${encodeURIComponent(t.trim().toLowerCase().replace(/\s+/g, "-"))}`);
        }
        return parseList(httpGet(url, HEADERS));
    }

    function search(query, page) {
        return parseList(httpGet(`${BASE}/search?q=${encodeURIComponent(query)}&page=${page}`, HEADERS));
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        const html = httpGet(url, HEADERS);
        const titles = JSON.parse(htmlSelect(html, "h1") || "[]");
        const covers = JSON.parse(htmlSelect(html, "div.flex-shrink-0 img, main img") || "[]");
        const descs = JSON.parse(htmlSelect(html, "p.text-sm.text--secondary") || "[]");
        const genreEls = JSON.parse(htmlSelect(html, "a[href*='/search?genre=']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Manga",
            coverURL: covers.length > 0 ? absUrl(covers[0].attrs["data-src"] || covers[0].attrs.src) : null,
            author: null,
            status: null,
            summary: descs.length > 0 ? descs[0].text.trim() : "",
            genres: genreEls.map(g => g.text.trim()).filter(Boolean)
        });
    }

    function getChapters(mangaId) {
        const html = httpGet(absUrl(mangaId), HEADERS);
        const links = JSON.parse(htmlSelect(html, "div#chapters a[href*='/chapters/']") || "[]");
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            const rawText = (el.text || "").trim();
            const titleAttr = (el.attrs && el.attrs.title) || "";
            const dateMatch = (rawText + " " + titleAttr).match(/(\d+\s+(?:min|minute|hour|day|week|month|year)s?\s+ago|yesterday|today|\d{4}-\d{2}-\d{2}|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i);
            const title = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "MangaPill",
                uploadedAt: dateMatch ? dateMatch[0] : null
            });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const html = httpGet(absUrl(chapterId), HEADERS);
        const imgs = JSON.parse(htmlSelect(html, "chapter-page img, picture img") || "[]");
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs["data-src"] || img.attrs.src);
            if (!src) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
