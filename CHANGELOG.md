# Changelog

## 0.4.0

### Added

- **First-launch guided tour**: after onboarding, a step-by-step coach-mark
  tour highlights the BAS, Records, Reports, Calculator and Settings tabs.
  It has Back, Skip and Done controls, remembers that it has been seen, and
  can be replayed any time from **Settings → Tutorial**.
- **Web/PWA update prompt**: the hosted web app checks `version.json` on the
  same origin on launch, resume and periodically. When a newer build is
  deployed it shows **New version available** with Later / Update; updating
  activates the new service worker, clears stale caches and reloads into the
  new version.
- BAS home quick actions now use the same add flows as the Records tab,
  including the scan-receipt / type-it-in choice for expenses.

### Changed

- Web builds now bake the version and build number from `pubspec.yaml` via
  `--dart-define` and publish `version.json` alongside `index.html`.

## 0.3.0

### Added

- **Four new themes**: **Ocean** (cool blue and teal), **Sunset** (warm amber
  and terracotta with floating navigation), **Violet** (purple and slate with a
  gold accent) and **High Contrast** (accessible black, white and yellow with
  strong borders). Together with Classic, Emerald and Compact there are now
  **seven themes** in Settings → Appearance.
- **Independent UI styles**: **Rounded** (default), **Flat**, **Sharp** and
  **Outlined** in Settings → Appearance. Shapes, borders and elevation can be
  changed without changing the colour theme or navigation.
- **Duplicate confirmation**: before adding or saving income, expenses, wages
  or categories that match an existing entry, OpenAusBAS asks for confirmation
  and offers an **Add anyway?** choice.

### Changed

- Google Drive cloud backup now uses a single-click **Sign in with Google**
  flow. The Client ID field was removed from Settings; OAuth credentials are
  app-owned and configured at build time via the bundled
  `assets/google_auth.json` asset or `--dart-define=GOOGLE_OAUTH_CLIENT_ID=...`.
  Legacy stored client IDs still work silently as a fallback.

## 0.2.0

### Added

- Optional **Google Drive backup & sync** using your own Google OAuth client
  (shared `openausbas-sync.qbs` appdata file with OpenAusBAS-Desktop).
  Auto-pulls remote changes on open, debounced auto-upload after data changes,
  manual Sync now / Disconnect / Auto sync controls, and timestamped conflict
  backups. Stays local and offline when disconnected. See
  [`docs/CLOUD_SYNC.md`](docs/CLOUD_SYNC.md).
- **Category search** in the transaction category picker for income, expenses
  and wages, and in the Categories sheet for editing or adding categories.
- **Three UI layouts** in Settings: **Classic** (default original look),
  **Emerald** (modern green & gold with floating pill navigation) and
  **Compact** (denser, smaller navigation).
- Subtle **sound effects** (tap, success, delete) on key actions, with a
  **Sound effects** toggle in Settings.

### Changed

- Renamed the app to **OpenAusBAS** across the interface, Android launcher,
  web/PWA manifest and shell, Linux window title, docs and release artifacts.
- Onboarding now uses the OpenAusBAS name and the shared dark blue & gold
  kangaroo-head / Southern Cross app icon.
- Linked the companion desktop app, **OpenAusBAS-Desktop** (PySide6), from the
  README, and updated cloud-sync/project docs.

### Fixed

- Cloud-pulled `.qbs` files are validated before replacing local data, and both
  local and remote copies are preserved as backups on conflict.
- Disconnecting cloud sync clears the stored sync markers so reconnecting to a
  different Google account starts safely from a fresh comparison.

## 0.1.0

- First release: Australian BAS, GST and PAYG bookkeeping in a PWA, with
  on-device receipt scanning/OCR, 164 categories, reports, automation,
  validation, backups and `.qbs` import/export.
