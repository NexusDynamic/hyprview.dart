import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hyprview/display/manchester.dart';
import 'package:hyprview/display/power.dart';
import 'package:hyprview/display/scale.dart';
import 'package:hyprview/model/groups.dart';
import 'package:hyprview/model/stream_info.dart';
import 'package:hyprview/model/view_settings.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

// Ported from the Python viewer's tests (test_display, test_power,
// test_manchester, test_groups).

const _audioRate = 48000;
const _refRate = 500.0;

/// Event rows for Manchester audio played at the given onsets: one row per
/// level change on the reference clock, with ±1 tick of jitter.
(List<double>, List<double>) _triggerRows(
  List<(double, List<double>)> words, {
  double speed = 1,
}) {
  final t = <double>[], level = <double>[];
  var k = 0;
  for (final (onset, audio) in words) {
    var prev = false;
    for (var i = 0; i <= audio.length; i++) {
      final high = i < audio.length && audio[i] > 0;
      if (high != prev) {
        final jitter = [-1, 0, 1][k++ % 3];
        t.add(
          ((onset + i / _audioRate / speed) * _refRate).round() / _refRate +
              jitter / _refRate,
        );
        level.add(high ? 1 : 0);
      }
      prev = high;
    }
  }
  return (t, level);
}

List<int?> _values(List<DecodedWord> w) => [for (final x in w) x.value];

