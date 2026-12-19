// @id org.comix.en
// @name Comix
// @version 2.1.1
// @language en
// @baseURL https://comix.li
// @iconURL https://comix.li/favicon.ico
// @nsfw false
    const BASES = ["https://comix.li", "https://comix.name"];

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror", "Isekai", "Martial Arts", "Mystery", "Romance", "Sci-Fi", "Slice of Life", "Sports", "Supernatural"],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"]
        });
    }

    function fetchWithFallback(path) {
        for (const b of BASES) {
            const html = httpGet(b + path, JSON.stringify({ "Referer": b + "/" }));
            if (html && html.length > 400 && parseCards(html) !== "[]") return html;
        }
        return webViewGet(BASES[0] + path);
    }

    function absUrl(u) {
        if (!u) return null;
        if (u.startsWith("http")) return u;
        return u.startsWith("/") ? BASES[0] + u : BASES[0] + "/" + u;
    }

    function parseCards(html) {
        if (!html) return "[]";
        const items = [];
        const seen = {};
        const imgLinks = JSON.parse(htmlSelect(html, "a[href*='/title/'], div.comic-item a") || "[]");
        const coverByHref = {};
        const titleByHref = {};
        for (const el of imgLinks) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            if (!rawHref || rawHref.includes("?review=") || rawHref.includes("?cm_id=") || rawHref.includes("-chapter-")) continue;
            const cleanHref = absUrl(rawHref.split("?")[0]);
            if (!cleanHref) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            if (imgs.length > 0) {
                const rawSrc = imgs[0].attrs["data-src"] || imgs[0].attrs.src || "";
                if (rawSrc && !rawSrc.startsWith("data:") && !rawSrc.includes("avatar")) {
                    coverByHref[cleanHref] = absUrl(rawSrc);
                }
            }
            const candidate = (el.text || el.attrs.title || (imgs[0] && imgs[0].attrs.alt) || "")
                .replace(/^Image\s+\d+:\s*/i, "")
                .trim();
            if (candidate && candidate.length > 1 && !titleByHref[cleanHref]) {
                titleByHref[cleanHref] = candidate;
            }
        }
        for (const href of Object.keys(coverByHref)) {
            if (seen[href]) continue;
            const title = titleByHref[href] || "";
            if (!title) continue;
            seen[href] = true;
            items.push({ id: href, title: title, coverURL: coverByHref[href], status: null });
        }
        return JSON.stringify(items);
    }

    function getPopular(page) { return parseCards(fetchWithFallback(`/browse?sort=views_7d:desc&page=${page}`)); }
    function getLatest(page) { 
        // Force the latest sort param specifically
        return parseCards(fetchWithFallback(`/browse?sort=updated_at:desc&page=${page}`)); 
    }
    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const sortMap = { "Popular": "views_7d:desc", "Latest": "updated_at:desc", "Top Rated": "rated_avg:desc", "A-Z": "title:asc" };
        let path = `/browse?sort=${sortMap[f.sort] || "views_7d:desc"}&page=${page}`;
        if (f.status && f.status !== "Any") path += `&status=${f.status.toLowerCase()}`;
        return parseCards(fetchWithFallback(path));
    }
    function search(query, page) { return parseCards(fetchWithFallback(`/browse?keyword=${encodeURIComponent(query)}&page=${page}`)); }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, JSON.stringify({ "Referer": BASES[0] + "/" }));
        let titles = JSON.parse(htmlSelect(html, "h1, div.comic-title") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, div.comic-title") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "img[src*='/images/covers/'], div.comic-cover img") || "[]");
        const descs = JSON.parse(htmlSelect(html, "div.description, p.synopsis, div.prose") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Comic",
            coverURL: covers.length > 0 ? absUrl(covers[0].attrs.src) : null,
            author: null,
            status: null,
            summary: descs.length > 0 ? descs[0].text.trim() : "",
            genres: []
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        let html = httpGet(url, JSON.stringify({ "Referer": BASES[0] + "/" }));
        let links = JSON.parse(htmlSelect(html, "a[href*='chapter'], div.chapter-list a") || "[]");
        if (links.length === 0) {
            html = webViewGet(url);
            links = JSON.parse(htmlSelect(html, "a[href*='chapter'], div.chapter-list a") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href || seen[href] || href.includes("?cm_id=")) continue;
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
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, JSON.stringify({ "Referer": BASES[0] + "/" }));
        let imgs = JSON.parse(htmlSelect(html, "div.read-container img, div.chapter-images img, main img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = JSON.parse(htmlSelect(html, "div.read-container img, div.chapter-images img, main img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs.src || img.attrs["data-src"]);
            if (!src || src.includes("logo") || src.includes("avatar")) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASES[0] + "/" } });
        }
        return JSON.stringify(pages);
    }