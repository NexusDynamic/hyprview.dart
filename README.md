# hyprview

Hyperscanner live stream and `.hsd` recording viewer for desktop (Linux,
macOS, Windows), the web (Chrome, Edge) and mobile. It is a Flutter port of
the PySide6 `hyperscanner-viewer`, without LSL.

## Features

- **Large recordings.** Files of a gigabyte or more open in seconds and stay
  responsive. `HsdFile` from
  [libhyperscanner](https://gitlab.au.dk/zeyus/libhyperscanner.dart) indexes
  the file once in a background isolate (about 100 MB/s). Views are then
  drawn from summary pyramids, or by decoding only the chunks on screen, so
  memory stays around the cache budget (Preferences) whatever the file
  size. The recording can be viewed while it is being indexed.
- **Navigation.** Any window from 0.5 s to the whole recording. The
  overview strip shows the entire file, coloured by activity so artefacts
  stand out; click or drag it to jump.
- **Display** (as in the Python viewer):
  - stacked lanes; fixed, auto (shared) or per-channel amplitude scaling on
    the 1-2-5 series; baseline removal; a scale bar;
  - show, hide or exclude (bad) channels; reference as recorded, to the
    average of the good channels, to one channel, or to the mean of chosen
    channels (e.g. linked ears); a mean-of-channels trace;
  - channel quality: channels with much more line noise or amplitude than
    the others, or flat ones, get a yellow or red dot; tap a channel's name
    to leave it out of the reference, or “Exclude flagged”;
  - high-pass and notch filters, zero-phase for recordings and causal for
    live data;
  - colour by power (RMS or δ/θ/α/β/γ band) as trace colour, lane heatmap or
    both;
  - event ports drawn as steps, with Manchester trigger decoding;
  - Port setup to merge ports into tabs.
- **Controls.** The most used settings (window, scale, filters, reference,
  flagged channels) are chips above the plot; the rest are in the panel's
  Display, Channels and Signal tabs (a sheet on phones). “Use as defaults”
  makes a tab's settings what new tabs of its kind start with.
- **Live devices.** Native serial on desktop, WebSerial in Chrome and Edge,
  USB serial on Android. Includes recording to `.hsd`: to a file on desktop,
  through the File System Access API on the web, and to app documents on
  Android. iOS can open recordings only.

## Keyboard and mouse

| Input | Action |
|---|---|
| Wheel | Amplitude scale |
| Ctrl + wheel, pinch | Time window |
| Shift + wheel, sideways scroll, drag | Scroll through time |
| Click or tap a channel name | Exclude it (bad channel) or include it |
| Right-click or long-press a trace | Hide, exclude, or reference to it |
| ← / →, Page Up / Page Down, Home / End | Scroll |
| + / − | Shorter / longer window |
| Ctrl+O, Ctrl+B, Ctrl+W, Ctrl+Page Up/Down, F5 | Open, panel, close tab, switch tab, refresh ports |

## Development

```sh
flutter run -d linux [recording.hsd]
flutter run -d chrome --wasm
flutter test
# Also exercise a large recording (screenshots with SCREENSHOT_DIR=…):
BIG_HSD=/path/to/large.hsd flutter test test/app_test.dart
```

On the web, recordings are indexed in a web worker built from
`tool/hsd_worker.dart`. Run `tool/build_worker.sh` once (it writes
`web/hsd_worker.js`, gitignored) before `flutter run -d chrome`; CI builds
it into the release. Without it the app still works, but indexes on the
UI thread, which is much slower.

`libhyperscanner` is pinned to a tag of its git repository. `usb_serial`
is overridden with a copy in `third_party/usb_serial` that has its Android
build script updated for AGP 9, and `desktop_drop` with a copy in
`third_party/desktop_drop` that fixes dropping files from e.g. Dolphin on
Linux (see `HYPRVIEW_PATCH.md` in each).

To work against a local libhyperscanner checkout, create
`pubspec_overrides.yaml` (gitignored). It replaces the whole
`dependency_overrides` section, so repeat `desktop_drop` and `usb_serial`:

```yaml
dependency_overrides:
  desktop_drop:
    path: third_party/desktop_drop
  libhyperscanner:
    path: ../libhyperscanner
  usb_serial:
    path: third_party/usb_serial
```

## Releases

GitLab CI (`.gitlab-ci.yml`) runs `flutter analyze` and `flutter test` on
every push. Pushing a tag `vX.Y.Z` (or `vX.Y.Z-rc.N`) whose version matches
`pubspec.yaml` also builds the following and publishes a GitLab release
with download links:

| Platform | Built by | Asset |
|---|---|---|
| Linux x64 | CI | `hyprview-X.Y.Z-linux-x64.tar.gz`; run `./install-desktop-entry.sh` inside it for a menu entry |
| Android | CI | `hyprview-X.Y.Z-android.apk` (sideload) |
| Web | CI | `hyprview-X.Y.Z-web.zip`, static files to put on a web server (`WEB_BASE_HREF` in the CI file sets the path) |
| macOS, Windows | by hand | Flutter can only build these on macOS and Windows respectively |

```sh
git tag -a v0.3.0 -m "Release notes…" && git push origin v0.3.0
```

To add a macOS or Windows build to an existing release, build it locally
and attach it with a personal access token that has the `api` scope:

```sh
GITLAB_TOKEN=glpat-… tool/attach_release_asset.sh v0.3.0 hyprview-0.3.0-macos.zip "macOS (zip)"
```

### One-time setup

- Settings → Repository → Protected tags: protect `v*`, so tag pipelines
  can read the protected signing variables.
- Package registry and releases enabled for the project (the release
  links point to the generic package registry, which does not expire).
- Android signing. Sideloading does not need a Play developer account, but
  every release must be signed with the same key so updates install over
  older versions. Create a key once, and keep a backup of it:

  ```sh
  keytool -genkeypair -v -keystore hyprview.jks -alias hyprview \
    -keyalg RSA -keysize 4096 -validity 10000
  base64 -w0 hyprview.jks   # value for ANDROID_KEYSTORE_B64
  ```

  Then add protected, masked CI/CD variables `ANDROID_KEYSTORE_B64`,
  `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and
  `ANDROID_KEY_PASSWORD`. keytool's default PKCS12 keystores use one
  password for the store and the key, so the two password variables have
  the same value. Without them, CI (and local builds) sign release
  APKs with debug keys. Locally, set `ANDROID_KEYSTORE_PATH` and the same
  three variables to sign with the release key.

### Layout

```
lib/model/      stream description, port grouping, view settings
lib/display/    1-2-5 scales, power (Welch), Manchester decoding, colours
lib/sources/    data behind a tab: recordings (HsdFile), live devices
lib/platform/   file picking, drag and drop, serial ports, recording sinks
lib/settings/   preferences (easy_shared_preferences)
lib/ui/         main window, per-tab controller, plot, overview, panel
```
