# Google Drive backup & sync (OpenAusBAS and OpenAusBAS-Desktop)

OpenAusBAS is local and offline by default. **Cloud backup** is optional: when
you connect it, the mobile app and **OpenAusBAS-Desktop** share one hidden file
in **your own Google Drive**, so you can move between your phone and computer
without exporting and importing `.qbs` files by hand.

The app never ships a shared OAuth client secret, and there is no OpenAusBAS
cloud account or server in the middle. Each user creates their own free Google
Cloud project and OAuth client, then pastes their own **Client ID** into
**Settings → Cloud backup** (OpenAusBAS-Desktop also asks for that client's
**Client secret**). A builder distributing a Flutter build can instead bake a
default client ID in at compile time with
`--dart-define=GOOGLE_OAUTH_CLIENT_ID=...`.

The sync protocol is shared:

- **Scope:** `https://www.googleapis.com/auth/drive.appdata`
- **Remote file:** a single hidden Drive file named `openausbas-sync.qbs`
  (`application/octet-stream`) in Drive's private `appDataFolder` containing
  the raw SQLite `.qbs` bytes.
- Because it lives in `appDataFolder`, it does not clutter your normal Google
  Drive view and other Drive apps cannot see it.

---

## 1. Create a Google Cloud project

1. Go to the [Google Cloud Console](https://console.cloud.google.com/) and
   sign in with the Google account whose Drive you want to use.
2. Create a project (top bar project picker → **New project**), name it
   something like `OpenAusBAS Sync`, and select it.
3. No billing account is needed for personal Google Drive API use.

## 2. Enable the Google Drive API

1. Open **APIs & Services → Library**.
2. Search for **Google Drive API**, open it, and click **Enable**.

## 3. Configure the OAuth consent screen

1. Open **APIs & Services → OAuth consent screen** (in newer consoles this is
   under **Google Auth Platform**).
2. Choose **External** for a personal project (choose **Internal** if you are
   using a Google Workspace organisation and only want people in it to use it).
3. Fill in the app name (`OpenAusBAS`), your user support email and developer
   contact email.
4. Add the scope `https://www.googleapis.com/auth/drive.appdata`
   (shown as **Google Drive application data** / `drive.appdata`).
5. Add your own Google account as a **Test user** if the app is in **Testing**
   mode.
6. Save. For personal use you can keep it in Testing and add your account as a
   test user. Note that Google may expire refresh tokens for apps left in
   Testing after about 7 days — if you get signed out weekly, use **Publish
   app** (it may show an "unverified app" warning; that is expected for a
   personal client).

> You are creating your own OAuth app, so Google's warning "Google hasn't
> verified this app" is normal. Click **Advanced → Go to OpenAusBAS**.

## 4. Create OAuth client ID(s)

Open **APIs & Services → Credentials → Create credentials → OAuth client ID**.
The type depends on the app you are connecting:

### Mobile: Android APK

Create **two** clients in the same project:

1. **Android** client:
   - Package name: `au.basmate.app`
   - SHA-1 certificate fingerprint: the fingerprint of the keystore that signed
     the APK. For a debug build you can print it with:

     ```bash
     keytool -list -v \
       -keystore ~/.android/debug.keystore \
       -alias androiddebugkey -storepass android -keypass android
     ```

     Copy the **SHA1** line. If you built a release APK with your own keystore,
     add its SHA-1 too (or create a second Android client).
2. **Web application** client: see the Web section below. On Android the app
   uses this Web client ID as the Google Sign-In server client ID while the
   Android client authorises the installed APK. **Paste the Web application
   client ID into OpenAusBAS → Settings → Cloud backup.**

### Mobile: Web / PWA

Create an OAuth client ID of type **Web application**:

- **Authorised JavaScript origins:** add each exact origin where you open the
  PWA, for example `https://localhost:8443` and
  `https://192.168.1.23:8443` (your LAN address from `tools/serve.py`). Use
  the scheme, host and port exactly, with no path or trailing slash. If you
  serve the build from a different host or port, add that origin too.
- **Authorised redirect URIs:** add the same origin with a trailing slash, e.g.
  `https://localhost:8443/` (and `http://localhost:8080/` only if you use the
  plain-HTTP local test mode).

Paste that **Client ID** into the PWA at **Settings → Cloud backup** and press
**Connect Google Drive**.

### OpenAusBAS-Desktop (Windows, macOS, Linux)

Create an OAuth client ID of type **Desktop app**. No redirect URI setup is
needed — the desktop app uses Google's loopback (`http://localhost`) flow and
opens your browser to sign in.

Copy both the **Client ID** and **Client secret** into
OpenAusBAS-Desktop → **Settings/Preferences → Cloud backup**, then click
**Connect Google Drive**.

### Builder default for Flutter builds

Instead of asking every user to paste a client ID, a builder can compile the
default Flutter client ID into the mobile/web build:

```bash
flutter build apk --release --split-per-abi \
  --dart-define=GOOGLE_OAUTH_CLIENT_ID="<your-web-client-id>.apps.googleusercontent.com"

bash tools/build-web.sh
# or pass the same --dart-define through your own flutter build web command
```

`--dart-define=GOOGLE_OAUTH_CLIENT_ID=...` is a Flutter/mobile compile-time
default for the Settings field; users can still override it in Settings, and
OpenAusBAS-Desktop has its own fields in Settings. Never commit a real client
secret to the mobile repo.

## 5. Connect in the app

On mobile:

1. Open **Settings → Cloud backup**.
2. Paste your Client ID into **Google OAuth Client ID**.
3. Tap **Connect Google Drive**, sign in with the Google account whose Drive
   you want to use, and approve the `drive.appdata` scope.
4. The status tile shows the connected email and last sync time. **Sync now**,
   **Disconnect**, and the **Auto sync** switch are on the same screen.

On OpenAusBAS-Desktop:

1. Open **Settings/Preferences → Cloud backup**.
2. Enter **Client ID** and **Client secret**.
3. Click **Connect Google Drive** to complete the browser sign-in, then
   **Sync now** to do the first sync if it has not already run.

Tip: connect the first device, wait for its initial upload, then connect the
second device so the second one pulls the existing Drive file instead of
starting from an empty local library.

---

## 6. How sync works

- **Shared remote file:** `openausbas-sync.qbs` in the Drive
  `appDataFolder`. All devices connected with the same Google account (and the
  same OAuth project) use that one file.
- **Auto pull on open:** when the app starts and is connected with Auto sync
  on, it checks Drive and pulls the remote copy when the remote is newer and
  local has not changed. On the desktop this check runs before the database is
  opened; on mobile it runs quietly after startup.
- **Debounced auto upload after changes:** after you add/edit/delete
  transactions or categories, save extras, attach receipts, create/import a
  worksheet, or import/restore a file, the app waits briefly (about 1–1.5
  seconds) and uploads a consistent SQLite snapshot. Changing theme, layout or
  the selected quarter does not trigger an upload.
- **Manual sync:** **Sync now** runs a full check (pull if remote changed,
  push if local changed) at any time.
- **No changes:** if neither side changed since the last sync, the check is a
  no-op.
- **Conflicts:** if both the local file and the remote file changed since the
  last sync (or on a first connection that already has files on both sides),
  the app keeps data from both sides:
  - It saves a timestamped copy of the local file in the app's backups folder
    (e.g. `openausbas-conflict-YYYYmmdd-HHMMSS.qbs`).
  - It compares the remote modified time with the local file time and keeps
    the newer side as the active file; the other side is kept as a backup
    (`openausbas-remote-conflict-...qbs` when the remote copy loses).
  - Before any download replaces the local file, another timestamped backup of
    the existing local file is made. Downloads are validated as SQLite `.qbs`
    files and written atomically, so a bad remote file never replaces your
    local books.
- **State:** each device remembers the last remote modified time and a SHA-256
  hash of its local file (`config.json` fields on mobile, `sync_state.json` in
  the desktop config folder) so it can tell which side changed.
- **Offline/failed network:** sync failures never block the app or lose local
  data; the app keeps working locally and retries on a later sync/startup.

---

## 7. Security and privacy

- **No shared secret:** we cannot ship one OAuth client secret for everyone.
  Each user's data stays between their device and their own Google Drive, using
  their own Google Cloud project's OAuth client.
- **Tokens stay on your device:** the mobile app uses the platform Google
  Sign-In storage; the desktop app stores its OAuth token in
  `google_token.json` in its config folder with owner-only permissions (0600).
  Tokens are never sent to any OpenAusBAS server (there isn't one).
- **Data in your own Drive:** the synced `.qbs` file sits in your Google
  Drive's hidden application-data folder. Only OpenAusBAS / OpenAusBAS-Desktop
  (with your Google sign-in) can read it.
- **Local by default:** the app still opens, edits and exports `.qbs` files
  with no network connection and no cloud connection. Disconnecting **Disconnect**
  removes the stored token and stops all sync; your local books are untouched.
- **Keep `.qbs` backups anyway:** Drive sync is convenience, not a substitute
  for tax-record backups. Keep local exports from **Settings → Data** and
  treat the Drive file like part of your Google account security. You can
  revoke the app's access at any time from your Google Account's third-party
  connections page.
- **Scope is minimal:** `drive.appdata` only reaches the app's own hidden
  folder; the app cannot read or list the rest of your Drive.

---

## 8. Troubleshooting

| Symptom | Likely cause | What to do |
| --- | --- | --- |
| "Google hasn't verified this app" warning | You created a personal (unverified) OAuth app | Click **Advanced → Go to OpenAusBAS** (or "Continue"). This is your own project. |
| `redirect_uri_mismatch` / `invalid_client` on the web PWA | Origin or redirect URI in the Web OAuth client does not exactly match the URL in the browser | Add the exact scheme + host + port to **Authorised JavaScript origins** and the same URL with `/` to **Authorised redirect URIs**. `localhost` is not the same as `127.0.0.1`, and `:8443` must match. |
| Android sign-in fails with `ApiException: 10` / `DEVELOPER_ERROR` | Package name or SHA-1 does not match the Android OAuth client | Confirm package name `au.basmate.app` and add the SHA-1 of the exact keystore that signed the installed APK (debug vs release keys differ). Wait a few minutes after saving the client. |
| `access_denied` / account cannot consent | Your Google account is not a test user on a Testing-mode consent screen | Add your account under **OAuth consent screen → Test users**, or publish the app. |
| Sync works for a week, then asks to reconnect | Refresh token expired because the OAuth app stayed in **Testing** | Reconnect, or set the consent screen publishing status to **Production** (for personal use). |
| `403` / "Google Drive API has not been used in project..." | Drive API not enabled, or wrong project selected | Enable **Google Drive API** in the same Cloud project that owns the OAuth client. |
| Nothing uploaded after edits | Not connected, Auto sync off, or no network | Open **Settings → Cloud backup**, check the status, turn on **Auto sync**, press **Sync now**. |
| A conflict backup appeared | Local and remote both changed between syncs | Nothing is lost: the losing side is saved as `openausbas-conflict-*.qbs` (or `openausbas-remote-conflict-*.qbs`) in the backups folder. Open the one you want and import it, or copy the needed entries across. |
| Phone and desktop do not share the same file | Different Google accounts, or a different Cloud project/client | Both devices must connect with the same Google account and project's OAuth client. Check the connected email shown in each app. |
| "File is not a valid .qbs" / remote refused | Remote file corrupt or not an OpenAusBAS database | The app keeps your local file and does not replace it. Restore/keep a good local `.qbs` backup; if the remote copy stays unreadable, remove the hidden `openausbas-sync.qbs` from your Drive's `appDataFolder` (using your own Google Cloud project) and press **Sync now** to upload your local copy again. |
| Web/PWA sign-in popup blocked or origin not trusted | Browser blocks third-party/popup sign-in, or PWA is on plain HTTP | Use the HTTPS address (`tools/serve.py`), trust the local CA on the device, and allow popups for that origin. |
| Desktop connect says cloud libraries are missing | `google-auth-oauthlib` not installed | Reinstall the desktop app's dependencies (`requirements.txt` / `pyproject.toml`). |
| Connection says Not connected after restart | Sign-in expired/revoked, or token removed | Press **Connect Google Drive** again. Local data is never removed by a disconnect. |

For the local web hosting/certificate side (HTTPS, service worker, backups),
see [`docs/WEB.md`](WEB.md) and [`docs/HOSTING.md`](HOSTING.md).
