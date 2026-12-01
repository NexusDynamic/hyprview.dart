@TestOn('vm')
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

// signal_viewer still builds its window with package:flutter/material.dart,
// and material_ui widgets need material_ui's own Material ancestor.
// Switch once signal_viewer has moved to material_ui.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';
import 'package:hyprview/main.dart';
import 'package:signal_viewer/signal_viewer.dart';
import 'package:signal_viewer_xdf/signal_viewer_xdf.dart';
import 'package:hyprview/hyperscanner/file_session.dart';

/// Real fonts, so screenshots are readable.
Future<void> _loadFonts() async {
  final root = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  final dir = Directory('${root.path}/artifacts/material_fonts');
  if (!dir.existsSync()) return;
  final roboto = FontLoader('Roboto')
    ..addFont(
      File('${dir.path}/Roboto-Regular.ttf')
          .readAsBytes()
          .then((b) => ByteData.sublistView(b)),
    );
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      File('${dir.path}/MaterialIcons-Regular.otf')
          .readAsBytes()
          .then((b) => ByteData.sublistView(b)),
    );
  await icons.load();
}

/// Save a screenshot of the app when SCREENSHOT_DIR is set.
Future<void> _screenshot(WidgetTester tester, String name) async {
  final dir = Platform.environment['SCREENSHOT_DIR'];
  if (dir == null) return;
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('app')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Pump until [done] or [timeout], letting real async work (the file
/// isolate) run in between.
Future<void> _settle(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 60),
}) async {
  final end = DateTime.now().add(timeout);
  while (!done() && DateTime.now().isBefore(end)) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
  // A few more rounds for the data that follows.
  for (var i = 0; i < 10; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }
}

Future<AppState> _app(
  WidgetTester tester,
  List<String> files, {
  Size size = const Size(1400, 860),
}) async {
  await tester.runAsync(_loadFonts);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final prefs = Preferences();
  final state = AppState(
    prefs,
    providers: hyprviewProviders(),
    config: hyprviewConfig,
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: const Key('app'),
      child: MaterialApp(
        theme: ThemeData(
          fontFamily: 'Roboto',
          colorSchemeSeed: const Color(0xFF2C728E),
          visualDensity: VisualDensity.compact,
        ),
        home: MainWindow(state: state),
      ),
    ),
  );
  if (files.isNotEmpty) {
    await tester.runAsync(
      // As the platform writes paths: the file name shown is the part after
      // the last separator, and Windows' is a backslash.
      () => state.openFiles([
        for (final f in files)
          fileAtPath(f.replaceAll('/', Platform.pathSeparator))!,
      ]),
    );
  }
  return state;
}

