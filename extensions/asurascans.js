
    const BASE = "https://asurascans.com";
    const BLOCKED_GENRES = ["bookmark", "follow", "share", "discord", "reddit", "weekly", "monthly", "all", "resources", "search", "login", "register", "home", "series", "comics", "novels", "ebooks", "guilds"];

    function getFilterSchema() {
        return JSON.stringify({
            genres: [
                "Action", "Adventure", "Comedy", "Drama", "Fantasy", "Horror",
                "Mystery", "Psychological", "Romance", "Sci-Fi", "Slice of Life",
                "Sports", "Supernatural", "Thriller", "Martial Arts", "Murim",
                "Isekai", "Reincarnation", "Regression", "System", "Tower/Dungeon",
                "Academy", "Magic", "Monsters", "Demons", "Villainess", "Ecchi",
                "Harem", "Yuri", "Yaoi", "Tragedy", "Office Workers"
            ],
            themes: [
                "Isekai", "Murim", "Regression", "Reincarnation", "System",
                "Tower/Dungeon", "Academy", "Magic", "Monsters", "Demons",
                "Time Travel", "Office Workers", "Sports", "Tragedy", "Yuri",
                "Yaoi", "Ecchi", "Harem", "Psychological", "Mystery",
                "Adventure", "Horror", "Slice of Life", "Romance", "Sci-Fi",
                "Supernatural", "Thriller", "Martial Arts", "Comedy", "Drama",
                "Action", "Adventure", "Fantasy"
            ],
            types: ["All", "Manhwa", "Manga", "Manhua", "Comic"],
            statuses: ["Any", "Ongoing", "Completed", "Hiatus"],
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
            // Skip rating badges and numeric-only titles
            let title = (el.attrs && el.attrs.title) || "";
            if (!title || /^[0-9.]+$/.test(title) || title.toLowerCase().includes("rating") || title.toLowerCase().includes("review")) {
                title = "";
            }
            if (!title) {
                const spans = JSON.parse(htmlSelect(el.html, "h3, h4, span.font-bold, span.text-sm.font-bold, h2, div.title") || "[]");
                for (const sp of spans) {
                    const t = (sp.text || "").trim();
                    // Filter out numeric values, rating badges, and chapter labels
                    if (t && t.length > 1 && !t.toLowerCase().includes("chapter") && !/^[0-9.]+$/.test(t) && !/^\d+\.\d+$/.test(t)) {
                        title = t;
                        break;
                    }
                }
            }
            if (!title) title = (imgs[0].attrs && imgs[0].attrs.alt) || "";
            title = (title || "").trim();
            if (!title || /^[0-9.]+$/.test(title)) continue;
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

    function getPopular(page) {
        if (page === 1) {
            const ranked = fetchAndParseCards(`${BASE}/series-ranking`);
            if (ranked !== "[]") return ranked;
        }
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${page}&order=popular`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${page}&order=popular`);
    }
    function getLatest(page) {
        const browse = fetchAndParseCards(`${BASE}/browse/comics?page=${page}&order=update`);
        if (browse !== "[]") return browse;
        return fetchAndParseCards(`${BASE}/series?page=${page}&order=update`);
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const orderMap = { "Popular": "popular", "Latest": "update", "Top Rated": "rating", "A-Z": "title" };
        let url = `${BASE}/browse/comics?page=${page}&order=${orderMap[f.sort] || "popular"}`;
        if (f.status && f.status !== "Any") url += `&status=${f.status.toLowerCase()}`;
        if (Array.isArray(f.genres) && f.genres.length > 0) {
            url += `&genres=${encodeURIComponent(f.genres.map(g => g.toLowerCase()).join(","))}`;
        }
        if (Array.isArray(f.themes) && f.themes.length > 0) {
            url += `&themes=${encodeURIComponent(f.themes.map(t => t.toLowerCase()).join(","))}`;
        }
        return fetchAndParseCards(url);
    }

    function search(query, page) { return fetchAndParseCards(`${BASE}/browse/comics?page=${page}&name=${encodeURIComponent(query)}`); }

    function getMangaDetails(id) {
        const url = absUrl(id.replace("asuracomic.net", "asurascans.com"));
        const hdrs = JSON.stringify({ "Referer": BASE + "/" });
        let html = httpGet(url, hdrs);
        // Try multiple title selectors, prioritizing actual title elements over rating badges
        let titles = JSON.parse(htmlSelect(html, "div.title h1, h1, h1.title, h2, span.title, div.series-title h1, h1.manga-title") || "[]");
        // Filter out numeric-only titles and rating badges
        const ratingPattern = /^[0-9]+\.?[0-9]*$/;
        for (let i = 0; i < titles.length; i++) {
            const t = titles[i].text ? titles[i].text.trim() : "";
            if (t && t.length > 1 && !ratingPattern.test(t) && !t.toLowerCase().includes("rating") && !t.toLowerCase().includes("review") && !t.toLowerCase().includes("chapter")) {
                titles[i].text = t;
            } else {
                titles.splice(i, 1);
                i--;
            }
        }
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "div.title h1, h1, h1.title, h2, span.title, div.series-title h1, h1.manga-title") || "[]");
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
        // Asura hydrates the full chapter list client-side; SSR often includes only First + Latest preview links
        if (links.length <= 5) {
            const wvHtml = webViewGet(url);
            const wvLinks = JSON.parse(htmlSelect(wvHtml, "a[href*='/chapter/'], a[href*='/chapter-'], li a[href*='chapter']") || "[]");
            if (wvLinks.length > links.length) {
                html = wvHtml;
                links = wvLinks;
            }
        }
        const byNum = {};
        const fallback = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            if (slug && !href.includes(slug)) continue;
            const rawText = (el.text || "").trim();
            const dateMatch = rawText.match(/(\d+\s+(?:min|minute|hour|day|week|month|year)s?\s+ago|last\s+week|yesterday|today|(?:Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\s+\d{1,2},?\s+\d{4})/i);
            const cleanedText = rawText.replace(dateMatch ? dateMatch[0] : "", "").trim();
            // Prefer chapter number from URL path (/chapter/48) over link text
            const urlNum = href.match(/\/chapter[\/-](\d+(?:\.\d+)?)/i);
            const textNum = cleanedText.match(/Chapter\s*(\d+(?:\.\d+)?)|(\d+(?:\.\d+)?)/i);
            const num = urlNum ? parseFloat(urlNum[1]) : (textNum ? parseFloat(textNum[1] || textNum[2]) : NaN);
            const title = (!cleanedText || cleanedText.toLowerCase() === "first chapter" || cleanedText.toLowerCase() === "latest chapter")
                ? (isNaN(num) ? "Chapter" : `Chapter ${num}`)
                : cleanedText;
            const entry = {
                id: href,
                title: title,
                chapterNumber: isNaN(num) ? 0 : num,
                scanlator: "Asura Scans",
                uploadedAt: dateMatch ? dateMatch[0] : null
            };
            if (!isNaN(num)) {
                const key = String(num);
                const prev = byNum[key];
                if (!prev || (!prev.uploadedAt && entry.uploadedAt)) {
                    byNum[key] = entry;
                }
            } else {
                fallback.push(entry);
            }
        }
        const chapters = Object.values(byNum).concat(fallback);
        chapters.sort((a, b) => b.chapterNumber - a.chapterNumber);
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
