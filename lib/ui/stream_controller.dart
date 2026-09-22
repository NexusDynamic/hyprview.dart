import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:libhyperscanner/libhyperscanner.dart';

import '../display/colors.dart';
import '../display/manchester.dart';
import '../display/power.dart';
import '../display/scale.dart';
import '../model/stream_info.dart';
import '../model/view_settings.dart';
import '../sources/live_session.dart';
import '../sources/stream_source.dart';

/// Shortest time window, in seconds.
const minWindowS = 0.5;

/// Height of an event trace, in lanes.
const eventHeight = 0.8;

/// Power of each channel over the window and, for the heatmap, per bin.
class PowerData {
  final String metric;

  /// Per output channel (NaN where it could not be computed).
  final Float64List perChannel;

  /// Heatmap bins: start of the first, length of each, values per channel.
  final double binStart;
  final double binS;
  final List<Float64List> binned;

  const PowerData(
    this.metric,
    this.perChannel,
    this.binStart,
    this.binS,
    this.binned,
  );
}

/// State and data of one tab: the time window, display settings and the
/// data fetched for them.
class StreamController extends ChangeNotifier {
  final StreamSource source;
  ViewSettings _settings;
  ManchesterSettings _manchester;

  /// Start of the window (recordings). Live views follow the newest data.
  double _t0 = 0;

  /// Width of the plot in physical pixels: the number of bins requested.
  int _bins = 1000;

  bool _active = false;
  bool _disposed = false;

  HsEnvelope? _data;
  HsEnvelope? _overview;
  PowerData? _power;
  ui.Image? _heatmap;
  (double, double)? _powerLevels;

  double? _autoScale;
  final Map<int, double> _channelScales = {};

  final _dataPipe = _Pipe();
  final _overviewPipe = _Pipe();
  final _powerPipe = _Pipe();
  Timer? _liveTimer;
  DateTime _lastPower = DateTime(0);

  List<List<DecodedWord>>? _words;
  Object? _wordsKey;
  List<double>? _eventPeaks;

  String? error;

  StreamController(
    this.source,
    ViewSettings settings, {
    ManchesterSettings manchester = const ManchesterSettings(),
  }) : _settings = settings.validFor(source.info),
       // ignore: prefer_initializing_formals
       _manchester = manchester {
    _t0 = source.start;
    source.changes.addListener(_onSourceChanged);
  }

  StreamInfo get info => source.info;

  ViewSettings get settings => _settings;

  ManchesterSettings get manchester => _manchester;

  HsEnvelope? get data => _data;

  HsEnvelope? get overview => _overview;

  PowerData? get power => _power;

  ui.Image? get heatmap => _heatmap;

  (double, double)? get powerLevels => _powerLevels;

  /// Whether data is being fetched.
  bool get busy =>
      _dataPipe.running || _overviewPipe.running || _powerPipe.running;

  /// Whether the trace data is for the current window and settings.
  bool get settled => !busy && !(_data?.approximate ?? false);

  /// Whether the tab is visible; only visible tabs fetch data.
  bool get active => _active;

  set active(bool v) {
    if (_active == v) return;
    _active = v;
    if (v) {
      _refreshAll();
    } else {
      _liveTimer?.cancel();
      _liveTimer = null;
    }
  }

  // -- window ---------------------------------------------------------------

  double get windowS => _settings.windowS;

  double get maxWindowS {
    if (source.live) return liveBufferS;
    return math.max(minWindowS, source.end - source.start);
  }

  double get t0 => source.live ? math.max(0, source.end - windowS) : _t0;

  double get t1 => t0 + windowS;

  bool get live => source.live;

  /// Move the window to start at [t].
  void scrollTo(double t) {
    if (source.live) return;
    final lo = source.start;
    final hi = math.max(lo, source.end - windowS);
    final v = t.clamp(lo, hi).toDouble();
    if (v == _t0) return;
    _t0 = v;
    _changed(data: true, power: true);
  }

  /// Move by [fraction] of the window.
  void scrollBy(double fraction) => scrollTo(_t0 + fraction * windowS);

  /// Set the window length, keeping its centre (or its start at the
  /// beginning of the recording).
  void setWindow(double seconds) {
    final w = seconds.clamp(minWindowS, maxWindowS).toDouble();
    if (w == windowS) return;
    final centre = _t0 + windowS / 2;
    _settings = _settings.copyWith(windowS: w);
    if (!source.live) {
      final atStart = _t0 <= source.start + 1e-9;
      _t0 = atStart ? source.start : centre - w / 2;
      final hi = math.max(source.start, source.end - w);
      _t0 = _t0.clamp(source.start, hi).toDouble();
    }
    _changed(data: true, power: true);
  }

