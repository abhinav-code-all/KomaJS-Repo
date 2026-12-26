
    const BASE = "https://nhentai.xxx";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [],
            themes: [],
            tags: [
                "ahegao",
                "ai generated",
                "anal",
                "anal intercourse",
                "anthology",
                "bald",
                "bbm",
                "bbw",
                "beauty mark",
                "big areolae",
                "big ass",
                "big breasts",
                "big penis",
                "bikini",
                "blackmail",
                "blindfold",
                "blowjob",
                "bodystocking",
                "bondage",
                "bukkake",
                "bunny girl",
                "catgirl",
                "cheating",
                "collar",
                "condom",
                "crossdressing",
                "cunnilingus",
                "dark skin",
                "defloration",
                "demon girl",
                "dilf",
                "double penetration",
                "drugs",
                "elf",
                "exhibitionism",
                "fairy",
                "females only",
                "femdom",
                "filming",
                "fingering",
                "footjob",
                "full censorship",
                "full color",
                "futanari",
                "gag",
                "garter belt",
                "gender bender",
                "glasses",
                "glory hole",
                "gloves",
                "gothic lolita",
                "group",
                "gyaru",
                "hairy",
                "handjob",
                "harem",
                "horns",
                "huge breasts",
                "impregnation",
                "incest",
                "kemonomimi",
                "kimono",
                "kissing",
                "lactation",
                "lingerie",
                "maid",
                "males only",
                "masturbation",
                "mermaid",
                "milf",
                "mind break",
                "mind control",
                "mosaic censorship",
                "mother",
                "multi-work series",
                "muscle",
                "nakadashi",
                "netorare",
                "no penetration",
                "pantyhose",
                "paizuri",
                "piercing",
                "ponytail",
                "pregnant",
                "prostitution",
                "rough translation",
                "saliva",
                "schoolboy uniform",
                "schoolgirl uniform",
                "sex toys",
                "sister",
                "sleeping",
                "slime girl",
                "small breasts",
                "sole female",
                "sole male",
                "squirting",
                "stockings",
                "stomach deformation",
                "story arc",
                "sweating",
                "swimsuit",
                "tail",
                "tankoubon",
                "tanlines",
                "teacher",
                "tentacles",
                "tights",
                "tomgirl",
                "transparent clothing",
                "twintails",
                "uncensored",
                "unusual pupils",
                "urination",
                "very long hair",
                "virginity",
                "whip",
                "x-ray",
                "yaoi",
                "yuri",
                "ffm threesome",
                "mmf threesome"
            ],
            types: ["All", "Doujinshi", "Manga", "Artist CG", "Game CG", "Image Set"],
            statuses: ["Any", "Completed"],
            sorts: ["Popular", "Latest"],
            languages: ["English", "Japanese", "Chinese", "Korean", "Translated", "All"],
            popularWindows: ["All-Time", "Today", "Week"],
            isDoujinshiSource: true,
            supportsExcludeTags: true,
            supportsTagAutocomplete: true,
            supportsArtistAutocomplete: true,
            supportsGroupAutocomplete: true
        });
    }

    function absUrl(u) {
        if (!u) return null;
        if (u.startsWith("http")) return u;
        return u.startsWith("/") ? BASE + u : BASE + "/" + u;
    }

    function stripTagCount(raw) {
        return String(raw == null ? "" : raw)
            .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
            .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
            .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
            .trim();
    }

    function toList(value) {
        if (Array.isArray(value)) return value.map(v => String(v == null ? "" : v).trim()).filter(Boolean);
        if (typeof value === "string") return value.split(",").map(v => v.trim()).filter(Boolean);
        return [];
    }

    function parseTagCount(raw) {
        const s = String(raw == null ? "" : raw).trim().replace(/,/g, "");
        const m = s.match(/^([\d.]+)\s*([kKmM]?)$/);
        if (!m) return null;
        let n = parseFloat(m[1]);
        if (isNaN(n)) return null;
        const suffix = m[2].toLowerCase();
        if (suffix === "k") n *= 1000;
        else if (suffix === "m") n *= 1000000;
        return Math.round(n);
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
        if (lang && lang !== "All") parts.push(`language:"${lang.toLowerCase()}"`);
        if (Array.isArray(f.types)) {
            for (const t of f.types) {
                if (!t || t === "All") continue;
                if (t.startsWith("Exclude:")) parts.push(`-category:"${t.slice(8).toLowerCase()}"`);
                else parts.push(`category:"${t.toLowerCase()}"`);
            }
        }
        for (const raw of toList(f.tags)) {
            const negated = raw.startsWith("-");
            const s = raw.replace(/^-+/, "").trim();
            if (!s) continue;
            const clause = s.includes(":") ? s : `tag:"${s.toLowerCase()}"`;
            parts.push(negated ? `-${clause}` : clause);
        }
        for (const raw of toList(f.excludeTags)) {
            const s = raw.trim().replace(/^-+/, "");
            if (s) parts.push(s.includes(":") ? `-${s}` : `-tag:"${s.toLowerCase()}"`);
        }
        for (const raw of toList(f.artist)) {
            const s = raw.trim().toLowerCase().replace(/^"|"$/g, "");
            if (s) parts.push(`artist:"${s}"`);
        }
        for (const raw of toList(f.group)) {
            const s = raw.trim().toLowerCase().replace(/^"|"$/g, "");
            if (s) parts.push(`group:"${s}"`);
        }
        for (const raw of toList(f.genres)) {
            const s = raw.trim().toLowerCase();
            if (s) parts.push(`tag:"${s}"`);
        }
        for (const raw of toList(f.themes)) {
            const s = raw.trim().toLowerCase();
            if (s) parts.push(`tag:"${s}"`);
        }
        for (const raw of toList(f.excludedGenres)) {
            const s = raw.trim().toLowerCase();
            if (s) parts.push(`-tag:"${s}"`);
        }
        for (const raw of toList(f.excludedThemes)) {
            const s = raw.trim().toLowerCase();
            if (s) parts.push(`-tag:"${s}"`);
        }
        for (const raw of toList(f.parodies)) {
            const name = raw.trim().toLowerCase().replace(/"/g, '\\"');
            if (name) parts.push(`parody:"${name}"`);
        }
        for (const raw of toList(f.excludedParodies)) {
            const name = raw.trim().toLowerCase().replace(/"/g, '\\"');
            if (name) parts.push(`-parody:"${name}"`);
        }
        return parts.join(" ").trim() || "english";
    }

    function fetchTagDirectory(page) {
        const url = `${BASE}/parodies/popular/?page=${page || 1}`;
        let html = httpGet(url, HEADERS);
        let cards = JSON.parse(htmlSelect(html, "div.tags_box div.thumb, div.tags_thumbs div.thumb") || "[]");
        if (cards.length === 0) {
            html = webViewGet(url);
            cards = JSON.parse(htmlSelect(html, "div.tags_box div.thumb, div.tags_thumbs div.thumb") || "[]");
        }
        const entries = [];
        for (const card of cards) {
            const caps = JSON.parse(htmlSelect(card.html, "div.caption") || "[]");
            const counts = JSON.parse(htmlSelect(card.html, "span.c_num, span.tag_count") || "[]");
            const name = stripTagCount(caps.length > 0 ? caps[0].text : "");
            if (!name) continue;
            const count = counts.length > 0 ? parseTagCount(counts[0].text) : null;
            entries.push({ name: name, count: count });
            if (count !== null && count <= 10) break;
        }
        return JSON.stringify(entries);
    }

    function getPopular(page) { return fetchCards(`${BASE}/search/?q=english&sort=popular&page=${page}`); }
    function getLatest(page) { return fetchCards(`${BASE}/search/?q=english&sort=date&page=${page}`); }

    function mapSort(f) {
        const sort = String((f && f.sort) || "Popular").trim().toLowerCase();
        if (sort === "latest") return "date";
        const win = String((f && f.popularWindow) || "All-Time").trim().toLowerCase();
        if (win === "today") return "popular-today";
        if (win === "week") return "popular-week";
        if (win === "month") return "popular-month";
        return "popular";
    }

    function getFiltered(filtersJSON, page) {
        const f = JSON.parse(filtersJSON || "{}");
        const q = buildQuery("", f);
        // nhentai.xxx v2 API: Popular uses "popular", Latest uses "date"
        const sort = mapSort(f);
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}&sort=${sort}&page=${page}`);
    }

    function search(query, page, filtersJSON) {
        const f = JSON.parse(filtersJSON || "{}");
        const q = buildQuery(query, f);
        const sortParam = f.sort === "Latest" ? "" : "&sort=popular";
        return fetchCards(`${BASE}/search/?q=${encodeURIComponent(q)}${sortParam}&page=${page}`);
    }

    function extractParodies(html) {
        const out = [];
        const sections = JSON.parse(htmlSelect(html, "li.tags, li.parodies") || "[]");
        for (const sec of sections) {
            const labels = JSON.parse(htmlSelect(sec.html, "span.text") || "[]");
            if (!labels.some(l => /^parodies$/i.test((l.text || "").trim()))) continue;
            const nameEls = JSON.parse(htmlSelect(sec.html, "span.tag_name") || "[]");
            for (const n of nameEls) {
                const name = stripTagCount(n.text || "").split("|")[0].trim();
                if (name) out.push(name);
            }
        }
        if (out.length === 0) {
            const anchors = JSON.parse(htmlSelect(html, "a[href*='/parody/']") || "[]");
            for (const a of anchors) {
                const nameEls = JSON.parse(htmlSelect(a.html || "", "span.tag_name") || "[]");
                const name = stripTagCount(nameEls.length > 0 ? nameEls[0].text : a.text).split("|")[0].trim();
                if (name) out.push(name);
            }
        }
        return Array.from(new Set(out));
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
        const tagEls = JSON.parse(htmlSelect(html, "a[href*='/tag/'] span.tag_name, a[href*='/tag/']") || "[]");
        const artistEls = JSON.parse(htmlSelect(html, "a[href*='/artist/'] span.tag_name, a[href*='/artist/']") || "[]");
        const groupEls = JSON.parse(htmlSelect(html, "a[href*='/group/'] span.tag_name, a[href*='/group/']") || "[]");
        const cleanTag = el => stripTagCount(el && el.text).split("|")[0].trim();
        const uniqueClean = els => Array.from(new Set(els.map(cleanTag).filter(Boolean)));
        const tags = uniqueClean(tagEls);
        const artists = uniqueClean(artistEls);
        const groups = uniqueClean(groupEls);
        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? titles[0].text.trim() : "Gallery",
            coverURL: covers.length > 0 ? pickRealSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            status: "completed",
            summary: "",
            genres: tags,
            tags: tags,
            parodies: extractParodies(html)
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
        const sel = "div.gallery_thumb img, a.thumb_img img, div.g_thumb img, div.thumbs img, img.lazyload";
        let html = httpGet(url, HEADERS);
        let thumbs = JSON.parse(htmlSelect(html, sel) || "[]");
        if (thumbs.length === 0) {
            html = webViewGet(url);
            thumbs = JSON.parse(htmlSelect(html, sel) || "[]");
        }
        const pages = [];
        const seen = {};
        let idx = 0;
        for (const img of thumbs) {
            const raw = pickRealSrc(img);
            if (!raw || raw.includes("cover") || raw.includes("thumb.")) continue;
            // Convert thumbnail host (t1.nhentai.xxx -> i1.nhentai.xxx) and suffix (1t.jpg -> 1.jpg)
            let full = raw
                .replace(/\/\/t(\d*)\.nhentai\.xxx\//i, "//i$1.nhentai.xxx/")
                .replace(/t\.(jpg|png|webp|jpeg)$/i, ".$1");
            if (seen[full]) continue;
            seen[full] = true;
            pages.push({ index: idx++, imageURL: full, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
