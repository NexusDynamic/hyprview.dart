@Tags(['lsl', 'benchmark'])
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';

/// User + system CPU seconds of this process (Linux only, else 0).
double _cpu() {
  if (!Platform.isLinux) return 0;
  final f = File('/proc/self/stat')
      .readAsStringSync()
      .split(') ')
      .last
      .split(' ');
  return (int.parse(f[11]) + int.parse(f[12])) / 100;
}

void main() {
  test('64 channels at 2 kHz into a tab', () async {
    const ch = 64, rate = 2000.0, seconds = 5;
    final id = DateTime.now().microsecondsSinceEpoch;
    final outlet = await lsl.createOutlet(
      LslOutletSpec(
        name: 'bench_$id',
        type: 'EEG',
        channelCount: ch,
        rate: rate,
        sourceId: 'bench_$id',
      ),
      const LslOutletOptions(),
    );
    final d = lsl.discover();
    LslStreamDescription? s;
    while (s == null) {
      s = (await d.streams()).where((x) => x.name == 'bench_$id').firstOrNull;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final session = await LslSession.open(s, const LslInletOptions());
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final block = (rate / 50).round(); // 20 ms blocks, as a device would
    final values = Float32List(block * ch);
    final cpu0 = _cpu();
    final wall = Stopwatch()..start();
    final t0 = lsl.clock();
    for (var b = 0; b < seconds * 50; b++) {
      final times = Float64List.fromList([
        for (var i = 0; i < block; i++) t0 + (b * block + i) / rate,
      ]);
      await outlet.push(values, times);
      final due = Duration(milliseconds: (b + 1) * 20);
      final wait = due - wall.elapsed;
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    for (var i = 0; i < 100 && session.received < seconds * rate; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final cpu = _cpu() - cpu0;
    final secs = wall.elapsedMilliseconds / 1000;
    // ignore: avoid_print
    print(
      'received ${session.received} / ${(seconds * rate).round()}, '
      'lost ${session.lostSampleCount}'
      '${Platform.isLinux ? ', CPU ${(100 * cpu / secs).toStringAsFixed(1)}% '
                'of one core (outlet + inlet + liblsl threads)' : ''}',
    );
    expect(session.received, (seconds * rate).round());
    expect(session.lostSampleCount, 0);
    await session.close();
    await outlet.close();
    d.close();
  });
}
