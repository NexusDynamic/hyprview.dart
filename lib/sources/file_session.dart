import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

import '../model/groups.dart';
import '../model/stream_info.dart';
import 'stream_source.dart';

/// An open .hsd recording.
class FileSession extends ChangeNotifier {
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
  }) async {
    final file = await HsdFile.openInBackground(
      spec,
      options: cacheBytes == null
          ? const HsdFileOptions()
          : HsdFileOptions(cacheBytes: cacheBytes),
    );
    return FileSession._(name, path, file);
  }

  HsdIndex get index => _index;

  double? get derivedProgress => _derivedProgress;

  bool get closed => _closed;

  /// One stream per port with samples. The index knows the ports once the
  /// first chunk is read.
  List<StreamInfo> get ports => [
    for (final p in _index.ports.values)
      StreamInfo.port(_index.config, p.portIdx, channelCount: p.channelCount),
  ];

  List<StreamGroup> groups(Map<int, PortAssignment> assignments) =>
      buildGroups(ports, assignments);

  /// A one-line description for the status bar.
  String describe() {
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
    for (final p in info.ports) {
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
    final s = session.index.irregular[info.ports.first];
    if (s == null) return EventSamples.empty;
    return EventSamples(s.times, s.channels);
  }
}
