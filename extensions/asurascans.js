// @id org.asurascans.en
// @name Asura Scans
// @version 1.4.1
// @language en
// @baseURL https://asurascans.com
// @iconURL https://asurascans.com/favicon.ico
// @nsfw false
    const BASE = "https://asurascans.com";
    const BLOCKED_GENRES = ["bookmark", "follow", "share", "discord", "reddit", "weekly", "monthly", "all", "resources", "search", "login", "register", "home", "series", "comics", "novels", "ebooks", "guilds"];

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Action", "Adventure", "Comedy", "Drama", "Fantasy", "Martial Arts", "Mystery", "Romance", "Sci-Fi", "Supernatural"],
            themes: ["Isekai", "Murim", "Regression", "Reincarnation", "System", "Tower/Dungeon", "Academy", "Magic", "Monsters", "Demons"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"]
        });
    }

    function absUrl(u) {
        if (!u) return null;
        if (u.startsWith("http")) return u;
        return u.startsWith("/") ? BASE + u : BASE + "/" + u;
    }

    function isSeriesHref(href) {
        if (!href) return false;
        const path = href.replace(BASE, "").replace("https://asuracomic.net", "").split("?")[0];
        return (/^\/series\/[a-zA-Z0-9\-_]+\/?$/.test(path) || /^\/comics\/[a-zA-Z0-9\-_]+\/?$/.test(path))
            && !path.includes("/chapter");
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/series/'], a[href*='/comics/']") || "[]");
        const seen = {};
        const items = [];
        for (const el of links) {
            const href = el.attrs && el.attrs.href;
            if (!isSeriesHref(href)) continue;
            const id = absUrl(href.split("?")[0]);
            if (seen[id]) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            if (imgs.length === 0) continue;
            const rawCover = imgs[0].attrs && (imgs[0].attrs.src || imgs[0].attrs["data-src"]);
            if (!rawCover || rawCover.startsWith("data:") || rawCover.includes("logo")) continue;
            const cover = absUrl(rawCover);
            let title = (el.attrs && el.attrs.title) || "";
            if (!title) {
                const spans = JSON.parse(htmlSelect(el.html, "h3, h4, span.font-bold, span.text-sm.font-bold, h2, div.title") || "[]");
                for (const sp of spans) {
                    const t = (sp.text || "").trim();
                    if (t && t.length > 1 && !t.toLowerCase().includes("chapter") && !/^[0-9.]+$/.test(t)) {
                        title = t;
                        break;
                    }
                }
            }
            if (!title) title = (imgs[0].attrs && imgs[0].attrs.alt) || "";
            title = (title || "").trim();
            if (!title) continue;
            seen[id] = true;
            items.push({ id: id, title: title, coverURL: cover, status: null });
        }
        return JSON.stringify(items);
    }

    function fetchAndParseCards(url) {
        const hdrs = JSON.stringify({ "Referer": BASE + "/", "Accept": "text/html,application/xhtml+xml" });
        let html = httpGet(url, hdrs);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url);
            parsed = parseCards(html);
        }
        return parsed;
    }

    function getPopular(page) { return fetchAndParseCards(`${BASE}/browse/comics?page=${page}&order=popular`); }
    function getLatest(page) { return fetchAndParseCards(`${BASE}/browse/comics?page=${page}&order=update`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating", "A-Z": "title" };
        let url = `${BASE}/browse/comics?page=${page}&order=${orderMap[f.sort] || "popular"}`;
        if (f.status && f.status !== "Any") url += `&status=${f.status.toLowerCase()}`;
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            url += `&genres=${encodeURIComponent(f.genres.map(g => g.toLowerCase()).join(","))}`;
        }
        return fetchAndParseCards(url);
    }

    function search(query, page) { return fetchAndParseCards(`${BASE}/browse/comics?page=${page}&name=${encodeURIComponent(query)}`); }

    function getMangaDetails(id) {
        const url = absUrl(id.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        let titles = JSON.parse(htmlSelect(html, "h1, span.text-xl.font-bold, h2.title, div.series-title") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, span.text-xl.font-bold, h2.title, div.series-title") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "img[src*='covers'], img[alt*='poster'], main img, div.cover img") || "[]");
        let coverURL = null;
        for (const img of covers) {
            const s = (img.attrs && (img.attrs.src || img.attrs["data-src"])) || "";
            if (!s || s.startsWith("data:") || s.includes("logo")) continue;
            coverURL = absUrl(s);
            break;
        }
        const descs = JSON.parse(htmlSelect(html, "span.font-medium.text-sm.text-\\[\\#A2A2A2\\], div.prose p, main p, div.description, p.summary") || "[]");
        const genreEls = JSON.parse(htmlSelect(html, "a[href*='genres='], a[href*='/browse?'], button[class*='bg-\\[#343434\\]'], div.genres a, a[href*='/genres/']") || "[]");
        const genres = genreEls
            .map(g => (g.text || "").trim())
            .filter(t => t.length > 1 && t.length < 24 && !BLOCKED_GENRES.includes(t.toLowerCase()));

        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Series",
            coverURL: coverURL,
            author: null,
            status: null,
            summary: descs.map(d => d.text.trim()).filter(Boolean).slice(0, 3).join("\n"),
            genres: Array.from(new Set(genres))
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        const slugMatch = url.match(/\/(?:series|comics)\/([^\/?#]+)/);
        const slug = slugMatch ? slugMatch[1] : "";
        let html = httpGet(url, hdrs);
        let links = JSON.parse(htmlSelect(html, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']") || "[]");
        if (links.length === 0) {
            html = webViewGet(url);
            links = JSON.parse(htmlSelect(html, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href || seen[href]) continue;
            if (slug && !href.includes(slug)) continue;
            seen[href] = true;
            const rawText = (el.text || "").trim();
            const dateMatch = rawText.match(/(\d+\s+(?:min|minute|hour|day|week|month|year)s?\s+ago|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i);
            const title = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim() || "Chapter";
            const m = title.match(/Chapter\s*(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)/i);
            const num = m ? parseFloat(m[1] || m[2]) : 0;
            chapters.push({
                id: href,
                title: title,
                chapterNumber: num,
                scanlator: "Asura Scans",
                uploadedAt: dateMatch ? dateMatch[0] : null
            });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        let imgs = JSON.parse(htmlSelect(html, "img[src*='asura-images/chapters'], img[alt*='chapter page'], main img[src*='cdn'], div.reader-area img, div#reader img") || "[]");
        if (imgs.length === 0) {
            html = webViewGet(url);
            imgs = JSON.parse(htmlSelect(html, "img[src*='asura-images/chapters'], img[alt*='chapter page'], main img[src*='cdn'], div.reader-area img, div#reader img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = img.attrs && (img.attrs.src || img.attrs["data-src"]);
            if (!src || src.startsWith("data:") || src.includes("logo") || src.includes("avatar") || src.includes("cover")) continue;
            pages.push({ index: idx++, imageURL: absUrl(src), headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }