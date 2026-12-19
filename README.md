# KomaJS Community Extension Repo

Standalone, **100% on-device** JavaScript extensions for **KomaReader** (iOS 17+ `JavaScriptCore` — zero PC server, zero Suwayomi, zero JVM).

## Contents
- `repo.json` — Extension repository manifest read by KomaReader (`Browse → +`).
- `extensions/` — 13 standalone `.js` extension scripts (8 SFW/general + 5 18+ NSFW).
- `TEMPLATE.js` — Starter template showing all KomaJS SDK APIs (`httpGet`, `httpPost`, `httpGetWithMeta`, `webViewGet`, `htmlSelect`, `htmlSelectFirst`, `getStorage`/`setStorage`, `btoa`/`atob`, `URLSearchParams`).

## Included Extensions
**SFW / General**
- `mangadex.js` (API v5, include + exclude tags)
- `asurascans.js` (`asurascans.com`)
- `mangapill.js`
- `mangabuddy.js`
- `weebcentral.js`
- `mangakakalot.js` (`mangakakalot.gg` — live replacement for encrypted MangaFire)
- `comix.js` (`comix.li` / `comix.name`)
- `mangakatana.js`

**18+ / NSFW** (English default, Japanese 2nd in language filter)
- `nhentai.js` (API v2, include + exclude tags)
- `hentai2read.js` (Popular vs Latest + exclude tags)
- `hentairead.js` (`hentairead.io`)
- `threehentai.js` (`3hentai.net` — live replacement for blocked HentaiHand)
- `nhentai_xxx.js`

## How to Host on GitHub & Load in KomaReader
1. Create a new public GitHub repository named `KomaJS-Repo`.
2. Replace `YOUR_USERNAME` in `repo.json` with your GitHub username.
3. Push this entire `KomaJS-Repo/` folder to `main`:
   ```bash
   cd KomaJS-Repo
   git init
   git add .
   git commit -m "Initial KomaJS extension repo"
   git branch -M main
   git remote add origin https://github.com/<YOUR_USERNAME>/KomaJS-Repo.git
   git push -u origin main
   ```
4. Open **KomaReader → Browse → `+`** and paste:
   ```
   https://raw.githubusercontent.com/<YOUR_USERNAME>/KomaJS-Repo/main/repo.json
   ```
5. Switch to **Browse → Extensions** to install, update, toggle, or uninstall any extension with 1 tap!

### Installing a Single `.js` Extension Directly
You can also paste any direct `.js` URL into **Browse → `+`**. KomaReader reads the `// @id`, `// @name`, `// @version`, `// @language`, `// @baseURL`, `// @iconURL`, and `// @nsfw` headers automatically.
