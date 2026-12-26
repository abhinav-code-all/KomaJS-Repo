// @id org.hitomi.en
// @name Hitomi
// @version 1.2.1
// @language en
// @baseURL https://hitomi.la
// @iconURL https://hitomi.la/favicon.ico
// @nsfw true
    const BASE = "https://hitomi.la";
    const LTN = "https://ltn.gold-usergeneratedcontent.net";
    const TN = "https://tn.gold-usergeneratedcontent.net";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json,text/html" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [],
            themes: [],
            parodies: [
                "original",
                "arknights",
                "azur lane",
                "bleach",
                "blue archive",
                "chainsaw man",
                "dandadan",
                "demon slayer",
                "dragon ball z",
                "evangelion",
                "fate grand order",
                "final fantasy vii",
                "frieren",
                "genshin impact",
                "granblue fantasy",
                "hololive",
                "honkai star rail",
                "idolmaster cinderella girls",
                "jujutsu kaisen",
                "kantai collection",
                "love live",
                "my hero academia",
                "naruto",
                "nikke",
                "one piece",
                "overwatch",
                "persona 5",
                "pokemon",
                "re zero",
                "spy x family",
                "street fighter",
                "sword art online",
                "touhou project",
                "zenless zone zero"
            ],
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
            languages: ["English", "Japanese", "Chinese", "Korean", "All"],
            popularWindows: ["All-Time", "Month", "Week", "Today"],
            isDoujinshiSource: true,
            supportsExcludeTags: true,
            supportsTagAutocomplete: true,
            supportsArtistAutocomplete: true,
            supportsGroupAutocomplete: true,
            supportsParodyAutocomplete: true
        });
    }

    function safeJSON(text, fallback) {
        if (!text || text.trim().length === 0) return fallback;
        try { return JSON.parse(text); } catch (e) { return fallback; }
    }

    function parseGalleryInfo(raw) {
        const jsonText = String(raw || "").replace(/^var\s+galleryinfo\s*=\s*/, "").replace(/;\s*$/, "");
        return safeJSON(jsonText, null);
    }

    function coverURLFromHash(hash) {
        if (!hash || String(hash).length < 4) return null;
        const h = String(hash);
        return `${TN}/webpbigtn/${h.slice(-1)}/${h.slice(-3, -1)}/${h}.webp`;
    }

    function languageSlug(value) {
        const v = String(value || "English").toLowerCase();
        if (v === "all" || v === "japanese" || v === "chinese" || v === "korean") return v;
        return "english";
    }

    function popularKey(value) {
        const v = String(value || "").toLowerCase();
        if (v === "today" || v === "week" || v === "month") return v;
        return "year";
    }

    function typeSlug(value) {
        const map = {
            "doujinshi": "doujinshi",
            "manga": "manga",
            "artist cg": "artistcg",
            "game cg": "gamecg",
            "image set": "imageset",
            "anime": "anime"
        };
        return map[String(value || "").toLowerCase()] || "";
    }

    function parseListField(value) {
        if (Array.isArray(value)) {
            return value.map(v => String(v || "").trim()).filter(Boolean);
        }
        if (typeof value === "string") {
            return value.split(",").map(v => v.trim()).filter(Boolean);
        }
        return [];
    }

    function searchToken(value) {
        return String(value || "").trim().toLowerCase().replace(/\s+/g, "_");
    }

    function nozomiExists(path) {
        const meta = safeJSON(httpGetWithMeta(`${LTN}${path}`, JSON.stringify({ "Range": "bytes=0-3", "Referer": BASE + "/" })), null);
        return !!meta && (meta.statusCode === 200 || meta.statusCode === 206);
    }

    const TAG_SLUG_CACHE = {};

    function resolveTagSlug(tag, lang, sort, win) {
        const raw = String(tag || "").trim().toLowerCase();
        if (!raw) return "";
        if (raw.startsWith("female:") || raw.startsWith("male:")) return raw;
        const popular = String(sort || "").toLowerCase() === "popular";
        const cacheKey = `${raw}|${lang}|${popular ? win : "date"}`;
        const cached = TAG_SLUG_CACHE[cacheKey];
        if (cached) return cached;
        const candidates = [raw, "female:" + raw, "male:" + raw];
        const prefixes = ["/n/tag", "/tag"];
        let found = raw;
        outer: for (const candidate of candidates) {
            const encoded = encodeURIComponent(candidate);
            for (const prefix of prefixes) {
                const path = popular
                    ? `${prefix}/popular/${win}/${encoded}-${lang}.nozomi`
                    : `${prefix}/${encoded}-${lang}.nozomi`;
                if (nozomiExists(path)) {
                    found = candidate;
                    break outer;
                }
            }
        }
        TAG_SLUG_CACHE[cacheKey] = found;
        return found;
    }

    function filteredListingURL(filters, page) {
        const f = filters && typeof filters === "object" ? filters : {};
        const p = Math.max(1, parseInt(page, 10) || 1);
        const lang = languageSlug(f.language);
        const popular = String(f.sort || "Popular").toLowerCase() !== "latest";
        const win = popularKey(f.popularWindow);
        const paging = `?page=${p}`;

        const parodies = parseListField(f.parodies);
        const artist = String(f.artist || "").trim();
        const group = String(f.group || "").trim();
        const types = parseListField(f.types).map(typeSlug).filter(Boolean);
        const tags = parseListField(f.tags);
        const excludeTags = parseListField(f.excludeTags);

        const totalFacets =
            parodies.length +
            (artist ? 1 : 0) +
            (group ? 1 : 0) +
            types.length +
            tags.length;

        // Multi-facet or exclude-tag queries route through Hitomi's search.html (hash pagination)
        if (totalFacets > 1 || excludeTags.length > 0) {
            const terms = [];
            for (const parody of parodies) {
                terms.push(`series:${searchToken(parody)}`);
            }
            if (artist) terms.push(`artist:${searchToken(artist)}`);
            if (group) terms.push(`group:${searchToken(group)}`);
            for (const t of types) {
                terms.push(`type:${searchToken(t)}`);
            }
            for (const tag of tags) {
                const resolved = resolveTagSlug(tag, lang, "Latest", win);
                terms.push(searchToken(resolved));
            }
            for (const ex of excludeTags) {
                const resolved = resolveTagSlug(ex, lang, "Latest", win);
                terms.push(`-${searchToken(resolved)}`);
            }
            if (lang && lang !== "all") {
                terms.push(`language:${lang}`);
            }
            const hash = p > 1 ? `#${p}` : "";
            return `${BASE}/search.html?${encodeURIComponent(terms.join(" "))}${hash}`;
        }

        // Single-facet or unfiltered queries use direct Hitomi listing URLs (?page=N)
        let area = "";
        let facet = "";
        if (parodies.length === 1) { area = "series"; facet = parodies[0]; }
        else if (artist) { area = "artist"; facet = artist; }
        else if (group) { area = "group"; facet = group; }
        else if (types.length === 1) { area = "type"; facet = types[0]; }
        else if (tags.length === 1) {
            area = "tag";
            facet = resolveTagSlug(tags[0], lang, popular ? "Popular" : "Latest", win);
        }

        if (!area) {
            return popular
                ? `${BASE}/popular/${win}-${lang}.html${paging}`
                : `${BASE}/index-${lang}.html${paging}`;
        }
        const encodedFacet = encodeURIComponent(facet);
        if (popular) return `${BASE}/${area}/popular/${win}/${encodedFacet}-${lang}.html${paging}`;
        return `${BASE}/${area}/${encodedFacet}-${lang}.html${paging}`;
    }

    function normalizeImgSrc(src) {
        let s = String(src || "").trim();
        if (!s || s.startsWith("data:")) return null;
        if (s.includes(",")) s = s.split(",")[0].trim().split(/\s+/)[0];
        if (s.startsWith("//")) s = "https:" + s;
        return s || null;
    }

    function parseGalleryBlock(html, gid) {
        if (!html) return null;
        const titles = safeJSON(htmlSelect(html, "h1 a, h1"), []);
        const imgs = safeJSON(htmlSelect(html, "div.dj-img1 img, picture img, img"), []);
        let cover = null;
        if (imgs.length > 0 && imgs[0].attrs) {
            cover = normalizeImgSrc(imgs[0].attrs["data-src"] || imgs[0].attrs.src);
        }
        if (!cover) {
            const sources = safeJSON(htmlSelect(html, "div.dj-img1 source, picture source"), []);
            if (sources.length > 0 && sources[0].attrs) {
                cover = normalizeImgSrc(sources[0].attrs["data-srcset"] || sources[0].attrs.srcset);
            }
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
        const html = webViewGet(url, 15, "div.gallery-content > div");
        if (!html) return "[]";
        const cards = safeJSON(htmlSelect(html, "div.gallery-content > div"), []);
        const items = [];
        const seen = {};
        for (const c of cards) {
            const links = safeJSON(htmlSelect(c.html, "a[href*='.html']"), []);
            if (links.length === 0) continue;
            const href = (links[0].attrs && links[0].attrs.href) || "";
            const m = href.match(/(?:-|\/)(\d+)\.html/);
            const gid = m ? m[1] : href;
            if (!gid || seen[gid]) continue;
            seen[gid] = true;
            const g = parseGalleryBlock(c.html, gid);
            if (g) items.push(g);
        }
        return JSON.stringify(items);
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return parseListing(`${BASE}/popular/year-english.html?page=${p}`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return parseListing(`${BASE}/index-english.html?page=${p}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        return parseListing(filteredListingURL(f, page));
    }

    function search(query, page) {
        const q = String(query || "").trim();
        if (!q) return "[]";
        const p = Math.max(1, parseInt(page, 10) || 1);
        const hash = p > 1 ? `#${p}` : "";
        return parseListing(`${BASE}/search.html?${encodeURIComponent(q)}${hash}`);
    }

    function getMangaDetails(id) {
        const gid = String(id).replace(/[^0-9]/g, "");
        const info = parseGalleryInfo(httpGet(`${LTN}/galleries/${gid}.js`, HEADERS));
        if (!info) {
            return JSON.stringify({ id: gid, title: `Gallery #${gid}`, coverURL: null, author: null, status: "completed", summary: "", genres: [], tags: [], parodies: [] });
        }
        const unique = arr => Array.from(new Set(arr));
        const tags = unique((info.tags || []).map(t => (t && t.tag || "").trim()).filter(Boolean));
        const artists = unique((info.artists || []).map(a => (a && a.artist || "").trim()).filter(Boolean));
        const groups = unique((info.groups || []).map(g => (g && g.group || "").trim()).filter(Boolean));
        const parodies = unique((info.parodys || []).map(p => (p && p.parody || "").trim()).filter(Boolean));
        const firstFile = Array.isArray(info.files) && info.files[0] ? info.files[0] : null;
        const metaParts = [];
        if (info.type) metaParts.push(`Type: ${info.type}`);
        if (Array.isArray(info.files)) metaParts.push(`${info.files.length} pages`);
        if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
        if (info.date) metaParts.push(String(info.date).split(" ")[0]);
        return JSON.stringify({
            id: gid,
            title: info.title || info.japanese_title || `Gallery #${gid}`,
            coverURL: coverURLFromHash(firstFile && firstFile.hash),
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            parodies: parodies,
            status: "completed",
            summary: metaParts.join(" • "),
            genres: tags,
            tags: tags
        });
    }

    function getChapters(mangaId) {
        const gid = String(mangaId).replace(/[^0-9]/g, "");
        const info = parseGalleryInfo(httpGet(`${LTN}/galleries/${gid}.js`, HEADERS));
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
        const info = parseGalleryInfo(httpGet(`${LTN}/galleries/${gid}.js`, HEADERS));
        const gg = loadGG();
        if (info && Array.isArray(info.files) && info.files.length > 0 && gg) {
            const pages = [];
            for (let i = 0; i < info.files.length; i++) {
                const f = info.files[i];
                if (!f || !f.hash) continue;
                const hash = String(f.hash);
                const subMatch = hash.match(/([0-9a-f]{2})([0-9a-f])$/i);
                const g = subMatch ? parseInt(subMatch[2] + subMatch[1], 16) : 0;
                const sub = "w" + (1 + gg.m(g));
                // Live Hitomi serves page images as .webp (jpg/avif return 404)
                const imageURL = `https://${sub}.gold-usergeneratedcontent.net/${gg.b}${gg.s(hash)}/${hash}.webp`;
                pages.push({
                    index: pages.length,
                    imageURL: imageURL,
                    headers: { "Referer": BASE + "/" }
                });
            }
            if (pages.length > 0) return JSON.stringify(pages);
        }
        // Fallback: WebView reader DOM (single-page fallback if gg.js/galleries API is unreachable)
        const html = webViewGet(`${BASE}/reader/${gid}.html`, 12, "img.lillie");
        const imgs = safeJSON(htmlSelect(html, "div#comicImages img, img.lillie"), []);
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = normalizeImgSrc(img.attrs && (img.attrs["data-src"] || img.attrs.src));
            if (!src) continue;
            pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
