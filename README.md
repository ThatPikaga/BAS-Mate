<p align="center">
  <img src="assets/branding/icon.png" alt="BAS Mate app icon" width="128" height="128" />
</p>

# 🧾 BAS Mate

[![PWA](https://img.shields.io/badge/PWA-Offline--first-blue?logo=pwa)](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps)
[![Flutter](https://img.shields.io/badge/Flutter-Android_+_Web-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![ML Kit](https://img.shields.io/badge/ML_Kit-On--device_OCR-4285F4?logo=google&logoColor=white)](https://developers.google.com/ml-kit/vision/text-recognition/v2)
[![Tesseract.js](https://img.shields.io/badge/Tesseract.js-6.0.1-9cf?logo=github)](https://github.com/naptha/tesseract.js)
[![SQLite](https://img.shields.io/badge/SQLite-WASM_+_IndexedDB-003B57?logo=sqlite&logoColor=white)](https://sqlite.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

> **Australian BAS, GST and PAYG bookkeeping that stays on your device** — one Flutter codebase that ships as an Android APK *and* as a self-hosted PWA. Your books live in a plain SQLite `.qbs` file you own. No account, no upload, and nothing is sent anywhere unless you tap "check for rate updates".

---

## Table of Contents

<details>
<summary>📖 Click to expand</summary>

- [Features](#features)
- [How to Use](#how-to-use)
- [Customisation & Configuration](#customisation--configuration)
- [Under the Hood](#under-the-hood)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Development Process & AI Collaboration](#-development-process--ai-collaboration)
- [Setup & Local Development](#-setup--local-development)
- [Hosting the PWA](#hosting-the-pwa)
- [Offline, PWA & Platform Capabilities](#offline-pwa--platform-capabilities)
- [Contributing](#-contributing)
- [License](#-license)

</details>

---

## Features

| Category | Description |
|----------|-------------|
| **The BAS itself** | Every ATO label worked out from your transactions: **G1, G2, G3, 1A, 1B, G10, G11, W1–W5, 5A, 5B, 6A, 6B, 1C–1F, 7, 7C, 7D, 8A, 8B and 9** – quarterly (Q1 Jul–Sep … Q4 Apr–Jun) and annual, with "you owe / the ATO owes you" as the headline number. |
| **Receipt scanning** | Point at a receipt (or pick a screenshot). Text is read **on the device**, then merchant, ABN, date, total and GST are pulled out and a category is suggested. One review screen, then *Add expense*. The photo is stored against the row. |
| **Understands AU receipts** | `TOTAL INCL GST`, `GST 10% $4.95`, `SUBTOTAL` / `TOTAL EX GST`, `EFTPOS` / `CASH` tender lines, `12/07/26`, `16 JUL 2026`, refunds, and OCR noise (`rn`→`m`, `O`→`0`). |
| **Categories that match reality** | **164 categories** with the right GST treatment baked in, a **248-entry merchant knowledge base** and **333 receipt keywords** – and it **learns**: file Bunnings once and every later Bunnings receipt is suggested for that category. |
| **Validation before you lodge** | Dates outside the year, missing categories, 0% business use, negative amounts, annual-vs-quarters mismatches, an ABN that fails the ATO checksum, and GST that doesn't equal total ÷ 11. |
| **Australian tax treatment** | Cash-basis GST, business-use percentages, capital vs non-capital purchases, GST-free / input-taxed / export treatment, PAYG instalment methods (T1×T2, T7/T8/T9/T11), fuel tax credits, WET and LCT labels. |
| **Automation** | BAS due-date countdown (28 Oct / 28 Feb / 28 Apr / 28 Jul) with overdue warnings, super guarantee dates, tax-invoice reminders over $82.50, duplicate detection, recurring bills, and instant asset write-off notes. |
| **Ledger & reports** | Income, expense and wage records with GST and super worked out; profit & loss, GST summary, category breakdown, quarterly comparison, PAYG/super, CSV export for your accountant. |
| **You own the file** | Everything is a standard SQLite `.qbs` file. A snapshot is written automatically before the first change, backups are one tap, and import/export means nothing is trapped. |
| **Works offline** | Android: ML Kit is bundled in the APK. Web: Tesseract.js is vendored into the build. No CDN, no internet, no telemetry. |

---

## How to Use

<details>
<summary>📲 Install — Android APK</summary>

```bash
flutter build apk --release --split-per-abi
```

`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` is the one for modern
phones (~34 MB). Copy it to the phone and open it; allow "install unknown apps"
for your file manager.

</details>

<details>
<summary>🌐 Install — PWA (Android and iOS, no store)</summary>

```bash
bash tools/build-web.sh     # builds build/web (needs the Flutter SDK)
python3 tools/serve.py      # HTTPS on :8443, prints a QR code for the phone
```

Scan the QR code, install the one-time certificate, then add it to the home screen.

- **Android / Chrome** – open the link → ⋮ menu → **Install app**.
- **iOS / Safari** – open the link → **Share** → **Add to Home Screen**.
  (Safari only; Chrome on iOS cannot install a PWA.)

Once installed it runs offline and keeps its ledger in the browser's storage.
Plain-English guide: [`docs/WEB.md`](docs/WEB.md). Hosting details:
[`docs/HOSTING.md`](docs/HOSTING.md).

</details>

<details>
<summary>🧾 Scan a receipt</summary>

1. Tap **Scan** on the Records screen (or the camera in the app bar).
2. Point at the receipt, or pick a screenshot from your photos.
3. Text is read on the device – Google ML Kit in the Android app, Tesseract in
   the browser. Nothing is uploaded.
4. The app pulls out **merchant, ABN (checksum-validated), date, total and GST**,
   then suggests a category.
5. Check the one screen it shows you, tap **Add expense**.

No camera handy? Type the expense in by hand – scanning is an accelerator, not a
requirement.

</details>

<details>
<summary>📊 Read the BAS</summary>

1. Choose the quarter (or the year) on the BAS screen.
2. Each ATO label shows where its number came from – tap through to the rows.
3. **Validation** lists anything that would be rejected or questioned.
4. "You owe / the ATO owes you" is the headline, plus the due date.
5. Share or copy the summary, or use the calculator for "what if" numbers.

</details>

<details>
<summary>💾 Back up (please read this one)</summary>

Browser storage can be cleared by the browser, by "clear site data", or by
uninstalling. On Android, an uninstall takes the app's private storage with it.

Export a `.qbs` copy from **Settings → Data** and keep it somewhere real. Restore
from **Settings → Backups**.

</details>

---

## Customisation & Configuration

### 1. ATO rates and thresholds (`assets/rules.json`)

This file is the "up to date" part of the app – rates by financial year, with the
ATO source URLs recorded next to them:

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

Change `gst_rate` to `0.0` for a GST-free business, or add the next financial
year as the ATO publishes it. No code change needed.

### 2. Categories, merchants and keywords (`lib/data/au_categories.dart`)

The taxonomy is a set of grouped `PresetCategory` lists (`_motorVehicle`,
`_occupancy`, `_assets`, …) flattened into `auPresetCategories`, plus two lookup
maps:

```dart
const Map<String, String> auMerchantCategories = { /* 248 merchants */ };
const Map<String, String> auCategoryKeywords   = { /* 333 keywords  */ };
```

Add a `PresetCategory('Name', gstTreatment, note: '…')` to the group that fits,
and an entry to each map. GST treatment per category is what drives 1A/1B
credits, so keep it right.

### 3. Receipt photo size and quality (`lib/receipts/capture.dart`)

```dart
const int kReceiptImageMaxEdge  = 1600;  // longest edge, in pixels
const int kReceiptJpegQuality   = 80;    // baseline JPEG re-encode
```

Smaller means a smaller `.qbs` file; bigger means better OCR on fine print.
1600 px is the balance the tests are built around.

### 4. The OCR engine (chosen at compile time)

| Platform | Engine | Where |
|----------|--------|-------|
| Android | Google ML Kit Text Recognition v2 (bundled, offline) | `lib/receipts/ocr/ocr_android.dart` |
| Web | Tesseract.js 6.0.1 in a Web Worker (vendored) | `lib/receipts/ocr/ocr_web.dart` |
| Desktop / tests | Honest no-op that reports "unavailable" | `lib/receipts/ocr/ocr_fallback.dart` |

The UI only imports `lib/receipts/ocr/ocr.dart`, which picks the implementation
at compile time. Tesseract's exact versions, sizes and regeneration commands are
documented in [`web/tesseract/README.md`](web/tesseract/README.md).

### 5. Branding and PWA identity

- `web/manifest.json` – name, theme colour (`#0A5A46`), background (`#EEF5F4`),
  icons and the two home-screen shortcuts (Add expense, View BAS).
- `web/icons/` – `Icon-192/512` plus `Icon-maskable-*`. Replace all four.
- `assets/branding/icon.png` – the Android launcher icon source.
- `assets/fonts/Manrope-Variable.ttf` – the app's single font.
- `web/index.html` – the branded loader and error panel shown before Flutter
  boots.

---

## Under the Hood

<details>
<summary>⚡ One OCR interface, three implementations</summary>

`lib/receipts/ocr/ocr.dart` is the whole story:

```dart
export 'ocr_fallback.dart'
    if (dart.library.io) 'ocr_android.dart'
    if (dart.library.js_interop) 'ocr_web.dart';
```

Dart cannot tell Android and a Linux desktop apart at compile time (both have
`dart:library.io`), so desktop builds resolve to the Android implementation and
report `receiptOcrAvailable == false` at runtime. The async getter decides
whether the scan button appears – the OS never guesses.

The two engines share `normaliseOcrText` / `normaliseConfidence` from
`ocr_fallback.dart`, so text cleanup is identical on both and testable in a VM.

</details>

<details>
<summary>🔢 ABN validation — the ATO modulus 89</summary>

An ABN is eleven digits. Subtract 1 from the first, weight each digit, and the
sum must divide cleanly by 89:

```dart
const weights = [10, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19];

nums[0] -= 1;
sum = Σ nums[i] × weights[i];
valid ⇔ sum % 89 == 0;
```

An eleven-digit number on a receipt that fails this is OCR noise, not an ABN – so
it is dropped instead of being filed as a supplier.

</details>

<details>
<summary>🧮 Total and GST reconciliation</summary>

Receipts disagree with themselves, so every number is checked three ways:

- **Total anchors** – `TOTAL`, `AMOUNT DUE`, `BALANCE`. `SUBTOTAL` is only used
  when no total line exists, and that downgrades confidence with a warning.
- **GST as a cross-check** – a printed `GST 10% $4.95` is compared against
  `total ÷ 11`. A mismatch is reported instead of silently claiming the credit.
- **`incl` vs `ex`** – "TOTAL EX GST" and "TOTAL INCL GST" are read differently,
  because one is the invoice value and the other is the amount paid.
- **Refunds** keep their negative sign; **tender lines** (`EFTPOS`, `CASH`,
  `CHANGE`) are stripped so a $50 note never becomes the total.

</details>

<details>
<summary>📅 Dates, and the future-date guard</summary>

Three written formats are accepted:

```regex
\d{1,2}/\d{1,2}/\d{2,4}      // 12/07/26, 12/07/2026
\d{1,2}\s+[A-Z]{3,9}\s+\d{4} // 16 JUL 2026, 16 July 2026
\d{4}-\d{2}-\d{2}            // ISO
```

`parseReceiptDate` is deliberately time-independent, so it stays deterministic
and testable. The future-date check lives in `parseReceipt`, which *does* know
the current time: receipts print expiry dates too, and a "purchase" dated next
year is dropped with a warning rather than filed.

</details>

<details>
<summary>🏷️ The categoriser ladder</summary>

Six sources, consulted in descending priority, and every suggestion carries a
`reason` you can read:

1. **Your own history** for the same merchant – this is what makes it learn.
2. An **exact merchant match** in the 248-entry base.
3. **Keyword hits** (333) across merchant name *and* receipt text.
4. A small table of **well-known ABNs**.
5. **Amount heuristics**.
6. An "Uncategorised" fallback, with the best keyword alternatives offered.

It never writes to a worksheet. It prefills the editor and lets you confirm –
which is also why confirming keeps the reason string: that's how the next
receipt from the same shop gets recognised.

</details>

<details>
<summary>💾 One database, two platforms</summary>

The same `QbsDatabase` code runs on both:

- **Android** – bundled SQLite over real files.
- **Browser** – SQLite compiled to WebAssembly running over IndexedDB, so the
  `.qbs` file is a genuine SQLite database, not a JSON blob in localStorage.

Both sides sit behind `lib/data/platform/`, which is why every screen works
unchanged on either platform. Backups are `VACUUM INTO` snapshots.

</details>

<details>
<summary>📴 The service worker (`web/sw.js`)</summary>

Flutter is built with `--pwa-strategy=none`, so this one hand-written worker owns
caching (and `flutter_bootstrap.js` passes `serviceWorkerSettings: null` so
Flutter never registers its own):

| Request | Strategy |
|---------|----------|
| `install` | Best-effort precache of the app shell; a 404 is ignored because the hashed asset names only exist after the build |
| Navigation | **Network-first**, falling back to the cached `index.html` – a redeployed build is picked up, offline still works |
| Static assets | **Cache-first**, filled on success: `canvaskit/`, `assets/`, fonts, Tesseract |
| Stable-named entrypoints (`main.dart.js`, `sqlite3.wasm`, OCR engine) | **Stale-while-revalidate** – they change on upgrade but cannot be content-hashed |
| Never cached | `sw.js` itself, non-GET, and anything cross-origin |

Every cache write is guarded, so a failed write can never break the network
response. `tools/test-sw.mjs` asserts this contract in Node, with no browser.

</details>

<details>
<summary>🔒 Exactly one network request exists</summary>

`package:http` is imported in exactly one file. The whole app makes a single
kind of request:

```dart
// lib/data/rules_repository.dart
const String rulesUrl =
    'https://raw.githubusercontent.com/ThatPikaga/OpenAusBAS/master/rules.json';
```

It runs only when you explicitly tap **check for rate updates**, and it fetches a
small JSON file of ATO rates – no ledger data is ever in the request. Everything
else (the two links in Settings) is `url_launcher` opening a browser page you
asked for. There is no analytics, no crash reporting and no account.

</details>

<details>
<summary>🚫 What we deliberately do <em>not</em> do</summary>

Being honest about the scanning stack, since it differs from a typical
label-scanner PWA:

- **No barcode/DataMatrix decoding.** Receipts carry their totals as printed
  text, not as structured 2D codes, so ZXing-style decoding would add weight and
  buy nothing. (The sibling D-Scanner app needs it for freight labels; this one
  does not.)
- **No live camera stream.** Photos go through the platform camera intent or the
  photo library (`image_picker`), not `getUserMedia`. That avoids permission and
  media-pipeline differences across Android WebView and iOS Safari, and gives a
  full-resolution still instead of a compressed video frame.
- **No image preprocessing before OCR.** Photos are downscaled (1600 px) and
  re-encoded (JPEG 80) but not contrast-stretched or gamma-corrected. That is a
  deliberate trade: a still photo is a much better input than a video frame, ML
  Kit handles faint print on Android well, and every pixel-processing step would
  have to be written twice (Dart for Android, `dart:ui` for web). It does mean a
  dim, low-contrast photo can OCR poorly in the browser – the review screen shows
  what was read, and typing it in always works.

</details>

---

## Tech Stack

| Technology | Purpose |
|------------|---------|
| **Flutter / Dart 3.14** | One codebase for the Android APK and the web build |
| **Google ML Kit (Text Recognition v2)** | On-device OCR in the Android app, model bundled in the APK |
| **Tesseract.js 6.0.1 + tesseract.js-core 6.1.2** | OCR in the browser via WebAssembly, self-hosted and offline |
| **SQLite (sqlite3 dart) + SQLite WASM** | The `.qbs` ledger; real files on Android, WASM over IndexedDB on the web |
| **Service Worker + Cache API** | Offline-first PWA caching (hand-written, no Workbox) |
| **Flutter web + CanvasKit (bundled)** | The app itself in the browser, with no CDN dependency |
| **`python3` stdlib `tools/serve.py`** | Dependency-free HTTPS/HTTP static server with a local CA |
| **`cloudflared`** | Optional temporary public link for sharing an install window |
| **`flutter_test` + CDP headless Chrome** | 218 unit/widget tests, plus real-browser and service-worker checks |

---

## Project Structure

<details>
<summary>📂 Expand to view</summary>

```text
lib/
  core/                 BAS maths, money, ATO rules, automation (pure Dart)
  data/
    qbs_database.dart   .qbs SQLite read/write
    app_controller.dart App state and the workflow
    au_categories.dart  164 categories, 248 merchants, 333 keywords
    rules.json          -> assets/rules.json (rates by financial year)
    platform/           dart:io on native, SQLite WASM + IndexedDB on web
  receipts/
    capture.dart        camera / photo library, downscale, JPEG re-encode
    ocr/                ocr.dart picks ML Kit or Tesseract at compile time
    receipt_parser.dart TOTAL/GST/ABN/date extraction (pure Dart, never throws)
    categoriser.dart    the six-step suggestion ladder
    decision.dart       what the review screen shows
  ui/                   screens, theme, widgets (Manrope, the app's own style)
assets/
  rules.json            ATO rates - the file you edit each July
  branding/             launcher icon and its foreground layer
  fonts/Manrope-Variable.ttf
web/                    PWA shell, copied verbatim into build/web/
  index.html            branded loader + error panel, SW registration
  flutter_bootstrap.js  loader config (serviceWorkerSettings: null)
  manifest.json         installable manifest, icons, shortcuts
  sw.js                 the only service worker
  sqlite3.wasm          SQLite compiled to WebAssembly
  tesseract/            vendored Tesseract.js, WASM cores, eng.traineddata.gz
  icons/                Icon-192/512 + maskable variants
tools/
  build-web.sh          one-command Flutter web build
  serve.py              HTTPS/HTTP static server, local CA, --check
  test-web.sh           the whole web/PWA verification suite
  test-sw.mjs           service-worker contract tests (Node, no browser)
  cdp_check.mjs         headless Chrome: load, console, errors, screenshot
docs/
  WEB.md                plain-English PWA guide for the person holding the phone
  HOSTING.md            servers, ports, certificates, caching, systemd
test/                   9 files - BAS maths, database, parser, OCR, UI
```

</details>

---

## 🔧 Development Process & AI Collaboration

This project was built in a **single-day sprint** with an AI-augmented workflow:
five parallel agent work streams, each with a written brief and its own log, all
merged into one app.

### Why I Think This Was Rapid

- **Strict file ownership.** Each brief named the *only* files an agent could
  touch – e.g. Agent A owned `lib/receipts/receipt_parser.dart` and its test, and
  was forbidden from touching `lib/` otherwise. Five agents in one working tree,
  no collisions.
- **Contracts written first.** `lib/receipts/models.dart` was the interface every
  agent coded against, so the parser, categoriser and review UI were built
  simultaneously without integration archaeology.
- **Offline-first by design.** Nothing is stored externally and everything is
  processed client-side, so there was no auth, no user management and no data
  pipeline to build.
- **Verification as a deliverable.** Every stream ended with `flutter analyze`
  clean and tests passing – plus a 5,000-input fuzz run on the receipt parser
  that must never throw.

### The Five Work Streams

| Agent | Brief | Delivered |
|-------|-------|-----------|
| **A** | Receipt text parser (pure Dart) | `receipt_parser.dart` – TOTAL/GST/ABN/date heuristics, 20+ realistic receipt scenarios |
| **B** | Category taxonomy | 164 categories with GST treatment, 248 merchants, 333 keywords, learning from history |
| **C** | Web/PWA shell and self-hosting | `manifest.json`, hand-written `sw.js`, vendored Tesseract, `serve.py`, `docs/WEB.md`, `docs/HOSTING.md` |
| **D** | Platform OCR engines | ML Kit on Android, Tesseract.js in a Worker on web, shared normalisation helpers |
| **E** | Review UI | The review screen, scan progress panel, and their widget tests |

### My Role & Interventions

| Area | Contribution |
|------|--------------|
| **Architecture & Briefs** | Split the app into five independent streams with explicit file ownership and exact public APIs, so agents could not step on each other. |
| **Tax domain decisions** | Which ATO labels to compute, cash-basis GST, business-use percentages, GST-free vs input-taxed treatment, PAYG methods, the $82.50 tax-invoice threshold. |
| **UX & visual design** | The review flow that shows exactly one confirmable screen, the "you owe" headline, validation wording, Manrope, and the green/navy palette. |
| **Debugging & validation** | Resolving the deliberate deviations the agents flagged (e.g. keeping date parsing time-independent), and wiring the modules together. |

### AI Models Used

- **Primary:** an agentic coding assistant running against the local repo.
- **Verification:** `flutter test` (218 tests), `flutter analyze`, `tools/test-web.sh`
  and headless Chrome via `tools/cdp_check.mjs` – real browser, real service
  worker, real console errors.

---

## 🚀 Setup & Local Development

### Prerequisites

- **Flutter SDK** (stable, Dart 3.14+) – the Android and web builds.
- **Android SDK** – only for the APK.
- `python3` for the server, `node` for the web tests, `openssl` for the CA.

### Run it

```bash
git clone https://github.com/ThatPikaga/OpenAusBAS.git
cd OpenAusBAS
flutter pub get
flutter test                    # 218 tests
flutter analyze                 # clean

bash tools/build-web.sh         # -> build/web
python3 tools/serve.py          # HTTPS :8443 + QR code
```

`flutter run -d linux` works on the desktop, but OCR is unavailable there (the
app says so instead of pretending).

### Verify before you ship

```bash
python3 tools/serve.py --check        # PASS/FAIL table on build/web
bash tools/test-web.sh                # SW contract, manifest, icons, Tesseract, TLS
node tools/cdp_check.mjs http://127.0.0.1:8080/ /tmp/shot.png 15000
```

---

## Hosting the PWA

`build/web` is a plain static folder, so any static host works.

### Temporary public link (share an install window)

Useful for letting someone install the app without a permanent deployment. The
link dies when the tunnel process does — and the installed app keeps working
offline, because the service worker has already cached everything.

```bash
python3 tools/serve.py --http --bind 127.0.0.1 --port 8080 &
cloudflared tunnel --url http://127.0.0.1:8080
# prints https://<random-words>.trycloudflare.com
```

This gives a **publicly trusted certificate**, which is what iOS Safari and
Android Chrome require for install and service-worker registration. A LAN
address with a self-signed certificate cannot do this.

> ⚠️ The quick-tunnel URL is **ephemeral** – every restart produces a new one.
> Use it to share an install window, not as a permanent address.

### Permanent hosting

Upload `build/web` as-is to Cloudflare Pages, Netlify, Vercel or any web server —
`main.dart.js`, `sqlite3.wasm`, `tesseract/` and `sw.js` all use relative paths,
so a sub-path deployment works. For a computer you control (ports, TLS, systemd),
see [`docs/HOSTING.md`](docs/HOSTING.md).

---

## Offline, PWA & Platform Capabilities

| Platform | Support |
|----------|---------|
| **Android (APK)** | • Bundled ML Kit – OCR works in airplane mode, first run included. <br> • Own launcher icon, no browser UI. |
| **Android (PWA)** | • Chrome generates a **WebAPK** – own icon and splash screen. <br> • Tesseract.js OCR from the vendored copy. |
| **iOS (PWA only)** | • Safari → **Share → Add to Home Screen** (Chrome on iOS cannot install). <br> • `apple-mobile-web-app-*` meta tags hide Safari UI, safe-area insets respected. <br> • **There is no native iOS build** – `ios/` is not in the repo. |
| **Linux desktop** | • `linux/` compiles for development; OCR reports unavailable rather than silently failing. |
| **Offline** | • Cache-first service worker after the first visit – works in airplane mode. <br> • Ledger persists in SQLite (files on Android, WASM + IndexedDB on the web). |

### 🌐 Browser Compatibility

- **Android**: Chrome, Samsung Internet, Edge — install prompt supported.
- **iOS**: **Safari only** for installation; the same page in another browser
  will not offer "Add to Home Screen".
- **Desktop**: Chrome, for testing with DevTools device emulation.

### One caveat about browser storage

Android's WebAPK storage and iOS home-screen storage survive normal restarts, but
they are still browser storage: "clear site data", storage pressure, or an
uninstall can take the ledger with it. The app snapshots a `.qbs` before the
first edit, but **export a copy regularly** — Settings → Data.

---

## 🤝 Contributing

Contributions are welcome! Please open an issue or submit a pull request for any
improvements, bug fixes, or new features.

1. Fork the repository.
2. Create your feature branch (`git checkout -b feature/AmazingFeature`).
3. Keep the layering: `lib/core/` stays pure Dart (no Flutter, no `dart:io`),
   platform code stays behind `lib/data/platform/`, and the parser must never
   throw on bad input.
4. Run `flutter test`, `flutter analyze` and `bash tools/test-web.sh` before
   pushing.
5. Open a Pull Request.

Tax figures change. If you update a rate in `assets/rules.json`, cite the ATO
source in the same commit.

---

## 📄 License

Distributed under the **MIT License**. See the [LICENSE](LICENSE) file for full
details.

---

> **Not tax advice, and it does not lodge anything.** Check every figure against
> the ATO or your accountant.
> *Made with Flutter, ML Kit, Tesseract.js and SQLite.*
