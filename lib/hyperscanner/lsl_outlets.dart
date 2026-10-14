import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:libhyperscanner/libhyperscanner.dart';
import 'package:signal_viewer/signal_viewer.dart';

import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';

import 'file_session.dart';
import 'live_session.dart';
import 'port_stream.dart';

/// LSL stream types of the display kinds (as the Python viewer).
const lslTypes = {
  Kind.eeg: 'EEG',
  Kind.emg: 'EMG',
  Kind.imu: 'IMU',
  Kind.event: 'Markers',
  Kind.other: 'Misc',
};

/// The outlet of one port: `Hyperscanner<N>_port<P>_<kind>`, with the
/// device's channel labels (not the names from Port setup, as in the
/// Python viewer).
LslOutletSpec portOutletSpec(
  StreamInfo port,
  int device, {
  String sourceSuffix = '',
  Map<String, String> acquisition = const {},
}) {
  final p = port.channels.first.port;
  return LslOutletSpec(
    name: 'Hyperscanner${device}_port${p}_${port.kind.name}',
    type: lslTypes[port.kind]!,
    channelCount: port.channelCount,
    rate: port.rate,
    // Values in physical units, as decoded: 64-bit, so wide channels keep
    // their resolution.
    format: LSLChannelFormat.double64,
    sourceId: 'hyperscanner-$device-port$p$sourceSuffix',
    channels: [
      for (var c = 0; c < port.channelCount; c++)
        LSLChannel(
          port.labels[c],
          unit: port.unit(c),
          type: lslTypes[port.kind]!,
        ),
    ],
    desc: {
      'acquisition': {'manufacturer': 'Hyperscanner', ...acquisition},
    },
  );
}

/// The string marker stream of values decoded from one trigger channel.
LslOutletSpec manchesterOutletSpec(
  StreamInfo port,
  int channel,
  ManchesterSettings settings,
  int device, {
  String sourceSuffix = '',
}) {
  final p = port.channels.first.port;
  final label = port.labels[channel].replaceAll(RegExp(r'\W+'), '_');
  return LslOutletSpec(
    name: 'Hyperscanner${device}_port${p}_${label}_manchester',
    type: 'Markers',
    channelCount: 1,
    rate: 0,
    format: LSLChannelFormat.string,
    sourceId: 'hyperscanner-$device-port$p-ch$channel-manchester$sourceSuffix',
    channels: [LSLChannel('${port.labels[channel]} (Manchester)')],
    desc: {
      'encoding': {
        'clock_hz': '${settings.clockHz}',
        'bit_order': settings.order.name,
        'preamble': '${settings.preamble}',
      },
      'acquisition': {'manufacturer': 'Hyperscanner'},
    },
  );
}

/// An outlet that collects samples and pushes them as one chunk per
/// [flush], one push at a time.
class _Batched {
  final LslOutlet outlet;
  final int channels;
  final _values = <double>[];
  final _times = <double>[];
  Future<void>? _inFlight;

  _Batched(this.outlet) : channels = outlet.spec.channelCount;

  void add(List<double> values, int offset, double t) {
    for (var c = 0; c < channels; c++) {
      _values.add(values[offset + c]);
    }
    _times.add(t);
  }

  /// Push what was collected, unless the previous push is still going (then
  /// it goes with the next).
  void flush(void Function(Object error) onError) {
    if (_times.isEmpty || _inFlight != null) return;
    final values = Float64List.fromList(_values);
    final times = Float64List.fromList(_times);
    _values.clear();
    _times.clear();
    _inFlight = outlet
        .push(values, times)
        .catchError((Object e) => onError(e))
        .whenComplete(() => _inFlight = null);
  }

  Future<void> close() async {
    await _inFlight;
    await outlet.close();
  }
}

/// Decodes one trigger channel as samples come, for its marker outlet.
class _MarkerFeed {
  final LslOutlet outlet;
  final ManchesterSettings settings;
  final _t = <double>[];
  final _level = <double>[];

  _MarkerFeed(this.outlet, this.settings);

  void add(double t, double level) {
    _t.add(t);
    _level.add(level);
  }

  /// Push the words finished by [now]; times are shifted by [offset] onto
  /// the LSL clock.
  void flush(double now, double offset) {
    if (_t.isEmpty) return;
    final (words, consumed) = decodeManchester(
      _t,
      _level,
      settings: settings,
      tEnd: now,
    );
    final done = [
      for (final w in words)
        if (w.value != null) w,
    ];
    if (done.isNotEmpty) {
      outlet.pushStrings(
        [for (final w in done) '${w.value}'],
        [for (final w in done) w.t + offset],
      );
    }
    _t.removeRange(0, consumed);
    _level.removeRange(0, consumed);
  }
}

