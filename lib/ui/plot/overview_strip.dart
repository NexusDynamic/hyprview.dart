import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

import '../../display/colors.dart';
import '../stream_controller.dart';
import 'trace_painter.dart';

/// The whole recording at a glance: one row per lane, coloured by the
/// signal's peak-to-peak range in each column relative to that channel's
/// typical range (bright = unusually large, e.g. artefacts). The current
/// window is outlined; click or drag to move it.
class OverviewStrip extends StatelessWidget {
  final StreamController controller;
  final PlotStyle style;

  const OverviewStrip({
    super.key,
    required this.controller,
    required this.style,
  });

  void _moveTo(double x, double width) {
    final c = controller;
    final left = PlotGeometry.leftAxis;
    final w = width - left - 8;
    if (w <= 0) return;
    final f = ((x - left) / w).clamp(0.0, 1.0);
    final start = c.source.start, end = c.source.end;
    c.scrollTo(start + f * (end - start) - c.windowS / 2);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          onTapDown: (d) => _moveTo(d.localPosition.dx, width),
          onHorizontalDragUpdate: (d) => _moveTo(d.localPosition.dx, width),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: CustomPaint(
              size: Size(width, 40),
              painter: _OverviewPainter(controller, style),
            ),
          ),
        );
      },
    );
  }
}

class _OverviewPainter extends CustomPainter {
  final StreamController c;
  final PlotStyle style;

  _OverviewPainter(this.c, this.style) : super(repaint: c.repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTRB(
      PlotGeometry.leftAxis,
      4,
      size.width - 8,
      size.height - 4,
    );
    canvas.drawRect(Offset.zero & size, Paint()..color = style.background);
    canvas.drawRect(
      r,
      Paint()..color = style.foreground.withValues(alpha: 0.05),
    );
    final start = c.source.start;
    final end = math.max(start + 1e-6, c.source.end);
    double x(double t) => r.left + (t - start) / (end - start) * r.width;

    final env = c.overview;
    final lanes = c.lanes;
    if (env != null && !env.samples && lanes.isNotEmpty) {
      _paintActivity(canvas, r, env, lanes, x);
    } else if (c.info.irregular) {
      final e = c.events();
      final tick = Paint()
        ..color = style.foreground.withValues(alpha: 0.6)
        ..strokeWidth = 1;
      for (var i = 0; i < e.length; i++) {
        final xi = x(e.times[i]);
        canvas.drawLine(Offset(xi, r.top), Offset(xi, r.bottom), tick);
      }
    }

    // The window.
    final w = Rect.fromLTRB(
      x(c.t0).clamp(r.left, r.right),
      r.top - 2,
      math.max(x(c.t1).clamp(r.left, r.right), x(c.t0) + 2),
      r.bottom + 2,
    );
    canvas.drawRect(
      w,
      Paint()..color = style.foreground.withValues(alpha: 0.12),
    );
    canvas.drawRect(
      w,
      Paint()
        ..color = style.foreground.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final label = TracePainter.plotText(
      'overview',
      style.foreground.withValues(alpha: 0.6),
      size: 10,
      fontFamily: style.fontFamily,
    );
    label.paint(
      canvas,
      Offset(r.left - label.width - 8, r.center.dy - label.height / 2),
    );
  }

  void _paintActivity(
    Canvas canvas,
    Rect r,
    HsEnvelope env,
    List<int> lanes,
    double Function(double) x,
  ) {
    final rows = lanes.length;
    final rowH = r.height / rows;
    final bins = env.length;
    final paint = Paint();
    final tmp = List<double>.filled(bins, 0);
    for (var row = 0; row < rows; row++) {
      final ch = lanes[row];
      if (ch >= env.min.length) continue;
      final mn = env.min[ch], mx = env.max[ch];
      var n = 0;
      for (var b = 0; b < bins; b++) {
        final p = mx[b] - mn[b];
        if (p.isFinite && p > 0) tmp[n++] = p;
      }
      if (n == 0) continue;
      final sorted = tmp.sublist(0, n)..sort();
      final median = sorted[n ~/ 2];
      final top = sorted[math.min(n - 1, (n * 0.99).floor())];
      final lo = math.log(median / 4);
      final hi = math.log(math.max(top, median * 4));
      final y = r.top + row * rowH;
      for (var b = 0; b < bins; b++) {
        final p = mx[b] - mn[b];
        if (!p.isFinite || p <= 0) continue;
        final t = (math.log(p) - lo) / (hi - lo);
        paint.color = viridis(t);
        final x0 = x(env.start + b * env.step);
        final x1 = x(env.start + (b + 1) * env.step);
        canvas.drawRect(
          Rect.fromLTRB(x0, y, math.max(x1, x0 + 0.5), y + rowH + 0.3),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_OverviewPainter old) => old.c != c || old.style != style;
}
