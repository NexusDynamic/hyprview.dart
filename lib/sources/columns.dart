import 'dart:math' as math;
import 'dart:typed_data';

import 'package:libhyperscanner/libhyperscanner.dart';

/// Apply [spec] to [cols] (one list per channel, evenly spaced at [rate])
/// with causal filters, as for live data. Returns the processed columns,
/// plus the mean trace if asked for.
List<Float64List> applyCausal(
  List<Float64List> cols,
  double rate,
  HsDerivedSpec spec,
) {
  if (spec.averageReference) averageReference(cols, exclude: spec.exclude);
  if (spec.filters) {
    final sos = Sos.display(rate, highpass: spec.highpass, notch: spec.notch);
    final filter = SosStreamFilter(sos, cols.length);
    for (var c = 0; c < cols.length; c++) {
      final col = cols[c];
      var s = 0;
      while (s < col.length && col[s].isNaN) {
        s++;
      }
      var e = col.length;
      while (e > s && col[e - 1].isNaN) {
        e--;
      }
      filter.process(c, col, from: s, to: e);
    }
  }
  final meanOf = spec.meanOf;
  if (meanOf == null || cols.isEmpty) return cols;
  final n = cols.first.length;
  final mean = Float64List(n);
  for (var i = 0; i < n; i++) {
    var sum = 0.0;
    var count = 0;
    for (final c in meanOf) {
      final v = cols[c][i];
      if (v.isNaN) continue;
      sum += v;
      count++;
    }
    mean[i] = count == 0 ? double.nan : sum / count;
  }
  return [...cols, mean];
}

HsStats columnStats(List<double> x, [int from = 0, int? to]) {
  to ??= x.length;
  final s = HsStats();
  var n = 0;
  var mn = double.infinity, mx = double.negativeInfinity;
  var shift = double.nan, sum = 0.0, sumSq = 0.0;
  for (var i = from; i < to; i++) {
    final v = x[i];
    if (v.isNaN) continue;
    if (n == 0) shift = v;
    if (v < mn) mn = v;
    if (v > mx) mx = v;
    final d = v - shift;
    sum += d;
    sumSq += d * d;
    n++;
  }
  if (n == 0) return s;
  final m = sum / n;
  return HsStats(
    mn,
    mx,
    shift + m,
    math.sqrt(math.max(0, sumSq / n - m * m)),
    n,
  );
}

/// Reduce evenly spaced columns (first sample at [start]) to an envelope
/// over [t0, t1] with [bins] bins, like [HsdFile.envelope].
HsEnvelope envelopeOf(
  List<Float64List> cols,
  double start,
  double rate,
  double t0,
  double t1,
  int bins, {
  bool binStats = false,
}) {
  final n = cols.isEmpty ? 0 : cols.first.length;
  final from = ((t0 - start) * rate).floor().clamp(0, n);
  final to = ((t1 - start) * rate).ceil().clamp(from, n);
  final spb = (t1 - t0) * rate / bins;
  final stats = [for (final c in cols) columnStats(c, from, to)];
  if (spb <= 2) {
    final values = [
      for (final c in cols) Float32List.fromList(c.sublist(from, to)),
    ];
    return HsEnvelope(
      samples: true,
      start: start + from / rate,
      step: 1 / rate,
      min: values,
      max: values,
      stats: stats,
      samplingRate: rate,
    );
  }
  Float32List nans() => Float32List(bins)..fillRange(0, bins, double.nan);
  final mins = [for (final _ in cols) nans()];
  final maxs = [for (final _ in cols) nans()];
  final means = binStats ? [for (final _ in cols) nans()] : null;
  final stds = binStats ? [for (final _ in cols) nans()] : null;
  final startF = (t0 - start) * rate;
  for (var c = 0; c < cols.length; c++) {
    final col = cols[c], mn = mins[c], mx = maxs[c];
    var current = -1;
    final acc = HsStats();
    void flush() {
      if (current >= 0 && means != null) {
        means[c][current] = acc.mean;
        stds![c][current] = acc.std;
      }
    }

    for (var i = from; i < to; i++) {
      final v = col[i];
      if (v.isNaN) continue;
      final b = ((i - startF) / spb).floor();
      if (b < 0 || b >= bins) continue;
      if (mn[b].isNaN || v < mn[b]) mn[b] = v;
      if (mx[b].isNaN || v > mx[b]) mx[b] = v;
      if (means != null) {
        if (b != current) {
          flush();
          acc.clear();
          current = b;
        }
        acc.merge(v, v, v, 0, 1);
      }
    }
    flush();
  }
  return HsEnvelope(
    samples: false,
    start: t0,
    step: (t1 - t0) / bins,
    min: mins,
    max: maxs,
    stats: stats,
    samplingRate: rate,
    binMean: means,
    binStd: stds,
  );
}