/// Channels to publish decoded trigger values of.
typedef DecodedChannels = ({
  Set<HsChannelRef> refs,
  ManchesterSettings settings,
});

/// Publishes a live device's ports as LSL streams, and the values decoded
/// from trigger channels as marker streams.
///
/// Sample times keep the device's clock; the offset to the LSL clock is
/// fixed by the first block.
class DeviceOutlets {
  final LiveSession live;
  final LslOutletOptions options;

  /// The trigger channels to decode (the device's tabs), asked each push.
  final DecodedChannels Function() decoded;

  final void Function(String message) onError;

  final Map<int, _Batched?> _ports = {};
  final Map<HsChannelRef, _MarkerFeed?> _markers = {};
  ManchesterSettings? _markerSettings;
  double? _offset;
  Timer? _timer;
  bool _closed = false;

  DeviceOutlets._(
    this.live,
    this.options, {
    required this.decoded,
    required this.onError,
  });

  /// Open an outlet for each enabled port (so consumers see them at once),
  /// then publish every block the device sends.
  static Future<DeviceOutlets> start(
    LiveSession live,
    LslOutletOptions options, {
    required DecodedChannels Function() decoded,
    required void Function(String message) onError,
  }) async {
    final o = DeviceOutlets._(
      live,
      options,
      decoded: decoded,
      onError: onError,
    );
    final device = live.config.device.deviceNumber;
    try {
      for (final p in live.config.enabledPorts) {
        final port = portStream(live.config, p.portIdx);
        o._ports[p.portIdx] = _Batched(
          await lsl.createOutlet(portOutletSpec(port, device), options),
        );
      }
    } catch (_) {
      await o.close();
      rethrow;
    }
    live.tap = o._onBlock;
    o._timer = Timer.periodic(
      Duration(milliseconds: options.pushIntervalMs),
      (_) => o._flush(),
    );
    return o;
  }

  int get _device => live.config.device.deviceNumber;

  int get streamCount =>
      _ports.values.nonNulls.length + _markers.values.nonNulls.length;

  void _onBlock(SampleBlock b, double refRate) {
    if (_closed || b.isEmpty) return;
    double t(int i) => refRate > 0 ? b.sampleRefIdx[i] / refRate : lsl.clock();
    _offset ??= lsl.clock() - t(b.length - 1);
    final offset = refRate > 0 ? _offset! : 0.0;
    if (!_ports.containsKey(b.portIdx)) _openPort(b);
    final out = _ports[b.portIdx];
    if (out != null && out.channels == b.channelCount) {
      for (var i = 0; i < b.length; i++) {
        out.add(b.data, i * b.channelCount, t(i) + offset);
      }
    }
    for (final e in _markers.entries) {
      final feed = e.value;
      if (feed == null || e.key.port != b.portIdx) continue;
      if (e.key.channel >= b.channelCount) continue;
      for (var i = 0; i < b.length; i++) {
        feed.add(t(i), b.value(i, e.key.channel));
      }
    }
  }

  void _openPort(SampleBlock b) {
    _ports[b.portIdx] = null; // while it is created
    final port = portStream(
      live.config,
      b.portIdx,
      channelCount: b.channelCount,
    );
    lsl
        .createOutlet(portOutletSpec(port, _device), options)
        .then((o) {
          if (_closed) return o.close();
          _ports[b.portIdx] = _Batched(o);
        })
        .catchError(
          (Object e) => onError('LSL outlet of port ${b.portIdx}: $e'),
        );
  }

  /// Open and close marker outlets to match [decoded].
  void _syncMarkers() {
    final want = decoded();
    if (want.settings != _markerSettings) {
      for (final m in _markers.values) {
        m?.outlet.close();
      }
      _markers.clear();
      _markerSettings = want.settings;
    }
    for (final ref in [..._markers.keys]) {
      if (!want.refs.contains(ref)) _markers.remove(ref)?.outlet.close();
    }
    for (final ref in want.refs) {
      if (_markers.containsKey(ref)) continue;
      if (!live.config.enabledPorts.any((p) => p.portIdx == ref.port)) {
        continue;
      }
      final port = portStream(live.config, ref.port);
      if (ref.channel >= port.channelCount) continue;
      _markers[ref] = null;
      final settings = want.settings;
      lsl
          .createOutlet(
            manchesterOutletSpec(port, ref.channel, settings, _device),
            options,
          )
          .then((o) {
            if (_closed ||
                _markerSettings != settings ||
                !_markers.containsKey(ref)) {
              return o.close();
            }
            _markers[ref] = _MarkerFeed(o, settings);
          })
          .catchError((Object e) => onError('LSL marker outlet: $e'));
    }
  }

