// @id org.mangabuddy.en
// @name MangaBuddy
// @version 1.0.0
// @language en
// @baseURL https://mangabuddy.com
// @iconURL https://mangabuddy.com/favicon.ico
// @nsfw false
    const BASE = "https://mangabuddy.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror", "Isekai", "Martial Arts", "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life", "Sports", "Supernatural", "Ecchi", "Harem"],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated"]
        });
    }

    function absUrl(u) {
        if (!u) return null;
        if (u.startsWith("http")) return u;
        return u.startsWith("/") ? BASE + u : BASE + "/" + u;
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const blocked = ["/auth/", "/genres/", "/popular", "/latest", "/search", "/history", "/bookmark", "/home", "/top-", "/status/"];
        const cards = JSON.parse(htmlSelect(html, "div.book-item, div.latest-item, div.comic-item, div.item") || "[]");
        for (const c of cards) {
            const links = JSON.parse(htmlSelect(c.html, "div.title a, h3 a, a") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href] || blocked.some(b => href.includes(b))) continue;
            const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
            const title = (links[0].attrs.title || links[0].text || (imgs[0] && imgs[0].attrs.alt) || "").trim();
            if (!title) continue;
            const cover = imgs.length > 0 ? absUrl(imgs[0].attrs["data-src"] || imgs[0].attrs.src) : null;
            seen[href] = true;
            items.push({ id: href, title: title, coverURL: cover, status: null });
        }
        if (items.length === 0) {
            // Fallback for Comizy/MangaBuddy updated template using root-level /<slug> links
            const allLinks = JSON.parse(htmlSelect(html, "a[href^='/']") || "[]");
            for (const el of allLinks) {
                const rawHref = (el.attrs && el.attrs.href) || "";
                if (!rawHref || rawHref === "/" || rawHref.includes("/chapter")) continue;
                if (blocked.some(b => rawHref.startsWith(b))) continue;
                if (!/^\/[a-zA-Z0-9\-_]+\/?$/.test(rawHref)) continue;
                const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
                if (imgs.length === 0) continue;
                const href = absUrl(rawHref);
                if (seen[href]) continue;
                const title = (el.attrs.title || imgs[0].attrs.alt || el.text || "").trim();
                if (!title) continue;
                const cover = absUrl(imgs[0].attrs["data-src"] || imgs[0].attrs.src);
                seen[href] = true;
                items.push({ id: href, title: title, coverURL: cover, status: null });
            }
        }
        return JSON.stringify(items);
    }

    function fetchAndParse(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url);
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) { return fetchAndParse(`${BASE}/popular?page=${page}`); }
    function getLatest(page) { return fetchAndParse(`${BASE}/latest?page=${page}`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
            return fetchAndParse(`${BASE}/genres/${slug}?page=${page}`);
        }
        return f.sort === "Latest" ? getLatest(page) : getPopular(page);
    }

    function search(query, page) {
        return fetchAndParse(`${BASE}/search?q=${encodeURIComponent(query)}&page=${page}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "div.name.box h1, h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "div.name.box h1, h1") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div.img-cover img") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.section-body.summary p, p.content") || "[]");
        const genreEls = JSON.parse(htmlSelect(html, "div.meta-data a[href*='/genres/']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Manga",
            coverURL: covers.length > 0 ? absUrl(covers[0].attrs["data-src"] || covers[0].attrs.src) : null,
            author: null,
            status: null,
            summary: descs.map(d => d.text.trim()).join("\n"),
            genres: genreEls.map(g => g.text.trim()).filter(Boolean)
        });
    }

    function getChapters(mangaId) {
        const html = httpGet(absUrl(mangaId), HEADERS);
        const links = JSON.parse(htmlSelect(html, "ul#chapter-list a, div.chapter-list a") || "[]");
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            const title = (el.text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "MangaBuddy",
                uploadedAt: null
            });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        let html = httpGet(absUrl(chapterId), HEADERS);
        let imgs = JSON.parse(htmlSelect(html, "div#chapter-images img, div.chapter-image img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(absUrl(chapterId));
            imgs = JSON.parse(htmlSelect(html, "div#chapter-images img, div.chapter-image img") || "[]");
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
