# hyprview

![screenshot of hyperview showing the traces from a recorded EEG](hyprview_screenshot.webm)

Hyperscanner live stream and `.hsd` recording viewer for desktop (Linux,
macOS, Windows), the web (Chrome, Edge) and mobile, with Lab Streaming Layer
(LSL) support outside the web, and XDF recordings everywhere. It is a
Flutter port of the PySide6 `hyperscanner-viewer`.

hyprview is the Hyperscanner provider (`lib/hyperscanner/`) on top of the
generic viewer from the [liblsl.dart](https://github.com/NexusDynamic/liblsl.dart)
workspace, which the LSL Viewer app (`apps/lsl_viewer` there) shares:

| Package | What |
|---|---|
| `signal_core` | pyramids, filters, chunked large-file engine |
| `signal_viewer` | the UI: tabs, plots, panels, preferences, source providers |
| `signal_viewer_lsl` | LSL streams, recording to XDF, replay, test outlets |
| `signal_viewer_xdf`, `xdf` | XDF recordings (pyxdf-compatible) |
| libhyperscanner | device protocol, `.hsd` files (uses `signal_core`) |

**Check it out in action (Sans LSL functionality, that is only available in the app versions): [https://nozzle.localhose.com/hyprview/](https://nozzle.localhose.com/hyprview/)**

## Shared platform

This app shares the majority of its functionality with the [`lsl_viewer`](https://github.com/NexusDynamic/liblsl.dart/tree/main/apps/lsl_viewer) app from [`liblsl.dart`](https://github.com/NexusDynamic/liblsl.dart), using a few signal processing and UI layer packages built for this purpose. The main difference is that only this app (`hyperview`) has the hyperscanner integration, which is built on the Dart port of the hyperscanner_lib ([libhyperscanner.dart](https://gitlab.au.dk/tech_ear-eeg/hyperscanner-tools/libhyperscanner.dart)), and `hyperview` also can read the `.hsd` files from the hyperscanner. All of the other functionality from `lsl_viewer`, including `XDF` file support, LSL streams / WebScockets relay, webserial and generic serial device support is also available in `hyperview`.

## Features

- **Large recordings.** Files of a gigabyte or more open in seconds and stay
  responsive. `HsdFile` from
  [libhyperscanner](https://gitlab.au.dk/tech_ear-eeg/hyperscanner-tools/libhyperscanner.dart) indexes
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
- **LSL** (desktop and Android; the web app works without it):
  - **View streams:** *LSL* in the toolbar lists the streams on the network;
    *View* opens one in a tab, like a live device. Any channel format and
    rate works: regular streams get the usual filters and scaling (time
    stamp gaps are filled by interpolation and counted as lost), irregular
    ones are drawn as steps, and string streams as markers with their text.
  - **Publish the device:** with a device connected, *Publish* sends each
    enabled port as `Hyperscanner<N>_port<P>_<kind>` (source id
    `hyperscanner-<N>-port<P>`), with the device's channel labels and units,
    stamped on the device's clock. Channels decoded as Manchester triggers
    (Decode, in event tabs) also go out as string marker streams
    `Hyperscanner<N>_port<P>_<label>_manchester`, stamped at each word's
    onset. As in the Python viewer.
  - **Replay a recording:** *Replay over LSL* publishes the current
    recording in real time from the start of the window, under the same
    names (source ids end in `-replay`), for testing a pipeline without the
    device.
  - **Settings** (*LSL → Settings…*, advanced): how often samples are
    collected and pushed (20 ms), chunk sizes, buffers, clock sync and
    dejitter, zero-copy blocking sends, looping replays, and the network
    (known peers for networks without multicast, session id, discovery
    scope, IPv6; these apply after a restart). Larger intervals and chunks
    use less CPU for more latency. Receiving 64 channels at 2 kHz uses
    about 7% of one core, sender included (`test/lsl_bench_test.dart`).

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

### LSL

The viewer packages and `liblsl` come from pub.dev. The `liblsl` package's
build hook compiles liblsl for the target (so desktop builds
need a C++ compiler, and the first build takes about a minute). Only
`signal_viewer_lsl`'s native backend imports liblsl, chosen by a
conditional import (`dart.library.ffi`); the web gets a stub, so the web
build does not include it and hides the LSL controls. Tests that need LSL
on loopback are tagged `lsl` (excluded in CI): `flutter test --tags lsl`.

Platforms: Android asks for local network permissions and takes a Wi-Fi
multicast lock the first time LSL is used. macOS has the network client and
server entitlements and a local network usage description. iOS has the
usage description, but multicast discovery also needs Apple's
`com.apple.developer.networking.multicast` entitlement, which must be
requested from Apple and is not in `ios/Runner`; without it only known
peers work.

`desktop_drop` is overridden with a copy in `third_party/desktop_drop`
that fixes dropping files from e.g. Dolphin on Linux (see
`HYPRVIEW_PATCH.md` there).

Web: `web/flutter_bootstrap.js` registers `web/coi_sw.js`, a service worker
that adds the COOP/COEP headers so the page is cross-origin isolated (and
Flutter can render on a worker thread) on hosts that cannot send those
headers. It reloads the page once on the first visit; `?coi=0` skips it.

## Releases

GitLab CI (`.gitlab-ci.yml`) runs `flutter analyze` and `flutter test` on
every push. Pushing a tag `vX.Y.Z` (or `vX.Y.Z-rc.N`) whose version matches
`pubspec.yaml` also builds the following and publishes a GitLab release
with download links:

| Platform | Built by | Asset |
|---|---|---|
| Linux x64 | CI | `hyprview-X.Y.Z-linux-x64.tar.gz`; run `./install-desktop-entry.sh` inside it for a menu entry. The `lsl` command line tool is in `cli/bin/lsl` |
| Android | CI | `hyprview-X.Y.Z-android.apk` (arm64 only, sideload) |
| Web | CI | `hyprview-X.Y.Z-web.zip`, static files to put on a web server (`WEB_BASE_HREF` in the CI file sets the path) |
| macOS, Windows | GitHub | `hyprview-X.Y.Z-macos.zip`, `hyprview-X.Y.Z-windows-x64.zip`: built by the GitHub mirror's release of the same tag (see below), linked from the GitLab release |

The CI jobs run in `ghcr.io/gmeligio/flutter-android`, copied into this
project's container registry by the `mirror:image` job the first time a
pipeline needs it (pulls from ghcr.io are slow and sometimes cut off). To
update Flutter, change `FLUTTER_VERSION` in `.gitlab-ci.yml`.

```sh
git tag -a v0.3.0 -m "Release notes…"
git push origin v0.3.0 && git push mirror v0.3.0   # mirror: the macOS and Windows builds
```

The `lsl` command line tool (`lsl_tools`: list, record, share, relay and
bridge LSL streams) is not built here: CI takes the prebuilt one from the
liblsl.dart release `lsl_viewer-v<LSL_CLI_VERSION>` (set in the CI file),
bundles it with Linux; the GitHub builds bundle it with Windows and
macOS. To bundle it in a local Windows build, unzip
`lsl-cli-<version>-windows-x64.zip` from that release into a `cli` folder
next to `hyprview.exe` before zipping. For macOS, `tool/package_macos.sh
X.Y.Z` builds the app, puts the tool in
`hyprview.app/Contents/Helpers/lsl/bin/lsl`, signs it and the app again (a
file added to a signed app makes macOS call it damaged) and writes
`dist/hyprview-X.Y.Z-macos.zip`.

To add a locally built macOS or Windows build to an existing release
(e.g. one from before the GitHub mirror), attach it with a personal access token that has the `api` scope:

```sh
GITLAB_TOKEN=glpat-… tool/attach_release_asset.sh v0.3.0 hyprview-0.3.0-macos.zip "macOS (zip)"
```

Tokens expire even when created without an expiry date (GitLab sets one),
and an expired token's upload error does not say so: if attaching fails,
check the token first.

### GitHub mirror

The same tag pushed to the GitHub mirror (`git push mirror vX.Y.Z`) runs
`.github/workflows/release.yml`, which needs no hand builds: it tests on
Linux, macOS and Windows (`test.yml`, also run on every push to `main`),
builds Linux, Windows (both with `cli/`), macOS (`tool/package_macos.sh`,
ad hoc signed), Android (one APK per ABI) and the web (`build.yml`, which
can also be run by hand from the Actions tab), publishes a GitHub release
with the CHANGELOG section as its notes and, for non-pre-releases, deploys
the web build to GitHub Pages (the `gh-pages` branch, served at https://nexusdynamic.org/hyprview.dart/ with base href
`/hyprview.dart/`). The Flutter version is pinned in
`.github/actions/setup-flutter/action.yml` and `LSL_CLI_VERSION` in
`build.yml`; keep both the same as in `.gitlab-ci.yml`.

One-time setup on GitHub: Settings → Pages → Deploy from a branch,
`gh-pages` / root (after the first release has created the branch), and
the Actions secrets `ANDROID_KEYSTORE_B64`, `ANDROID_KEYSTORE_PASSWORD`,
`ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD` (the same values as on
GitLab, so APKs from either update each other).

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
lib/main.dart          the app: its name and providers (runSignalViewer)
lib/hyperscanner/      HyperscannerProvider: .hsd files (HsdFile), the
                       device over serial, recording, port streams, LSL
                       outlets (publish the device, replay a recording)
```

Everything else (tabs, plots, panels, dialogs, preferences, LSL, XDF) is in
the liblsl.dart packages above.