  void _flush() {
    if (_closed) return;
    for (final p in _ports.values) {
      p?.flush((e) => onError('LSL push: $e'));
    }
    _syncMarkers();
    final offset = _offset;
    if (offset == null) return;
    for (final m in _markers.values) {
      m?.flush(live.now, offset);
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _timer?.cancel();
    if (live.tap == _onBlock) live.tap = null;
    for (final p in _ports.values) {
      p?.flush((_) {});
    }
    await Future.wait([
      for (final p in _ports.values.nonNulls) p.close(),
      for (final m in _markers.values.nonNulls) m.outlet.close(),
    ]);
  }
}

// -- replay -------------------------------------------------------------------

/// A regular port being replayed: windows read ahead from the recording.
class _ReplayPort {
  final StreamInfo port;
  final _Batched out;

  /// Time of the next sample to push.
  double next;
  final List<HsSignalWindow> _windows = [];
  int _i = 0;
  bool _reading = false;

  /// Bumped by [rewind], so a read still going from before is dropped.
  int _generation = 0;

  /// Seconds read per request.
  static const blockS = 2.0;

  _ReplayPort(this.port, this.out, this.next);

  /// Time of the first sample not read yet.
  double get _readTo {
    if (_windows.isEmpty) return next;
    final w = _windows.last;
    return w.start + w.length / w.samplingRate;
  }

  void readAhead(FileSession file, double target, double end) {
    if (_reading || file.closed) return;
    final from = _readTo;
    if (from >= end || from > target + blockS) return;
    _reading = true;
    final generation = _generation;
    file.file
        .read(
          HsReadRequest(
            channels: port.channels,
            t0: from,
            t1: math.min(end, from + blockS),
          ),
        )
        .then((w) {
          if (generation == _generation && w.length > 0) _windows.add(w);
        })
        .whenComplete(() => _reading = false);
  }

  void rewind(double t) {
    _generation++;
    _windows.clear();
    _i = 0;
    next = t;
  }

  /// Collect the samples before [target], stamped [offset] later.
  void collect(double target, double offset) {
    final n = port.channelCount;
    final row = List<double>.filled(n, 0);
    while (_windows.isNotEmpty) {
      final w = _windows.first;
      while (_i < w.length) {
        final t = w.start + _i / w.samplingRate;
        if (t >= target) return;
        var any = false;
        for (var c = 0; c < n; c++) {
          row[c] = w.channels[c][_i];
          if (!row[c].isNaN) any = true;
        }
        // No data here (before the port starts or after it ends).
        if (any) out.add(row, 0, t + offset);
        next = t + 1 / w.samplingRate;
        _i++;
      }
      _windows.removeAt(0);
      _i = 0;
    }
  }
}

/// A sample of an irregular port or a decoded word, due at [t].
class _Due {
  final double t;
  final List<double>? values;
  final String? text;
  const _Due(this.t, {this.values, this.text});
}

/// Irregular ports and markers of a replay: all samples, in time order.
class _ReplayEvents {
  final _Batched? out;
  final LslOutlet? markers;
  final List<_Due> due;
  int _i = 0;

  _ReplayEvents(this.due, {this.out, this.markers});

  void rewind(double t) {
    _i = 0;
    while (_i < due.length && due[_i].t < t) {
      _i++;
    }
  }

  void collect(double target, double offset) {
    final texts = <String>[];
    final times = <double>[];
    while (_i < due.length && due[_i].t < target) {
      final d = due[_i++];
      if (d.values != null) out?.add(d.values!, 0, d.t + offset);
      if (d.text != null) {
        texts.add(d.text!);
        times.add(d.t + offset);
      }
    }
    if (texts.isNotEmpty) markers?.pushStrings(texts, times);
  }
}

/// Plays a recording in real time as LSL streams, named as the device's
/// streams (source ids end in `-replay`), with the recording's time
/// stamps shifted to now.
class RecordingReplay extends ChangeNotifier {
  final FileSession file;
  final LslOutletOptions options;
  final bool loop;
  final void Function(String message) onError;

  final List<_ReplayPort> _regular;
  final List<_ReplayEvents> _events;
  final List<LslOutlet> _outlets;

