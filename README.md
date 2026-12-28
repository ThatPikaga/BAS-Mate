# BAS Mate

Australian BAS, GST and PAYG bookkeeping that stays on your device — an Android
app and a self-hosted web app (PWA) built from the same code.

Your books live in a plain SQLite `.qbs` file you own. There is no account, no
upload, and nothing is sent anywhere unless you tap "check for rate updates".

---

## What it does

### The BAS itself
- Every ATO label worked out from your transactions: **G1, G2, G3, 1A, 1B,
  G10, G11, W1–W5, 5A, 5B, 6A, 6B, 1C–1F, 7, 7C, 7D, 8A, 8B and 9**.
- Quarterly view (Q1 Jul–Sep … Q4 Apr–Jun) plus an annual view, with
  "you owe / the ATO owes you" as the headline number.
- Cash-basis GST, business-use percentages, capital vs non-capital purchases,
  GST-free/input-taxed/export treatment, PAYG instalment methods (T1×T2,
  T7/T8/T9/T11), fuel tax credits, WET and LCT labels.
- Validation before you lodge: dates outside the year, missing categories, 0%
  business use, negative amounts, and annual-vs-quarters mismatches.

### Receipt scanning (the point of the app)
1. Tap **Scan** on the Records screen (or the camera in the app bar).
2. Point at the receipt, or pick a screenshot from your photos.
3. Text is read **on the device** — Google ML Kit in the Android app, Tesseract
   in the browser. Nothing is uploaded.
4. The app pulls out the **merchant, ABN (checksum-validated), date, total and
   GST**, then suggests a category.
5. Check the one screen it shows you, tap **Add expense** — the photo is stored
   in the ledger against the row.

It understands Australian receipts: `TOTAL INCL GST`, `GST 10% $4.95`,
`SUBTOTAL`/`TOTAL EX GST`, `EFTPOS`/`CASH` tender lines, `12/07/26`,
`16 JUL 2026`, refunds, and OCR noise (`rn`→`m`, `O`→`0`).

### Categories that match how Australians actually claim
164 categories with the right GST treatment baked in — fuel, tolls, tools,
tyres, registration & CTP (GST-free), bank and merchant fees (input-taxed, so
**no** 1B credit), council rates and water (GST-free), home office, insurance,
software, freight, professional fees, PPE, donations, capital equipment and the
rest. A 248-entry merchant knowledge base (Bunnings, Ampol, Woolworths, Telstra,
Xero, Uber, Officeworks…) and 333 receipt keywords do the matching, and the app
**learns**: file Bunnings once and every later Bunnings receipt is suggested for
the same category.

### Automation
- **BAS due-date countdown** (28 Oct / 28 Feb / 28 Apr / 28 Jul) with overdue
  warnings, and super guarantee dates.
- **Tax invoice reminders**: over $82.50 (incl GST) you need one to claim the
  credit, and the app says so before you save.
- **Duplicate detection**: the same merchant, amount and rough date twice is
  flagged before it doubles your GST credit.
- **Recurring bills**: subscriptions, rent and insurance are spotted from the
  ledger with their likely next date.
- **GST checks**: a GST-free or input-taxed purchase claiming a credit, GST that
  doesn't match amount ÷ 11, or a big purchase with no GST at all — each one
  taps through to the row that needs fixing.
- **Instant asset write-off** notes on capital purchases for the year.
- Quarter coverage, so an empty quarter stands out before you lodge.

### The rest
- Income, expense and wage records with GST and super worked out for you.
- Reports: profit & loss, GST summary, category breakdown, quarterly
  comparison, PAYG/super, CSV export for your accountant.
- A BAS calculator for "what if" numbers, plus share/copy of the summary.
- Backups: a SQLite snapshot is written automatically before the first change to
  a file, and you can take one any time. Restore from Settings → Backups.
- Import and export `.qbs` files, so nothing is trapped in the app.

---

## Install

### Android (APK)
```bash
flutter build apk --release --split-per-abi
```
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` is the one for modern
phones (~35 MB). Copy it to the phone and open it; allow "install unknown apps"
for your file manager.

### Web app / PWA (any phone, no Android needed)
```bash
bash tools/build-web.sh     # builds build/web (needs the Flutter SDK)
python3 tools/serve.py      # HTTPS on :8443, prints a QR code for the phone
```
Scan the QR code, install the one-time certificate, then "Add to Home screen".
The app then runs offline and keeps its ledger in the browser's storage.

- Plain-English guide: [`docs/WEB.md`](docs/WEB.md)
- Hosting, certificates, caching, systemd: [`docs/HOSTING.md`](docs/HOSTING.md)
- `python3 tools/serve.py --check` validates a build before you serve it.

**Back up.** Browser storage can be cleared by the browser, by "clear site
data", or by uninstalling. Export a `.qbs` copy from Settings → Data and keep it
somewhere real.

---

## Development

```bash
flutter test                    # 218 tests
flutter analyze                 # clean
flutter build apk --release --split-per-abi
bash tools/build-web.sh
```

Layout:
```
lib/core/         BAS maths, money, ATO rules, automation (pure Dart)
lib/data/         .qbs SQLite read/write, controller, platform file system
lib/data/platform/  dart:io on native, SQLite WASM + IndexedDB on web
lib/receipts/     capture, OCR (ML Kit / Tesseract), parser, categoriser
lib/ui/           screens in the app's own style
web/              PWA shell: index.html, manifest, sw.js, vendored Tesseract
tools/            serve.py, build-web.sh, headless browser smoke test
docs/             WEB.md, HOSTING.md
```

The same `QbsDatabase` code runs on both platforms: on Android it uses the
bundled SQLite over real files, in the browser SQLite compiled to WebAssembly
over IndexedDB. See `lib/data/platform/`.

---

Not tax advice, and it does not lodge anything. Check every figure against the
ATO or your accountant. MIT licensed.
