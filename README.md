<p align="center">
  <img src="assets/branding/icon.png" alt="OpenAusBAS app icon" width="128" height="128" />
</p>

# OpenAusBAS

[![latest release](https://img.shields.io/github/v/release/ThatPikaga/OpenAusBAS.mobile?label=download&color=0A5A46)](https://github.com/ThatPikaga/OpenAusBAS.mobile/releases/latest)
[![PWA](https://img.shields.io/badge/PWA-offline--first-blue?logo=pwa)](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps)
[![Flutter](https://img.shields.io/badge/Flutter-Android_%2B_Web-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![PySide6](https://img.shields.io/badge/Desktop-PySide6-41CD52?logo=qt&logoColor=white)](https://doc.qt.io/qtforpython-6/)
[![Desktop companion](https://img.shields.io/badge/Desktop-OpenAusBAS--Desktop-1f9d78?logo=qt&logoColor=white)](https://github.com/ThatPikaga/OpenAusBAS)
[![SQLite](https://img.shields.io/badge/SQLite-WASM_%2B_IndexedDB-003B57?logo=sqlite&logoColor=white)](https://sqlite.org)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

> Australian BAS, GST and PAYG bookkeeping that stays on your device. Your books
> live in a plain SQLite `.qbs` file you own. Local and offline by default — no
> account, no subscription, no telemetry. The app only talks to the network when
> you ask it to check for ATO rate updates, or when you tap **Sign in with
> Google** for optional Google Drive backup/sync. [OpenAusBAS-Desktop](https://github.com/ThatPikaga/OpenAusBAS)
> is the companion desktop app (PySide6, dark blue & gold icon).

---

## Install

**Web app (Android and iOS, no store)** — open the hosted PWA:

**https://thatpikaga.github.io/OpenAusBAS.mobile/**

On Android/Chrome use the menu → **Install app**; on iOS/Safari use
**Share → Add to Home Screen**. The hosted copy updates automatically on each
push to `master`, and the app prompts when a newer build is available.

Prefer to host it yourself? Download the release zip, unzip it, and serve the
folder:

```bash
unzip OpenAusBAS-0.4.0-web.zip -d openausbas
cd openausbas
python3 -m http.server 8080      # then open http://localhost:8080
```

The folder is plain static files, so it also goes straight onto any host
(Cloudflare Pages, Netlify, a web server of your own) for a permanent address.
To install on a phone the page must be served over **HTTPS with a trusted
certificate** — on a LAN address or an IP the browser will not install it. See
Hosting under [Setup & Local Development](#setup--local-development).

Then add the app to your home screen:

- **Android / Chrome** — ⋮ menu → **Install app**
- **iOS / Safari** — **Share** → **Add to Home Screen** (Safari only)

It runs offline after the first visit. The source in this repository is only
needed if you want to build it yourself — see
[Setup & Local Development](#setup--local-development).

**New here?** After it opens, tap **See it with demo data** for a full year of
one person's books — every figure invented, nothing saved over your own file.

**On your computer?** Get the companion desktop app,
[OpenAusBAS-Desktop](https://github.com/ThatPikaga/OpenAusBAS), for Windows,
macOS and Linux. It opens the same `.qbs` files and can sync with the phone
through optional Google Drive backup.

---

## Table of Contents

<details>
<summary>Click to expand</summary>

- [Features](#features)
- [How to Use](#how-to-use)
- [Screenshots](#screenshots)
- [Customisation & Configuration](#customisation--configuration)
- [Under the Hood](#under-the-hood)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Setup & Local Development](#setup--local-development)
- [Offline, PWA & Platform Capabilities](#offline-pwa--platform-capabilities)
- [Contributing](#contributing)
- [License](#license)

</details>

---

## Features

| Category | Description |
|----------|-------------|
| **The BAS itself** | Every ATO label from your transactions — **G1, G2, G3, 1A, 1B, G10, G11, W1–W5, 5A, 5B, 6A, 6B, 1C–1F, 7, 7C, 7D, 8A, 8B, 9** — quarterly and annual, with "you owe / the ATO owes you" as the headline. |
| **Receipt scanning** | Photo → on-device OCR → merchant, ABN, date, total and GST → suggested category. One review screen, then *Add expense*. The photo is kept against the row. |
| **Reads real receipts** | `TOTAL INCL GST`, `GST 10% $4.95`, `SUBTOTAL` / `TOTAL EX GST`, `EFTPOS` / `CASH` tender lines, `12/07/26`, `16 JUL 2026`, refunds, and OCR noise (`rn`→`m`, `O`→`0`). |
| **Categories that match reality** | **164 categories** with GST treatment baked in, a **248-entry merchant knowledge base** and **333 receipt keywords** — and it learns: file Bunnings once and later Bunnings receipts match. |
| **Validation before you lodge** | Dates outside the year, missing categories, 0% business use, negative amounts, annual-vs-quarters mismatches, an ABN failing the ATO checksum, and GST that isn't total ÷ 11. |
| **Australian tax treatment** | Cash-basis GST, business-use percentages, capital vs non-capital, GST-free / input-taxed / export, PAYG instalments (T1×T2, T7/T8/T9/T11), fuel tax credits, WET and LCT. |
| **Automation** | BAS due-date countdown (28 Oct / 28 Feb / 28 Apr / 28 Jul), super dates, tax-invoice reminders over $82.50, duplicate detection with a confirmation prompt and **Add anyway?** choice before saving duplicate income, expenses, wages or categories, recurring bills, instant asset write-off notes. |
| **Reports** | Profit & loss, GST summary, category breakdown, quarterly comparison, PAYG/super, CSV export for your accountant. |
| **Category search** | Search the category list as you type when picking a category or managing categories. |
| **7 themes & 4 UI styles** | **Classic** (default), **Emerald**, **Compact**, **Ocean**, **Sunset**, **Violet** and **High Contrast** themes, plus independent **Rounded** (default), **Flat**, **Sharp** and **Outlined** UI styles, selectable in Settings → Appearance. |
| **Subtle sound effects** | Soft tap, success and delete chimes — on by default, with a **Sound effects** toggle in Settings. |
| **Optional Google Drive backup & sync** | Tap **Sign in with Google** to sync your `.qbs` across phone and OpenAusBAS-Desktop through a hidden file in your own Drive. Auto-pulled on open and debounced auto-upload after changes, with conflict backups. Stays local if disconnected. See [`docs/CLOUD_SYNC.md`](docs/CLOUD_SYNC.md). |
| **Desktop companion** | **[OpenAusBAS-Desktop](https://github.com/ThatPikaga/OpenAusBAS)** (Python, PySide6, dark blue & gold icon) for Windows, macOS and Linux shares the same `.qbs` file format and Sign in with Google cloud sync. |
| **You own the file** | A SQLite `.qbs` file, snapshotted automatically before the first change. One-tap backups, import and export. |
| **Works offline** | ML Kit is bundled in the Android app; Tesseract.js is vendored into the web build. No CDN. |

---

## How to Use

<details>
<summary>Scan a receipt</summary>

1. Tap **Scan** on the Records screen (or the camera in the app bar).
2. Point at the receipt, or pick a screenshot from your photos.
3. Text is read on the device — ML Kit in the Android app, Tesseract in the
   browser. Nothing is uploaded.
4. Check the one screen it shows you, then tap **Add expense**.

No camera handy? Type it in — scanning is an accelerator, not a requirement.

</details>

<details>
<summary>Read the BAS</summary>

1. Pick the quarter (or the year). Tap any label to see the rows behind it.
2. **Validation** lists anything that would be rejected or questioned.
3. Share or copy the summary; the calculator does "what if" numbers.

</details>

<details>
<summary>Back up</summary>

Export a `.qbs` copy from **Settings → Data**. Browser and app storage can both be
cleared by the browser, storage pressure, or an uninstall — so keep a copy
somewhere real. Restore from **Settings → Backups**.

There is also optional Google Drive backup/sync: open **Settings → Cloud
backup**, tap **Sign in with Google** and choose your Google account to sync
with OpenAusBAS-Desktop. It stays local if you leave it disconnected — see
[`docs/CLOUD_SYNC.md`](docs/CLOUD_SYNC.md).

</details>

---

## Screenshots

Captured from the deployed web/PWA build using the built-in demo data (all
figures invented). The phone layout defaults to the **Classic** theme with the
**Rounded** UI style; seven themes, four UI styles and cloud backup are in
Settings.

<table>
  <tr>
    <td width="33%"><img src="docs/screenshots/bas.png" alt="BAS screen with quarterly GST and PAYG figures"><br><sub><b>BAS</b> — quarterly or annual, with payment or refund</sub></td>
    <td width="33%"><img src="docs/screenshots/records.png" alt="Records screen listing income transactions"><br><sub><b>Records</b> — income, expenses and wages</sub></td>
    <td width="33%"><img src="docs/screenshots/reports.png" alt="Reports screen with profit and loss"><br><sub><b>Reports</b> — profit &amp; loss, GST and exports</sub></td>
  </tr>
  <tr>
    <td width="33%"><img src="docs/screenshots/calculator.png" alt="BAS calculator screen with GST and PAYG fields"><br><sub><b>Calc</b> — GST, PAYG and what-if calculator</sub></td>
    <td width="33%"><img src="docs/screenshots/categories.png" alt="Categories sheet with search field"><br><sub><b>Categories</b> — search 100+ categories as you type</sub></td>
    <td width="33%"><img src="docs/screenshots/category-picker.png" alt="Category picker sheet with search field and filtered results"><br><sub><b>Category search</b> — pick expense, income or wage categories fast</sub></td>
  </tr>
  <tr>
    <td width="33%"><img src="docs/screenshots/settings-appearance.png" alt="Settings screen showing theme and UI style choices and sound effects toggle"><br><sub><b>Settings</b> — 7 themes, 4 UI styles and sound</sub></td>
    <td width="33%"><img src="docs/screenshots/settings-cloud.png" alt="Settings screen showing optional Google Drive cloud backup controls"><br><sub><b>Cloud backup</b> — optional Google Drive sync with Sign in with Google</sub></td>
    <td width="33%"><img src="docs/screenshots/emerald.png" alt="BAS screen using the Emerald layout"><br><sub><b>Emerald layout</b> — green &amp; gold with floating navigation</sub></td>
  </tr>
</table>

The screenshots are reproducible from the web build:
`bash tools/build-web.sh`, serve `build/web`, and capture at a 393×851 phone
viewport with the demo data loaded.

## Customisation & Configuration

### 1. ATO rates (`assets/rules.json`)

The "up to date" part of the app — rates by financial year, with ATO source URLs
recorded beside them:

```json
{
  "checked_on": "2026-12-28",
  "gst_rate": 0.10,
  "financial_years": {
    "2025-26": { "super_rate": 0.120 },
    "2026-27": { "super_rate": 0.120 }
  }
}
```

Set `gst_rate` to `0.0` for a GST-free business, or add the next financial year.
No code change needed.

### 2. Categories, merchants and keywords (`lib/data/au_categories.dart`)

Grouped `PresetCategory` lists (`_motorVehicle`, `_occupancy`, `_assets`, …)
flattened into `auPresetCategories`, plus two lookup maps:

```dart
const Map<String, String> auMerchantCategories = { /* 248 merchants */ };
const Map<String, String> auCategoryKeywords   = { /* 333 keywords  */ };
```

Add a `PresetCategory('Name', gstTreatment, note: '…')` to the right group and an
entry to each map. The GST treatment is what drives 1A/1B credits, so keep it
right.

### 3. Receipt photo size and quality (`lib/receipts/capture.dart`)

```dart
const int kReceiptImageMaxEdge = 1600;  // longest edge, in pixels
const int kReceiptJpegQuality  = 80;    // baseline JPEG re-encode
```

### 4. The OCR engine (chosen at compile time)

| Platform | Engine | File |
|----------|--------|------|
| Android | Google ML Kit Text Recognition v2 (bundled, offline) | `ocr_android.dart` |
| Web | Tesseract.js 6.0.1 in a Web Worker (vendored) | `ocr_web.dart` |
| Desktop / tests | Honest no-op that reports "unavailable" | `ocr_fallback.dart` |

Versions, sizes and regeneration commands: [`web/tesseract/README.md`](web/tesseract/README.md).

### 5. Demo data (`lib/data/demo_data.dart`)

The "See it with demo data" file is built by `DemoData.build` — one sole trader's
year: mortgage interest, rates, water, power, groceries, fuel, one work trip. Edit
the category tables and the month loop to change the story.

### 6. Branding

`web/manifest.json` (name, theme `#0A5A46`, shortcuts), `web/icons/` (`Icon-192/512`
plus maskable), `assets/branding/icon.png` (launcher), `web/index.html` (loader).
The launcher icon is a gold kangaroo head with Southern Cross stars on a deep
blue-teal rounded square, shared with the OpenAusBAS-Desktop companion.

### 7. Cloud backup/sync (`docs/CLOUD_SYNC.md`)

Off by default. Open **Settings → Cloud backup** and tap **Sign in with
Google**, then choose your Google account and allow Drive app-data access.
OpenAusBAS uses an app-owned OAuth client configured at build time (bundled
`assets/google_auth.json` or `--dart-define=GOOGLE_OAUTH_CLIENT_ID=...`), so
there is nothing to paste into Settings. There is no OpenAusBAS server or
account: your `.qbs` file syncs through your own Google Drive. See
[`docs/CLOUD_SYNC.md`](docs/CLOUD_SYNC.md) for the one-time publisher setup,
privacy notes and troubleshooting.

---

## Under the Hood

<details>
<summary>One OCR interface, three implementations</summary>

`lib/receipts/ocr/ocr.dart` is the whole story:

```dart
export 'ocr_fallback.dart'
    if (dart.library.io) 'ocr_android.dart'
    if (dart.library.js_interop) 'ocr_web.dart';
```

Dart can't tell Android from a Linux desktop at compile time (both have
`dart:library.io`), so desktop resolves to the Android implementation and reports
`receiptOcrAvailable == false` at runtime. An async getter decides whether the
scan button appears. Both real engines share `normaliseOcrText` from
`ocr_fallback.dart`, so text cleanup is identical and testable in a VM.

Photos are downscaled and re-encoded, but not contrast-stretched or gamma-
corrected: a full-resolution still is a far better OCR input than a video frame,
and ML Kit handles faint thermal print well on Android.

</details>

<details>
<summary>ABN validation — the ATO modulus 89</summary>

Subtract 1 from the first digit, weight each, and the sum must divide by 89:

```dart
const weights = [10, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19];

nums[0] -= 1;
sum = Σ nums[i] × weights[i];
valid ⇔ sum % 89 == 0;
```

An eleven-digit number that fails this is OCR noise, not an ABN — so it is
dropped rather than filed as a supplier.

</details>

<details>
<summary>Total and GST reconciliation</summary>

- **Total anchors** — `TOTAL`, `AMOUNT DUE`, `BALANCE`. `SUBTOTAL` is used only
  when no total exists, and that lowers confidence with a warning.
- **GST as a cross-check** — a printed `GST 10% $4.95` is compared with
  `total ÷ 11`; a mismatch is reported rather than silently claiming the credit.
- **`incl` vs `ex`** — "TOTAL EX GST" and "TOTAL INCL GST" are read differently.
- **Refunds** keep their negative sign. **Tender lines** (`EFTPOS`, `CASH`,
  `CHANGE`) are stripped so a $50 note never becomes the total.

</details>

<details>
<summary>Dates, and the future-date guard</summary>

```regex
\d{1,2}/\d{1,2}/\d{2,4}        // 12/07/26, 12/07/2026
\d{1,2}\s+[A-Z]{3,9}\s+\d{4}   // 16 JUL 2026
\d{4}-\d{2}-\d{2}              // ISO
```

`parseReceiptDate` is time-independent, so it stays deterministic and testable.
The future check lives in `parseReceipt`, which *does* know the time: receipts
print expiry dates too, and a "purchase" dated next year is dropped with a
warning.

</details>

<details>
<summary>The categoriser ladder</summary>

Six sources in descending priority, each carrying a `reason` you can read:

1. **Your history** for the same merchant — this is what makes it learn.
2. An **exact merchant** match in the 248-entry base.
3. **Keyword hits** (333) across merchant name *and* receipt text.
4. A small table of **well-known ABNs**.
5. **Amount heuristics**.
6. An "Uncategorised" fallback offering the best keyword alternatives.

It never writes to a worksheet — it prefills the editor and lets you confirm.
Confirming keeps the reason string, which is how the next receipt from the same
shop gets recognised.

</details>

<details>
<summary>One database, two platforms</summary>

The same `QbsDatabase` code runs on both: bundled SQLite over real files on
Android, SQLite compiled to WebAssembly over IndexedDB in the browser — a genuine
SQLite file either way, not JSON in localStorage. Everything sits behind
`lib/data/platform/`. Backups are `VACUUM INTO` snapshots.

</details>

<details>
<summary>The service worker (`web/sw.js`)</summary>

Flutter is built with `--pwa-strategy=none`, so this one hand-written worker owns
caching (`flutter_bootstrap.js` passes `serviceWorkerSettings: null` so Flutter
never registers its own):

| Request | Strategy |
|---------|----------|
| `install` | Best-effort precache of the shell; 404s ignored, because hashed asset names exist only after the build |
| Navigation | **Network-first** → cached `index.html`, so a redeploy is picked up and offline still works |
| Static assets | **Cache-first**: `canvaskit/`, `assets/`, fonts, Tesseract |
| Stable-named entrypoints (`main.dart.js`, `sqlite3.wasm`, OCR engine) | **Stale-while-revalidate** — they change on upgrade but can't be content-hashed |
| Never cached | `sw.js` itself, non-GET, cross-origin |

`tools/test-sw.mjs` asserts this contract in Node, with no browser.

</details>

---

## Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter / Dart 3.14** | One codebase for the Android app and the web build |
| **PySide6 (Qt for Python)** | OpenAusBAS-Desktop companion app for Windows, macOS and Linux |
| **Google ML Kit (Text Recognition v2)** | On-device OCR on Android, model bundled in the APK |
| **Tesseract.js 6.0.1 + core 6.1.2** | OCR in the browser via WebAssembly, self-hosted |
| **SQLite + SQLite WASM** | The `.qbs` ledger: real files on Android, WASM over IndexedDB on the web |
| **Service Worker + Cache API** | Offline-first caching, hand-written (no Workbox) |
| **Google Drive API (`drive.appdata`) + OAuth** | Optional cloud backup/sync with OpenAusBAS-Desktop via Sign in with Google |
| **Flutter web + CanvasKit (bundled)** | The app in the browser, no CDN |
| **`python3` stdlib `tools/serve.py`** | Dependency-free HTTPS/HTTP server with a local CA |
| **`flutter_test` + CDP headless Chrome** | 218 unit/widget tests, plus real-browser and SW checks |

---

## Project Structure

<details>
<summary>Expand to view</summary>

```text
lib/
  core/                 BAS maths, money, ATO rules, automation (pure Dart)
  services/             sound effects, Google Drive cloud sync (Flutter)
  data/
    qbs_database.dart   .qbs SQLite read/write
    au_categories.dart  164 categories, 248 merchants, 333 keywords
    demo_data.dart      the "See it with demo data" year (John Doe)
    platform/           dart:io on native, SQLite WASM + IndexedDB on web
  receipts/
    capture.dart        camera / photo library, downscale, JPEG re-encode
    ocr/                ocr.dart picks ML Kit or Tesseract at compile time
    receipt_parser.dart TOTAL/GST/ABN/date extraction (never throws)
    categoriser.dart    the six-step suggestion ladder
  ui/                   screens, theme, widgets
assets/
  rules.json            ATO rates - the file you edit each July
  branding/             launcher icon + foreground layer
  fonts/Manrope-Variable.ttf
web/                    PWA shell, copied verbatim into build/web/
  index.html            branded loader + error panel, SW registration
  manifest.json         installable manifest, icons, shortcuts
  sw.js                 the only service worker
  sqlite3.wasm          SQLite compiled to WebAssembly
  tesseract/            vendored Tesseract.js, WASM cores, eng.traineddata.gz
tools/
  build-web.sh          one-command Flutter web build
  serve.py              HTTPS/HTTP server, local CA, --check
  test-web.sh           the web/PWA verification suite
  test-sw.mjs           service-worker contract tests (Node)
  cdp_check.mjs         headless Chrome: load, console, errors, screenshot
docs/                   WEB.md, HOSTING.md, CLOUD_SYNC.md, screenshots/
                        CLOUD_SYNC.md (Google Drive backup/sync setup)
test/                   9 files - BAS maths, database, parser, OCR, UI
```

</details>

---

## Setup & Local Development

```bash
git clone https://github.com/ThatPikaga/OpenAusBAS.mobile.git
cd OpenAusBAS.mobile
flutter pub get
flutter test                    # 218 tests
flutter analyze                 # clean
```

Needs the Flutter SDK (Dart 3.14+); the Android SDK only for the APK. `python3`
for the server, `node` for the web tests, `openssl` for the CA.

```bash
bash tools/build-web.sh         # -> build/web
python3 tools/serve.py --check  # PASS/FAIL table on the build
bash tools/test-web.sh          # SW contract, manifest, icons, Tesseract, TLS
python3 tools/serve.py          # HTTPS :8443 + QR code
```

For the Android app: `flutter build apk --release --split-per-abi` — the arm64
APK is the one for modern phones.

### Hosting

The public copy is deployed to **GitHub Pages** automatically by
`.github/workflows/pages.yml` on every push to `master`:

**https://thatpikaga.github.io/OpenAusBAS.mobile/**

The workflow builds with `BASE_HREF=/OpenAusBAS.mobile/`, publishes
`build/web`, and writes `version.json` (from `pubspec.yaml`) so running
installs can detect newer builds. You can also upload `build/web` as-is to
Cloudflare Pages, Netlify, Vercel or any web server; all paths are relative, so
a sub-path deployment works (pass `BASE_HREF=/your/path/` to
`tools/build-web.sh`).

For a temporary link to share an install window, `cloudflared tunnel --url
http://127.0.0.1:8080` gives a publicly trusted certificate, which iOS and
Android require for install and service-worker registration. The URL is
ephemeral, and the app keeps working offline once installed.

---

## Offline, PWA & Platform Capabilities

| Platform | Support |
|----------|---------|
| **Android (APK)** | Bundled ML Kit — OCR works in airplane mode, first run included. |
| **Android (PWA)** | Chrome generates a WebAPK: own icon and splash screen. |
| **iOS (PWA only)** | Safari → **Share → Add to Home Screen**; `apple-mobile-web-app-*` meta tags hide Safari UI and respect safe-area insets. No native iOS build. |
| **Linux desktop** | `linux/` compiles for development; OCR reports unavailable rather than failing silently. The full desktop companion is **OpenAusBAS-Desktop** (PySide6). |
| **Offline** | Cache-first service worker after the first visit; ledger persists in SQLite (files on Android, WASM + IndexedDB on web). Optional Google Drive sync stays off until you tap **Sign in with Google**. |
| **Browsers** | Android — Chrome, Samsung Internet, Edge (install prompt supported). iOS — Safari only for installation. Desktop — Chrome, for device emulation. |

---

## Contributing

1. Fork the repository.
2. Create your branch (`git checkout -b feature/AmazingFeature`).
3. Keep the layering: `lib/core/` stays pure Dart (no Flutter, no `dart:io`),
   platform code stays behind `lib/data/platform/`, and the parser must never
   throw on bad input.
4. Run `flutter test`, `flutter analyze` and `bash tools/test-web.sh`.
5. Open a Pull Request.

Tax figures change. If you update a rate in `assets/rules.json`, cite the ATO
source in the same commit.

---

## License

Distributed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

> Not tax advice, and it does not lodge anything. Check every figure against the
> ATO or your accountant.
