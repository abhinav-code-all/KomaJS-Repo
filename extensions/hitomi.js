// @id org.hitomi.en
// @name Hitomi
// @version 1.1.2
// @language en
// @baseURL https://hitomi.la
// @iconURL https://hitomi.la/favicon.ico
// @nsfw true
    const BASE = "https://hitomi.la";
    const LTN = "https://ltn.gold-usergeneratedcontent.net";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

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

    function safeJSON(text, fallback) {
        if (!text || text.trim().length === 0) return fallback;
        try { return JSON.parse(text); } catch (e) { return fallback; }
    }

    function parseGalleryBlock(html, gid) {
        if (!html) return null;
        const titles = safeJSON(htmlSelect(html, "h1 a, h1"), []);
        const imgs = safeJSON(htmlSelect(html, "div.dj-img1 img, img"), []);
        let cover = null;
        if (imgs.length > 0 && imgs[0].attrs) {
            let src = imgs[0].attrs["data-src"] || imgs[0].attrs.src || "";
            if (src.startsWith("//")) src = "https:" + src;
            if (src) cover = src;
        }
        const title = titles.length > 0 ? titles[0].text.trim() : `Gallery #${gid}`;
        return {
            id: String(gid),
            title: title,
            coverURL: cover,
            status: "completed"
        };
    }

    function parseListing(url) {
        const html = webViewGet(url, 10, "div.gallery-content > div");
        if (!html) return "[]";
        const cards = safeJSON(htmlSelect(html, "div.gallery-content > div"), []);
        const items = [];
        const seen = {};
        for (const c of cards) {
            const links = safeJSON(htmlSelect(c.html, "a[href*='.html']"), []);
            if (links.length === 0) continue;
            const href = (links[0].attrs && links[0].attrs.href) || "";
            const m = href.match(/-(\d+)\.html/);
            const gid = m ? m[1] : href;
            if (seen[gid]) continue;
            seen[gid] = true;
            const g = parseGalleryBlock(c.html, gid);
            if (g) items.push(g);
        }
        return JSON.stringify(items);
    }

    function getPopular(page) { 
        return parseListing(`${BASE}/popular-english.html?page=${page}`);
    }
    function getLatest(page) { 
        return parseListing(`${BASE}/index-english.html?page=${page}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        const lang = (f.language || "English").toLowerCase();
        const langSlug = lang === "all" ? "all" : lang;
        // Return distinct results based on sort
        if (f.sort === "Latest") return parseListing(`${BASE}/index-${langSlug}.html?page=${page}`);
        return parseListing(`${BASE}/popular-${langSlug}.html?page=${page}`);
    }

    function search(query, page) {
        return parseListing(`${BASE}/search.html?${encodeURIComponent(query)}&page=${page}`);
    }

    function getMangaDetails(id) {
        const gid = String(id).replace(/[^0-9]/g, "");
        const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
        const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        const info = safeJSON(jsonText, null);
        if (!info) {
            return JSON.stringify({ id: gid, title: `Gallery #${gid}`, coverURL: null, author: null, status: "completed", summary: "", genres: [] });
        }
        const tags = (info.tags || []).map(t => (t.tag || "").trim()).filter(Boolean);
        const artists = (info.artists || []).map(a => (a.artist || "").trim()).filter(Boolean);
        const groups = (info.groups || []).map(g => (g.group || "").trim()).filter(Boolean);
        const metaParts = [];
        if (info.type) metaParts.push(`Type: ${info.type}`);
        if (Array.isArray(info.files)) metaParts.push(`${info.files.length} pages`);
        if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
        if (info.date) metaParts.push(String(info.date).split(" ")[0]);
        return JSON.stringify({
            id: gid,
            title: info.title || info.japanese_title || `Gallery #${gid}`,
            coverURL: null,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            status: "completed",
            summary: metaParts.join(" • "),
            genres: tags,
            tags: tags
        });
    }

    function getChapters(mangaId) {
        const gid = String(mangaId).replace(/[^0-9]/g, "");
        const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
        const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        const info = safeJSON(jsonText, null);
        const uploadedAt = info && info.date ? String(info.date).split(" ")[0] : null;
        const groupName = info && Array.isArray(info.groups) && info.groups[0] ? info.groups[0].group : null;
        return JSON.stringify([{
            id: gid,
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: groupName ? `Group: ${groupName}` : "Hitomi",
            uploadedAt: uploadedAt
        }]);
    }

    function loadGG() {
        const js = httpGet(`${LTN}/gg.js`, HEADERS);
        if (!js) return null;
        const bMatch = js.match(/b:\s*'([^']+)'/);
        const bVal = bMatch ? bMatch[1] : "";
        const oMatch = js.match(/var\s+o\s*=\s*(\d+)/);
        let defaultO = oMatch ? parseInt(oMatch[1], 10) : 0;
        const altOMatch = js.match(/o\s*=\s*(\d+)\s*;\s*break;/);
        const matchO = altOMatch ? parseInt(altOMatch[1], 10) : 1;
        const caseSet = {};
        const re = /case\s+(\d+)\s*:/g;
        let m;
        while ((m = re.exec(js)) !== null) {
            caseSet[parseInt(m[1], 10)] = true;
        }
        return {
            b: bVal,
            m: function(g) { return caseSet[g] ? matchO : defaultO; },
            s: function(h) {
                const sm = /(..)(.)$/.exec(h);
                return sm ? String(parseInt(sm[2] + sm[1], 16)) : "0";
            }
        };
    }

    function getPages(chapterId) {
        const gid = String(chapterId).replace(/[^0-9]/g, "");
        // Primary: resolve direct gold-usergeneratedcontent.net URLs via galleries/{id}.js + gg.js
        const raw = httpGet(`${LTN}/galleries/${gid}.js`, HEADERS);
        const jsonText = raw.replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        const info = safeJSON(jsonText, null);
        const gg = loadGG();
        if (info && Array.isArray(info.files) && info.files.length > 0 && gg) {
            const pages = [];
            for (let i = 0; i < info.files.length; i++) {
                const f = info.files[i];
                if (!f || !f.hash) continue;
                const hash = String(f.hash);
                const ext = f.haswebp ? "webp" : ((f.name && f.name.split(".").pop()) || "jpg");
                const subMatch = hash.match(/([0-9a-f]{2})([0-9a-f])$/i);
                const g = subMatch ? parseInt(subMatch[2] + subMatch[1], 16) : 0;
                const sub = "w" + (1 + gg.m(g));
                const path = gg.b + gg.s(hash) + "/" + hash + "." + ext;
                pages.push({
                    index: pages.length,
                    imageURL: `https://${sub}.gold-usergeneratedcontent.net/${path}`,
                    headers: { "Referer": BASE + "/" }
                });
            }
            if (pages.length > 0) return JSON.stringify(pages);
        }
        // Fallback: WebView reader DOM
        const html = webViewGet(`${BASE}/reader/${gid}.html`, 10);
        const imgs = safeJSON(htmlSelect(html, "div#comicImages img, img.lillie"), []);
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            let src = (img.attrs && (img.attrs["data-src"] || img.attrs.src)) || "";
            if (src.startsWith("//")) src = "https:" + src;
            if (!src || src.startsWith("data:")) continue;
            pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
