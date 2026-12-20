
    const BASE = "https://mangabuddy.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Doujinshi", "Drama", "Ecchi",
                "Fantasy", "Harem", "Historical", "Horror", "Isekai", "Josei",
                "Martial Arts", "Mature", "Mecha", "Mystery", "Psychological",
                "Romance", "Sci-Fi", "Seinen", "Shoujo", "Shounen",
                "Slice of Life", "Smut", "Sports", "Supernatural", "Thriller",
                "Tragedy", "Yaoi", "Yuri"
            ],
            themes: [
                "Academy", "Demons", "Magic", "Monsters", "Murim",
                "Office Workers", "Regression", "Reincarnation", "School Life",
                "System", "Time Travel", "Tower/Dungeon"
            ],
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

    function getPopular(page) {
        const main = fetchAndParse(`${BASE}/status/all?sort=views&page=${page}`);
        if (main !== "[]") return main;
        const top = fetchAndParse(`${BASE}/top/week?page=${page}`);
        if (top !== "[]") return top;
        return fetchAndParse(`${BASE}/popular?page=${page}`);
    }
    function getLatest(page) {
        const main = fetchAndParse(`${BASE}/status/all?sort=updated_at&page=${page}`);
        if (main !== "[]") return main;
        const alt = fetchAndParse(`${BASE}/latest-updates?page=${page}`);
        if (alt !== "[]") return alt;
        return fetchAndParse(`${BASE}/latest?page=${page}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            const slug = f.genres[0].toLowerCase().replace(/\s+/g, "-");
            return fetchAndParse(`${BASE}/genres/${slug}?page=${page}`);
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            const themeSlug = f.themes[0].toLowerCase().replace(/\s+/g, "-");
            return fetchAndParse(`${BASE}/themes/${themeSlug}?page=${page}`);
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
        const url = absUrl(mangaId);
        const xhrHeaders = JSON.stringify({ "Referer": url, "X-Requested-With": "XMLHttpRequest" });
        const slug = url.replace(BASE, "").replace(/^\/+|\/+$/g, "").split("/")[0];
        let html = "";
        let rows = [];

        // Fetch manga detail page first to extract numeric bookId (required by many MangaBuddy titles)
        const detailHtml = httpGet(url, HEADERS);
        const bookIdMatch = (detailHtml || "").match(/var\s+bookId\s*=\s*['"]?(\d+)['"]?/i)
            || (detailHtml || "").match(/book_id\s*[:=]\s*['"]?(\d+)['"]?/i);
        const apiKey = bookIdMatch ? bookIdMatch[1] : slug;

        if (apiKey) {
            html = httpGet(`${BASE}/api/manga/${apiKey}/chapters?source=detail`, xhrHeaders);
            rows = JSON.parse(htmlSelect(html, "li, a[href*='/chapter']") || "[]");
        }
        if (rows.length === 0 && slug && apiKey !== slug) {
            html = httpGet(`${BASE}/api/manga/${slug}/chapters?source=detail`, xhrHeaders);
            rows = JSON.parse(htmlSelect(html, "li, a[href*='/chapter']") || "[]");
        }
        if (rows.length === 0 && detailHtml) {
            html = detailHtml;
            rows = JSON.parse(htmlSelect(html, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a") || "[]");
        }
        if (rows.length === 0) {
            html = webViewGet(url);
            rows = JSON.parse(htmlSelect(html, "ul#chapter-list li, div.chapter-list li, ul#chapter-list a, div.chapter-list a") || "[]");
        }
        const seen = {};
        const chapters = [];
        for (const el of rows) {
            const links = (el.attrs && el.attrs.href) ? [el] : JSON.parse(htmlSelect(el.html, "a") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href] || !href.includes("chapter")) continue;
            seen[href] = true;
            const title = (links[0].text || "").trim() || "Chapter";
            const m = title.match(/(\d+(?:\.\d+)?)/) || href.match(/chapter[\/-](\d+(?:\.\d+)?)/i);
            const times = JSON.parse(htmlSelect(el.html, "time, span.chapter-update, span.time") || "[]");
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 0,
                scanlator: "MangaBuddy",
                uploadedAt: times.length > 0 ? (times[0].text || "").trim() : null
            });
        }
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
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
