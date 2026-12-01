// Frame times of the real app with a large recording, on a real engine:
//   BIG_HSD=/path/to/large.hsd fvm flutter drive --profile -d linux \
//     --driver=test_driver/integration_test.dart \
//     --target=integration_test/perf_test.dart
// Prints p50/p90/max build and raster times while idle, scrolling and
// opening a menu on the largest tab.
import 'dart:io';

// signal_viewer still builds its window with package:flutter/material.dart,
// and material_ui widgets need material_ui's own Material ancestor.
// Switch once signal_viewer has moved to material_ui.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/main.dart';
import 'package:signal_viewer/signal_viewer.dart';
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
    await tester.pumpWidget(
      SignalViewerApp(
        prefs: prefs,
        config: hyprviewConfig,
        providers: hyprviewProviders(),
        files: [path],
      ),
    );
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

    // Latency: from a step to its data being there, one step at a time.
    Future<void> latency(String phase, void Function() step) async {
      final ms = <double>[];
      for (var i = 0; i < 30; i++) {
        final before = c.data;
        step();
        final sw = Stopwatch()..start();
        while (sw.elapsed < const Duration(seconds: 3)) {
          await tester.pump(const Duration(milliseconds: 1));
          final d = c.data;
          // New data for the new window (envelopes start at its start).
          if (d != null &&
              !identical(d, before) &&
              (d.start - c.t0).abs() < 1e-6) {
            break;
          }
        }
        ms.add(sw.elapsedMicroseconds / 1000);
        if (sw.elapsed >= const Duration(seconds: 3)) {
          final d = c.data;
          debugPrint(
            'PERF timeout: error ${c.error}, t0 ${c.t0}, data start '
            '${d?.start} samples ${d?.samples} same ${identical(d, before)}',
          );
        }
        // Let the quality and power updates finish before the next step.
        await wait(const Duration(milliseconds: 400));
      }
      ms.sort();
      final line =
          'PERF latency $phase: p50 ${ms[15].toStringAsFixed(1)} '
          'p90 ${ms[27].toStringAsFixed(1)} max ${ms.last.toStringAsFixed(1)} ms';
      debugPrint(line);
      lines.add(line);
      timings.clear();
    }

    await latency('scroll', () => c.scrollBy(0.1));
    await latency('window', () => c.stepWindow(c.windowS >= 20 ? -1 : 1));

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
