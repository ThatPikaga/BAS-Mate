# Changelog

## Unreleased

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
