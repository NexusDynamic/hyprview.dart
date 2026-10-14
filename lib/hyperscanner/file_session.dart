import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:libhyperscanner/libhyperscanner.dart';
import 'package:signal_viewer/signal_viewer.dart';

import 'port_stream.dart';

/// An open .hsd recording.
class FileSession extends SourceSession {
  final String name;

  /// Path on disk (desktop and mobile), for recent files.
  final String? path;

  final HsdFile file;
  HsdIndex _index;
  double? _derivedProgress;
  late final StreamSubscription<HsdIndex> _indexSub;
  late final StreamSubscription<HsDerivedProgress> _derivedSub;
  bool _closed = false;

  FileSession._(this.name, this.path, this.file) : _index = file.index {
    _indexSub = file.onIndex.listen((index) {
      _index = index;
      notifyListeners();
    });
    _derivedSub = file.onDerivedProgress.listen((p) {
      _derivedProgress = p.done ? null : p.progress;
      notifyListeners();
    });
  }

  static Future<FileSession> open(
    String name,
    HsByteSourceSpec spec, {
    String? path,
    int? cacheBytes,
    SamplePrecision precision = SamplePrecision.exact,
  }) async {
    final file = await HsdFile.openInBackground(
      spec,
      options: cacheBytes == null
          ? HsdFileOptions(precision: precision)
          : HsdFileOptions(cacheBytes: cacheBytes, precision: precision),
    );
    return FileSession._(name, path, file);
  }

  HsdIndex get index => _index;

  double? get derivedProgress => _derivedProgress;

  @override
  bool get closed => _closed;

  /// One stream per port with samples. The index knows the ports once the
  /// first chunk is read.
  @override
  List<StreamInfo> get streams => [
    for (final p in _index.ports.values)
      portStream(_index.config, p.portIdx, channelCount: p.channelCount),
  ];

  @override
  String get label => name;

  @override
  String get tooltip => path ?? name;

  @override
  bool get groupable => true;

  @override
  String get rememberKey => 'file:$name';

  @override
  double? get progress => _index.complete ? null : _index.progress;

  @override
  StreamSource sourceFor(StreamInfo info) => FileStreamSource(this, info);

  @override
  String get memberNoun => 'ports';

  /// The indexing progress while it runs, see [describe].
  String? get indexingStatus {
    final i = _index;
    if (i.complete) return null;
    final left = i.remaining;
    return '$name: indexing ${(i.progress * 100).toStringAsFixed(0)}%'
        '${left == null ? '' : ' · about ${formatRemaining(left)} left'}';
  }

  /// A one-line description for the status bar, or the indexing progress
  /// while it runs.
  @override
  String describe() => indexingStatus ?? summary();

  /// What the recording is: device, firmware, duration and so on.
  String summary() {
    final c = _index.config.device;
    final parts = [
      name,
      if (c.deviceNumber >= 0) 'device ${c.deviceNumber}',
      if (c.firmwareVersion.isNotEmpty) 'fw ${c.firmwareVersion}',
      '${_index.duration.toStringAsFixed(1)} s',
      _index.randomAccess ? 'ASCII' : 'RAW',
      if (_index.lostSampleCount > 0)
        '${_index.lostSampleCount} lost sample(s) interpolated',
      if (_index.corruptSampleCount > 0)
        '${_index.corruptSampleCount} corrupt line(s) skipped',
    ];
    return parts.join(' · ');
  }

  @override
  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _indexSub.cancel();
    await _derivedSub.cancel();
    await file.close();
  }
}

/// One tab's view of a recording.
class FileStreamSource implements StreamSource {
  final FileSession session;
  @override
  final StreamInfo info;

  FileStreamSource(this.session, this.info);

  @override
  bool get live => false;

  @override
  Listenable get changes => session;

  @override
  double? get derivedProgress => session.derivedProgress;

  @override
  bool get indexing => !session.index.complete;

  @override
  double get start {
    if (info.irregular) return 0;
    var t = double.infinity;
    for (final p in info.streamIndices) {
      final port = session.index.ports[p];
      if (port != null && port.t0 < t) t = port.t0;
    }
    return t.isFinite ? t : 0;
  }

  @override
  double get end => session.index.duration;

  @override
  Future<HsEnvelope?> envelope(
    double t0,
    double t1,
    int bins,
    HsDerivedSpec derived, {
    bool binStats = false,
  }) async {
    if (info.irregular || session.closed) return null;
    return session.file.envelope(
      HsEnvelopeRequest(
        channels: info.channels,
        t0: t0,
        t1: t1,
        bins: bins,
        derived: derived,
        binStats: binStats,
      ),
    );
  }

  @override
  Future<HsSignalWindow?> read(
    double t0,
    double t1,
    HsDerivedSpec derived,
  ) async {
    if (info.irregular || session.closed) return null;
    return session.file.read(
      HsReadRequest(channels: info.channels, t0: t0, t1: t1, derived: derived),
    );
  }

  @override
  EventSamples events() {
    final s = session.index.irregular[info.streamIndices.first];
    if (s == null) return EventSamples.empty;
    return EventSamples(s.times, s.channels);
  }
}
