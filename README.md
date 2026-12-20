# KomaReader

An open-source, 100% free, ad-free, standalone iOS manga & webtoon reader designed to be built and deployed from **Windows (WSL2)**, **Linux**, or **macOS** using [`xtool`](https://github.com/xtool-org/xtool).

## What Makes KomaReader Better Than Tachimanga
- **Zero Paywall & Zero Ads:** Unlimited bulk & background chapter downloads, AniList tracker sync, double-page spread mode, and full library backup/restore are all free.
- **Standalone On-Device Extension Engine:** Runs `.js` extension modules directly on your iPhone via Apple's built-in `JavaScriptCore` + `SwiftSoup` + `URLSession` cookie jar—no companion PC server required when your laptop is off.
- **Built-in MangaDex Extension:** Ships with a working MangaDex API v5 JS extension out of the box, plus support for adding custom JSON+JS extension repositories.
- **On-Device Vision OCR:** Extract/copy text from raw manga speech bubbles locally using Apple's `Vision` framework (`VNRecognizeTextRequest`).
- **4 Reading Modes:** Paged (Right-to-Left Manga, Left-to-Right Comic), Double-Page Spread, and Seamless Vertical Webtoon.

---

## Building & Installing on iPhone from Windows (WSL2 + xtool)

1. **Install WSL2 (Ubuntu)** in PowerShell (Admin):
   ```powershell
   wsl --install -d Ubuntu
   ```
2. **Inside Ubuntu (WSL), install dependencies & Swift:**
   Follow the official `xtool` setup guide at https://xtool.sh to install:
   - Swift toolchain (6.x)
   - `usbmuxd` / `libimobiledevice`
   - `xtool`
3. **Register your Xcode SDK & Apple ID:**
   ```bash
   xtool setup
   ```
4. **Attach your iPhone via USB to WSL** (using `usbipd-win` on Windows):
   ```powershell
   usbipd list
   usbipd bind --busid <BUSID>
   usbipd attach --wsl --busid <BUSID>
   ```
5. **Build, sign, and deploy KomaReader to your iPhone:**
   ```bash
   cd "/mnt/c/Users/Abhinavjit Singh/.gemini/antigravity/scratch/KomaReader"
   xtool dev
   ```

---

## Writing Your Own Extensions
Extensions are standalone `.js` files implementing:
- `getPopular(page)`
- `getLatest(page)`
- `search(query, page)`
- `getMangaDetails(id)`
- `getChapters(mangaId)`
- `getPages(chapterId)`

Each extension has access to native Swift bridge functions:
- `httpGet(url, headersJson)` -> returns response string
- `httpPost(url, body, headersJson)` -> returns response string
- `htmlSelect(html, cssSelector)` -> returns JSON array of `{ text, html, attrs }`
