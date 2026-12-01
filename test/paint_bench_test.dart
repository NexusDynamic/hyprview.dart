import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
// signal_viewer still builds its window with package:flutter/material.dart,
// and material_ui widgets need material_ui's own Material ancestor.
// Switch once signal_viewer has moved to material_ui.
// ignore: deprecated_member_use
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:signal_viewer/signal_viewer.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

/// A source with synthetic data, answering instantly.
class _Synthetic implements StreamSource {
  @override
  final StreamInfo info;
  final _changes = ChangeNotifier();

  _Synthetic(this.info);

  @override
  bool get live => false;
  @override
  double get start => 0;
  @override
  double get end => 3600;
  @override
  Listenable get changes => _changes;
  @override
  double? get derivedProgress => null;
  @override
  bool get indexing => false;

  @override
  Future<HsEnvelope?> envelope(
    double t0,
    double t1,
    int bins,
    HsDerivedSpec derived, {
    bool binStats = false,
  }) async {
    final r = math.Random(1);
    final mins = <Float32List>[], maxs = <Float32List>[];
    for (var c = 0; c < info.channelCount; c++) {
      final mn = Float32List(bins), mx = Float32List(bins);
      for (var b = 0; b < bins; b++) {
        final v = math.sin(b / 20 + c) * 50;
        mn[b] = v - r.nextDouble() * 30;
        mx[b] = v + r.nextDouble() * 30;
      }
      mins.add(mn);
      maxs.add(mx);
    }
    return HsEnvelope(
      samples: false,
      start: t0,
      step: (t1 - t0) / bins,
      min: mins,
      max: maxs,
      stats: [for (final _ in mins) HsStats(-80, 80, 0, 30, bins)],
      samplingRate: 500,
    );
  }

  @override
  Future<HsSignalWindow?> read(double t0, double t1, HsDerivedSpec d) async =>
      null;

  @override
  EventSamples events() => EventSamples.empty;
}

void main() {
  test('painting 32 channels x 2000 bins', () async {
    const n = 32;
    final info = StreamInfo(
      key: 'bench',
      name: 'bench',
      kind: Kind.eeg,
      rate: 500,
      labels: [for (var i = 0; i < n; i++) 'ch$i'],
      units: List.filled(n, 'uV'),
      channels: [for (var i = 0; i < n; i++) HsChannelRef(0, i)],
    );
    final c = StreamController(_Synthetic(info), const ViewSettings())
      ..setBins(2000)
      ..active = true;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(c.data, isNotNull);
    final painter = TracePainter(c, const PlotStyle(dark: false));
    const size = Size(2100, 1000);
    void frame() {
      final rec = ui.PictureRecorder();
      painter.paint(Canvas(rec), size);
      rec.endRecording().dispose();
    }

    for (var i = 0; i < 20; i++) {
      frame();
    }
    final sw = Stopwatch()..start();
    const frames = 200;
    for (var i = 0; i < frames; i++) {
      frame();
    }
    final ms = sw.elapsedMicroseconds / 1000 / frames;
    debugPrint('paint: ${ms.toStringAsFixed(2)} ms per frame');
    // Well within a 60 fps frame (16.7 ms), leaving room for raster.
    // Shared CI runners are slower and noisy, so only check the order there.
    expect(ms, lessThan(Platform.environment.containsKey('CI') ? 16 : 8));

    // Drawing the recorded picture: what the raster thread does every
    // frame (Impeller keeps no raster cache). With a polyline with round
    // joins per lane this took ~190 ms here (~260 ms on a Linux desktop
    // with Impeller); as triangles ~26 ms here (2-3 ms on the desktop).
    // The tester renders in software, so only the order counts.
    final rec = ui.PictureRecorder();
    painter.paint(Canvas(rec), size);
    final picture = rec.endRecording();
    final raster = Stopwatch();
    for (var i = 0; i < 10; i++) {
      if (i == 2) raster.start(); // warm up first
      final image = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      image.dispose();
    }
    final rasterMs = raster.elapsedMicroseconds / 1000 / 8;
    debugPrint('raster: ${rasterMs.toStringAsFixed(2)} ms per frame');
    expect(rasterMs, lessThan(100));
    picture.dispose();
    c.dispose();
  });
}
