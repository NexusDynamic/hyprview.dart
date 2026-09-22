import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

import '../model/groups.dart';
import '../model/stream_info.dart';
import 'columns.dart';
import 'stream_source.dart';

/// Seconds of live data kept per port.
const liveBufferS = 60.0;

/// Samples of one regular port on its unwrapped counter, in a ring buffer.
/// Lost samples are filled by linear interpolation, as in recordings.
class _RegularBuffer {
  final int channelCount;
  final double rate;
  final int capacity;
  final List<Float32List> _data;

  /// Ordinal of the next sample.
  int written = 0;

  /// Time of ordinal 0.
  double t0 = 0;
  int _lastIdx = -1;
  late final Float64List _last = Float64List(channelCount);
  int lost = 0;

  _RegularBuffer(this.channelCount, this.rate)
    : capacity = (rate * liveBufferS).ceil() + 1,
      _data = List.generate(
        channelCount,
        (_) => Float32List((rate * liveBufferS).ceil() + 1),
      );

  int get first => math.max(0, written - capacity);

  void add(SampleBlock b, double refRate) {
    for (var i = 0; i < b.length; i++) {
      final idx = b.sampleIdx[i];
      var step = 1;
      if (_lastIdx < 0) {
        t0 = refRate > 0 ? b.sampleRefIdx[i] / refRate : 0;
      } else {
        step = (idx - _lastIdx) % 256;
        if (step == 0) step = 256;
      }
      _lastIdx = idx;
      for (var k = 1; k < step; k++) {
        final f = k / step;
        _put([
          for (var c = 0; c < channelCount; c++)
            _last[c] + (b.value(i, c) - _last[c]) * f,
        ]);
        lost++;
      }
      final row = b.row(i);
      _put(row);
    }
  }

  void _put(List<double> row) {
    final slot = written % capacity;
    for (var c = 0; c < channelCount; c++) {
      _data[c][slot] = row[c];
      _last[c] = row[c];
    }
    written++;
  }

  /// Copy ordinals [from, to) of [channel] into [dest] at [offset].
  void copy(int channel, int from, int to, Float64List dest, int offset) {
    final a = math.max(from, first), z = math.min(to, written);
    final src = _data[channel];
    for (var o = a; o < z; o++) {
      dest[offset + o - from] = src[o % capacity];
    }
  }
}

/// Samples of an irregular port, grown without limit (events are rare).
class _IrregularBuffer {
  final int channelCount;
  final List<double> times = [];
  final List<List<double>> values;

  _IrregularBuffer(this.channelCount)
    : values = List.generate(channelCount, (_) => []);

  void add(SampleBlock b, double refRate) {
    for (var i = 0; i < b.length; i++) {
      times.add(refRate > 0 ? b.sampleRefIdx[i] / refRate : 0);
      for (var c = 0; c < channelCount; c++) {
        values[c].add(b.value(i, c));
      }
    }
  }
}

/// A connected Hyperscanner streaming samples.
class LiveSession extends ChangeNotifier {
  final HyperscannerSession session;
  final String portName;
  final Map<int, _RegularBuffer> _regular = {};
  final Map<int, _IrregularBuffer> _irregular = {};
  late final StreamSubscription<SampleBlock> _sub;
  final _changes = _Changes();
  bool _stopped = false;
  String? _error;
  DateTime? _recordingSince;
  int corruptCount = 0;

  LiveSession._(this.session, this.portName) {
    _sub = session.samples.listen(_onBlock);
    session.done.then((_) {
      _stopped = true;
      notifyListeners();
    });
  }

  static Future<LiveSession> connect(
    SerialTransport transport,
    String portName,
  ) async {
    final session = await HyperscannerSession.connect(transport);
    final live = LiveSession._(session, portName);
    await session.startSampling();
    return live;
  }

  HsConfig get config => session.config;

  bool get stopped => _stopped;

  String? get error => _error;

  Listenable get changes => _changes;

  double get _refRate {
    final p = config.device.sampleRefPortIdx;
    return p < 0 ? 0 : config.port(p).samplingRate.toDouble();
  }

  /// Latest time with data.
  double get now {
    final r = _refRate;
    return r > 0 ? config.sampleRefIdx / r : 0;
  }

  int get lostSampleCount => _regular.values.fold(0, (s, b) => s + b.lost);

  void _onBlock(SampleBlock b) {
    final rate = config.port(b.portIdx).samplingRate.toDouble();
    if (rate > 0) {
      final buf = _regular[b.portIdx];
      if (buf == null || buf.channelCount != b.channelCount) {
        _regular[b.portIdx] = _RegularBuffer(b.channelCount, rate);
        notifyListeners(); // a new port: tabs change
      }
      _regular[b.portIdx]!.add(b, _refRate);
    } else {
      final buf = _irregular[b.portIdx] ??= () {
        scheduleMicrotask(notifyListeners);
        return _IrregularBuffer(b.channelCount);
      }();
      buf.add(b, _refRate);
    }
    _changes.ping();
  }

