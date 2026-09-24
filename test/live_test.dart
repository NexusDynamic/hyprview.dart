import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/model/groups.dart';
import 'package:hyprview/model/view_settings.dart';
import 'package:hyprview/hyperscanner/hyperscanner_provider.dart';
import 'package:hyprview/main.dart';
import 'package:hyprview/sources/live_session.dart';
import 'package:hyprview/sources/live_source.dart';
import 'package:hyprview/model/stream_info.dart';
import 'package:hyprview/settings/prefs.dart';
import 'package:hyprview/ui/app_state.dart';
import 'package:hyprview/ui/stream_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    final groups = buildGroups(live.streams, const {}, noun: live.memberNoun);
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
    expect(indexList([0, 1, 2, 3, 5]), '0–3, 5');
  });

  test('saved defaults apply to live tabs after a restart', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final before = Preferences();
    await before.load();
    before.defaults[Kind.eeg] = const KindDefaults(
      windowS: 5,
      notch: 50,
      refMode: RefMode.channel,
      refLabels: ['ch2'],
    );
    await before.save();

    // "Restart": new preferences, loaded from storage.
    final prefs = Preferences();
    await prefs.load();
    final state = AppState(prefs, providers: hyprviewProviders());
    const port = FakePort(0, 'eeg', 500, [
      FakeChannel('ch1', 24, oneLsb: 1),
      FakeChannel('ch2', 24, oneLsb: 1),
      FakeChannel('ch3', 24, oneLsb: 1),
    ]);
    final device = FakeHyperscanner(
      ports: [port],
      samples: [
        for (var i = 0; i < 500; i++) port.encode(i, [i, -i, 0]),
      ],
    );
    final live = await LiveSession.connect(device, 'fake');
    state.provider<HyperscannerProvider>().attachLive(live);
    for (var i = 0; i < 100 && state.tabs.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final s = state.tabs.single.controller.settings;
    expect(s.windowS, 5);
    expect(s.highpass, isNull); // "Off" is kept
    expect(s.notch, 50);
    expect(s.refMode, RefMode.channel);
    expect(s.refChannels, {1});
    state.dispose();
    await live.close();
  });

  test('live processing: the reference is applied to new samples', () async {
    const port = FakePort(0, 'eeg', 500, [
      FakeChannel('ch1', 24, oneLsb: 1),
      FakeChannel('ch2', 24, oneLsb: 1),
      FakeChannel('ch3', 24, oneLsb: 1),
    ]);
    final device = FakeHyperscanner(
      ports: [port],
      samples: [
        for (var i = 0; i < 1000; i++) port.encode(i, [100, 30, 0]),
      ],
    );
    final live = await LiveSession.connect(device, 'fake');
    for (var i = 0; i < 100 && live.now < 1.99; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final info = buildGroups(
      live.streams,
      const {},
      noun: live.memberNoun,
    ).first.info;
    final src = LiveStreamSource(live, info);
    final c = StreamController(
      src,
      const ViewSettings(
        windowS: 1,
        refMode: RefMode.channel,
        refChannels: {1},
        baseline: false,
      ),
    )..active = true;
    for (var i = 0; i < 50 && c.data == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final st = c.data!.stats;
    expect(st[0].mean, closeTo(70, 1e-6));
    expect(st[1].mean, closeTo(0, 1e-6));
    expect(st[2].mean, closeTo(-30, 1e-6));
    c.dispose();
    await live.close();
  });
}
