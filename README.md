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
  - show, hide or mark channels as bad; average reference over the good
    channels; a mean-of-channels trace;
  - high-pass and notch filters, zero-phase for recordings and causal for
    live data;
  - colour by power (RMS or δ/θ/α/β/γ band) as trace colour, lane heatmap or
    both;
  - event ports drawn as steps, with Manchester trigger decoding;
  - Port setup to merge ports into tabs.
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
| Right-click or long-press a trace | Hide it or mark it bad |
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

`pubspec.yaml` overrides two dependencies:

- `libhyperscanner` points to `../libhyperscanner` for development.
- `usb_serial` points to a copy in `third_party/usb_serial` that has its
  Android build script updated for AGP 9 (see `HYPRVIEW_PATCH.md` there).

### Layout

```
lib/model/      stream description, port grouping, view settings
lib/display/    1-2-5 scales, power (Welch), Manchester decoding, colours
lib/sources/    data behind a tab: recordings (HsdFile), live devices
lib/platform/   file picking, drag and drop, serial ports, recording sinks
lib/settings/   preferences (easy_shared_preferences)
lib/ui/         main window, per-tab controller, plot, overview, panel
```