  List<StreamInfo> get ports => [
    for (final e in _regular.entries)
      StreamInfo.port(config, e.key, channelCount: e.value.channelCount),
    for (final e in _irregular.entries)
      StreamInfo.port(config, e.key, channelCount: e.value.channelCount),
  ];

  List<StreamGroup> groups(Map<int, PortAssignment> assignments) =>
      buildGroups(ports, assignments);

  String describe() {
    final d = config.device;
    return [
      'HS $portName',
      if (d.deviceNumber >= 0) 'device ${d.deviceNumber}',
      if (d.firmwareVersion.isNotEmpty) 'fw ${d.firmwareVersion}',
      if (d.latestBatteryMillivolts != null)
        'battery ${(d.latestBatteryMillivolts! / 1000).toStringAsFixed(2)} V',
      if (lostSampleCount > 0) '$lostSampleCount lost',
      if (_stopped) 'stopped',
    ].join(' · ');
  }

  // -- recording ------------------------------------------------------------

  bool get recording => session.isRecording;

  DateTime? get recordingSince => _recordingSince;

  void startRecording(StreamSink<List<int>> sink) {
    session.startRecording(sink);
    _recordingSince = DateTime.now();
    notifyListeners();
  }

  Future<void> stopRecording() async {
    await session.stopRecording();
    _recordingSince = null;
    notifyListeners();
  }

  Future<void> close() async {
    if (recording) await stopRecording();
    await _sub.cancel();
    try {
      await session.stopSampling();
    } catch (e) {
      _error = '$e';
    }
    await session.close();
    _stopped = true;
    notifyListeners();
  }

  // -- data -----------------------------------------------------------------

  /// Columns of the regular channels [refs] over [t0, t1), aligned on the
  /// first port's sample grid.
  (List<Float64List>, double)? columns(
    List<HsChannelRef> refs,
    double rate,
    double t0,
    double t1,
  ) {
    final bufs = {for (final r in refs) r.port: _regular[r.port]};
    if (bufs.values.any((b) => b == null)) return null;
    final start = (t0 * rate).floor();
    final end = (t1 * rate).ceil();
    final n = math.max(0, end - start);
    final cols = [
      for (final _ in refs) Float64List(n)..fillRange(0, n, double.nan),
    ];
    for (var i = 0; i < refs.length; i++) {
      final b = bufs[refs[i].port]!;
      // Tick of ordinal 0 on the common grid.
      final origin = (b.t0 * rate).round();
      b.copy(refs[i].channel, start - origin, end - origin, cols[i], 0);
    }
    return (cols, start / rate);
  }

  EventSamples events(int port) {
    final b = _irregular[port];
    if (b == null) return EventSamples.empty;
    return EventSamples(Float64List.fromList(b.times), [
      for (final v in b.values) Float32List.fromList(v),
    ]);
  }
}

class _Changes extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// One tab's view of a live device: the newest [liveBufferS] seconds.
class LiveStreamSource implements StreamSource {
  final LiveSession session;
  @override
  final StreamInfo info;

  LiveStreamSource(this.session, this.info);

  @override
  bool get live => true;

  @override
  Listenable get changes => session.changes;

  @override
  double? get derivedProgress => null;

  @override
  double get end => session.now;

  @override
  double get start => math.max(0, end - liveBufferS);

  @override
  Future<HsEnvelope?> envelope(
    double t0,
    double t1,
    int bins,
    HsDerivedSpec derived, {
    bool binStats = false,
  }) async {
    final w = await read(t0, t1, derived);
    if (w == null) return null;
    final cols = [for (final c in w.channels) Float64List.fromList(c)];
    return envelopeOf(
      cols,
      w.start,
      info.rate,
      t0,
      t1,
      bins,
      binStats: binStats,
    );
  }

  @override
  Future<HsSignalWindow?> read(
    double t0,
    double t1,
    HsDerivedSpec derived,
  ) async {
    if (info.irregular) return null;
    // Filters start in steady state a few seconds early so they settle.
    final pad = derived.padSamples(info.rate) / info.rate;
    final from = math.max(start, t0 - pad);
    final got = session.columns(info.channels, info.rate, from, t1);
    if (got == null) return null;
    final (cols, colStart) = got;
    final out = applyCausal(cols, info.rate, derived);
    final skip = ((t0 - colStart) * info.rate).round().clamp(
      0,
      cols.first.length,
    );
    return HsSignalWindow(colStart + skip / info.rate, info.rate, [
      for (final c in out) Float32List.fromList(c.sublist(skip)),
    ]);
  }

  @override
  EventSamples events() => session.events(info.ports.first);
}
