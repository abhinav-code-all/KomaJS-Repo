// @id org.nhentai.en
// @name NHentai
// @version 1.4.6
// @language en
// @baseURL https://nhentai.net
// @iconURL https://nhentai.net/favicon.ico
// @nsfw true
    const BASE = "https://nhentai.net";
    const API = "https://nhentai.net/api/v2";
    const API_HEADERS = JSON.stringify({ "Referer": BASE + "/", "Accept": "application/json" });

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
            parodies: [
                "original",
                "touhou project",
                "kantai collection",
                "fate grand order",
                "the idolmaster",
                "blue archive",
                "granblue fantasy",
                "genshin impact",
                "pokemon",
                "azur lane",
                "hololive",
                "neon genesis evangelion",
                "love live",
                "girls und panzer",
                "one piece",
                "sailor moon",
                "mahou shoujo lyrical nanoha",
                "fate stay night",
                "arknights",
                "naruto",
                "sword art online",
                "to love-ru",
                "my hero academia",
                "nijisanji",
                "street fighter",
                "princess connect",
                "puella magi madoka magica",
                "zenless zone zero",
                "touken ranbu",
                "king of fighters",
                "yu-gi-oh",
                "vocaloid",
                "code geass",
                "final fantasy vii",
                "bleach",
                "k-on",
                "love live sunshine",
                "cardcaptor sakura",
                "honkai star rail",
                "dragon ball z",
                "shingeki no kyojin",
                "kono subarashii sekai ni syukufuku o",
                "dead or alive",
                "the melancholy of haruhi suzumiya",
                "free",
                "kimetsu no yaiba",
                "toheart2",
                "girls frontline",
                "gochuumon wa usagi desu ka",
                "fate kaleid liner prisma illya",
                "bakemonogatari",
                "jujutsu kaisen",
                "goddess of victory nikke",
                "monster hunter",
                "ore no imouto ga konna ni kawaii wake ga nai",
                "bang dream",
                "ojamajo doremi",
                "detective conan",
                "dragon quest iii",
                "toaru kagaku no railgun",
                "haikyuu",
                "ragnarok online",
                "boku wa tomodachi ga sukunai",
                "danganronpa",
                "re zero kara hajimeru isekai seikatsu",
                "ensemble stars",
                "darkstalkers",
                "love live nijigasaki high school idol club",
                "queens blade",
                "voiceroid",
                "osomatsu-san",
                "samurai spirits",
                "ah my goddess",
                "ranma 12",
                "league of legends",
                "persona 4",
                "yu-gi-oh zexal",
                "smile precure",
                "sousou no frieren",
                "guilty gear",
                "persona 5",
                "kuroko no basuke",
                "infinite stratos",
                "sakura taisen",
                "senki zesshou symphogear",
                "mahou sensei negima",
                "gundam seed destiny",
                "the legend of zelda",
                "to heart",
                "kemono friends",
                "pretty cure",
                "toaru majutsu no index",
                "strike witches",
                "saki",
                "dragon ball",
                "tenchi muyo",
                "amagami",
                "kanon",
                "lucky star",
                "pripara"
            ],
            types: ["All", "Doujinshi", "Manga", "Misc"],
            sorts: ["Popular", "Latest"],
            languages: ["English", "Japanese", "Chinese", "Translated", "Textless", "All"],
            popularWindows: ["All-Time", "Today", "Week", "Month"],
            isDoujinshiSource: true,
            supportsExcludeTags: true,
            supportsTagAutocomplete: true,
            supportsArtistAutocomplete: true,
            supportsGroupAutocomplete: true,
            supportsParodyAutocomplete: true,
            supportsMinPagesFilter: true
        });
    }

    function safeJSON(text, fallback) {
        if (!text || String(text).trim().length === 0) return fallback;
        try { return JSON.parse(text); } catch (e) { return fallback; }
    }

    function normalizePage(page) {
        const parsed = parseInt(page, 10);
        return Math.max(1, Number.isFinite(parsed) ? parsed : 1);
    }

    function stripTagCount(raw) {
        return String(raw == null ? "" : raw)
            .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
            .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
            .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
            .trim();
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

    function toList(value) {
        if (Array.isArray(value)) return value.map(v => String(v == null ? "" : v).trim()).filter(Boolean);
        if (typeof value === "string") return value.split(",").map(v => v.trim()).filter(Boolean);
        return [];
    }

    function escapeQueryValue(raw) {
        return String(raw == null ? "" : raw).trim().toLowerCase().replace(/\\/g, "\\\\").replace(/"/g, '\\"');
    }

    function buildQuery(baseQuery, filters) {
        const parts = [];
        const f = filters || {};
        if (baseQuery && String(baseQuery).trim().length > 0) parts.push(String(baseQuery).trim());
        const lang = f.language == null ? "English" : String(f.language).trim();
        if (lang && lang.toLowerCase() !== "all") {
            parts.push(`language:${escapeQueryValue(lang)}`);
        }
        for (const rawType of toList(f.types)) {
            if (rawType.toLowerCase() === "all") continue;
            if (rawType.toLowerCase().startsWith("exclude:")) {
                const slug = escapeQueryValue(rawType.slice(8)).replace(/\s+/g, "-");
                if (slug) parts.push(`-category:${slug}`);
            } else {
                const slug = escapeQueryValue(rawType).replace(/\s+/g, "-");
                if (slug) parts.push(`category:${slug}`);
            }
        }
        for (const g of toList(f.genres)) parts.push(`tag:"${escapeQueryValue(g)}"`);
        for (const t of toList(f.themes)) parts.push(`tag:"${escapeQueryValue(t)}"`);
        for (const p of toList(f.parodies)) parts.push(`parody:"${escapeQueryValue(p)}"`);
        for (const g of toList(f.excludedGenres)) parts.push(`-tag:"${escapeQueryValue(g)}"`);
        for (const t of toList(f.excludedThemes)) parts.push(`-tag:"${escapeQueryValue(t)}"`);
        for (const p of toList(f.excludedParodies)) parts.push(`-parody:"${escapeQueryValue(p)}"`);
        const addRawToken = (raw, negated) => {
            const clean = String(raw || "").trim().replace(/^-+/, "").trim();
            if (!clean) return;
            const colon = clean.indexOf(":");
            if (colon > 0) {
                const prefix = clean.slice(0, colon).trim();
                let value = clean.slice(colon + 1).trim();
                const unquoted = value.replace(/^"|"$/g, "");
                if (!unquoted) return;
                if (/\s/.test(unquoted)) value = `"${escapeQueryValue(unquoted)}"`;
                parts.push(`${negated ? "-" : ""}${prefix}:${value}`);
            } else {
                parts.push(`${negated ? "-" : ""}tag:"${escapeQueryValue(clean)}"`);
            }
        };
        for (const raw of toList(f.tags)) {
            const s = raw.trim();
            if (!s) continue;
            addRawToken(s, s.startsWith("-"));
        }
        for (const raw of toList(f.excludeTags)) {
            addRawToken(raw, true);
        }
        for (const raw of toList(f.artist)) {
            const name = raw.trim().toLowerCase().replace(/^"|"$/g, "");
            if (name) parts.push(`artist:"${escapeQueryValue(name)}"`);
        }
        for (const raw of toList(f.group)) {
            const name = raw.trim().toLowerCase().replace(/^"|"$/g, "");
            if (name) parts.push(`group:"${escapeQueryValue(name)}"`);
        }
        const minPages = parseInt(f.minPages, 10);
        if (Number.isFinite(minPages) && minPages > 0) {
            parts.push(`pages:>=${minPages}`);
        }
        const uniqueParts = Array.from(new Set(parts));
        return uniqueParts.length > 0 ? uniqueParts.join(" ") : "*";
    }

    function mapSort(filters) {
        const f = filters || {};
        if (f.sort === "Latest") return "date";
        if (f.sort && f.sort !== "Popular") return "popular";
        const win = String(f.popularWindow || "All-Time").trim().toLowerCase();
        if (win === "today") return "popular-today";
        if (win === "week") return "popular-week";
        if (win === "month") return "popular-month";
        return "popular";
    }

    let CDN_CACHE = null;

    function pickValidServer(list, fallback) {
        if (Array.isArray(list)) {
            for (const server of list) {
                if (typeof server !== "string") continue;
                const trimmed = server.trim();
                const normalized = trimmed.startsWith("//") ? `https:${trimmed}` : trimmed;
                if (/^https:\/\/[a-z0-9.-]+(?::[0-9]+)?\/?$/i.test(normalized)) {
                    return normalized.replace(/\/+$/, "");
                }
            }
        }
        return fallback;
    }

    function getCDNConfig() {
        if (CDN_CACHE) return CDN_CACHE;
        const fallback = { imageBase: "https://i1.nhentai.net", thumbBase: "https://t1.nhentai.net" };
        const meta = safeJSON(httpGetWithMeta(`${API}/cdn`, API_HEADERS), {});
        if (meta.statusCode >= 200 && meta.statusCode < 300) {
            const cdn = safeJSON(meta.body || "", {});
            CDN_CACHE = {
                imageBase: pickValidServer(cdn.image_servers || cdn.images, fallback.imageBase),
                thumbBase: pickValidServer(cdn.thumb_servers || cdn.thumbs, fallback.thumbBase)
            };
            return CDN_CACHE;
        }
        return fallback;
    }

    function getCDNBase() {
        return getCDNConfig().imageBase;
    }

    function getThumbBase() {
        return getCDNConfig().thumbBase;
    }

    function normalizeThumbURL(raw) {
        const p = typeof raw === "string" ? raw.trim() : String((raw && raw.path) || "").trim();
        if (!p) return null;
        if (/^https?:\/\//i.test(p)) return p;
        if (p.startsWith("//")) return `https:${p}`;
        return `${getThumbBase()}/${p.replace(/^\/+/, "")}`;
    }

    function mapV2List(parsed) {
        const list = (parsed && Array.isArray(parsed.result)) ? parsed.result : [];
        return JSON.stringify(list.map(g => {
            let thumb = normalizeThumbURL(g && g.thumbnail);
            if (!thumb && g && g.media_id) {
                thumb = `${getThumbBase()}/galleries/${g.media_id}/thumb.jpg`;
            }
            const rawTitle = (g && (g.english_title || g.japanese_title)) || "";
            const title = String(rawTitle).trim() || `Gallery #${(g && g.id) || ""}`;
            const tags = Array.isArray(g && g.tags) ? Array.from(new Set(g.tags.map(tag => {
                const name = typeof tag === "string" ? tag : (tag && tag.name) || "";
                return stripTagCount(name);
            }).filter(Boolean))) : [];
            return {
                id: String((g && g.id != null) ? g.id : ""),
                title: title,
                coverURL: thumb,
                status: (g && g.num_pages) ? `${g.num_pages}p` : "completed",
                tags: tags,
                genres: tags
            };
        }).filter(m => m.id.length > 0));
    }

    function fetchTagDirectory(page) {
        const currentPage = normalizePage(page);
        const url = `${API}/tags/tag?sort=popular&page=${currentPage}&per_page=120`;
        const parsed = safeJSON(httpGet(url, API_HEADERS), {});
        const list = Array.isArray(parsed.result) ? parsed.result : [];
        const entries = [];
        for (const t of list) {
            const name = stripTagCount((t && t.name) || "");
            if (!name) continue;
            const rawCount = t && t.count;
            const count = typeof rawCount === "number" ? rawCount : parseTagCount(rawCount);
            if (count !== null && count <= 10) break;
            entries.push({ name: name, count: count });
        }
        return JSON.stringify(entries);
    }

    function suggestFilterOptions(kind, query) {
        const rawKind = String(kind || "").toLowerCase();
        const q = String(query || "").trim();
        if (!q) return "[]";
        const typeMap = {
            tag: "tag",
            genre: "tag",
            theme: "tag",
            artist: "artist",
            group: "group",
            parody: "parody",
            parodies: "parody"
        };
        const apiType = typeMap[rawKind];
        if (!apiType) return "[]";
        const body = JSON.stringify({ type: apiType, query: q, limit: 15 });
        const headers = JSON.stringify({ "Content-Type": "application/json", "Referer": BASE + "/", "Accept": "application/json" });
        const raw = httpPost(`${API}/tags/search`, body, headers);
        const list = safeJSON(raw, []);
        if (!Array.isArray(list)) return "[]";
        const outKind = rawKind === "parodies" ? "parody" : rawKind;
        const out = [];
        for (const t of list) {
            if (!t || !t.name) continue;
            const name = String(t.name).trim();
            if (!name) continue;
            const slug = String(t.slug || name.toLowerCase().replace(/[^a-z0-9]+/g, "-")).trim();
            const count = typeof t.count === "number" ? t.count : parseTagCount(t.count);
            out.push({
                id: `${slug}::${outKind}`,
                name: name,
                slug: slug,
                kind: outKind,
                count: count,
                isFuzzyMatch: false
            });
        }
        return JSON.stringify(out);
    }

    function getPopular(page) {
        const p = normalizePage(page);
        const url = `${API}/search?query=${encodeURIComponent("language:english")}&sort=popular&page=${p}`;
        return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
    }

    function getLatest(page) {
        const p = normalizePage(page);
        const url = `${API}/search?query=${encodeURIComponent("language:english")}&sort=date&page=${p}`;
        return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        const q = buildQuery("", f);
        const sort = mapSort(f);
        const p = normalizePage(page);
        const url = `${API}/search?query=${encodeURIComponent(q)}&sort=${encodeURIComponent(sort)}&page=${p}`;
        return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
    }

    function search(query, page, filtersJSON) {
        const f = safeJSON(filtersJSON, {});
        const q = buildQuery(query, f);
        const sort = mapSort(f);
        const p = normalizePage(page);
        const url = `${API}/search?query=${encodeURIComponent(q)}&sort=${encodeURIComponent(sort)}&page=${p}`;
        return mapV2List(safeJSON(httpGet(url, API_HEADERS), {}));
    }

    function extractEmbeddedGallery(html) {
        const text = String(html || "");
        const match = text.match(/<script[^>]*data-url="\/api\/v2\/galleries\/[^"]*"[^>]*>([\s\S]*?)<\/script>/i);
        if (!match) return null;
        const payload = safeJSON(match[1], null);
        if (!payload) return null;
        if (typeof payload.body === "string") {
            const body = safeJSON(payload.body, null);
            if (body && body.id) return body;
        }
        if (payload.id) return payload;
        return null;
    }

    function collectTagNames(tags, type) {
        return Array.from(new Set((Array.isArray(tags) ? tags : [])
            .filter(t => t && String(t.type || "").toLowerCase() === type)
            .map(t => stripTagCount((t && t.name) || ""))
            .filter(Boolean)));
    }

    function extractImageSource(el) {
        if (!el || !el.attrs) return "";
        const attrs = el.attrs;
        const candidates = [attrs["data-src"], attrs["data-srcset"], attrs["data-lazy-src"], attrs.srcset, attrs.src];
        for (const candidate of candidates) {
            if (!candidate) continue;
            const first = String(candidate).split(",")[0].trim().split(/\s+/)[0];
            if (first && !first.startsWith("data:")) return first;
        }
        return "";
    }

    function buildPagesFromGallery(g) {
        if (!g || !Array.isArray(g.pages) || g.pages.length === 0) return null;
        const cdnBase = getCDNBase();
        const pages = [];
        for (const p of g.pages) {
            const rawPath = typeof p === "string" ? p : (p && p.path) || "";
            const path = String(rawPath || "").trim();
            if (!path) continue;
            let url;
            if (/^https?:\/\//i.test(path)) url = path;
            else if (path.startsWith("//")) url = `https:${path}`;
            else url = `${cdnBase}/${path.replace(/^\/+/, "")}`;
            pages.push({ index: pages.length, imageURL: url, headers: { "Referer": BASE + "/" } });
        }
        return pages.length > 0 ? pages : null;
    }

    function getMangaDetails(id) {
        const gid = String(id == null ? "" : id).replace(/[^0-9]/g, "");
        let g = safeJSON(httpGet(`${API}/galleries/${gid}`, API_HEADERS), {});
        if (!g || (!g.id && !g.title && !g.english_title)) {
            // Fallback: HTML page embeds the API gallery payload even behind the 18+ age gate.
            const html = webViewGet(`${BASE}/g/${gid}/`);
            const embedded = extractEmbeddedGallery(html);
            if (embedded) {
                g = embedded;
            } else {
                const h1s = safeJSON(htmlSelect(html, "h1.title, h1") || "[]", []).filter(h => !/^are you 18/i.test(String((h && h.text) || "").trim()));
                const covers = safeJSON(htmlSelect(html, "div#cover img, img[data-src*='cover'], img[src*='cover'], picture source") || "[]", []);
                const tagEls = safeJSON(htmlSelect(html, "a[href*='/tag/'] span.name, a[href*='/tag/']") || "[]", []);
                const parodyEls = safeJSON(htmlSelect(html, "a[href*='/parody/'] span.name, a[href*='/parody/']") || "[]", []);
                const artistEls = safeJSON(htmlSelect(html, "a[href*='/artist/'] span.name, a[href*='/artist/']") || "[]", []);
                const groupEls = safeJSON(htmlSelect(html, "a[href*='/group/'] span.name, a[href*='/group/']") || "[]", []);
                const rawCover = covers.length > 0 ? extractImageSource(covers[0]) : "";
                const artists = Array.from(new Set(artistEls.map(a => stripTagCount(a.text)).filter(Boolean)));
                const groups = Array.from(new Set(groupEls.map(gr => stripTagCount(gr.text)).filter(Boolean)));
                const tags = Array.from(new Set(tagEls.map(t => stripTagCount(t.text)).filter(Boolean)));
                const parodies = Array.from(new Set(parodyEls.map(p => stripTagCount(p.text)).filter(Boolean)));
                const summaryParts = [];
                if (groups.length > 0) summaryParts.push(`Group: ${groups.join(", ")}`);
                return JSON.stringify({
                    id: gid || id,
                    title: h1s.length > 0 ? String(h1s[0].text || "").trim() : `Gallery #${gid}`,
                    coverURL: normalizeThumbURL(rawCover),
                    author: artists.length > 0 ? artists[0] : null,
                    artists: artists,
                    groups: groups,
                    status: "completed",
                    summary: summaryParts.join(" • "),
                    genres: tags,
                    tags: tags,
                    parodies: parodies
                });
            }
        }
        const tags = collectTagNames(g.tags, "tag");
        const parodies = collectTagNames(g.tags, "parody");
        const artists = collectTagNames(g.tags, "artist");
        const groups = collectTagNames(g.tags, "group");
        const thumb = normalizeThumbURL(g.thumbnail) || normalizeThumbURL(g.cover);
        let title = "";
        if (g.title && typeof g.title === "object") {
            title = g.title.english || g.title.pretty || g.title.japanese || "";
        } else if (typeof g.title === "string") {
            title = g.title;
        }
        if (!String(title || "").trim()) {
            title = g.english_title || g.japanese_title || `Gallery #${gid}`;
        }
        const metaParts = [];
        if (g.num_pages) metaParts.push(`${g.num_pages} pages`);
        if (groups.length > 0) metaParts.push(`Group: ${groups.join(", ")}`);
        if (g.num_favorites) metaParts.push(`♥ ${g.num_favorites}`);
        return JSON.stringify({
            id: String((g.id != null) ? g.id : (gid || id)),
            title: String(title).trim(),
            coverURL: thumb,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            status: "completed",
            summary: metaParts.join(" • "),
            genres: tags,
            tags: tags,
            parodies: parodies
        });
    }

    function getChapters(mangaId) {
        const gid = String(mangaId == null ? "" : mangaId).replace(/[^0-9]/g, "");
        let g = safeJSON(httpGet(`${API}/galleries/${gid}`, API_HEADERS), {});
        if (!g || !g.id) {
            const embedded = extractEmbeddedGallery(webViewGet(`${BASE}/g/${gid}/`));
            if (embedded) g = embedded;
        }
        let uploadedAt = null;
        if (typeof g.upload_date === "number" && Number.isFinite(g.upload_date)) {
            const d = new Date(g.upload_date * 1000);
            if (!isNaN(d.getTime())) uploadedAt = d.toISOString().split("T")[0];
        } else if (typeof g.upload_date === "string" && g.upload_date.trim().length > 0) {
            uploadedAt = g.upload_date.trim();
        }
        const tags = Array.isArray(g.tags) ? g.tags : [];
        const groupTag = tags.find(t => t && String(t.type || "").toLowerCase() === "group");
        return JSON.stringify([{
            id: gid || String(mangaId == null ? "" : mangaId),
            title: "Full Gallery",
            chapterNumber: 1,
            scanlator: (groupTag && groupTag.name) ? `Group: ${stripTagCount(groupTag.name)}` : "NHentai",
            uploadedAt: uploadedAt
        }]);
    }

    function getPages(chapterId) {
        const gid = String(chapterId == null ? "" : chapterId).replace(/[^0-9]/g, "");
        let g = safeJSON(httpGet(`${API}/galleries/${gid}`, API_HEADERS), {});
        let pages = buildPagesFromGallery(g);
        if (!pages) {
            const html = webViewGet(`${BASE}/g/${gid}/`);
            const embedded = extractEmbeddedGallery(html);
            if (embedded) {
                g = embedded;
                pages = buildPagesFromGallery(g);
            }
            if (!pages) {
                const imgs = safeJSON(htmlSelect(html, "div.thumb-container img, a.gallerythumb img, div.gallerythumb img, picture source, img[data-src], img[data-srcset]") || "[]", []);
                const imageServerHost = getCDNBase().replace(/^https?:\/\//i, "");
                const seen = new Set();
                pages = [];
                for (const img of imgs) {
                    let full = extractImageSource(img);
                    if (!full) continue;
                    if (full.startsWith("//")) full = `https:${full}`;
                    full = full
                        .replace(/\/\/t\d*\.nhentai\.net\//i, `//${imageServerHost}/`)
                        .replace(/t\.(jpg|png|webp|jpeg)(\?.*)?$/i, ".$1$2");
                    if (!/^https?:\/\//i.test(full) || seen.has(full)) continue;
                    seen.add(full);
                    pages.push({ index: pages.length, imageURL: full, headers: { "Referer": BASE + "/" } });
                }
            }
        }
        return JSON.stringify(pages || []);
    }