  /// Step the window through the 1-2-5 series.
  void stepWindow(int direction) =>
      setWindow(stepScale(windowS, direction).clamp(minWindowS, maxWindowS));

  /// Zoom by [factor] around the time [anchor] (e.g. under the pointer).
  void zoom(double factor, double anchor) {
    final w = (windowS * factor).clamp(minWindowS, maxWindowS).toDouble();
    if (w == windowS) return;
    final f = (anchor - t0) / windowS;
    _settings = _settings.copyWith(windowS: w);
    if (!source.live) {
      final hi = math.max(source.start, source.end - w);
      _t0 = (anchor - f * w).clamp(source.start, hi).toDouble();
    }
    _changed(data: true, power: true);
  }

  /// Plot width in physical pixels.
  void setBins(int bins) {
    bins = bins.clamp(16, 8192);
    if (bins == _bins) return;
    _bins = bins;
    _changed(data: true, overview: true);
  }

  // -- settings -------------------------------------------------------------

  void update(ViewSettings s) {
    final old = _settings;
    _settings = s.validFor(info);
    final spec =
        derivedSpec(info, old, lanesOf(old)) !=
        derivedSpec(info, _settings, lanes);
    if (_settings.scaleMode != old.scaleMode ||
        !setEquals(_settings.bad, old.bad) ||
        _settings.mean != old.mean) {
      _autoScale = null;
      _channelScales.clear();
      _updateScales();
    }
    _changed(
      data: spec,
      overview: spec,
      power:
          spec ||
          _settings.colour != old.colour ||
          _settings.powerMetric != old.powerMetric ||
          _settings.powerStyle != old.powerStyle,
    );
    if (!spec) notifyListeners();
  }

  set manchester(ManchesterSettings m) {
    _manchester = m;
    _wordsKey = null;
    notifyListeners();
  }

  /// Channels shown, top to bottom.
  List<int> get lanes => lanesOf(_settings);

  List<int> lanesOf(ViewSettings s) => [
    for (var c = 0; c < info.channelCount; c++)
      if (!s.hidden.contains(c)) c,
  ];

  /// Channels that make up the mean trace: shown and not bad.
  List<int> get averaged => [
    for (final c in lanes)
      if (!_settings.bad.contains(c)) c,
  ];

  HsDerivedSpec get spec => derivedSpec(info, _settings, lanes);

  bool get meanMode => _settings.mean && info.canMean;

  // -- scales ---------------------------------------------------------------

  /// Value per lane for output channel [ch] (the mean trace is
  /// [info.channelCount]), or null when there is nothing to scale by.
  double scaleFor(int ch) {
    switch (_settings.scaleMode) {
      case ScaleMode.fixed:
        return _settings.scale;
      case ScaleMode.auto:
        return _autoScale ?? _settings.scale;
      case ScaleMode.perChannel:
        return _channelScales[ch] ?? _settings.scale;
    }
  }

  /// The shared scale shown on the scale bar, or null in per-channel mode.
  double? get sharedScale =>
      _settings.scaleMode == ScaleMode.perChannel ? null : scaleFor(0);

  /// Baseline subtracted from output channel [ch].
  double baselineFor(int ch) {
    if (!(_settings.baseline || _settings.scaleMode == ScaleMode.perChannel)) {
      return 0;
    }
    final d = _data;
    if (d == null || ch >= d.stats.length) return 0;
    final m = d.stats[ch].mean;
    return m.isFinite ? m : 0;
  }

  /// Wheel over the plot: step the fixed scale.
  void stepAmplitude(int direction) {
    if (_settings.scaleMode == ScaleMode.perChannel) return;
    final current = scaleFor(0);
    update(
      _settings.copyWith(
        scaleMode: ScaleMode.fixed,
        scale: stepScale(current, direction).clamp(1e-3, 1e7),
      ),
    );
  }

