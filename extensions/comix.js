
    const BASES = ["https://comix.li", "https://comix.name"];
    const BASE = BASES[0];

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Ecchi", "Fantasy",
                "Horror", "Isekai", "Martial Arts", "Mystery", "Romance",
                "Sci-Fi", "Slice of Life", "Sports", "Supernatural", "Thriller",
                "Action", "Adventure", "Comedy", "Drama", "Historical",
                "Josei", "Mature", "Mecha", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen",
                "Slice of Life", "Sports", "Supernatural", "Thriller", "Tragedy",
                "Murim", "System", "Tower/Dungeon", "Villainess"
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
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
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

    function parseCards(html) {
        if (!html) return "[]";
        // Handle JSON responses from /api/manga/* endpoints first
        const trimmed = html.trim();
        if (trimmed.startsWith("{") || trimmed.startsWith("[")) {
            try {
                const parsed = JSON.parse(trimmed);
                const rawList = Array.isArray(parsed) ? parsed : (parsed.data || parsed.items || parsed.results || (parsed.result && parsed.result.items) || []);
                if (Array.isArray(rawList) && rawList.length > 0) {
                    return JSON.stringify(rawList.map(m => {
                        const slug = m.hash_id || m.slug || m.id || "";
                        const title = (m.title || m.name || "").trim();
                        const cover = m.poster || m.cover || m.cover_url || (m.poster && (m.poster.large || m.poster.medium || m.poster.small)) || null;
                        const coverURL = typeof cover === "string" ? absUrl(cover) : (cover && (cover.large || cover.medium || cover.small) ? absUrl(cover.large || cover.medium || cover.small) : null);
                        if (!slug || !title) return null;
                        return { id: String(slug).startsWith("http") ? slug : `${BASE}/title/${slug}`, title: title, coverURL: coverURL, status: m.status || null };
                    }).filter(Boolean));
                }
            } catch (e) {}
        }
        const items = [];
        const seen = {};
        // Use community API endpoints for faster loading
        const cards = JSON.parse(htmlSelect(html, "div.comic-item, div.comic-card, div.item, article.comic-item") || "[]");
        for (const c of cards) {
            const links = JSON.parse(htmlSelect(c.html, "a[href*='/title/'], a[href*='/manga/']") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href]) continue;
            seen[href] = true;
            const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
            const title = (links[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
            if (!title) continue;
            const cover = imgs.length > 0 ? pickImgSrc(imgs[0]) : null;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }
        // Fallback: parse all title links
        if (items.length === 0) {
            const allLinks = JSON.parse(htmlSelect(html, "a[href*='/title/'], a[href*='/manga/']") || "[]");
            for (const el of allLinks) {
                const href = absUrl(el.attrs && el.attrs.href);
                if (!href || seen[href]) continue;
                seen[href] = true;
                const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
                const title = (el.text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
                if (!title) continue;
                items.push({ id: href, title: title, coverURL: imgs.length > 0 ? pickImgSrc(imgs[0]) : null, status: null });
            }
        }
        return JSON.stringify(items);
    }

    function httpGetFast(url, headers) {
        const html = httpGet(url, headers);
        if (html && html.length > 400) return html;
        return null;
    }

    function getPopular(page) { 
        // Use community API for faster response
        const apiHtml = httpGet(BASE + "/api/manga/browse?sort=views_7d:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        // Fallback to regular browse
        const html = httpGet(BASE + "/browse?sort=views_7d:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }
    function getLatest(page) { 
        // Use community API for faster response
        const apiHtml = httpGet(BASE + "/api/manga/browse?sort=updated_at:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        // Fallback to regular browse
        const html = httpGet(BASE + "/browse?sort=updated_at:desc&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }
    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const sortMap = { "Popular": "views_7d:desc", "Latest": "updated_at:desc", "Top Rated": "rated_avg:desc", "A-Z": "title:asc" };
        const sort = sortMap[f.sort] || "views_7d:desc";
        // Build genre filter if present
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const genreSlugs = f.genres.map(g => g.toLowerCase().replace(/\s+/g, "-")).join(",");
            const url = BASE + "/api/manga/filter?genres=" + genreSlugs + "&sort=" + sort + "&page=" + page;
            const apiHtml = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
            if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            const themeSlugs = f.themes.map(t => t.toLowerCase().replace(/\s+/g, "-")).join(",");
            const url = BASE + "/api/manga/filter?tags=" + themeSlugs + "&sort=" + sort + "&page=" + page;
            const apiHtml = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
            if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        }
        const path = "/browse?sort=" + sort + "&page=" + page;
        const html = httpGet(BASE + path, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }
    function search(query, page) { 
        const url = BASE + "/api/manga/search?q=" + encodeURIComponent(query) + "&page=" + page;
        const apiHtml = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        if (apiHtml && apiHtml.length > 400) return parseCards(apiHtml);
        const html = httpGet(BASE + "/browse?keyword=" + encodeURIComponent(query) + "&page=" + page, JSON.stringify({ "Referer": BASE + "/" }));
        return parseCards(html);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let titles = JSON.parse(htmlSelect(html, "h1, div.comic-title h1, h2.title") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, div.comic-title h1, h2.title") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div.poster img, div.cover img, main img") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.description, div.summary, p.synopsis, main p") || "[]");
        const genres = JSON.parse(htmlSelect(html, "a[href*='genres='], a[href*='/genre/'], div.genres a") || "[]");
        const authors = JSON.parse(htmlSelect(html, "a[href*='/author/'], a[href*='/artist/']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: covers.length > 0 ? pickImgSrc(covers[0]) : null,
            author: authors.length > 0 ? authors[0].text.trim() : null,
            status: null,
            summary: descs.map(d => (d.text || "").trim()).filter(Boolean).slice(0, 3).join("\n"),
            genres: Array.from(new Set(genres.map(g => (g.text || "").trim()).filter(t => t.length > 1 && t.length < 32)))
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let links = JSON.parse(htmlSelect(html, "a[href*='chapter'], div.chapter-list a, ul.chapter-list a, div.chapters a") || "[]");
        if (links.length === 0) {
            html = webViewGet(url);
            links = JSON.parse(htmlSelect(html, "a[href*='chapter'], div.chapter-list a, ul.chapter-list a, div.chapters a") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href || seen[href] || href.includes("?cm_id=") || href.includes("avatar") || href.includes("logo")) continue;
            seen[href] = true;
            const title = (el.text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "Comix",
                uploadedAt: null
            });
        }
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, JSON.stringify({ "Referer": BASE + "/" }));
        let imgs = JSON.parse(htmlSelect(html, "div.read-container img, div.chapter-images img, main img, .reading-content img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = JSON.parse(htmlSelect(html, "div.read-container img, div.chapter-images img, main img, .reading-content img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs.src || img.attrs["data-src"]);
            if (!src || src.includes("logo") || src.includes("avatar") || src.includes("cover")) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
