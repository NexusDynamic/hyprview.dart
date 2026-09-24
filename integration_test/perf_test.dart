// Frame times of the real app with a large recording, on a real engine:
//   BIG_HSD=/path/to/large.hsd fvm flutter drive --profile -d linux \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/perf_test.dart
// Prints p50/p90/max build and raster times while idle, scrolling and
// opening a menu on the largest tab.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/main.dart';
import 'package:hyprview/settings/prefs.dart';
import 'package:hyprview/ui/plot/stream_plot.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  final path =
      Platform.environment['BIG_HSD'] ??
      const String.fromEnvironment('BIG_HSD');

  testWidgets('frame times with a large recording', (tester) async {
    final timings = <FrameTiming>[];
    void onTimings(List<FrameTiming> t) => timings.addAll(t);
    SchedulerBinding.instance.addTimingsCallback(onTimings);

    Future<void> wait(Duration d) async {
      final end = DateTime.now().add(d);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    String report(String phase) {
      double ms(Duration d) => d.inMicroseconds / 1000;
      List<double> sorted(Iterable<double> v) => v.toList()..sort();
      String stats(List<double> v) {
        if (v.isEmpty) return 'no frames';
        double q(double p) => v[((v.length - 1) * p).round()];
        return 'p50 ${q(.5).toStringAsFixed(1)} p90 ${q(.9).toStringAsFixed(1)} '
            'max ${v.last.toStringAsFixed(1)}';
      }

      final build = sorted(timings.map((t) => ms(t.buildDuration)));
      final raster = sorted(timings.map((t) => ms(t.rasterDuration)));
      final line =
          'PERF $phase: ${timings.length} frames; build '
          '${stats(build)}; raster ${stats(raster)} (ms)';
      timings.clear();
      debugPrint(line);
      return line;
    }

    final prefs = Preferences();
    await prefs.load();
    await tester.pumpWidget(HyprviewApp(prefs: prefs, files: [path]));
    // Wait for indexing and the first data.
    await wait(const Duration(seconds: 20));
    // The tab with the most channels.
    final eeg = find.textContaining('ports 0');
    if (eeg.evaluate().isNotEmpty) {
      await tester.tap(eeg.first);
      await wait(const Duration(seconds: 3));
    }
    final lines = <String>[];
    timings.clear();
    await wait(const Duration(seconds: 3));
    lines.add(report('idle'));

    final c = tester.widget<StreamPlot>(find.byType(StreamPlot)).controller;
    for (var i = 0; i < 60; i++) {
      c.scrollBy(0.1);
      await wait(const Duration(milliseconds: 50));
    }
    await wait(const Duration(seconds: 1));
    lines.add(report('scroll'));

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.textContaining('Notch').first);
      await wait(const Duration(milliseconds: 600));
      // Tapping the chip again closes its menu.
      await tester.tap(find.textContaining('Notch').first);
      await wait(const Duration(milliseconds: 400));
    }
    lines.add(report('menu'));

    for (var i = 0; i < 20; i++) {
      c.stepAmplitude(i.isEven ? 1 : -1);
      await wait(const Duration(milliseconds: 100));
    }
    lines.add(report('scale'));

    SchedulerBinding.instance.removeTimingsCallback(onTimings);
    binding.reportData = {'perf': lines};
  }, skip: path.isEmpty);
}
