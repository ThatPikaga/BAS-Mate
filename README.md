# bas_mate

A new Flutter project.

## Web / PWA

BAS Mate also runs as a **self-hosted web app**: the same Flutter build, served
from your own computer, opened on your phone over Wi-Fi, installed to the home
screen and working offline. Your books stay in the browser on your device - no
cloud, no account.

```bash
bash tools/build-web.sh     # build build/web (needs the Flutter SDK)
python3 tools/serve.py      # HTTPS on :8443, prints a QR code for the phone
python3 tools/serve.py --check            # validate the build folder
bash tools/test-web.sh      # the whole web/PWA test suite (no Dart build needed)
```

The first run creates a local certificate authority in `certs/` (git-ignored) so
the phone can install the app and keep working offline. Scan the QR code, install
the certificate once, then "Add to Home screen".

- Plain-English guide: [`docs/WEB.md`](docs/WEB.md)
- Hosting, certificates, caching, systemd: [`docs/HOSTING.md`](docs/HOSTING.md)

**Back up.** The web build stores its SQLite database in browser storage.
Clearing site data deletes your books; export a `.qbs` copy from
Settings → Data and keep it somewhere real.