void main() {
  group('scales', () {
    test('niceScale rounds up to 1-2-5', () {
      for (final (v, n) in [
        (0.07, 0.1),
        (1.0, 1.0),
        (1.5, 2.0),
        (3.0, 5.0),
        (100.0, 100.0),
        (101.0, 200.0),
        (4999.0, 5000.0),
      ]) {
        expect(niceScale(v), n, reason: '$v');
      }
    });

    test('stepScale walks the series', () {
      expect(
        [
          for (final v in [1.0, 2.0, 5.0, 150.0]) stepScale(v, 1),
        ],
        [2, 5, 10, 200],
      );
      expect(
        [
          for (final v in [1.0, 2.0, 5.0, 150.0, 0.1]) stepScale(v, -1),
        ],
        [0.5, 1, 2, 100, 0.05],
      );
    });

    test('auto scales', () {
      final s = autoScaleShared([10, 10, 50])!;
      expect(s, inInclusiveRange(3 * 10 / laneFill, 2.5 * 3 * 10 / laneFill));
      expect(autoScaleShared([0, 0]), isNull);
      expect(autoScaleChannel(45) * laneFill, greaterThanOrEqualTo(45));
    });

    test('settle ignores small changes', () {
      expect(settle(null, 100), 100);
      expect(settle(100, 120), 100);
      expect(settle(100, 200), 200);
      expect(settle(100, null), 100);
    });

    test('formatRemaining', () {
      expect(formatRemaining(Duration.zero), '1 s');
      expect(formatRemaining(const Duration(seconds: 42)), '42 s');
      expect(formatRemaining(const Duration(seconds: 83)), '1 min 20 s');
      expect(formatRemaining(const Duration(seconds: 118)), '2 min');
      expect(
        formatRemaining(const Duration(minutes: 65, seconds: 10)),
        '1 h 5 min',
      );
      expect(formatRemaining(const Duration(minutes: 120)), '2 h');
    });

    test('parseHz and formatHz', () {
      expect(parseHz('0,5 Hz'), 0.5);
      expect(parseHz('off'), isNull);
      expect(parseHz('0'), isNull);
      expect(() => parseHz('abc'), throwsFormatException);
      expect(formatHz(0.5), '0.5 Hz');
      expect(formatHz(null), 'Off');
    });
  });

  group('power', () {
    const rate = 500.0;
    final t = [for (var i = 0; i < 20 * rate; i++) i / rate];

    test('band power finds the band', () {
      final a = [for (final x in t) math.sin(2 * math.pi * 10 * x)];
      final b = [for (final x in t) math.sin(2 * math.pi * 20 * x)];
      expect(
        bandPower(a, rate, 'alpha'),
        closeTo(1 / math.sqrt2, 0.05 / math.sqrt2),
      );
      expect(bandPower(b, rate, 'alpha'), lessThan(0.01));
      expect(
        bandPower(b, rate, 'beta'),
        closeTo(1 / math.sqrt2, 0.05 / math.sqrt2),
      );
      expect(bandPower(a, rate, 'beta'), lessThan(0.01));
      expect(bandPower(List.filled(100, 1), 60, 'gamma'), isNaN);
    });

    test('binned band power is aligned on the bin length', () {
      final x = Float32List.fromList([
        for (final v in t) math.sin(2 * math.pi * 10 * v),
      ]);
      final (first, bins) = binnedBandPower([x, x], 0.7, rate, 'alpha', 1);
      expect(first, 0);
      expect(bins, hasLength(2));
      expect(bins[0][0], isNaN); // only 30 % covered
      for (var b = 1; b < bins[0].length - 1; b++) {
        expect(bins[0][b], closeTo(1 / math.sqrt2, 0.1));
      }
    });

    test('bins hold two cycles of the band', () {
      expect(binLength('delta'), 2);
      expect(binLength('rms'), 0.5);
      expect(heatmapBin('rms', 2400), greaterThanOrEqualTo(6));
    });
  });

  group('manchester', () {
    for (final order in BitOrder.values) {
      for (final value in [1, 5, 170, 255, 1023]) {
        test('word $value ${order.name}', () {
          final audio = manchesterEncode(value, rate: _audioRate, order: order);
          final (t, level) = _triggerRows([(1.0, audio)]);
          final (words, used) = decodeManchester(
            t,
            level,
            settings: ManchesterSettings(order: order),
          );
          expect(_values(words), [value]);
          expect(words.single.t, closeTo(1, 0.01));
          expect(used, t.length);
        });
      }
    }

    test('a sequence of words, with clock error', () {
      for (final speed in [0.97, 1.0, 1.03]) {
        final words = [
          for (var i = 0; i < 5; i++)
            (1.0 + i, manchesterEncode(i * 37 + 3, rate: _audioRate)),
        ];
        final (t, level) = _triggerRows(words, speed: speed);
        final (decoded, _) = decodeManchester(t, level);
        expect(_values(decoded), [3, 40, 77, 114, 151], reason: '$speed');
      }
    });

    test('a word near the end is left for later', () {
      final (t, level) = _triggerRows([
        (1.0, manchesterEncode(9, rate: _audioRate)),
      ]);
      final (words, used) = decodeManchester(t, level, tEnd: t.last + 0.01);
      expect(words, isEmpty);
      expect(used, 0);
    });

    test('incremental decoding matches batch decoding', () {
      final (t, level) = _triggerRows([
        for (var i = 0; i < 4; i++)
          (1.0 + i, manchesterEncode(i + 1, rate: _audioRate)),
      ]);
      final (batch, _) = decodeManchester(t, level);
      final dec = ManchesterDecoder();
      final got = <DecodedWord>[];
      for (var i = 0; i < t.length; i += 3) {
        final end = math.min(t.length, i + 3);
        got.addAll(
          dec.feed(t.sublist(i, end), level.sublist(i, end), t[end - 1]),
        );
      }
      got.addAll(dec.feed(const [], const [], double.infinity));
      expect(_values(got), _values(batch));
    });
  });

  group('groups', () {
    StreamInfo port(int p, String kind, double rate, int n) => StreamInfo(
      key: 'hs:$p',
      name: 'Port $p',
      tag: 'P$p',
      kind: kindFromType(kind),
      rate: rate,
      labels: [for (var i = 0; i < n; i++) 'ch${i + 1}'],
      units: List.filled(n, 'uV'),
      channels: [for (var i = 0; i < n; i++) HsChannelRef(p, i)],
    );

    test('default groups follow device type and rate', () {
      final groups = buildGroups([
        port(0, 'eeg', 500, 8),
        port(1, 'eeg', 500, 8),
        port(5, 'eeg', 2000, 8),
        port(6, 'imu', 500, 6),
        port(7, 'event', 0, 5),
      ], const {}, noun: 'ports');
      expect(
        [for (final g in groups) g.info.name],
        ['EEG · ports 0–1', 'Port 5 (EEG)', 'Port 6 (IMU)', 'Port 7 (EVENT)'],
      );
      expect(groups.first.info.labels.first, 'P0:ch1');
      expect(groups.first.info.channelCount, 16);
    });

    test('assignments override type and group', () {
      final groups = buildGroups(
        [port(0, 'eeg', 500, 8), port(1, 'eeg', 500, 8)],
        const {'hs:1': SourceAssignment('Neck', Kind.emg)},
      );
      expect(
        [for (final g in groups) g.info.name],
        ['Port 0 (EEG)', 'Port 1 (Neck)'],
      );
      expect(groups.last.info.kind, Kind.emg);
    });

    test('channel names replace labels; device labels are kept', () {
      final groups = buildGroups(
        [
          port(0, 'eeg', 500, 8),
          port(1, 'eeg', 500, 8),
          port(5, 'emg', 2000, 4),
        ],
        const {
          'hs:0': SourceAssignment(
            'EEG',
            Kind.eeg,
            names: {0: 'Fp1', 1: 'Fp2'},
          ),
          'hs:1': SourceAssignment('EEG', Kind.eeg, names: {7: 'Cz'}),
          'hs:5': SourceAssignment('EMG', Kind.emg, names: {0: 'LHin'}),
        },
      );
      final eeg = groups.first.info;
      expect(eeg.labels.take(3), ['Fp1', 'Fp2', 'P0:ch3']);
      expect(eeg.labels.last, 'Cz');
      expect(eeg.deviceLabel(15), 'P1:ch8');
      expect(eeg.renamed(15), isTrue);
      expect(eeg.renamed(2), isFalse);
      final emg = groups.last.info;
      expect(emg.labels, ['LHin', 'ch2', 'ch3', 'ch4']);
      expect(emg.deviceLabel(0), 'ch1');
    });
  });
}
