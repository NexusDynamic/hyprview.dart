import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/model/groups.dart';
import 'package:hyprview/model/view_settings.dart';
import 'package:hyprview/sources/live_session.dart';
import 'package:hyprview/ui/stream_controller.dart';

import 'support/fake_device.dart';

void main() {
  test('a live device streams into ring buffers and tabs', () async {
    // 4 s of a 10 Hz sine on port 0 (500 Hz), with one sample dropped, and
    // a few events on port 7.
    const port = FakePort(0, 'eeg', 500, [
      FakeChannel('ch1', 24, oneLsb: 1),
      FakeChannel('ch2', 24, oneLsb: 1),
    ]);
    final samples = <Uint8List>[];
    for (var i = 0; i < 2000; i++) {
      if (i == 700) continue; // lost
      final v = (1000 * math.sin(2 * math.pi * 10 * i / 500)).round();
      samples.add(port.encode(i, [v, -v + 5000]));
      if (i % 500 == 250) {
        samples.add(testPorts[1].encode(i ~/ 500, [i ~/ 500, 1, 0, 0, 0]));
      }
    }
    final device = FakeHyperscanner(
      ports: [port, testPorts[1]],
      samples: samples,
    );
    final live = await LiveSession.connect(device, 'fake');
    // Wait for the samples to arrive.
    for (var i = 0; i < 100 && live.now < 3.9; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(live.now, closeTo(4, 0.01));
    expect(live.lostSampleCount, 1);

    final groups = live.groups(const {});
    expect(
      [for (final g in groups) g.info.name],
      ['Port 0 (EEG)', 'Port 7 (EVENT)'],
    );

    final eeg = LiveStreamSource(live, groups.first.info);
    final c = StreamController(eeg, const ViewSettings(windowS: 2, highpass: 1))
      ..active = true;
    for (var i = 0; i < 50 && c.data == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final d = c.data!;
    expect(c.t1, closeTo(live.now, 1e-9));
    expect(d.min, hasLength(2));
    // The 10 Hz sine passes the 1 Hz high-pass: about ±1000 around 0.
    expect(d.stats[0].max, closeTo(1000, 60));
    expect(d.stats[1].mean.abs(), lessThan(100));

    final events = LiveStreamSource(live, groups.last.info).events();
    expect(events.length, 4);

    c.dispose();
    await live.close();
    expect(device.received, contains('AS0'));
  });

  test('ports with the same name and rate are merged', () {
    // Pure grouping logic, without a device.
    expect(portList([0, 1, 2, 3, 5]), '0–3, 5');
  });
}
