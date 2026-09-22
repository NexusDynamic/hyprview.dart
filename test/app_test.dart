@TestOn('vm')
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/model/stream_info.dart';
import 'package:hyprview/model/view_settings.dart';
import 'package:hyprview/platform/files.dart';
import 'package:hyprview/settings/prefs.dart';
import 'package:hyprview/ui/app_state.dart';
import 'package:hyprview/ui/main_window.dart';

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

Future<AppState> _app(WidgetTester tester, List<String> files) async {
  await tester.runAsync(_loadFonts);
  tester.view.physicalSize = const Size(1400, 860);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final prefs = Preferences();
  final state = AppState(prefs);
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
      () => state.openFiles([for (final f in files) fileAtPath(f)!]),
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
      for (final f in [...state.files]) {
        await f.close();
      }
    });
  });

  final big = Platform.environment['BIG_HSD'];
  testWidgets('a large recording', (tester) async {
    final state = await _app(tester, [big!]);
    await _settle(
      tester,
      () => state.files.isNotEmpty && state.files.first.index.complete,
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
        reference: true,
      ),
    );
    await _settle(
      tester,
      () => c.settled && c.power != null,
      timeout: const Duration(minutes: 2),
    );
    await _screenshot(tester, 'big_power');
    await tester.runAsync(() async {
      for (final f in [...state.files]) {
        await f.close();
      }
    });
  }, skip: big == null);
}
