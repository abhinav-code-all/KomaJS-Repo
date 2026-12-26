    const BASE = "https://hentairead.com";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/", "Origin": BASE });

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
                "demon slayer",
                "dragon ball",
                "dragon ball z",
                "fate grand order",
                "fate stay night",
                "final fantasy vii",
                "genshin impact",
                "girls und panzer",
                "granblue fantasy",
                "hololive",
                "honkai star rail",
                "jujutsu kaisen",
                "kantai collection",
                "love live",
                "love live sunshine",
                "mahou shoujo lyrical nanoha",
                "my hero academia",
                "naruto",
                "neon genesis evangelion",
                "one piece",
                "overwatch",
                "persona 5",
                "pokemon",
                "sailor moon",
                "street fighter",
                "sword art online",
                "the idolmaster",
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
            sorts: ["Popular", "Latest", "Top Rated", "A-Z"],
            languages: ["English"],
            popularWindows: ["All-Time", "Today", "Week", "Month"],
            isDoujinshiSource: true,
            supportsExcludeTags: false,
            supportsTagAutocomplete: true,
            supportsArtistAutocomplete: true,
            supportsGroupAutocomplete: true,
            supportsParodyAutocomplete: true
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

    function parseListField(value) {
        if (Array.isArray(value)) {
            return value.map(v => String(v == null ? "" : v).trim()).filter(Boolean);
        }
        if (typeof value === "string") {
            return value.split(",").map(v => v.trim()).filter(Boolean);
        }
        return [];
    }

    function slugify(value) {
        return String(value || "").trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
    }

    function stripTagCount(raw) {
        return String(raw == null ? "" : raw)
            .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
            .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
            .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
            .trim();
    }

    function extractTrailingCount(raw) {
        const s = String(raw == null ? "" : raw).trim();
        const m = s.match(/(?:\(\s*([\d,.]+)\s*([kKmM]?)\s*\)|\s+([\d,.]+)\s*([kKmM])|\s+(\d{1,3}(?:,\d{3})+))\s*$/);
        if (!m) return null;
        const numStr = (m[1] || m[3] || m[5] || "").replace(/,/g, "");
        const suffix = (m[2] || m[4] || "").toLowerCase();
        let n = parseFloat(numStr);
        if (isNaN(n)) return null;
        if (suffix === "k") n *= 1000;
        else if (suffix === "m") n *= 1000000;
        return Math.round(n);
    }

    function absUrl(u) {
        if (!u) return null;
        const s = String(u).trim();
        if (!s || s.startsWith("data:")) return null;
        if (s.startsWith("//")) return "https:" + s;
        if (/^https?:\/\//i.test(s)) return s;
        return s.startsWith("/") ? BASE + s : BASE + "/" + s;
    }

    function pickSrc(img) {
        if (!img || !img.attrs) return null;
        const candidates = [
            img.attrs["data-src"],
            img.attrs["data-lazy-src"],
            img.attrs["data-original"],
            img.attrs.src,
            img.attrs["data-srcset"],
            img.attrs.srcset
        ];
        for (let x of candidates) {
            if (!x) continue;
            x = String(x).trim();
            if (!x || x.startsWith("data:")) continue;
            if (x.includes(",")) x = x.split(",")[0].trim().split(/\s+/)[0];
            const resolved = absUrl(x);
            if (resolved) return resolved;
        }
        return null;
    }

    function isGalleryUrl(href) {
        if (!href) return false;
        const lower = href.toLowerCase();
        if (
            lower.includes("/page/") ||
            lower.includes("/tag/") ||
            lower.includes("/genre/") ||
            lower.includes("/parody/") ||
            lower.includes("/artist/") ||
            lower.includes("/circle/") ||
            lower.includes("/group/") ||
            lower.includes("/chapter") ||
            lower.includes("/top-hentai/") ||
            lower.includes("/login")
        ) {
            return false;
        }
        return /\/(?:hentai|manga)\/[^/?#]+\/?$/i.test(href);
    }

    function parseCards(html) {
        if (!html) return "[]";
        const links = safeJSON(htmlSelect(html, "a[href*='/hentai/'], a[href*='/manga/'], div.item a"), []);
        const seen = {};
        const items = [];
        for (const el of links) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            const resolved = absUrl(rawHref.split("?")[0].split("#")[0]);
            if (!resolved || !isGalleryUrl(resolved)) continue;
            const cleanHref = resolved.replace(/\/+$/, "") + "/";
            if (seen[cleanHref]) continue;

            const imgs = safeJSON(htmlSelect(el.html || "", "picture img, img"), []);
            let cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
            if (!cover) {
                const sources = safeJSON(htmlSelect(el.html || "", "picture source"), []);
                if (sources.length > 0) cover = pickSrc(sources[0]);
            }
            if (!cover || cover.toLowerCase().includes("logo")) continue;

            const title = String(
                (el.attrs && el.attrs.title) ||
                (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) ||
                el.text ||
                ""
            ).trim();
            if (!title) continue;

            seen[cleanHref] = true;
            items.push({ id: cleanHref, title: title, coverURL: cover, status: "completed" });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 15, "a[href*='/hentai/'] img, div.item img");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function mapSort(filters) {
        const f = filters || {};
        const sort = String(f.sort || "Popular").trim().toLowerCase();
        if (sort === "latest") return { sortby: "new", order: "desc" };
        if (sort === "top rated") return { sortby: "rating", order: "desc" };
        if (sort === "a-z") return { sortby: "alphabet", order: "asc" };
        const win = String(f.popularWindow || "All-Time").trim().toLowerCase();
        if (win === "today") return { sortby: "daily_top", order: "desc" };
        if (win === "week") return { sortby: "weekly_top", order: "desc" };
        if (win === "month") return { sortby: "monthly_top", order: "desc" };
        return { sortby: "all_time_views", order: "desc" };
    }

    function fetchTagDirectory(page) {
        const p = normalizePage(page);
        const url = `${BASE}/hentai/page/${p}/?sortby=all_time_views&order=desc`;
        const html = httpGet(url, HEADERS);
        const els = safeJSON(htmlSelect(html, "a[href*='/tag/'], a[href*='/hentai/tag/']"), []);
        const seen = {};
        const entries = [];
        for (const e of els) {
            const rawText = (e && e.text) || "";
            const name = stripTagCount(rawText);
            if (!name || name.length < 2 || name.length >= 40) continue;
            const key = name.toLowerCase();
            if (seen[key]) continue;
            const count = extractTrailingCount(rawText);
            if (count !== null && count <= 10) break;
            seen[key] = true;
            entries.push(count !== null ? { name: name, count: count } : name);
        }
        return JSON.stringify(entries);
    }

    function getPopular(page) {
        const p = normalizePage(page);
        const primary = fetchCards(`${BASE}/hentai/page/${p}/?sortby=all_time_views&order=desc`);
        if (primary !== "[]") return primary;
        const daily = fetchCards(`${BASE}/hentai/page/${p}/?sortby=daily_top&order=desc`);
        if (daily !== "[]") return daily;
        return fetchCards(`${BASE}/manga/page/${p}/?m_orderby=views`);
    }

    function getLatest(page) {
        const p = normalizePage(page);
        const primary = fetchCards(`${BASE}/hentai/page/${p}/?sortby=new&order=desc`);
        if (primary !== "[]") return primary;
        return fetchCards(`${BASE}/manga/page/${p}/?m_orderby=latest`);
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        const p = normalizePage(page);
        const { sortby, order } = mapSort(f);
        const qs = `?sortby=${sortby}&order=${order}`;

        const parodies = parseListField(f.parodies);
        const artists = parseListField(f.artist);
        const groups = parseListField(f.group);
        const types = parseListField(f.types).filter(t => t.toLowerCase() !== "all");
        const tags = [
            ...parseListField(f.tags),
            ...parseListField(f.genres),
            ...parseListField(f.themes)
        ];

        const activeCount = parodies.length + artists.length + groups.length + types.length + tags.length;

        // Single-facet queries route to live-verified taxonomy pages
        if (activeCount === 1) {
            if (parodies.length === 1) {
                const slug = slugify(parodies[0]);
                if (slug) return fetchCards(`${BASE}/parody/${slug}/page/${p}/${qs}`);
            }
            if (artists.length === 1) {
                const slug = slugify(artists[0]);
                if (slug) return fetchCards(`${BASE}/artist/${slug}/page/${p}/${qs}`);
            }
            if (groups.length === 1) {
                const slug = slugify(groups[0]);
                if (slug) return fetchCards(`${BASE}/circle/${slug}/page/${p}/${qs}`);
            }
            if (types.length === 1) {
                const slug = slugify(types[0]);
                if (slug) return fetchCards(`${BASE}/genre/${slug}/page/${p}/${qs}`);
            }
            if (tags.length === 1) {
                const slug = slugify(tags[0]);
                if (slug) return fetchCards(`${BASE}/tag/${slug}/page/${p}/${qs}`);
            }
        }

        // Combined facets fall back to search query
        if (activeCount > 1) {
            const q = [...parodies, ...artists, ...groups, ...types, ...tags].join(" ").trim();
            if (q) return fetchCards(`${BASE}/hentai/page/${p}/?s=${encodeURIComponent(q)}&sortby=${sortby}&order=${order}`);
        }

        return fetchCards(`${BASE}/hentai/page/${p}/${qs}`);
    }

    function search(query, page, filtersJSON) {
        const p = normalizePage(page);
        const q = String(query || "").trim();
        if (!q) return getFiltered(filtersJSON, p);
        const f = safeJSON(filtersJSON, {});
        const { sortby, order } = mapSort(f);
        return fetchCards(`${BASE}/hentai/page/${p}/?s=${encodeURIComponent(q)}&sortby=${sortby}&order=${order}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeJSON(htmlSelect(html, "h1"), []);
        if (titles.length === 0) {
            html = webViewGet(url, 15, "h1");
            titles = safeJSON(htmlSelect(html, "h1"), []);
        }
        const covers = safeJSON(htmlSelect(html, "div.summary_image img, main picture img, main img"), []);
        const artistEls = safeJSON(htmlSelect(html, "a[href*='/artist/'], a[href*='/author/']"), []);
        const groupEls = safeJSON(htmlSelect(html, "a[href*='/circle/'], a[href*='/group/']"), []);
        const parodyEls = safeJSON(htmlSelect(html, "a[href*='/parody/']"), []);
        const tagEls = safeJSON(htmlSelect(html, "a[href*='/tag/'], a[href*='/genre/'], div.genres-content a"), []);
        const descs = safeJSON(htmlSelect(html, "div.summary__content p, div.description-summary p"), []);

        const uniqueClean = els => Array.from(new Set(els.map(e => stripTagCount(e && e.text)).filter(Boolean)));
        const artists = uniqueClean(artistEls);
        const groups = uniqueClean(groupEls);
        const parodies = uniqueClean(parodyEls);
        const tags = uniqueClean(tagEls);

        let coverURL = covers.length > 0 ? pickSrc(covers[0]) : null;
        if (!coverURL) {
            const sources = safeJSON(htmlSelect(html, "div.summary_image source, main picture source"), []);
            if (sources.length > 0) coverURL = pickSrc(sources[0]);
        }

        const summaryParts = descs.map(d => String((d && d.text) || "").trim()).filter(Boolean);
        if (summaryParts.length === 0 && groups.length > 0) {
            summaryParts.push(`Circle: ${groups.join(", ")}`);
        }

        return JSON.stringify({
            id: url,
            title: titles.length > 0 ? String(titles[0].text || "").trim() : "Series",
            coverURL: coverURL,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            groups: groups,
            parodies: parodies,
            status: "completed",
            summary: summaryParts.join("\n"),
            genres: tags,
            tags: tags
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        const normUrl = url ? url.replace(/\/+$/, "") : "";
        let html = httpGet(url, HEADERS);
        let rows = safeJSON(htmlSelect(html, "li.wp-manga-chapter, div.chapter-item"), []);
        if (rows.length === 0) {
            const readLinks = safeJSON(htmlSelect(html, "a[href*='/english/'], a.btn-read-now, a[href$='/read/']"), []);
            if (readLinks.length === 0) {
                html = webViewGet(url, 15, "li.wp-manga-chapter, a[href*='/english/'], h1");
                rows = safeJSON(htmlSelect(html, "li.wp-manga-chapter, div.chapter-item"), []);
            }
        }

        const seen = {};
        const chapters = [];
        for (const row of rows) {
            const links = safeJSON(htmlSelect(row.html || "", "a"), []);
            if (links.length === 0) continue;
            const href = absUrl(links[0].attrs && links[0].attrs.href);
            if (!href) continue;
            const normHref = href.replace(/\/+$/, "");
            if (seen[normHref]) continue;
            seen[normHref] = true;
            const title = String(links[0].text || "").trim() || "Chapter";
            const m = title.match(/(?:chapter|ch\.?|#)?\s*(\d+(?:\.\d+)?)/i);
            const dates = safeJSON(htmlSelect(row.html || "", "span.chapter-release-date, time"), []);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 1,
                scanlator: "HentaiRead",
                uploadedAt: dates.length > 0 ? String(dates[0].text || "").trim() : null
            });
        }

        if (chapters.length === 0) {
            const readLinks = safeJSON(htmlSelect(html, "a[href*='/english/'], a.btn-read-now, a[href$='/read/']"), []);
            let readerHref = normUrl ? `${normUrl}/english/` : url;
            for (const el of readLinks) {
                const candidate = absUrl(el.attrs && el.attrs.href);
                if (candidate && candidate.includes("/hentai/")) {
                    readerHref = candidate;
                    break;
                }
            }
            chapters.push({
                id: readerHref,
                title: "Full Gallery",
                chapterNumber: 1,
                scanlator: "HentaiRead",
                uploadedAt: null
            });
        }

        return JSON.stringify(chapters);
    }

    function extractPreloadedImages(sourceHtml) {
        if (!sourceHtml) return [];
        const match = sourceHtml.match(/(?:chapter_preloaded_images|hentai_images)\s*=\s*(\[[\s\S]*?\])\s*;/);
        if (!match) return [];
        const arr = safeJSON(match[1], []);
        if (!Array.isArray(arr)) return [];
        const seen = {};
        const pages = [];
        for (const entry of arr) {
            let raw = "";
            if (typeof entry === "string") raw = entry;
            else if (entry && typeof entry === "object") raw = entry.src || entry.url || entry.image || "";
            const resolved = absUrl(String(raw || "").replace(/\\\//g, "/"));
            if (!resolved || seen[resolved]) continue;
            seen[resolved] = true;
            pages.push({ index: pages.length, imageURL: resolved, headers: { "Referer": BASE + "/" } });
        }
        return pages;
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);

        // Primary: HentaiRead embeds full gallery image list in chapter_preloaded_images
        let preloaded = extractPreloadedImages(html);
        if (preloaded.length > 0) return JSON.stringify(preloaded);

        let imgs = safeJSON(htmlSelect(html, "div.reading-content img, img.wp-manga-chapter-img, div.reader-images img"), []);
        if (imgs.length === 0) {
            const wvHtml = webViewGet(url, 15, "div.reading-content img, img.wp-manga-chapter-img, div.reader-images img");
            preloaded = extractPreloadedImages(wvHtml);
            if (preloaded.length > 0) return JSON.stringify(preloaded);
            imgs = safeJSON(htmlSelect(wvHtml, "div.reading-content img, img.wp-manga-chapter-img, div.reader-images img"), []);
        }

        const seen = {};
        const pages = [];
        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || src.toLowerCase().includes("logo") || seen[src]) continue;
            seen[src] = true;
            pages.push({ index: pages.length, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