  void _updateScales() {
    final d = _data;
    if (d == null) return;
    if (_settings.scaleMode == ScaleMode.auto) {
      final chans = meanMode
          ? [info.channelCount]
          : (() {
              final good = averaged;
              return good.isEmpty ? lanes : good;
            })();
      final stds = [
        for (final c in chans)
          if (c < d.stats.length) d.stats[c].std,
      ];
      _autoScale = settle(_autoScale, autoScaleShared(stds));
    } else if (_settings.scaleMode == ScaleMode.perChannel) {
      for (var c = 0; c < d.stats.length; c++) {
        final s = d.stats[c];
        if (s.isEmpty) continue;
        _channelScales[c] = settle(
          _channelScales[c],
          autoScaleChannel(s.peakDeviation),
        )!;
      }
    }
  }

  // -- colours --------------------------------------------------------------

  Color laneColor(int ch, {required bool dark}) {
    if (_settings.bad.contains(ch)) return badChannelColor;
    final p = _power;
    final levels = _powerLevels;
    if (p != null &&
        levels != null &&
        powerActive &&
        _settings.powerStyle != PowerStyle.heatmap &&
        ch < p.perChannel.length) {
      final (lo, hi) = levels;
      return viridis((p.perChannel[ch] - lo) / (hi - lo));
    }
    return channelColor(ch, info.channelCount, dark: dark);
  }

  bool get powerActive =>
      _settings.colour == ColourMode.power &&
      info.filterable &&
      !meanMode &&
      info.kind != Kind.event;

  // -- events ---------------------------------------------------------------

  EventSamples events() => source.events();

  /// Largest absolute value of each event channel (at least 1), to
  /// normalise the step traces.
  List<double> eventPeaks(EventSamples e) {
    if (_eventPeaks != null &&
        _eventPeaks!.length == e.channels.length &&
        !source.live) {
      return _eventPeaks!;
    }
    return _eventPeaks = [
      for (final ch in e.channels)
        ch.fold<double>(1, (m, v) => v.abs() > m ? v.abs() : m),
    ];
  }

  /// Decoded Manchester words per channel (empty for channels not
  /// decoded).
  List<List<DecodedWord>> words() {
    final e = events();
    final key = (_settings.decoded, _manchester, e.length, source.end);
    if (_words != null && _wordsKey == key) return _words!;
    _wordsKey = key;
    return _words = [
      for (var c = 0; c < e.channels.length; c++)
        _settings.decoded.contains(c)
            ? decodeManchester(
                e.times,
                e.channels[c],
                settings: _manchester,
                tEnd: source.live ? source.end : double.infinity,
              ).$1
            : const [],
    ];
  }

  // -- fetching -------------------------------------------------------------

  void _onSourceChanged() {
    if (!_active) return;
    if (source.live) {
      // Redraw at most ~30 times a second.
      _liveTimer ??= Timer(const Duration(milliseconds: 33), () {
        _liveTimer = null;
        final powerDue =
            DateTime.now().difference(_lastPower).inMilliseconds >= 200;
        _changed(data: true, power: powerDue);
      });
      return;
    }
    // A file: index growth or a finished derived summary.
    if (!source.live && _t0 < source.start) _t0 = source.start;
    _changed(data: true, overview: true, power: true);
  }

  void _refreshAll() => _changed(data: true, overview: true, power: true);

  void _changed({
    bool data = false,
    bool overview = false,
    bool power = false,
  }) {
    if (_disposed) return;
    notifyListeners();
    if (!_active) return;
    if (data) _dataPipe.run(_fetchData);
    if (overview && !source.live) _overviewPipe.run(_fetchOverview);
    if (power) _powerPipe.run(_fetchPower);
  }

