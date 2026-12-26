    const BASE = "https://hentai2read.com";
    const CDN = "https://static.hentaicdn.com/hentai";
    const HEADERS = JSON.stringify({ "Referer": BASE + "/" });

    function getFilterSchema() {
        return JSON.stringify({
            genres: [],
            themes: [],
            parodies: [
                "original",
                "azur lane",
                "bleach",
                "blue archive",
                "dragon ball z",
                "evangelion",
                "fate grand order",
                "final fantasy vii",
                "genshin impact",
                "granblue fantasy",
                "idolmaster cinderella girls",
                "kantai collection",
                "love live",
                "my hero academia",
                "naruto",
                "one piece",
                "overwatch",
                "persona 5",
                "pokemon",
                "street fighter",
                "sword art online",
                "touhou project"
            ],
            tags: [
                "Adult", "Anal", "Big Breasts", "Comedy", "Compilation",
                "Doujinshi", "Ecchi", "Full Color", "Futanari", "Gender Bender",
                "Harem", "Incest", "Lactation", "Licensed", "Masturbation",
                "Netorare", "Oneshot", "Rape", "Robotics", "Romance",
                "School Life", "Serialized", "Tentacles", "Tragedy",
                "Un-censored", "Yaoi", "Yuri"
            ],
            types: ["All", "Doujinshi", "Original", "Tankoubon"],
            statuses: ["Any", "Ongoing", "Completed"],
            sorts: ["Popular", "Latest", "Trending", "Top Rated", "A-Z"],
            languages: ["English"],
            popularWindows: ["All-Time"],
            isDoujinshiSource: true,
            supportsExcludeTags: false,
            supportsTagAutocomplete: true,
            supportsArtistAutocomplete: true,
            supportsGroupAutocomplete: false,
            supportsParodyAutocomplete: true
        });
    }

    function safeJSON(text, fallback) {
        if (!text || String(text).trim().length === 0) return fallback;
        try { return JSON.parse(text); } catch (e) { return fallback; }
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

    function absUrl(u) {
        if (!u) return null;
        const s = String(u).trim();
        if (!s || s.startsWith("data:")) return null;
        if (s.startsWith("//")) return "https:" + s;
        if (s.startsWith("http://") || s.startsWith("https://")) return s;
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

    function isSeriesUrl(href) {
        if (!href) return false;
        const clean = href.split("?")[0].split("#")[0];
        if (!clean.startsWith(BASE + "/")) return false;
        const path = clean.slice(BASE.length).replace(/^\/+|\/+$/g, "");
        if (!path || path.includes("/")) return false;
        const blocked = {
            "hentai-list": true,
            "search": true,
            "login": true,
            "register": true,
            "user": true,
            "users": true,
            "forum": true,
            "contact": true,
            "dmca": true,
            "privacy": true,
            "terms": true,
            "rss": true
        };
        return !blocked[path.toLowerCase()];
    }

    function parseCards(html) {
        if (!html) return "[]";
        // Scope to main directory cards so sidebar popular widgets never pollute listings
        const gridCards = safeJSON(htmlSelect(html, "div.book-grid-item, div.js-book-grid > div"), []);
        const seen = {};
        const items = [];

        if (gridCards.length > 0) {
            for (const card of gridCards) {
                const cardHtml = card.html || "";
                const titleLinks = safeJSON(htmlSelect(cardHtml, "a.title, div.overlay-title a, h2 a, h3 a"), []);
                const allLinks = titleLinks.length > 0 ? titleLinks : safeJSON(htmlSelect(cardHtml, "a[href]"), []);

                let cleanHref = null;
                let title = "";
                for (const el of allLinks) {
                    const rawHref = (el.attrs && el.attrs.href) || "";
                    const resolved = absUrl(rawHref.split("?")[0].split("#")[0]);
                    if (!resolved || !isSeriesUrl(resolved)) continue;
                    cleanHref = resolved.replace(/\/+$/, "") + "/";
                    title = ((el.attrs && el.attrs.title) || el.text || "").trim();
                    if (title) break;
                }
                if (!cleanHref || seen[cleanHref]) continue;

                const imgs = safeJSON(htmlSelect(cardHtml, "div.img-container img, img.img-responsive, picture img, img"), []);
                let cover = imgs.length > 0 ? pickSrc(imgs[0]) : null;
                if (!cover) {
                    const sources = safeJSON(htmlSelect(cardHtml, "picture source"), []);
                    if (sources.length > 0) cover = pickSrc(sources[0]);
                }
                if (!title && imgs.length > 0 && imgs[0].attrs && imgs[0].attrs.alt) {
                    title = String(imgs[0].attrs.alt).trim();
                }
                if (!title || title.length < 2) continue;

                seen[cleanHref] = true;
                items.push({ id: cleanHref, title: title, coverURL: cover, status: null });
            }
            if (items.length > 0) return JSON.stringify(items);
        }

        // Fallback if layout omits book-grid-item wrappers
        const fallbackLinks = safeJSON(htmlSelect(html, "a.title, div.img-container a[href]"), []);
        for (const el of fallbackLinks) {
            const rawHref = (el.attrs && el.attrs.href) || "";
            const resolved = absUrl(rawHref.split("?")[0].split("#")[0]);
            if (!resolved || !isSeriesUrl(resolved)) continue;
            const cleanHref = resolved.replace(/\/+$/, "") + "/";
            if (seen[cleanHref]) continue;
            const imgs = safeJSON(htmlSelect(el.html || "", "img"), []);
            const title = ((el.attrs && el.attrs.title) || (imgs[0] && imgs[0].attrs && imgs[0].attrs.alt) || el.text || "").trim();
            if (!title || title.length < 2) continue;
            seen[cleanHref] = true;
            items.push({ id: cleanHref, title: title, coverURL: imgs.length > 0 ? pickSrc(imgs[0]) : null, status: null });
        }
        return JSON.stringify(items);
    }

    function fetchCards(url) {
        let html = httpGet(url, HEADERS);
        let parsed = parseCards(html);
        if (parsed === "[]") {
            html = webViewGet(url, 15, "div.book-grid-item");
            parsed = parseCards(html);
        }
        return parsed;
    }

    function fetchTagDirectory(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        const url = `${BASE}/hentai-list/all/any/all/most-popular/${p}`;
        const html = httpGet(url, HEADERS);
        const els = safeJSON(htmlSelect(html, "a[href*='/hentai-list/category/']"), []);
        const tags = Array.from(new Set(
            els.map(e => stripTagCount(e && e.text))
               .filter(t => t.length > 1 && t.length < 40)
        ));
        return JSON.stringify(tags);
    }

    function sortSlug(sort) {
        const s = String(sort || "Popular").toLowerCase();
        if (s === "latest") return "last-updated";
        if (s === "trending") return "trending";
        if (s === "top rated") return "top-rating";
        if (s === "a-z") return "name-az";
        return "most-popular";
    }

    function slugify(s) {
        return String(s || "").trim().toLowerCase().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
    }

    function stripTagCount(raw) {
        return String(raw == null ? "" : raw)
            .replace(/\s*\(\s*[\d,.]+\s*[kKmM]?\s*\)\s*$/, "")
            .replace(/\s+[\d,.]+\s*[kKmM]\s*$/i, "")
            .replace(/\s+\d{1,3}(?:,\d{3})+\s*$/, "")
            .trim();
    }

    function getPopular(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/hentai-list/all/any/all/most-popular/${p}`);
    }

    function getLatest(page) {
        const p = Math.max(1, parseInt(page, 10) || 1);
        return fetchCards(`${BASE}/hentai-list/all/any/all/last-updated/${p}`);
    }

    function getFiltered(filtersJSON, page) {
        const f = safeJSON(filtersJSON, {});
        const p = Math.max(1, parseInt(page, 10) || 1);
        const sortPath = sortSlug(f.sort);

        const parodies = parseListField(f.parodies);
        const artist = String(f.artist || "").trim();
        const types = parseListField(f.types).filter(t => t.toLowerCase() !== "all");
        const statuses = parseListField(f.statuses || f.status).filter(s => s.toLowerCase() !== "any");
        const rawTags = [
            ...parseListField(f.tags),
            ...parseListField(f.genres),
            ...parseListField(f.themes)
        ];

        if (parodies.length > 0) {
            const slug = slugify(parodies[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/parody/${slug}/all/${sortPath}/${p}`);
        }
        if (artist) {
            const slug = slugify(artist.split(",")[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/artist/${slug}/all/${sortPath}/${p}`);
        }
        if (rawTags.length > 0) {
            const slug = slugify(rawTags[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/category/${slug}/all/${sortPath}/${p}`);
        }
        if (types.length > 0) {
            const slug = slugify(types[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/category/${slug}/all/${sortPath}/${p}`);
        }
        if (statuses.length > 0) {
            const slug = slugify(statuses[0]);
            if (slug) return fetchCards(`${BASE}/hentai-list/all/${slug}/all/${sortPath}/${p}`);
        }
        return fetchCards(`${BASE}/hentai-list/all/any/all/${sortPath}/${p}`);
    }

    function search(query, page, filtersJSON) {
        const f = safeJSON(filtersJSON, {});
        const p = Math.max(1, parseInt(page, 10) || 1);
        const q = String(query || "").trim();
        if (!q) return getFiltered(filtersJSON, p);
        const sortPath = sortSlug(f.sort);
        return fetchCards(`${BASE}/hentai-list/search/${encodeURIComponent(q)}/all/${sortPath}/${p}`);
    }

    function getMangaDetails(id) {
        const url = absUrl(id);
        let html = httpGet(url, HEADERS);
        let titles = safeJSON(htmlSelect(html, "h3.block-title a, h1"), []);
        if (titles.length === 0) {
            html = webViewGet(url, 15, "h3.block-title a, h1");
            titles = safeJSON(htmlSelect(html, "h3.block-title a, h1"), []);
        }
        const covers = safeJSON(htmlSelect(html, "img[src*='hentaicdn.com/hentai/cover'], div.img-container img, img#arf-reader"), []);
        const artistEls = safeJSON(htmlSelect(html, "a[href*='/hentai-list/artist/'], a[href*='/hentai-list/author/'], a[href*='/artist/']"), []);
        const parodyEls = safeJSON(htmlSelect(html, "a[href*='/hentai-list/parody/'], a[href*='/parody/']"), []);
        const tagEls = safeJSON(htmlSelect(html, "a[href*='/hentai-list/category/'], a[href*='/tag/']"), []);
        const descs = safeJSON(htmlSelect(html, "li.text-primary p, div.description, p.text-muted"), []);

        const unique = arr => Array.from(new Set(arr));
        const cleanText = el => String((el && el.text) || "").trim();
        const cleanTag = el => stripTagCount((el && el.text) || "");
        const artists = unique(artistEls.map(cleanTag).filter(t => t && t !== "-"));
        const parodies = unique(parodyEls.map(cleanTag).filter(t => t && t !== "-"));
        const tags = unique(tagEls.map(cleanTag).filter(t => t.length > 1 && t.length < 32 && t !== "-"));

        let status = "completed";
        const statusEls = safeJSON(htmlSelect(html, "ul.list-simple-mini li, li.text-primary"), []);
        for (const li of statusEls) {
            const txt = cleanText(li).toLowerCase();
            if (txt.includes("status")) {
                if (txt.includes("ongoing")) status = "ongoing";
                else if (txt.includes("completed")) status = "completed";
                break;
            }
        }

        const title = titles.length > 0 ? cleanText(titles[0]) : "Series";
        return JSON.stringify({
            id: url,
            title: title,
            coverURL: covers.length > 0 ? pickSrc(covers[0]) : null,
            author: artists.length > 0 ? artists[0] : null,
            artists: artists,
            parodies: parodies,
            status: status,
            summary: descs.map(cleanText).filter(Boolean).join("\n"),
            genres: tags,
            tags: tags
        });
    }

    function getChapters(mangaId) {
        const url = absUrl(mangaId);
        const normUrl = url ? url.replace(/\/+$/, "") : "";
        let html = httpGet(url, HEADERS);
        let links = safeJSON(htmlSelect(html, "ul.nav-chapters a, div.media-body a.font-w600"), []);
        if (links.length === 0) {
            html = webViewGet(url, 15, "ul.nav-chapters a, div.media-body a.font-w600");
            links = safeJSON(htmlSelect(html, "ul.nav-chapters a, div.media-body a.font-w600"), []);
        }
        const seen = {};
        const chapters = [];
        for (const el of links) {
            const href = absUrl(el.attrs && el.attrs.href);
            if (!href) continue;
            const normHref = href.replace(/\/+$/, "");
            if (seen[normHref] || normHref === normUrl) continue;
            seen[normHref] = true;
            const title = String((el.text || "").replace(/\s+/g, " ")).trim() || "Chapter";
            const m = title.match(/(?:chapter|ch\.?|#)?\s*(\d+(?:\.\d+)?)/i);
            chapters.push({
                id: href,
                title: title,
                chapterNumber: m ? parseFloat(m[1]) : 1,
                scanlator: "Hentai2Read",
                uploadedAt: null
            });
        }
        if (chapters.length === 0 && normUrl) {
            chapters.push({
                id: normUrl + "/1/",
                title: "Chapter 1",
                chapterNumber: 1,
                scanlator: "Hentai2Read",
                uploadedAt: null
            });
        }
        return JSON.stringify(chapters);
    }

    function getPages(chapterId) {
        const url = absUrl(chapterId);
        let html = httpGet(url, HEADERS);

        // Hentai2Read stores the full chapter page list inside `var gData = { ... "images": [...] }`
        const extractFromGData = (sourceHtml) => {
            if (!sourceHtml) return [];
            const m = sourceHtml.match(/"images"\s*:\s*(\[[^\]]+\])/);
            if (!m) return [];
            const arr = safeJSON(m[1], []);
            if (!Array.isArray(arr)) return [];
            return arr.map((rel, i) => {
                const path = String(rel || "").replace(/\\\//g, "/").trim();
                if (!path) return null;
                let imgUrl;
                if (path.startsWith("http://") || path.startsWith("https://")) {
                    imgUrl = path;
                } else if (path.startsWith("//")) {
                    imgUrl = "https:" + path;
                } else {
                    imgUrl = `${CDN}/${path.replace(/^\/+/, "")}`;
                }
                return { index: i, imageURL: imgUrl, headers: { "Referer": BASE + "/" } };
            }).filter(Boolean);
        };

        let extracted = extractFromGData(html);
        if (extracted.length > 0) return JSON.stringify(extracted);

        const wvHtml = webViewGet(url, 15, "img#arf-reader");
        extracted = extractFromGData(wvHtml);
        if (extracted.length > 0) return JSON.stringify(extracted);

        let imgs = safeJSON(htmlSelect(html, "img#arf-reader, div.reader-content img, img[src*='hentaicdn.com/hentai/']"), []);
        if (imgs.length === 0) {
            imgs = safeJSON(htmlSelect(wvHtml, "img#arf-reader, div.reader-content img, img[src*='hentaicdn.com/hentai/']"), []);
        }
        const pages = [];
        let idx = 0;
        for (const img of imgs) {
            const src = pickSrc(img);
            if (!src || src.includes("/cover/")) continue;
            pages.push({ index: idx++, imageURL: src, headers: { "Referer": BASE + "/" } });
        }
        return JSON.stringify(pages);
    }
