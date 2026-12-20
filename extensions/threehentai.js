// @id org.threehentai.en
// @name 3Hentai
// @version 1.0.1
// @language en
// @baseURL https://3hentai.net
// @iconURL https://3hentai.net/favicon.ico
// @nsfw true
    const BASE = "https://3hentai.net";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Big Breasts", "Milf", "Incest", "Full Color", "Uncensored", "Schoolgirl Uniform", "Stockings", "Nakadashi", "Anal", "Blowjob", "Harem", "Romance", "Yuri", "Yaoi", "Netorare", "Femdom", "Bondage"],
            themes: ["Isekai", "Fantasy", "Elf", "Demons", "Monster Girl", "Maid", "Cosplay", "Office Workers"],
            types: ["All", "Doujinshi", "Manga", "Artist CG", "Image Set"],
            statuses: ["Any", "Completed"],
            sorts: ["Popular", "Latest"],
            languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
            popularWindows: ["All-Time", "Today", "Week"],
            isDoujinshiSource: true
        });
    }

    function absUrl(u) {
        if (!u) return null;
        if (u.startsWith("http")) return u;
        return u.startsWith("/") ? BASE + u : BASE + "/" + u;
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const c = [img.attrs["data-src"], img.attrs["data-original"], img.attrs.src];
        for (const x of c) {
            if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
        }
        return null;
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = JSON.parse(htmlSelect(html, "a[href*='/d/']") || "[]");
        const seen = {};
        const items = [];
        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            const m = rawHref.match(/\\/d\\/(\\d+)/);
            if (!m) continue;
            const id = `${BASE}/d/${m[1]}`;
            if (seen[id]) continue;
            const imgs = JSON.parse(htmlSelect(el.html, "img") || "[]");
            if (imgs.length === 0) continue;
            const cover = pickSrc(imgs[0]);
            const title = (imgs[0].attrs.alt || el.attrs.title || el.text || `Gallery #${m[1]}`).trim();
            if (!title) continue;
            seen[id] = true;
            items.push({ id: id, title: title, coverURL: cover, status: "completed" });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url);
            parsed = parseCards(html);
        }
        return parsed;
    }

    function buildQuery(baseQuery, filters) {
        const parts = [];
        if (baseQuery && baseQuery.trim()) parts.push(baseQuery.trim());
        const f = filters || {};
        const lang = f.language || "English";
        if (lang && lang !== "All") parts.push(`language:${lang.toLowerCase()}`);
        if (Array.isArray(f.genres)) {
            for (const g of f.genres) parts.push(`tag:"${g.toLowerCase()}"`);
        }
        if (Array.isArray(f.themes)) {
            for (const t of f.themes) parts.push(`tag:"${t.toLowerCase()}"`);
        }
        if (f.tags && f.tags.trim()) {
            for (const tok of f.tags.split(",")) {
                const s = tok.trim();
                if (s) parts.push(s.includes(":") ? s : `tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.excludeTags && f.excludeTags.trim()) {
            for (const tok of f.excludeTags.split(",")) {
                const s = tok.trim().replace(/^-+/, "");
                if (s) parts.push(s.includes(":") ? `-${s}` : `-tag:"${s.toLowerCase()}"`);
            }
        }
        if (f.artist && f.artist.trim()) parts.push(`artist:"${f.artist.trim().toLowerCase()}"`);
        if (f.group && f.group.trim()) parts.push(`group:"${f.group.trim().toLowerCase()}"`);
        return parts.join(" ").trim() || "language:english";
    }

    function mapSort(f) {
        if (f && f.sort === "Latest") return "recent";
        if (f && f.popularWindow === "Today") return "popular-24h";
        if (f && f.popularWindow === "Week") return "popular-7d";
        return "popular";
    }

    function getPopular(page) { return fetchCards(`${BASE}/search?q=${encodeURIComponent("language:english")}&sort=popular&page=${page}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search?q=${encodeURIComponent("language:english")}&sort=recent&page=${page}`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        return fetchCards(`${BASE}/search?q=${encodeURIComponent(buildQuery("", f))}&sort=${mapSort(f)}&page=${page}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        return fetchCards(`${BASE}/search?q=${encodeURIComponent(buildQuery(query, f))}&sort=${mapSort(f)}&page=${page}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "h1, div#main-info h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, div#main-info h1") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div#main-cover img, div.cover img") || "[]");
        const artists = JSON.parse(htmlSelect(html, "a[href*='/artists/'], a[href*='/artist/']") || "[]");
        const tags = JSON.parse(htmlSelect(html, "a[href*='/tags/'] span.name, a[href*='/tags/']") || "[]");
        const times = JSON.parse(htmlSelect(html, "time") || "[]");
        const uploaded = times.length > 0 ? (times[0].attrs.datetime || times[0].text || "") : "";
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Doujinshi",
            coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0].text.trim() : null,
            status: "completed",
            summary: uploaded ? `Uploaded: ${uploaded}` : "",
            genres: Array.from(new Set(tags.map(t => t.text.trim()).filter(t => t.length > 1 && t.length < 30)))
        });
    }

    function getChapters(mangaId) {
        return JSON.stringify([{
            id: absUrl(mangaId),
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: "3Hentai",
            uploadedAt: null
        }]);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let thumbs = JSON.parse(htmlSelect(html, "div.doujin-col img, a[href*='/d/'] img, div.thumbs img") || "[]");
        if (thumbs.length === 0) {
            html = webViewGet(url);
            thumbs = JSON.parse(htmlSelect(html, "div.doujin-col img, a[href*='/d/'] img, div.thumbs img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of thumbs) {
            const raw = pickSrc(img);
            if (!raw) continue;
            const full = raw.replace(/t\\.(jpg|png|webp)$/i, ".$1");
            pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }