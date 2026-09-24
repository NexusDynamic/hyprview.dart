import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:signal_viewer/signal_viewer.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

/// Cost of one live frame (32 channels at 500 Hz, 10 s window, high-pass
/// 0.1 Hz, notch 50 Hz, average reference): re-filtering the window and
/// its settling time every frame (as before) against processing only the
/// new samples.
void main() {
  test('live frame cost', () {
    const fs = 500.0, chans = 32;
    const spec = HsDerivedSpec(
      highpass: 0.1,
      notch: 50,
      averageReference: true,
    );
    final rng = math.Random(3);
    const total = 60 * 500;
    final raw = [
      for (var c = 0; c < chans; c++)
        Float64List.fromList([
          for (var i = 0; i < total; i++) rng.nextDouble() * 100,
        ]),
    ];
    const window = 5000;
    final pad = spec.padSamples(fs);
    const frames = 30;
    const block = 17; // samples per 33 ms frame

    // Before: copy window + pad, reference and filter it all, reduce.
    final sw = Stopwatch()..start();
    for (var f = 0; f < frames; f++) {
      final end = total - (frames - f) * block;
      final from = math.max(0, end - window - pad);
      final cols = [for (final c in raw) Float64List.sublistView(c, from, end)]
          .map(Float64List.fromList)
          .toList();
      averageReference(cols);
      final filter = SosStreamFilter(
        Sos.display(fs, highpass: spec.highpass, notch: spec.notch),
        chans,
      );
      for (var c = 0; c < chans; c++) {
        filter.process(c, cols[c]);
      }
      envelopeOf(cols, from / fs, fs, (end - window) / fs, end / fs, 1500);
    }
    final before = sw.elapsedMicroseconds / frames / 1000;

    // After: append the new block, read the window, reduce.
    final p = HsLiveProcessor(spec, chans, fs, total);
    final start = total - frames * block;
    p.append([for (final c in raw) c.sublist(0, start)], 0);
    sw.reset();
    for (var f = 0; f < frames; f++) {
      final a = start + f * block;
      p.append([for (final c in raw) c.sublist(a, a + block)], a);
      final cols = p.read(p.end - window, p.end);
      envelopeOf(
        cols,
        (p.end - window) / fs,
        fs,
        (p.end - window) / fs,
        p.end / fs,
        1500,
      );
    }
    final after = sw.elapsedMicroseconds / frames / 1000;
    // ignore: avoid_print
    print(
      'live frame: ${before.toStringAsFixed(2)} ms before, '
      '${after.toStringAsFixed(2)} ms now',
    );
    expect(after, lessThan(before));
  });
}