void main() {
  testWidgets('the welcome page offers to open a recording', (tester) async {
    await _app(tester, const []);
    await tester.pump();
    expect(find.text('Open recording…'), findsOneWidget);
    await _screenshot(tester, 'welcome');
  });

  testWidgets('the toolbar fits the default macOS window', (tester) async {
    await _app(tester, const [], size: const Size(800, 600));
    await tester.pump();
    expect(find.text('Source '), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens .xdf recordings alongside .hsd', (tester) async {
    final state = await _app(tester, [
      'test/fixtures/small.hsd',
      // From xdf-modules/example-files (MIT, see LICENSE-example-files).
      'test/fixtures/clock_resets.xdf',
    ]);
    expect(state.fileExtensions, ['hsd', 'xdf']);
    final xdf = state.sessions.whereType<XdfSession>().single;
    await tester.runAsync(() => xdf.file.indexed);
    await _settle(
      tester,
      () =>
          state.tabs.length == 5 &&
          state.tabs.every((t) => t.controller.settled),
    );
    expect(state.sessions.whereType<FileSession>(), hasLength(1));
    expect(
      [for (final t in state.tabs) t.title],
      [
        'small.hsd · Port 5 (EEG)',
        'small.hsd · Port 6 (IMU)',
        'small.hsd · Port 7 (EVENT)',
        'clock_resets.xdf · MyMarkerStream',
        'clock_resets.xdf · BioSemi',
      ],
    );
    expect(state.tabs[3].group.info.kind, Kind.event);
    final eeg = state.tabs[4];
    expect(eeg.group.info.kind, Kind.eeg);
    expect(eeg.group.info.rate, 100);
    state.current = 4;
    await _settle(tester, () => eeg.controller.data != null);
    expect(eeg.controller.data, isNotNull);
    await tester.runAsync(() async {
      for (final s in [...state.sessions]) {
        await s.close();
      }
    });
  });

  testWidgets('opening small.hsd shows EEG, IMU and event tabs', (
    tester,
  ) async {
    final state = await _app(tester, ['test/fixtures/small.hsd']);
    await _settle(
      tester,
      () =>
          state.tabs.isNotEmpty &&
          state.currentTab!.controller.settled &&
          state.currentTab!.controller.data != null,
    );
    expect(state.tabs, hasLength(3));
    expect(
      [for (final t in state.tabs) t.group.info.kind],
      [Kind.eeg, Kind.imu, Kind.event],
    );
    expect(find.textContaining('small.hsd · Port 5 (EEG)'), findsOneWidget);
    final c = state.currentTab!.controller;
    expect(c.data!.min, hasLength(8));
    await _screenshot(tester, 'small_eeg');

    // Hiding a channel only repaints; it is not fetched again.
    final data = c.data;
    c.update(c.settings.copyWith(hidden: {1}));
    await tester.pump();
    expect(c.lanes, isNot(contains(1)));
    expect(identical(c.data, data), isTrue);

    state.current = 1;
    await _settle(tester, () => state.currentTab!.controller.data != null);
    await _screenshot(tester, 'small_imu');
    state.current = 2;
    await _settle(tester, () => true);
    await _screenshot(tester, 'small_events');
    await tester.runAsync(() async {
      for (final f in [...state.sessions.whereType<FileSession>()]) {
        await f.close();
      }
    });
  });

  Future<void> closeFiles(WidgetTester tester, AppState state) =>
      tester.runAsync(() async {
        for (final f in [...state.sessions.whereType<FileSession>()]) {
          await f.close();
        }
      });

  Future<AppState> smallEeg(WidgetTester tester, {Size? size}) async {
    final state = await _app(tester, [
      'test/fixtures/small.hsd',
    ], size: size ?? const Size(1400, 860));
    await _settle(
      tester,
      () =>
          state.tabs.isNotEmpty &&
          state.currentTab!.controller.settled &&
          state.currentTab!.controller.data != null,
    );
    return state;
  }

  testWidgets('filters can be turned off from the menus', (tester) async {
    final state = await smallEeg(tester);
    final c = state.currentTab!.controller;
    expect(c.settings.highpass, 0.5); // EEG default
    // Quick bar chip.
    await tester.tap(find.text('HP 0.5 Hz'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off').last);
    await tester.pumpAndSettle();
    expect(c.settings.highpass, isNull);
    expect(find.text('HP Off'), findsOneWidget);

    // The notch presets in the Signal tab of the panel.
    c.update(c.settings.copyWith(notch: () => 50));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signal'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Presets').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off').last);
    await tester.pumpAndSettle();
    expect(c.settings.notch, isNull);
    await closeFiles(tester, state);
  });

  testWidgets('tapping a channel name excludes it; the menu references', (
    tester,
  ) async {
    final state = await smallEeg(tester);
    final c = state.currentTab!.controller;
    final rect = tester.getRect(find.byType(StreamPlot));
    final geo = PlotGeometry(rect.size, c.lanes.length);
    final label = rect.topLeft + Offset(40, geo.laneCentre(0));
    await tester.tapAt(label);
    await tester.pump();
    expect(c.settings.bad, {c.lanes[0]});
    await tester.tapAt(label);
    await tester.pump();
    expect(c.settings.bad, isEmpty);

    await tester.longPressAt(rect.topLeft + Offset(300, geo.laneCentre(2)));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Reference to'));
    await tester.pumpAndSettle();
    expect(c.settings.refMode, RefMode.channel);
    expect(c.settings.refChannels, {c.lanes[2]});
    await _settle(tester, () => c.settled);
    await closeFiles(tester, state);
  });

  testWidgets('naming a channel relabels it and keeps its settings', (
    tester,
  ) async {
    final state = await smallEeg(tester);
    var c = state.currentTab!.controller;
    final ch = c.lanes[1];
    final ref = c.info.channels[ch];
    c.setExcluded(ch, true);
    final rect = tester.getRect(find.byType(StreamPlot));
    final geo = PlotGeometry(rect.size, c.lanes.length);
    await tester.longPressAt(rect.topLeft + Offset(300, geo.laneCentre(1)));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Name '));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Cz');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    c = state.currentTab!.controller;
    final i = c.info.channels.indexOf(ref);
    expect(c.info.labels[i], 'Cz');
    expect(c.info.renamed(i), isTrue);
    expect(c.settings.bad, {i}); // matched by channel, not by name
    expect(state.prefs.sources['hs:${ref.stream}']!.names, {ref.channel: 'Cz'});

    // Port setup for other ports keeps this one's names.
    state.setSourceAssignments({
      'hs:99': const SourceAssignment('X', Kind.other),
    });
    expect(state.prefs.sources['hs:${ref.stream}']!.names, {ref.channel: 'Cz'});
    await _settle(tester, () => state.currentTab!.controller.settled);
    await closeFiles(tester, state);
  });

  testWidgets('the reference menu picks channels in a dialog', (tester) async {
    final state = await smallEeg(tester);
    final c = state.currentTab!.controller;
    await tester.tap(find.textContaining('Ref:'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mean of chosen channels…'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, c.info.labels[0]));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilterChip, c.info.labels[2]));
    await tester.pump();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(c.settings.refMode, RefMode.subset);
    expect(c.settings.refChannels, {0, 2});
    await _settle(tester, () => c.settled);
    await closeFiles(tester, state);
  });

  testWidgets('a phone-sized screen: nothing overflows', (tester) async {
    final state = await smallEeg(tester, size: const Size(360, 780));
    await _screenshot(tester, 'narrow_plot');
    await tester.tap(find.byTooltip('All controls'));
    await tester.pumpAndSettle();
    for (final tab in ['Channels', 'Signal', 'Display']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      await _screenshot(tester, 'narrow_panel_${tab.toLowerCase()}');
    }
    Navigator.of(tester.element(find.byType(ControlsPanel))).pop();
    await tester.pumpAndSettle();

    showPreferences(tester.element(find.byType(MainWindow)), state.prefs);
    await tester.pumpAndSettle();
    expect(find.text('New tabs start with'), findsOneWidget);
    await _screenshot(tester, 'narrow_preferences');
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    showSourceSetup(tester.element(find.byType(MainWindow)), [
      for (final f in state.sessions.whereType<FileSession>()) ...f.streams,
    ], const {});
    await tester.pumpAndSettle();
    await _screenshot(tester, 'narrow_ports');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await closeFiles(tester, state);
  });

  testWidgets('tabs shown below share the time axis', (tester) async {
    final state = await _app(tester, ['test/fixtures/small.hsd']);
    await _settle(
      tester,
      () =>
          state.tabs.length == 3 &&
          state.sessions.whereType<FileSession>().single.index.complete &&
          state.currentTab!.controller.settled,
    );
    final eeg = state.tabs[0], imu = state.tabs[1], events = state.tabs[2];
    state.current = 0;
    state.showBelow(eeg, [imu, events]);
    await _settle(tester, () => imu.controller.data != null);
    expect(imu.controller.active, isTrue);
    expect(find.text(imu.title), findsWidgets);
    await _screenshot(tester, 'small_linked');

    eeg.controller.setWindow(2);
    eeg.controller.scrollTo(3);
    expect(imu.controller.windowS, 2);
    expect(imu.controller.t0, 3);
    expect(events.controller.t0, 3);
    // Scrolling a tab below moves them all.
    imu.controller.scrollBy(0.5);
    expect(eeg.controller.t0, 4);
    expect(events.controller.t0, 4);

    // Closing a tab shown below takes it out.
    await tester.runAsync(() => state.closeTab(state.tabs.indexOf(events)));
    expect(eeg.below, [imu]);
    state.showBelow(eeg, const []);
    expect(imu.controller.link, isNull);
    eeg.controller.scrollTo(1);
    expect(imu.controller.t0, 4);
    await tester.pump(const Duration(seconds: 1));
    await closeFiles(tester, state);
  });

  testWidgets('spectrogram and XY views', (tester) async {
    final state = await _app(tester, ['test/fixtures/small.hsd']);
    await _settle(
      tester,
      () =>
          state.tabs.length == 3 &&
          state.sessions.whereType<FileSession>().single.index.complete &&
          state.currentTab!.controller.settled,
    );
    final eeg = state.tabs[0].controller, imu = state.tabs[1].controller;
    expect(eeg.views, [PlotView.traces, PlotView.spectrogram, PlotView.xy]);
    expect(state.tabs[2].controller.views, [PlotView.traces]);
    eeg.setView(PlotView.spectrogram, channel: 2);
    await tester.pump();
    expect(find.byType(SpectrogramView), findsOneWidget);
    expect(find.text('Channel: ch3'), findsOneWidget);
    await _settle(tester, () => false, timeout: const Duration(seconds: 1));
    await _screenshot(tester, 'small_spectrogram');

    state.current = 1;
    await tester.pump();
    // IMU channels are labelled x, y, z: XY starts on the first x and y.
    expect(imu.xChannel, 0);
    expect(imu.yChannel, 1);
    imu.setView(PlotView.xy);
    await tester.pump();
    expect(find.byType(XyView), findsOneWidget);
    await _settle(tester, () => false, timeout: const Duration(seconds: 1));
    await _screenshot(tester, 'small_xy');
    imu.setView(PlotView.traces);
    await tester.pump();
    expect(find.byType(XyView), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    await closeFiles(tester, state);
  });

  final big = Platform.environment['BIG_HSD'];
  testWidgets('a large recording', (tester) async {
    final state = await _app(tester, [big!]);
    await _settle(
      tester,
      () =>
          state.sessions.whereType<FileSession>().isNotEmpty &&
          state.sessions.whereType<FileSession>().first.index.complete,
      timeout: const Duration(minutes: 2),
    );
    final c = state.currentTab!.controller;
    await _screenshot(tester, 'big_start');
    c.setWindow(c.maxWindowS);
    await _settle(tester, () => c.settled, timeout: const Duration(minutes: 2));
    expect(c.data!.samples, isFalse);
    expect(c.data!.step * c.data!.length, closeTo(c.windowS, 1e-6));
    await _screenshot(tester, 'big_whole');
    c.update(c.settings.copyWith(scaleMode: ScaleMode.auto));
    await _settle(tester, () => c.settled);
    expect(c.sharedScale, greaterThan(1000)); // floating electrodes
    await _screenshot(tester, 'big_whole_auto');
    c.setWindow(10);
    c.scrollTo(600);
    await _settle(tester, () => c.settled);
    await _screenshot(tester, 'big_10s_auto');
    c.setWindow(60);
    c.scrollTo(1200);
    c.update(
      c.settings.copyWith(
        colour: ColourMode.power,
        powerStyle: PowerStyle.both,
        powerMetric: 'alpha',
        refMode: RefMode.average,
      ),
    );
    await _settle(
      tester,
      () => c.settled && c.power != null,
      timeout: const Duration(minutes: 2),
    );
    await _screenshot(tester, 'big_power');
    await tester.runAsync(() async {
      for (final f in [...state.sessions.whereType<FileSession>()]) {
        await f.close();
      }
    });
  }, skip: big == null);

  testWidgets('LSL: streams and settings dialogs, replay control', (
    tester,
  ) async {
    final state = await _app(tester, ['test/fixtures/small.hsd']);
    await _settle(tester, () => state.tabs.isNotEmpty);
    expect(find.text('LSL'), findsWidgets); // toolbar button and menu
    expect(find.text('Replay over LSL'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'LSL'));
    await _settle(tester, () => true);
    expect(find.text('LSL streams'), findsOneWidget);
    await _screenshot(tester, 'lsl_streams');
    await tester.tap(find.text('Settings…'));
    await _settle(tester, () => true);
    expect(find.text('LSL settings'), findsOneWidget);
    expect(find.text('Collect every'), findsOneWidget);
    await _screenshot(tester, 'lsl_settings');
    // Change an option and save it.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Collect every'),
      '50',
    );
    await tester.tap(find.text('OK'));
    await _settle(tester, () => true);
    expect(state.prefs.lsl.inlet.pullIntervalMs, 50);
    await tester.tap(find.text('Close'));
    await _settle(tester, () => true);

    await tester.runAsync(() async {
      for (final f in [...state.sessions.whereType<FileSession>()]) {
        await f.close();
      }
      state.provider<LslProvider>().stopDiscovery();
    });
  }, tags: ['lsl']);

  testWidgets('LSL settings fit a phone', (tester) async {
    final state = await _app(tester, const [], size: const Size(390, 844));
    await tester.tap(find.byType(PopupMenuButton<VoidCallback>));
    await _settle(tester, () => true);
    expect(find.text('LSL settings…'), findsOneWidget);
    await tester.ensureVisible(find.text('LSL settings…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LSL settings…'));
    await _settle(tester, () => true);
    expect(find.text('LSL settings'), findsOneWidget);
    await _screenshot(tester, 'lsl_settings_phone');
    expect(state.provider<LslProvider>().supported, isTrue);
  }, tags: ['lsl']);

  testWidgets('LSL streams open as live tabs, markers with their text', (
    tester,
  ) async {
    final state = await _app(tester, const []);
    final id = DateTime.now().microsecondsSinceEpoch;
    late LslOutlet eeg, markers;
    late LslDiscovery d;
    late List<LslStreamDescription> found;
    await tester.runAsync(() async {
      eeg = await lsl.createOutlet(
        LslOutletSpec(
          name: 'ui_eeg_$id',
          type: 'EEG',
          channelCount: 4,
          rate: 250,
          sourceId: 'ui_eeg_$id',
          channels: [
            for (final l in ['Fz', 'Cz', 'Pz', 'Oz']) LSLChannel(l, unit: 'uV'),
          ],
        ),
        const LslOutletOptions(),
      );
      markers = await lsl.createOutlet(
        LslOutletSpec(
          name: 'ui_markers_$id',
          type: 'Markers',
          channelCount: 1,
          rate: 0,
          format: LSLChannelFormat.string,
          sourceId: 'ui_markers_$id',
        ),
        const LslOutletOptions(),
      );
      d = lsl.discover();
      for (var i = 0; i < 100; i++) {
        found = [
          for (final s in await d.streams())
            if (s.name.endsWith('_$id')) s,
        ];
        if (found.length == 2) break;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      found.sort((a, b) => a.name.compareTo(b.name));
      for (final s in found) {
        await state.provider<LslProvider>().connect(s);
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
      // 4 s of 10 Hz, stamped as if it just happened, and three markers.
      final t = lsl.clock() - 4;
      const n = 1000;
      await eeg.push(
        Float32List.fromList([
          for (var i = 0; i < n; i++)
            for (var c = 0; c < 4; c++)
              50 * math.sin(2 * math.pi * 10 * i / 250 + c),
        ]),
        Float64List.fromList([for (var i = 0; i < n; i++) t + i / 250]),
      );
      for (final (dt, m) in [
        (0.5, 'start'),
        (2.0, 'stimulus A'),
        (3.2, 'resp'),
      ]) {
        await markers.pushStrings([m], [t + dt]);
      }
    });
    await _settle(tester, () => state.tabs.length == 2);
    expect(state.tabs.map((t) => t.title), [
      'LSL · ui_eeg_$id',
      'LSL · ui_markers_$id',
    ]);
    state.current = 0;
    await _settle(tester, () => state.currentTab!.controller.data != null);
    await _screenshot(tester, 'lsl_eeg_tab');
    state.current = 1;
    await _settle(
      tester,
      () => state.currentTab!.controller.events().text?[0].length == 3,
    );
    await _screenshot(tester, 'lsl_markers_tab');
    final e = state.currentTab!.controller.events();
    expect(e.text![0], ['start', 'stimulus A', 'resp']);

    await tester.runAsync(() async {
      while (state.tabs.isNotEmpty) {
        await state.closeTab(0);
      }
      await eeg.close();
      await markers.close();
      d.close();
    });
  }, tags: ['lsl']);
}
