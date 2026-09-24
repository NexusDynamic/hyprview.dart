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

  /// Columns of the regular channels [refs] over ticks [from, to) of the
  /// grid at [rate] Hz (tick = time × rate), NaN where there is no data.
  List<Float64List>? columnsAt(
    List<HsChannelRef> refs,
    double rate,
    int from,
    int to,
  ) {
    final bufs = {for (final r in refs) r.port: _regular[r.port]};
    if (bufs.values.any((b) => b == null)) return null;
    final n = math.max(0, to - from);
    final cols = [
      for (final _ in refs) Float64List(n)..fillRange(0, n, double.nan),
    ];
    for (var i = 0; i < refs.length; i++) {
      final b = bufs[refs[i].port]!;
      final origin = _origin(b, rate);
      b.copy(refs[i].channel, from - origin, to - origin, cols[i], 0);
    }
    return cols;
  }

  /// Tick of a buffer's ordinal 0 on the grid at [rate].
  static int _origin(_RegularBuffer b, double rate) => (b.t0 * rate).round();

  /// Ticks [first, end) that every port of [refs] has data for, or null
  /// if a port has none yet.
  (int, int)? tickRange(List<HsChannelRef> refs, double rate) {
    int? first, end;
    for (final port in {for (final r in refs) r.port}) {
      final b = _regular[port];
      if (b == null || b.written == 0) return null;
      final o = _origin(b, rate);
      first = math.max(first ?? o + b.first, o + b.first);
      end = math.min(end ?? o + b.written, o + b.written);
    }
    if (first == null || end == null) return null;
    return (first, math.max(first, end));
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
///
/// Processed data (reference, filters, mean) is kept in an
/// [HsLiveProcessor] that takes in each new sample once, so a redraw only
/// copies the window instead of filtering it again.
class LiveStreamSource implements StreamSource {
  final LiveSession session;
  @override
  final StreamInfo info;

  HsLiveProcessor? _processor;

  LiveStreamSource(this.session, this.info);

  int get _capacity => (liveBufferS * info.rate).ceil() + 1;

  /// The processor for [spec], brought up to date with the newest samples.
  HsLiveProcessor _processed(HsDerivedSpec spec) {
    var p = _processor;
    if (p == null || p.spec != spec) {
      p = _processor = HsLiveProcessor(
        spec,
        info.channelCount,
        info.rate,
        _capacity,
      );
    }
    final range = session.tickRange(info.channels, info.rate);
    if (range == null) return p;
    final (first, end) = range;
    var from = p.started ? math.max(p.end, first) : first;
    from = math.max(from, end - _capacity);
    if (end > from) {
      final cols = session.columnsAt(info.channels, info.rate, from, end);
      if (cols != null) p.append(cols, from);
    }
    return p;
  }

  /// Columns over [t0, t1) with [derived] applied, and their start time.
  (List<Float64List>, double)? _window(
    double t0,
    double t1,
    HsDerivedSpec derived,
  ) {
    if (info.irregular) return null;
    final from = (t0 * info.rate).floor();
    final to = (t1 * info.rate).ceil();
    if (derived.isIdentity) {
      final cols = session.columnsAt(info.channels, info.rate, from, to);
      return cols == null ? null : (cols, from / info.rate);
    }
    return (_processed(derived).read(from, to), from / info.rate);
  }

  @override
  bool get live => true;

  @override
  Listenable get changes => session.changes;

  @override
  double? get derivedProgress => null;

  @override
  bool get indexing => false;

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
    final w = _window(t0, t1, derived);
    if (w == null) return null;
    final (cols, start) = w;
    return envelopeOf(cols, start, info.rate, t0, t1, bins, binStats: binStats);
  }

  @override
  Future<HsSignalWindow?> read(
    double t0,
    double t1,
    HsDerivedSpec derived,
  ) async {
    final w = _window(t0, t1, derived);
    if (w == null) return null;
    final (cols, start) = w;
    return HsSignalWindow(start, info.rate, [
      for (final c in cols) Float32List.fromList(c),
    ]);
  }

  @override
  EventSamples events() => session.events(info.ports.first);
}
