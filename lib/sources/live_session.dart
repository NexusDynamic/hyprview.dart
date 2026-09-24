import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

import '../model/stream_info.dart';
import '../viewer/source.dart';
import 'live_buffers.dart';
import 'live_source.dart';
import 'stream_source.dart';

export 'live_buffers.dart' show liveBufferS;

/// Add the samples of [b] to [ring], filling lost ones (a gap in the
/// 8-bit sample counter) by linear interpolation, as in recordings.
void _addBlock(RegularRing ring, SampleBlock b, double refRate, _Counter last) {
  for (var i = 0; i < b.length; i++) {
    final idx = b.sampleIdx[i];
    if (last.idx < 0) {
      ring.t0 = refRate > 0 ? b.sampleRefIdx[i] / refRate : 0;
    } else {
      var step = (idx - last.idx) % 256;
      if (step == 0) step = 256;
      ring.fill(step - 1, b.data, i * b.channelCount);
    }
    last.idx = idx;
    ring.add(b.data, i * b.channelCount);
  }
}

class _Counter {
  int idx = -1;
}

/// A connected Hyperscanner streaming samples.
class LiveSession extends SourceSession implements LiveData {
  final HyperscannerSession session;
  final String portName;
  final Map<int, RegularRing> _regular = {};
  final Map<int, _Counter> _counters = {};
  final Map<int, IrregularLog> _irregular = {};
  late final StreamSubscription<SampleBlock> _sub;
  final _changes = Changes();

  /// Sees every block as it arrives, with the reference rate that turns
  /// `sampleRefIdx` into seconds (the LSL outlet).
  void Function(SampleBlock block, double refRate)? tap;
  bool _stopped = false;
  bool _closed = false;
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

  @override
  Listenable get changes => _changes;

  double get _refRate {
    final p = config.device.sampleRefPortIdx;
    return p < 0 ? 0 : config.port(p).samplingRate.toDouble();
  }

  @override
  double get now {
    final r = _refRate;
    return r > 0 ? config.sampleRefIdx / r : 0;
  }

  int get lostSampleCount => _regular.values.fold(0, (s, b) => s + b.lost);

  void _onBlock(SampleBlock b) {
    final rate = config.port(b.portIdx).samplingRate.toDouble();
    final refRate = _refRate;
    if (rate > 0) {
      final buf = _regular[b.portIdx];
      if (buf == null || buf.channelCount != b.channelCount) {
        _regular[b.portIdx] = RegularRing(b.channelCount, rate);
        _counters[b.portIdx] = _Counter();
        notifyListeners(); // a new port: tabs change
      }
      _addBlock(_regular[b.portIdx]!, b, refRate, _counters[b.portIdx]!);
    } else {
      final buf = _irregular[b.portIdx] ??= () {
        scheduleMicrotask(notifyListeners);
        return IrregularLog(b.channelCount);
      }();
      for (var i = 0; i < b.length; i++) {
        final t = refRate > 0 ? b.sampleRefIdx[i] / refRate : 0.0;
        buf.add(t, b.data, i * b.channelCount);
      }
    }
    tap?.call(b, refRate);
    _changes.ping();
  }

  @override
  List<StreamInfo> get streams => [
    for (final e in _regular.entries)
      StreamInfo.port(config, e.key, channelCount: e.value.channelCount),
    for (final e in _irregular.entries)
      StreamInfo.port(config, e.key, channelCount: e.value.channelCount),
  ];

  @override
  String get label => 'HS';

  @override
  String get titleSuffix => _stopped ? ' (stopped)' : '';

  @override
  String get tooltip => describe();

  @override
  bool get groupable => true;

  @override
  String get rememberKey => 'live';

  @override
  String get memberNoun => 'ports';

  @override
  bool get closed => _closed;

  @override
  StreamSource sourceFor(StreamInfo info) => LiveStreamSource(this, info);

  @override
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

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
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

  @override
  List<Float64List>? columnsAt(
    List<HsChannelRef> refs,
    double rate,
    int from,
    int to,
  ) => ringColumns(_regular, refs, rate, from, to);

  @override
  (int, int)? tickRange(List<HsChannelRef> refs, double rate) =>
      ringTickRange(_regular, refs, rate);

  @override
  EventSamples events(int port) =>
      _irregular[port]?.events() ?? EventSamples.empty;
}