  Future<void> _fetchData() async {
    if (info.irregular) {
      notifyListeners();
      return;
    }
    try {
      final d = await source.envelope(t0, t1, _bins, spec);
      if (_disposed) return;
      _data = d;
      error = null;
      _updateScales();
    } catch (e) {
      error = '$e';
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> _fetchOverview() async {
    if (info.irregular) return;
    try {
      final d = await source.envelope(
        source.start,
        math.max(source.start + minWindowS, source.end),
        math.min(_bins, 2000),
        spec,
      );
      if (_disposed) return;
      _overview = d;
    } catch (e) {
      error = '$e';
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> _fetchPower() async {
    _lastPower = DateTime.now();
    if (!powerActive) {
      if (_power != null) {
        _power = null;
        _setHeatmap(null);
        notifyListeners();
      }
      return;
    }
    final s = _settings;
    final metric = s.powerMetric;
    final heat = s.powerStyle != PowerStyle.trace;
    final binS = heatmapBin(metric, windowS);
    final w0 = t0, w1 = t1;
    PowerData? result;
    try {
      if (metric == 'rms') {
        // RMS is the standard deviation, available at any zoom.
        final d = _data ?? await source.envelope(w0, w1, _bins, spec);
        final per = Float64List.fromList([
          for (final st in d?.stats ?? const <HsStats>[]) st.std,
        ]);
        var binned = <Float64List>[];
        var first = w0;
        if (heat) {
          first = (w0 / binS).floor() * binS;
          final last = (w1 / binS).ceil() * binS;
          final bins = math.max(1, ((last - first) / binS).round());
          final env = await source.envelope(
            first,
            last,
            bins,
            spec,
            binStats: true,
          );
          binned = [
            for (final c in env?.binStd ?? const <Float32List>[])
              Float64List.fromList(c),
          ];
        }
        result = PowerData(metric, per, first, binS, binned);
      } else if (windowS <= maxBandWindowS) {
        final w = await source.read(w0, w1, spec);
        if (w != null && w.length > 0) {
          result = await compute(_bandPower, (
            w.channels,
            w.start,
            w.samplingRate,
            metric,
            heat ? binS : 0.0,
          ));
        }
      }
    } catch (e) {
      error = '$e';
    }
    if (_disposed) return;
    _power = result;
    _powerLevels = _levels(result);
    await _setHeatmap(result);
    if (!_disposed) notifyListeners();
  }

  (double, double)? _levels(PowerData? p) {
    if (p == null) return null;
    final good = averaged;
    final pool = <double>[
      if (_settings.powerStyle != PowerStyle.heatmap)
        for (final c in good)
          if (c < p.perChannel.length) p.perChannel[c],
      if (_settings.powerStyle != PowerStyle.trace)
        for (final c in good)
          if (c < p.binned.length) ...p.binned[c],
    ];
    return percentileLevels(pool);
  }

  /// Heatmap image: one row per lane, one column per bin.
  Future<void> _setHeatmap(PowerData? p) async {
    final old = _heatmap;
    if (p == null ||
        _powerLevels == null ||
        _settings.powerStyle == PowerStyle.trace ||
        p.binned.isEmpty) {
      _heatmap = null;
      old?.dispose();
      return;
    }
    final rows = lanes;
    final cols = p.binned.first.length;
    if (rows.isEmpty || cols == 0) {
      _heatmap = null;
      old?.dispose();
      return;
    }
    final (lo, hi) = _powerLevels!;
    final pixels = Uint8List(rows.length * cols * 4);
    for (var r = 0; r < rows.length; r++) {
      final values = rows[r] < p.binned.length ? p.binned[rows[r]] : null;
      for (var b = 0; b < cols; b++) {
        final v = values?[b] ?? double.nan;
        final o = (r * cols + b) * 4;
        if (!v.isFinite) continue; // transparent
        final c = viridis((v - lo) / (hi - lo));
        // Opaque pixels: the painter draws the image translucent.
        pixels[o] = (c.r * 255).round();
        pixels[o + 1] = (c.g * 255).round();
        pixels[o + 2] = (c.b * 255).round();
        pixels[o + 3] = 255;
      }
    }
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      pixels,
      cols,
      rows.length,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    _heatmap = await completer.future;
    old?.dispose();
  }

  @override
  void dispose() {
    _disposed = true;
    _liveTimer?.cancel();
    source.changes.removeListener(_onSourceChanged);
    _heatmap?.dispose();
    super.dispose();
  }
}

PowerData _bandPower((List<Float32List>, double, double, String, double) args) {
  final (channels, start, rate, metric, binS) = args;
  final per = Float64List.fromList([
    for (final c in channels) bandPower(Float64List.fromList(c), rate, metric),
  ]);
  if (binS <= 0) return PowerData(metric, per, start, 0, const []);
  final (first, binned) = binnedBandPower(channels, start, rate, metric, binS);
  return PowerData(metric, per, first, binS, binned);
}

/// Runs an async job with at most one in flight; a request made while one
/// runs starts one more afterwards (the newest state wins).
class _Pipe {
  bool _running = false;
  bool _again = false;

  bool get running => _running || _again;

  void run(Future<void> Function() job) {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    job().whenComplete(() {
      _running = false;
      if (_again) {
        _again = false;
        run(job);
      }
    });
  }
}
