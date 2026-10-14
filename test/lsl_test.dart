@Tags(['lsl'])
library;

import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:signal_viewer/signal_viewer.dart';
import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';
import 'package:hyprview/hyperscanner/file_session.dart';
import 'package:hyprview/hyperscanner/live_session.dart';
import 'package:hyprview/hyperscanner/lsl_outlets.dart';
import 'package:libhyperscanner/libhyperscanner.dart';
import 'package:signal_viewer_xdf/signal_viewer_xdf.dart';
import 'package:xdf/xdf.dart';

import 'support/fake_device.dart';

/// Wait for [name] to be discovered (with [sourceId], if given).
Future<LslStreamDescription> _find(
  LslDiscovery d,
  String name, {
  String? sourceId,
}) async {
  for (var i = 0; i < 100; i++) {
    final s = await d.streams();
    for (final x in s) {
      if (x.name == name && (sourceId == null || x.sourceId == sourceId)) {
        return x;
      }
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  throw StateError('$name not found');
}

/// Pull until [n] samples arrived.
Future<List<LslChunk>> _pullN(LslInlet inlet, int n) async {
  final chunks = <LslChunk>[];
  var got = 0;
  for (var i = 0; i < 200 && got < n; i++) {
    final c = await inlet.pull(1024);
    if (c.length > 0) {
      chunks.add(c);
      got += c.length;
    } else {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }
  return chunks;
}

/// Collects written bytes.
class _Bytes implements Sink<List<int>> {
  final builder = BytesBuilder();
  @override
  void add(List<int> data) => builder.add(data);
  @override
  void close() {}
}

void main() {
  test('numeric outlet to inlet, with metadata and time stamps', () async {
    expect(lsl.supported, isTrue);
    final name = 'hyprview_test_${DateTime.now().microsecondsSinceEpoch}';
    final outlet = await lsl.createOutlet(
      LslOutletSpec(
        name: name,
        type: 'EEG',
        channelCount: 2,
        rate: 100,
        sourceId: name,
        channels: const [
          LSLChannel('Cz', unit: 'uV'),
          LSLChannel('Pz', unit: 'uV'),
        ],
      ),
      const LslOutletOptions(),
    );
    final discovery = lsl.discover();
    final inlet = await lsl.openInlet(
      await _find(discovery, name),
      const LslInletOptions(),
    );
    expect(inlet.channels.map((c) => c.label), ['Cz', 'Pz']);
    expect(inlet.channels.first.unit, 'uV');
    expect(inlet.stream.rate, 100);

    // Let the inlet connect before pushing (liblsl drops earlier samples).
    await inlet.pull(1);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final t = lsl.clock();
    await outlet.push(
      Float32List.fromList([for (var i = 0; i < 20; i++) i.toDouble()]),
      Float64List.fromList([for (var i = 0; i < 10; i++) t + i / 100]),
    );
    final chunks = await _pullN(inlet, 10);
    final values = [for (final c in chunks) ...c.values!];
    final times = [for (final c in chunks) ...c.times];
    expect(values, [for (var i = 0; i < 20; i++) i.toDouble()]);
    // Clock sync puts the time stamps on our clock; dejitter may nudge them.
    expect(times.first, closeTo(t, 0.05));

    await inlet.close();
    await outlet.close();
    discovery.close();
  });

  test('string marker outlet keeps its time stamps', () async {
    final name = 'hyprview_markers_${DateTime.now().microsecondsSinceEpoch}';
    final outlet = await lsl.createOutlet(
      LslOutletSpec(
        name: name,
        type: 'Markers',
        channelCount: 1,
        rate: 0,
        format: LSLChannelFormat.string,
        sourceId: name,
      ),
      const LslOutletOptions(),
    );
    final discovery = lsl.discover();
    final found = await _find(discovery, name);
    expect(found.format, LSLChannelFormat.string);
    final inlet = await lsl.openInlet(
      found,
      const LslInletOptions(dejitter: false),
    );
    await inlet.pull(1);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final t = lsl.clock() - 2;
    await outlet.pushStrings(['start'], [t]);
    await outlet.pushStrings(['42'], [t + 1]);
    final chunks = await _pullN(inlet, 2);
    expect([for (final c in chunks) ...c.strings!], ['start', '42']);
    final times = [for (final c in chunks) ...c.times];
    expect(times[0], closeTo(t, 0.01));
    expect(times[1], closeTo(t + 1, 0.01));
    await inlet.close();
    await outlet.close();
    discovery.close();
  });

  test('an LSL session fills gaps and shows markers with their text', () async {
    final id = DateTime.now().microsecondsSinceEpoch;
    final outlet = await lsl.createOutlet(
      LslOutletSpec(
        name: 'hyprview_session_$id',
        type: 'EEG',
        channelCount: 2,
        rate: 100,
        sourceId: 'session_$id',
      ),
      const LslOutletOptions(),
    );
    final markers = await lsl.createOutlet(
      LslOutletSpec(
        name: 'hyprview_session_markers_$id',
        type: 'Markers',
        channelCount: 1,
        rate: 0,
        format: LSLChannelFormat.string,
        sourceId: 'session_markers_$id',
      ),
      const LslOutletOptions(),
    );
    final discovery = lsl.discover();
    // Exact time stamps, so the gap below is where it was pushed.
    const options = LslInletOptions(dejitter: false);
    final session = await LslSession.open(
      await _find(discovery, 'hyprview_session_$id'),
      options,
    );
    final markerSession = await LslSession.open(
      await _find(discovery, 'hyprview_session_markers_$id'),
      options,
    );
    expect(session.info.rate, 100);
    expect(session.info.labels, ['ch1', 'ch2']);
    expect(markerSession.info.irregular, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    // The last 2 s at 100 Hz, with samples 100-109 missing.
    final t = lsl.clock() - 2;
    final kept = [
      for (var i = 0; i < 200; i++)
        if (i < 100 || i >= 110) i,
    ];
    await outlet.push(
      Float32List.fromList([
        for (final i in kept) ...[i.toDouble(), -i.toDouble()],
      ]),
      Float64List.fromList([for (final i in kept) t + i / 100]),
    );
    await markers.pushStrings(['go'], [t + 0.5]);
    await markers.pushStrings(['7'], [t + 1.5]);
    for (var i = 0; i < 100 && session.received < kept.length; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    for (var i = 0; i < 100 && markerSession.received < 2; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(session.received, kept.length);
    expect(session.lostSampleCount, 10);
    // What arrived: 190 samples over 1.99 s (10 lost).
    expect(session.measuredRate, closeTo((kept.length - 1) / 1.99, 0.01));
    // Timing diagnostics: the gap is the largest interval.
    expect(session.largestInterval, closeTo(0.11, 1e-6));
    expect(session.backwards, 0);
    expect(session.intervalStd, greaterThan(0));
    // Metadata for the stream info dialog.
    expect(session.inlet.stream.xml, contains('<name>hyprview_session_$id'));
    expect(session.inlet.fullXml, contains('<desc'));
    expect((await session.inlet.timeCorrection()).abs(), lessThan(0.01));
    // Both streams count time from when the first of them opened.
    final end = session.now;
    expect(markerSession.now, greaterThanOrEqualTo(end - 0.1));

    final source = LiveStreamSource(session, session.info);
    final w = (await source.read(end - 2.1, end, HsDerivedSpec.none))!;
    // Where sample 0 is in the window (time 0 is not on this stream).
    final at = w.channels[0].indexOf(0);
    expect(at, greaterThanOrEqualTo(0));
    expect(w.channels[0].skip(at).where((v) => !v.isNaN), hasLength(200));
    expect(w.channels[0][at + 50], 50);
    expect(w.channels[1][at + 150], -150);
    // The gap is interpolated between samples 99 and 110.
    expect(w.channels[0][at + 105], closeTo(105, 1e-3));

    final e = LiveStreamSource(markerSession, markerSession.info).events();
    expect(e.markers, isTrue);
    expect(e.text![0], ['go', '7']);
    expect(e.times[1] - e.times[0], closeTo(1, 1e-6));
    // The numeric value where there is one.
    expect(e.channels[0][0].isNaN, isTrue);
    expect(e.channels[0][1], 7);

    await session.close();
    await markerSession.close();
    await outlet.close();
    await markers.close();
    discovery.close();
  });

  test('a live device is published, with decoded triggers', () async {
    const eeg = FakePort(0, 'eeg', 500, [
      FakeChannel('ch1', 24, oneLsb: 1),
      FakeChannel('ch2', 24, oneLsb: 1),
    ]);
    final events = testPorts[1];
    final device = FakeHyperscanner(ports: [eeg, events]);
    final live = await LiveSession.connect(device, 'fake');
    final outlets = await DeviceOutlets.start(
      live,
      const LslOutletOptions(),
      decoded: () => (
        refs: {const HsChannelRef(7, 2)},
        settings: const ManchesterSettings(),
      ),
      onError: (e) => fail(e),
    );
    // Marker outlets open with the first push.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final n = live.config.device.deviceNumber;
    final discovery = lsl.discover();
    const options = LslInletOptions(dejitter: false);
    final data = await lsl.openInlet(
      await _find(
        discovery,
        'Hyperscanner${n}_port0_eeg',
        sourceId: 'hyperscanner-$n-port0',
      ),
      options,
    );
    expect(data.channels.map((c) => c.label), ['ch1', 'ch2']);
    expect(data.stream.rate, 500);
    // Physical units as decoded, not reduced to 32-bit floats.
    expect(data.stream.format, LSLChannelFormat.double64);
    final marker = await lsl.openInlet(
      await _find(discovery, 'Hyperscanner${n}_port7_trig_in0_manchester'),
      options,
    );
    await data.pull(1);
    await marker.pull(1);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    // 3 s of a ramp, and the word 37 on trig_in0 from 0.5 s.
    final word = manchesterEncode(37, rate: 500);
    final bytes = BytesBuilder();
    var level = false, eventIdx = 0;
    for (var j = 0; j < 1500; j++) {
      bytes.add(eeg.encode(j, [j, -j]));
      final k = j - 250;
      final high = k >= 0 && k < word.length && word[k] > 0;
      if (high != level) {
        level = high;
        bytes.add(events.encode(eventIdx++, [0, 0, high ? 1 : 0, 0, 0]));
      }
    }
    device.send(bytes.takeBytes());

    final chunks = await _pullN(data, 1500);
    final values = [for (final c in chunks) ...c.values!];
    final times = [for (final c in chunks) ...c.times];
    expect(times, hasLength(1500));
    expect(values[2 * 700], 700);
    expect(values[2 * 700 + 1], -700);
    expect(times[1000] - times[0], closeTo(2, 1e-6));

    final words = await _pullN(marker, 1);
    expect(words.single.strings, ['37']);
    // Stamped at the word's onset on the device's clock.
    expect(words.single.times.single - times[0], closeTo(0.5, 0.01));

    await data.close();
    await marker.close();
    await outlets.close();
    await live.close();
    discovery.close();
  });

  test('a recording is replayed in real time', () async {
    final file = await FileSession.open(
      'small.hsd',
      HsByteSourceSpec.path(File('test/fixtures/small.hsd').absolute.path),
    );
    while (!file.index.complete) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    final eeg = file.streams.firstWhere((p) => !p.irregular);
    final p = eeg.channels.first.port;
    final n = file.index.config.device.deviceNumber;
    final replay = await RecordingReplay.start(
      file,
      from: 1,
      options: const LslOutletOptions(),
      onError: (e) => fail(e),
    );
    final discovery = lsl.discover();
    final inlet = await lsl.openInlet(
      await _find(
        discovery,
        'Hyperscanner${n}_port${p}_${eeg.kind.name}',
        sourceId: 'hyperscanner-$n-port$p-replay',
      ),
      const LslInletOptions(dejitter: false),
    );
    final started = lsl.clock();
    final chunks = await _pullN(inlet, (eeg.rate * 0.5).round());
    final times = [for (final c in chunks) ...c.times];
    final values = [for (final c in chunks) ...c.values!];
    // Real time: samples arrive about as fast as they are stamped.
    expect(times.last - times.first, lessThan(lsl.clock() - started + 0.1));
    expect(replay.position, greaterThan(1));
    final w = await file.file.read(
      HsReadRequest(channels: eeg.channels, t0: 1, t1: 3),
    );
    final first = [for (var c = 0; c < eeg.channelCount; c++) values[c]];
    // The first sample received matches some sample of the recording.
    final i = [
      for (var k = 0; k < w.length; k++)
        if (List.generate(
          eeg.channelCount,
          (c) => w.channels[c][k] == first[c],
        ).every((x) => x))
          k,
    ];
    expect(i, isNotEmpty);
    // And consecutive samples follow the recording.
    for (var k = 1; k < 20; k++) {
      expect(values[k * eeg.channelCount], w.channels[0][i.first + k]);
    }
    await inlet.close();
    await replay.close();
    await file.close();
    discovery.close();
  });

  test('streams are recorded to XDF, like LabRecorder', () async {
    final id = DateTime.now().microsecondsSinceEpoch;
    final eeg = await lsl.createOutlet(
      LslOutletSpec(
        name: 'hyprview_rec_$id',
        type: 'EEG',
        channelCount: 2,
        rate: 100,
        sourceId: 'rec_$id',
        channels: const [
          LSLChannel('Cz', unit: 'microvolts'),
          LSLChannel('Pz', unit: 'microvolts'),
        ],
      ),
      const LslOutletOptions(),
    );
    final markers = await lsl.createOutlet(
      LslOutletSpec(
        name: 'hyprview_rec_markers_$id',
        type: 'Markers',
        channelCount: 1,
        rate: 0,
        format: LSLChannelFormat.string,
        sourceId: 'rec_markers_$id',
      ),
      const LslOutletOptions(),
    );
    final discovery = lsl.discover();
    final out = _Bytes();
    final recorder = await LslRecorder.start(
      [
        await _find(discovery, 'hyprview_rec_$id'),
        await _find(discovery, 'hyprview_rec_markers_$id'),
      ],
      out,
      offsetInterval: const Duration(milliseconds: 300),
    );
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final t = lsl.clock();
    await eeg.push(
      Float32List.fromList([
        for (var i = 0; i < 150; i++) ...[i.toDouble(), -i.toDouble()],
      ]),
      Float64List.fromList([for (var i = 0; i < 150; i++) t + i / 100]),
    );
    await markers.pushStrings(['start', 'stop'], [t, t + 1.49]);
    for (var i = 0; i < 100 && recorder.sampleCount < 152; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await recorder.stop();
    await eeg.close();
    await markers.close();
    discovery.close();

    final rec = loadXdf(out.builder.takeBytes());
    expect(rec.header!.getElement('datetime'), isNotNull);
    final s = rec.stream('hyprview_rec_$id')!;
    expect(s.length, 150);
    expect(s.info.type, 'EEG');
    expect(s.info.label(0), 'Cz');
    expect(s.info.unit(1), 'microvolts');
    expect(s.info.sourceId, 'rec_$id');
    expect(s.channels[0][149], 149);
    expect(s.channels[1][10], -10);
    expect(s.footer!.sampleCount, 150);
    expect(s.clockTimes.length, greaterThanOrEqualTo(2));
    // Same computer: the offsets are ~0, so the time stamps stay put.
    expect(s.timestamps.first, closeTo(t, 0.01));
    expect(s.effectiveRate, closeTo(100, 0.01));
    final m = rec.stream('hyprview_rec_markers_$id')!;
    expect(m.strings.map((x) => x.single), ['start', 'stop']);
    expect(m.timestamps.last - m.timestamps.first, closeTo(1.49, 1e-3));
  });

  test('an XDF recording is replayed over LSL', () async {
    final id = DateTime.now().microsecondsSinceEpoch;
    final out = _Bytes();
    final w = XdfWriter(out);
    w.addStream(
      1,
      XdfStreamInfo(
        name: 'xdf_replay_$id',
        type: 'EEG',
        channelCount: 2,
        nominalRate: 100,
        channels: const [LSLChannel('C3'), LSLChannel('C4')],
      ),
    );
    w.addStream(
      2,
      XdfStreamInfo(
        name: 'xdf_replay_markers_$id',
        type: 'Markers',
        channelCount: 1,
        format: LSLChannelFormat.string,
      ),
    );
    w.writeSamples(
      1,
      [for (var i = 0; i < 150; i++) 500 + i / 100],
      [
        for (var i = 0; i < 150; i++) ...[i.toDouble(), 1000 - i.toDouble()],
      ],
    );
    w.writeStrings(2, [500.2, 501.0], ['a', 'b']);
    await w.close();
    final session = await XdfSession.open(
      'r.xdf',
      ByteSourceSpec.bytes(out.builder.takeBytes()),
    );
    await session.file.indexed;

    final replay = await LslReplay.start(session);
    expect(replay.streamCount, 2);
    final discovery = lsl.discover();
    // No dejittering, so time stamps are as sent.
    const options = LslInletOptions(dejitter: false);
    final eeg = await LslSession.open(
      await _find(discovery, 'xdf_replay_$id'),
      options,
    );
    final markers = await LslSession.open(
      await _find(discovery, 'xdf_replay_markers_$id'),
      options,
    );
    expect(eeg.info.type, 'EEG');
    expect(eeg.info.labels, ['C3', 'C4']);
    expect(markers.info.irregular, isTrue);
    for (var i = 0; i < 200 && !replay.finished; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
    expect(replay.finished, isTrue);
    // The inlet may connect after the first samples went out.
    expect(eeg.received, greaterThan(100));
    final source = LiveStreamSource(eeg, eeg.info);
    final win = (await source.read(0, eeg.now, DerivedSpec.none))!;
    final last = win.channels[0].lastWhere((v) => !v.isNaN);
    expect(last, 149);
    expect(win.channels[1].lastWhere((v) => !v.isNaN), 1000 - 149);
    final e = LiveStreamSource(markers, markers.info).events();
    expect(e.text![0].last, 'b');

    await replay.close();
    await eeg.close();
    await markers.close();
    await session.close();
    discovery.close();
  });

  test('test outlets: a generated signal and sent markers', () async {
    final id = DateTime.now().microsecondsSinceEpoch;
    final g = await LslSignalGenerator.start(
      name: 'gen_$id',
      channels: 3,
      rate: 200,
      frequency: 5,
      noise: 0,
    );
    final m = await LslMarkerSender.start(name: 'markers_$id');
    final discovery = lsl.discover();
    const options = LslInletOptions(dejitter: false);
    final signal = await LslSession.open(
      await _find(discovery, 'gen_$id'),
      options,
    );
    final marks = await LslSession.open(
      await _find(discovery, 'markers_$id'),
      options,
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await m.send('hello');
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(signal.info.channelCount, 3);
    expect(signal.received, greaterThan(150));
    expect(signal.measuredRate, closeTo(200, 1));
    final w = (await LiveStreamSource(
      signal,
      signal.info,
    ).read(signal.now - 1, signal.now, DerivedSpec.none))!;
    final ch0 = w.channels[0].where((v) => !v.isNaN);
    expect(ch0.reduce(math.max), closeTo(50, 1));
    expect(LiveStreamSource(marks, marks.info).events().text![0], ['hello']);
    await signal.close();
    await marks.close();
    await g.close();
    await m.close();
    discovery.close();
  });

  test(
    'a stream is forwarded: renamed, some channels, re-referenced',
    () async {
      final id = DateTime.now().microsecondsSinceEpoch;
      final src = await lsl.createOutlet(
        LslOutletSpec(
          name: 'fwd_src_$id',
          type: 'EEG',
          channelCount: 3,
          rate: 100,
          sourceId: 'fwd_src_$id',
          channels: const [LSLChannel('A'), LSLChannel('B'), LSLChannel('C')],
        ),
        const LslOutletOptions(),
      );
      final discovery = lsl.discover();
      const options = LslInletOptions(dejitter: false);
      final session = await LslSession.open(
        await _find(discovery, 'fwd_src_$id'),
        options,
      );
      final plain = await LslForward.start(
        session,
        name: 'fwd_plain_$id',
        channels: [2, 0],
      );
      final avg = await LslForward.start(
        session,
        name: 'fwd_avg_$id',
        derived: const DerivedSpec(averageReference: true),
      );
      final a = await LslSession.open(
        await _find(discovery, 'fwd_plain_$id'),
        options,
      );
      final b = await LslSession.open(
        await _find(discovery, 'fwd_avg_$id'),
        options,
      );
      expect(a.info.labels, ['C', 'A']);
      expect(b.info.labels, ['A', 'B', 'C']);
      await Future<void>.delayed(const Duration(milliseconds: 400));
      final t = lsl.clock();
      await src.push(
        Float32List.fromList([
          for (var i = 0; i < 50; i++) ...[1.0 * i, 10.0 + i, 100.0 + i],
        ]),
        Float64List.fromList([for (var i = 0; i < 50; i++) t + i / 100]),
      );
      for (var k = 0; k < 100 && (a.received < 50 || b.received < 50); k++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(plain.sent, 50);
      final wa = (await LiveStreamSource(
        a,
        a.info,
      ).read(a.now - 0.5, a.now, DerivedSpec.none))!;
      final last = wa.channels[0].lastIndexWhere((v) => !v.isNaN);
      expect(wa.channels[0][last], 149); // C
      expect(wa.channels[1][last], 49); // A
      final wb = (await LiveStreamSource(
        b,
        b.info,
      ).read(b.now - 0.5, b.now, DerivedSpec.none))!;
      final lb = wb.channels[0].lastIndexWhere((v) => !v.isNaN);
      // Mean of 49, 59, 149 is 85.67.
      expect(wb.channels[0][lb], closeTo(49 - 85.6667, 1e-3));
      expect(wb.channels[2][lb], closeTo(149 - 85.6667, 1e-3));
      // Same time stamps as the source.
      expect(a.measuredRate, closeTo(100, 0.1));
      for (final x in [a, b, session]) {
        await x.close();
      }
      await plain.close();
      await avg.close();
      await src.close();
      discovery.close();
    },
  );

  test('streams cross an LSL bridge over a WebSocket', () async {
    final id = DateTime.now().microsecondsSinceEpoch;
    final eeg = await lsl.createOutlet(
      LslOutletSpec(
        name: 'bridge_src_$id',
        type: 'EEG',
        channelCount: 2,
        rate: 100,
        sourceId: 'bridge_src_$id',
        channels: const [LSLChannel('Fz'), LSLChannel('Cz')],
      ),
      const LslOutletOptions(),
    );
    final markers = await lsl.createOutlet(
      LslOutletSpec(
        name: 'bridge_markers_$id',
        type: 'Markers',
        channelCount: 1,
        rate: 0,
        format: LSLChannelFormat.string,
        sourceId: 'bridge_markers_$id',
      ),
      const LslOutletOptions(),
    );
    final discovery = lsl.discover();
    final server = await LslBridgeServer.start(
      [
        await _find(discovery, 'bridge_src_$id'),
        await _find(discovery, 'bridge_markers_$id'),
      ],
      port: 0,
      token: 'secret',
    );
    final url = Uri.parse('ws://127.0.0.1:${server.port}');
    await expectLater(
      LslBridgeClient.connect(url, token: 'wrong'),
      throwsA(anything),
    );
    final client = await LslBridgeClient.connect(url, token: 'secret');
    if (client.streams.isEmpty) await client.onStreams.first;
    expect(client.streams.map((s) => s.description.name), [
      'bridge_src_$id',
      'bridge_markers_$id',
    ]);
    const options = LslInletOptions(dejitter: false);
    final a = LslSession.fromInlet(client.open(client.streams[0]), options);
    final b = LslSession.fromInlet(client.open(client.streams[1]), options);
    expect(a.info.labels, ['Fz', 'Cz']);
    expect(a.info.rate, 100);
    expect(a.inlet.stream.hostname, contains('via 127.0.0.1'));
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final t = lsl.clock();
    await eeg.push(
      Float32List.fromList([
        for (var i = 0; i < 100; i++) ...[i.toDouble(), -i.toDouble()],
      ]),
      Float64List.fromList([for (var i = 0; i < 100; i++) t + i / 100]),
    );
    await markers.pushStrings(['bridged'], [t + 0.5]);
    for (var k = 0; k < 150 && (a.received < 100 || b.received < 1); k++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(a.received, 100);
    expect(server.sent, greaterThanOrEqualTo(101));
    // Same computer: the clock offset is about 0.
    // but rounding errors, and slow CI might add some latency
    // if this fails a lot this might need to be raised
    // but it passes locally
    await client.linked.timeout(const Duration(seconds: 5));
    expect(client.link!.offset.abs(), lessThan(0.05));
    final w = (await LiveStreamSource(
      a,
      a.info,
    ).read(a.now - 1.1, a.now, DerivedSpec.none))!;
    final last = w.channels[0].lastIndexWhere((v) => !v.isNaN);
    expect(w.channels[0][last], 99);
    expect(w.channels[1][last], -99);
    expect(a.measuredRate, closeTo(100, 0.5));
    final e = LiveStreamSource(b, b.info).events();
    expect(e.text![0], ['bridged']);
    await a.close();
    await b.close();
    await client.close();
    await server.close();
    await eeg.close();
    await markers.close();
    discovery.close();
  });

  test(
    'a merged group of a device\'s ports is forwarded as one outlet',
    () async {
      FakePort port(int idx) => FakePort(idx, 'eeg', 500, [
        for (var c = 1; c <= 4; c++) FakeChannel('ch$c', 24, oneLsb: 1),
      ]);
      final p0 = port(0), p1 = port(1);
      final device = FakeHyperscanner(ports: [p0, p1]);
      final live = await LiveSession.connect(device, 'fake');
      // A little data so both ports are known.
      final warm = BytesBuilder();
      for (var j = 0; j < 50; j++) {
        warm.add(p0.encode(j, [j, j, j, j]));
        warm.add(p1.encode(j, [j, j, j, j]));
      }
      device.send(warm.takeBytes());
      for (var i = 0; i < 100 && live.streams.length < 2; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      // Both EEG ports in one tab of 8 channels.
      final group = buildGroups(live.streams, const {}, noun: 'ports').single;
      expect(group.info.channelCount, 8);
      final id = DateTime.now().microsecondsSinceEpoch;
      final forward = await LslSourceForward.start(
        live,
        group.info,
        name: 'merged_$id',
      );
      final discovery = lsl.discover();
      final inlet = await lsl.openInlet(
        await _find(discovery, 'merged_$id'),
        const LslInletOptions(dejitter: false),
      );
      expect(inlet.stream.channelCount, 8);
      expect(inlet.stream.rate, 500);
      expect(inlet.channels.map((c) => c.label), [
        for (final p in ['P0', 'P1'])
          for (var c = 1; c <= 4; c++) '$p:ch$c',
      ]);
      await inlet.pull(1);
      await Future<void>.delayed(const Duration(milliseconds: 300));

      // 1 s more: port 0 counts up, port 1 counts down.
      final bytes = BytesBuilder();
      for (var j = 50; j < 550; j++) {
        bytes.add(p0.encode(j, [j, j + 1, j + 2, j + 3]));
        bytes.add(p1.encode(j, [-j, -j - 1, -j - 2, -j - 3]));
      }
      device.send(bytes.takeBytes());
      final chunks = await _pullN(inlet, 400);
      final values = [for (final c in chunks) ...c.values!];
      final times = [for (final c in chunks) ...c.times];
      final m = times.length;
      expect(m, greaterThanOrEqualTo(400));
      // Every sample has all 8 channels of the same instant.
      for (var i = 0; i < m; i++) {
        final j = values[i * 8];
        expect(values.sublist(i * 8, i * 8 + 8), [
          j,
          j + 1,
          j + 2,
          j + 3,
          -j,
          -j - 1,
          -j - 2,
          -j - 3,
        ]);
      }
      for (var i = 1; i < m; i++) {
        expect(times[i] - times[i - 1], closeTo(1 / 500, 1e-6));
      }
      expect(forward.sent, greaterThanOrEqualTo(m));
      await inlet.close();
      discovery.close();
      await forward.close();
      await live.close();
    },
  );

  test(
    'a live tab is forwarded through a bridge (as from a browser)',
    () async {
      FakePort port(int idx) => FakePort(idx, 'eeg', 500, [
        for (var c = 1; c <= 2; c++) FakeChannel('ch$c', 24, oneLsb: 1),
      ]);
      final p0 = port(0);
      final device = FakeHyperscanner(ports: [p0]);
      final live = await LiveSession.connect(device, 'fake');
      final warm = BytesBuilder();
      for (var j = 0; j < 50; j++) {
        warm.add(p0.encode(j, [j, j]));
      }
      device.send(warm.takeBytes());
      for (var i = 0; i < 100 && live.streams.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final info = buildGroups(
        live.streams,
        const {},
        noun: 'ports',
      ).single.info;

      // The desktop: a bridge that takes published streams.
      final server = await LslBridgeServer.start(
        const [],
        port: 0,
        acceptPublish: true,
      );
      // The browser: connected to it, forwarding the tab through it.
      final client = await LslBridgeClient.connect(
        Uri.parse('ws://127.0.0.1:${server.port}'),
      );
      await client.onStreams.first;
      final id = DateTime.now().microsecondsSinceEpoch;
      final forward = await LslSourceForward.start(
        live,
        info,
        name: 'via_bridge_$id',
        create: client.publish,
      );
      final discovery = lsl.discover();
      final inlet = await lsl.openInlet(
        await _find(discovery, 'via_bridge_$id'),
        const LslInletOptions(dejitter: false),
      );
      expect(inlet.stream.channelCount, 2);
      await inlet.pull(1);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final bytes = BytesBuilder();
      for (var j = 50; j < 550; j++) {
        bytes.add(p0.encode(j, [j, -j]));
      }
      device.send(bytes.takeBytes());
      final chunks = await _pullN(inlet, 400);
      final values = [for (final c in chunks) ...c.values!];
      final times = [for (final c in chunks) ...c.times];
      expect(times.length, greaterThanOrEqualTo(400));
      for (var i = 0; i < times.length; i++) {
        expect(values[2 * i + 1], -values[2 * i]);
      }
      for (var i = 1; i < times.length; i++) {
        expect(times[i] - times[i - 1], closeTo(1 / 500, 1e-6));
      }
      // On the LSL clock (same computer here): close to now.
      expect((times.last - lsl.clock()).abs(), lessThan(1));
      expect(server.received, greaterThanOrEqualTo(times.length));
      await inlet.close();
      discovery.close();
      await forward.close();
      await client.close();
      await server.close();
      await live.close();
    },
  );
}