  /// Recording time where this pass started.
  double _from;

  /// LSL clock at [_from].
  double _startClock;
  late final Timer _timer;
  bool _closed = false;
  bool finished = false;
  DateTime _lastNotify = DateTime(0);

  RecordingReplay._(
    this.file,
    this.options,
    this.loop,
    this.onError,
    this._regular,
    this._events,
    this._outlets,
    this._from,
  ) : _startClock = lsl.clock() {
    _timer = Timer.periodic(
      Duration(milliseconds: options.pushIntervalMs),
      (_) => _tick(),
    );
    _tick();
  }

  /// Start publishing [file] from [from] seconds, with the values of
  /// [decoded] trigger channels as marker streams.
  static Future<RecordingReplay> start(
    FileSession file, {
    required double from,
    required LslOutletOptions options,
    DecodedChannels? decoded,
    bool loop = false,
    required void Function(String message) onError,
  }) async {
    final index = file.index;
    final device = index.config.device.deviceNumber;
    const suffix = '-replay';
    final acquisition = {'replay_of': file.name};
    final outlets = <LslOutlet>[];
    final regular = <_ReplayPort>[];
    final events = <_ReplayEvents>[];
    try {
      for (final port in file.streams) {
        final out = await lsl.createOutlet(
          portOutletSpec(
            port,
            device,
            sourceSuffix: suffix,
            acquisition: acquisition,
          ),
          options,
        );
        outlets.add(out);
        final p = port.channels.first.port;
        if (!port.irregular) {
          regular.add(_ReplayPort(port, _Batched(out), from));
          continue;
        }
        final s = index.irregular[p];
        final n = port.channelCount;
        events.add(
          _ReplayEvents(out: _Batched(out), [
            if (s != null)
              for (var i = 0; i < s.times.length; i++)
                _Due(
                  s.times[i],
                  values: [
                    for (var c = 0; c < n && c < s.channels.length; c++)
                      s.channels[c][i],
                  ],
                ),
          ]),
        );
        for (final ref in decoded?.refs ?? const <HsChannelRef>{}) {
          if (ref.port != p || s == null || ref.channel >= s.channels.length) {
            continue;
          }
          final (words, _) = decodeManchester(
            s.times,
            s.channels[ref.channel],
            settings: decoded!.settings,
          );
          final m = await lsl.createOutlet(
            manchesterOutletSpec(
              port,
              ref.channel,
              decoded.settings,
              device,
              sourceSuffix: suffix,
            ),
            options,
          );
          outlets.add(m);
          events.add(
            _ReplayEvents(markers: m, [
              for (final w in words)
                if (w.value != null) _Due(w.t, text: '${w.value}'),
            ]),
          );
        }
      }
    } catch (_) {
      for (final o in outlets) {
        o.close();
      }
      rethrow;
    }
    for (final e in events) {
      e.rewind(from);
    }
    return RecordingReplay._(
      file,
      options,
      loop,
      onError,
      regular,
      events,
      outlets,
      from,
    );
  }

  int get streamCount => _outlets.length;

  double get end => file.index.duration;

  /// Recording time being published.
  double get position =>
      finished ? end : math.min(end, _from + lsl.clock() - _startClock);

  void _tick() {
    if (_closed || finished) return;
    final target = position;
    final offset = _startClock - _from;
    for (final p in _regular) {
      p.readAhead(file, target, end);
      p.collect(target, offset);
      p.out.flush((e) => onError('LSL push: $e'));
    }
    for (final e in _events) {
      e.collect(target, offset);
      e.out?.flush((e) => onError('LSL push: $e'));
    }
    if (target >= end) {
      final waiting = _regular.any((p) => p.next < end - 1e-6 && p._reading);
      if (!waiting) {
        if (loop) {
          _restart();
        } else {
          finished = true;
          notifyListeners();
          return;
        }
      }
    }
    final now = DateTime.now();
    if (now.difference(_lastNotify).inMilliseconds >= 250) {
      _lastNotify = now;
      notifyListeners();
    }
  }

  /// Play again from the start, continuing the time stamps.
  void _restart() {
    _startClock += end - _from;
    _from = 0;
    for (final p in _regular) {
      p.rewind(0);
    }
    for (final e in _events) {
      e.rewind(0);
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    _timer.cancel();
    await Future.wait([
      for (final p in _regular) p.out.close(),
      for (final e in _events) e.out?.close() ?? Future.value(),
      for (final e in _events) e.markers?.close() ?? Future.value(),
    ]);
  }
}
