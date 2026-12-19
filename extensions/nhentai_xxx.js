// @id org.nhentaixxx.en
// @name nhentai.xxx
// @version 1.0.0
// @language en
// @baseURL https://nhentai.xxx
// @iconURL https://nhentai.xxx/favicon.ico
// @nsfw true
    const BASE = "https://nhentai.xxx";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: ["Big Breasts", "Sole Female", "Sole Male", "Full Color", "Uncensored", "Milf", "Stockings", "Nakadashi", "Schoolgirl Uniform", "Anal", "Blowjob", "Ahegao", "Netorare", "Yuri", "Yaoi", "Incest", "Mind Break", "Paizuri", "Femdom", "Bondage"],
            themes: ["Isekai", "Fantasy", "Monster Girl", "Demon", "Elf", "Academy", "Office Workers", "Cosplay", "Maid"],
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

    function pickRealSrc(img) {
        if (!img || !img.attrs) return null;
        const c = [img.attrs["data-src"], img.attrs["data-original"], img.attrs.src];
        for (const x of c) {
            if (x && !x.startsWith("data:") && x.trim().length > 0) return absUrl(x.trim());
        }
        return null;
    }

    function parseCards(html) {
        if (!html) return "[]";
        const cards = JSON.parse(htmlSelect(html, "div.gallery_item, div.gallery") || "[]");
        const seen = {};
        const items = [];
        for (const c of cards) {
            const links = JSON.parse(htmlSelect(c.html, "a[href*='/g/']") || "[]");
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href || seen[href]) continue;
            const imgs = JSON.parse(htmlSelect(c.html, "img") || "[]");
            const caps = JSON.parse(htmlSelect(c.html, "div.caption") || "[]");
            const title = (caps.length > 0 ? caps[0].text : (imgs[0] && imgs[0].attrs.alt) || "").trim();
            if (!title) continue;
            const cover = imgs.length > 0 ? pickRealSrc(imgs[0]) : null;
            seen[href] = true;
            items.push({ id: href, title: title, coverURL: cover, status: "completed" });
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
        if (lang && lang !== "All") parts.push(lang.toLowerCase());
        if (f.tags && f.tags.trim()) parts.push(f.tags.trim());
        if (f.artist && f.artist.trim()) parts.push(f.artist.trim());
        if (f.group && f.group.trim()) parts.push(f.group.trim());
        if (Array.isArray(f.genres)) {
            for (const g of f.genres) parts.push(g.toLowerCase());
        }
        return parts.join(" ").trim() || "english";
    }

    function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${page}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&page=${page}`); }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const q = buildQuery("", f);
        const sortParam = f.sort === "Latest" ? "" : "&sort=popular";
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}${sortParam}&page=${page}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        const q = buildQuery(query, f);
        const sortParam = f.sort === "Latest" ? "" : "&sort=popular";
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}${sortParam}&page=${page}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = JSON.parse(htmlSelect(html, "h1, div.info h1") || "[]");
        if (titles.length === 0) {
            html = webViewGet(url);
            titles = JSON.parse(htmlSelect(html, "h1, div.info h1") || "[]");
        }
        const covers = JSON.parse(htmlSelect(html, "div.cover img, div.left_cover img") || "[]");
        const tags = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.tag_name, a[href*='/tag/']") || "[]");
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
            coverURL: covers.length > 0 ? pickRealSrc(covers[0]) : null,
            author: null,
            status: "completed",
            summary: "",
            genres: Array.from(new Set(tags.map(t => t.text.trim()).filter(Boolean)))
        });
    }

    function getChapters(mangaId) {
        return JSON.stringify([{
            id: absUrl(mangaId),
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: "nhentai.xxx",
            uploadedAt: null
        }]);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);
        let thumbs = JSON.parse(htmlSelect(html, "div.gallery_thumb img, a.thumb_img img") || "[]");
        if (thumbs.length === 0) {
            html = webViewGet(url);
            thumbs = JSON.parse(htmlSelect(html, "div.gallery_thumb img, a.thumb_img img") || "[]");
        }
        const pages = [];
        let idx = 0;
        for (const img of thumbs) {
            const raw = pickRealSrc(img);
            if (!raw) continue;
            // Convert thumbnail URL to full page URL when possible
            const full = raw.replace(/t\.(jpg|png|webp)$/i, ".$1");
            pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
