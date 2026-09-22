import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../display/scale.dart';
import '../../model/view_settings.dart';

/// A foldable section of the controls panel.
class Section extends StatefulWidget {
  final String title;
  final Widget child;
  final bool initiallyOpen;

  const Section({
    super.key,
    required this.title,
    required this.child,
    this.initiallyOpen = true,
  });

  @override
  State<Section> createState() => _SectionState();
}

class _SectionState extends State<Section> {
  late bool _open = widget.initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(_open ? Icons.expand_more : Icons.chevron_right, size: 18),
                const SizedBox(width: 4),
                Text(widget.title, style: theme.textTheme.titleSmall),
              ],
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 10),
            child: widget.child,
          ),
        const Divider(height: 1),
      ],
    );
  }
}

/// A slider over a logarithmic range that snaps to the 1-2-5 series, with a
/// box to type any value.
class LogSlider extends StatefulWidget {
  final double value;
  final double min;
  final double max;
  final String suffix;
  final ValueChanged<double> onChanged;

  const LogSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix = '',
  });

  @override
  State<LogSlider> createState() => _LogSliderState();
}

class _LogSliderState extends State<LogSlider> {
  late final _text = TextEditingController(text: formatNumber(widget.value));
  final _focus = FocusNode();

  @override
  void didUpdateWidget(LogSlider old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _text.text = formatNumber(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  double _log(double v) => math.log(v) / math.ln10;

  void _submit(String s) {
    final v = double.tryParse(s.replaceAll(',', '.'));
    if (v != null && v > 0) {
      widget.onChanged(v.clamp(widget.min, widget.max));
    } else {
      _text.text = formatNumber(widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lo = _log(widget.min),
        hi = _log(math.max(widget.max, widget.min * 1.0001));
    final pos = _log(widget.value.clamp(widget.min, widget.max)).clamp(lo, hi);
    return Row(
      children: [
        Expanded(
          child: Slider(
            value: pos,
            min: lo,
            max: hi,
            onChanged: (p) {
              final v = niceScale(math.pow(10, p).toDouble())
                  .clamp(widget.min, widget.max)
                  .toDouble();
              if (v != widget.value) widget.onChanged(v);
            },
          ),
        ),
        SizedBox(
          width: 128,
          child: TextField(
            controller: _text,
            focusNode: _focus,
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              isDense: true,
              suffixText: widget.suffix,
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 8,
              ),
            ),
            onSubmitted: _submit,
            onTapOutside: (_) {
              if (_focus.hasFocus) {
                _submit(_text.text);
                _focus.unfocus();
              }
            },
          ),
        ),
      ],
    );
  }
}

/// A frequency box with presets; typed values accept "0,5", "1 Hz" or
/// "off".
class HzField extends StatefulWidget {
  final String label;
  final double? value;
  final List<double?> presets;
  final ValueChanged<double?> onChanged;

  const HzField({
    super.key,
    required this.label,
    required this.value,
    required this.presets,
    required this.onChanged,
  });

  @override
  State<HzField> createState() => _HzFieldState();
}

class _HzFieldState extends State<HzField> {
  late final _text = TextEditingController(text: formatHz(widget.value));
  final _focus = FocusNode();
  String? _error;

  @override
  void didUpdateWidget(HzField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _text.text = formatHz(widget.value);
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _submit(String s) {
    try {
      final v = parseHz(s);
      setState(() => _error = null);
      _text.text = formatHz(v);
      widget.onChanged(v);
    } on FormatException {
      setState(() => _error = 'Not a frequency');
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _text,
      focusNode: _focus,
      decoration: InputDecoration(
        labelText: widget.label,
        isDense: true,
        errorText: _error,
        border: const OutlineInputBorder(),
        suffixIcon: PopupMenuButton<double?>(
          icon: const Icon(Icons.arrow_drop_down),
          tooltip: 'Presets',
          onSelected: (v) {
            _text.text = formatHz(v);
            widget.onChanged(v);
          },
          itemBuilder: (_) => [
            for (final p in widget.presets)
              PopupMenuItem(value: p, child: Text(formatHz(p))),
          ],
        ),
      ),
      onSubmitted: _submit,
      onTapOutside: (_) {
        if (_focus.hasFocus) {
          _submit(_text.text);
          _focus.unfocus();
        }
      },
    );
  }
}

/// The dashed outline and message shown while files are dragged over the
/// window.
class DropOverlay extends StatelessWidget {
  final String message;
  final bool ok;

  const DropOverlay({super.key, required this.message, this.ok = true});

  @override
  Widget build(BuildContext context) {
    final color = ok ? Colors.blue : Colors.red;
    return IgnorePointer(
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          border: Border.all(color: color, width: 3),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
