import 'package:flutter/material.dart';

import '../../display/manchester.dart';
import '../../model/groups.dart';
import '../../model/stream_info.dart';
import '../../model/view_settings.dart';
import '../../settings/prefs.dart';
import '../widgets/widgets.dart';

/// Preferences: appearance, what new tabs start with, and memory.
Future<void> showPreferences(BuildContext context, Preferences prefs) =>
    showDialog<void>(
      context: context,
      builder: (_) => _PreferencesDialog(prefs),
    );

class _PreferencesDialog extends StatefulWidget {
  final Preferences prefs;
  const _PreferencesDialog(this.prefs);

  @override
  State<_PreferencesDialog> createState() => _PreferencesDialogState();
}

class _PreferencesDialogState extends State<_PreferencesDialog> {
  late ThemeMode _theme = widget.prefs.themeMode;
  late double _lineWidth = widget.prefs.lineWidth;
  late bool _antialias = widget.prefs.antialias;
  late int _cacheMb = widget.prefs.cacheMb;
  late Map<Kind, KindDefaults> _defaults = Map.of(widget.prefs.defaults);

  void _restore() => setState(() {
    _theme = ThemeMode.system;
    _lineWidth = 1;
    _antialias = true;
    _cacheMb = Preferences.defaultCacheMb;
    _defaults = Map.of(KindDefaults.factory);
  });

  void _ok() {
    final p = widget.prefs
      ..themeMode = _theme
      ..lineWidth = _lineWidth
      ..antialias = _antialias
      ..cacheMb = _cacheMb
      ..defaults = _defaults;
    p.save();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Preferences'),
      content: SizedBox(
        width: 720,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: {_theme},
                    onSelectionChanged: (s) => setState(() => _theme = s.first),
                  ),
                  SizedBox(
                    width: 240,
                    child: Row(
                      children: [
                        const Text('Line width'),
                        Expanded(
                          child: Slider(
                            value: _lineWidth,
                            min: 0.5,
                            max: 3,
                            divisions: 5,
                            label: '${_lineWidth.toStringAsFixed(1)} px',
                            onChanged: (v) => setState(() => _lineWidth = v),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilterChip(
                    label: const Text('Antialiasing'),
                    selected: _antialias,
                    onSelected: (v) => setState(() => _antialias = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('New tabs start with', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              for (final kind in [Kind.eeg, Kind.emg, Kind.imu, Kind.other])
                _kindRow(kind),
              const SizedBox(height: 16),
              Text('Memory', style: theme.textTheme.titleSmall),
              Row(
                children: [
                  const Text('Decoded data cache per recording'),
                  const SizedBox(width: 12),
                  DropdownButton<int>(
                    value: _cacheMb,
                    items: [
                      for (final mb in {
                        64,
                        128,
                        256,
                        512,
                        1024,
                        2048,
                        _cacheMb,
                      }.toList()..sort())
                        DropdownMenuItem(value: mb, child: Text('$mb MB')),
                    ],
                    onChanged: (v) => setState(() => _cacheMb = v!),
                  ),
                ],
              ),
              Text(
                'Applies to recordings opened afterwards.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _restore, child: const Text('Restore defaults')),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _ok, child: const Text('OK')),
      ],
    );
  }

  Widget _kindRow(Kind kind) {
    final d = _defaults[kind]!;
    void set(KindDefaults v) => setState(() => _defaults[kind] = v);
    KindDefaults copy({
      double? windowS,
      ScaleMode? scaleMode,
      double? scale,
      double? Function()? highpass,
      double? Function()? notch,
      bool? reference,
    }) => KindDefaults(
      windowS: windowS ?? d.windowS,
      scaleMode: scaleMode ?? d.scaleMode,
      scale: scale ?? d.scale,
      highpass: highpass != null ? highpass() : d.highpass,
      notch: notch != null ? notch() : d.notch,
      reference: reference ?? d.reference,
    );
    final filterable = kind == Kind.eeg || kind == Kind.emg;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text(kind.label)),
          SizedBox(
            width: 90,
            child: TextFormField(
              initialValue: formatNumber(d.windowS),
              decoration: const InputDecoration(
                labelText: 'Window',
                suffixText: 's',
                isDense: true,
              ),
              onChanged: (v) {
                final x = double.tryParse(v.replaceAll(',', '.'));
                if (x != null && x >= 0.5) set(copy(windowS: x));
              },
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<ScaleMode>(
            value: d.scaleMode,
            items: [
              for (final m in ScaleMode.values)
                DropdownMenuItem(value: m, child: Text(m.label)),
            ],
            onChanged: (m) => set(copy(scaleMode: m)),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 80,
            child: TextFormField(
              initialValue: formatNumber(d.scale),
              decoration: const InputDecoration(
                labelText: 'Scale',
                isDense: true,
              ),
              onChanged: (v) {
                final x = double.tryParse(v.replaceAll(',', '.'));
                if (x != null && x > 0) set(copy(scale: x));
              },
            ),
          ),
          if (filterable) ...[
            const SizedBox(width: 8),
            SizedBox(
              width: 120,
              child: HzField(
                label: 'High-pass',
                value: d.highpass,
                presets: highpassPresets,
                onChanged: (v) => set(copy(highpass: () => v)),
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 110,
              child: HzField(
                label: 'Notch',
                value: d.notch,
                presets: notchPresets,
                onChanged: (v) => set(copy(notch: () => v)),
              ),
            ),
            Checkbox(
              value: d.reference,
              onChanged: (v) => set(copy(reference: v)),
            ),
            const Text('Avg ref'),
          ],
        ],
      ),
    );
  }
}

/// Port setup: the signal type and tab name of each port. Ports with the
/// same tab name and rate are shown together.
Future<Map<int, PortAssignment>?> showPortSetup(
  BuildContext context,
  List<StreamInfo> ports,
  Map<int, PortAssignment> current,
) => showDialog<Map<int, PortAssignment>>(
  context: context,
  builder: (_) => _PortSetupDialog(ports, current),
);

class _PortSetupDialog extends StatefulWidget {
  final List<StreamInfo> ports;
  final Map<int, PortAssignment> current;
  const _PortSetupDialog(this.ports, this.current);

  @override
  State<_PortSetupDialog> createState() => _PortSetupDialogState();
}

class _PortSetupDialogState extends State<_PortSetupDialog> {
  late final Map<int, PortAssignment> _a = {
    for (final p in widget.ports)
      portIndex(p):
          widget.current[portIndex(p)] ?? PortAssignment.defaultFor(p),
  };
  late final Map<int, TextEditingController> _names = {
    for (final e in _a.entries)
      e.key: TextEditingController(text: e.value.group),
  };

  @override
  void dispose() {
    for (final c in _names.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _reset() => setState(() {
    for (final p in widget.ports) {
      final d = PortAssignment.defaultFor(p);
      _a[portIndex(p)] = d;
      _names[portIndex(p)]!.text = d.group;
    }
  });

  @override
  Widget build(BuildContext context) {
    final ports = [...widget.ports]
      ..sort((a, b) => portIndex(a) - portIndex(b));
    final groups = buildGroups(widget.ports, _a);
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Port setup'),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Table(
                columnWidths: const {
                  0: FixedColumnWidth(48),
                  1: FlexColumnWidth(1.4),
                  2: FixedColumnWidth(70),
                  3: FixedColumnWidth(120),
                  4: FlexColumnWidth(),
                },
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                children: [
                  TableRow(
                    children: [
                      for (final h in [
                        'Port',
                        'Detected',
                        'Channels',
                        'Signal type',
                        'Tab name',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Text(h, style: theme.textTheme.labelMedium),
                        ),
                    ],
                  ),
                  for (final p in ports)
                    TableRow(
                      children: [
                        Text('${portIndex(p)}'),
                        Text(
                          '${p.kind.label} · '
                          '${p.irregular ? 'irregular' : '${formatNumber(p.rate)} Hz'}',
                        ),
                        Text('${p.channelCount}'),
                        DropdownButton<Kind>(
                          value: _a[portIndex(p)]!.kind,
                          isDense: true,
                          items: [
                            for (final k in Kind.values)
                              DropdownMenuItem(value: k, child: Text(k.label)),
                          ],
                          onChanged: (k) => setState(
                            () => _a[portIndex(p)] = PortAssignment(
                              _a[portIndex(p)]!.group,
                              k!,
                            ),
                          ),
                        ),
                        TextField(
                          controller: _names[portIndex(p)],
                          decoration: const InputDecoration(isDense: true),
                          onChanged: (v) => setState(
                            () => _a[portIndex(p)] = PortAssignment(
                              v.trim().isEmpty
                                  ? 'Port ${portIndex(p)}'
                                  : v.trim(),
                              _a[portIndex(p)]!.kind,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Tabs', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              for (final g in groups)
                Text(
                  '• ${g.info.name} — ${g.info.channelCount} channels',
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _reset, child: const Text('Reset to device')),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _a),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

/// Manchester decoder settings.
Future<ManchesterSettings?> showDecoderSettings(
  BuildContext context,
  ManchesterSettings current,
) => showDialog<ManchesterSettings>(
  context: context,
  builder: (context) {
    var clock = current.clockHz;
    var order = current.order;
    var preamble = current.preamble;
    return StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Decoder settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 200,
              child: TextFormField(
                initialValue: formatNumber(clock),
                decoration: const InputDecoration(
                  labelText: 'Bit clock',
                  suffixText: 'Hz',
                ),
                onChanged: (v) {
                  final x = double.tryParse(v.replaceAll(',', '.'));
                  if (x != null && x >= 0.5 && x <= 1000) clock = x;
                },
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<BitOrder>(
              segments: const [
                ButtonSegment(value: BitOrder.lsb, label: Text('LSB first')),
                ButtonSegment(value: BitOrder.msb, label: Text('MSB first')),
              ],
              selected: {order},
              onSelectionChanged: (s) => setState(() => order = s.first),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Preamble (a 0 bit before the data)'),
              value: preamble,
              onChanged: (v) => setState(() => preamble = v!),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              ManchesterSettings(
                clockHz: clock,
                order: order,
                preamble: preamble,
              ),
            ),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  },
);

const _help = [
  ('Wheel', 'Amplitude scale (1-2-5 steps)'),
  ('Ctrl + wheel, pinch', 'Time window'),
  ('Shift + wheel, sideways scroll, drag', 'Scroll through time'),
  ('Right-click or long-press a trace', 'Hide it or mark it bad'),
  ('Click or drag the overview', 'Jump to that part of the recording'),
  ('← / →', 'Scroll by a tenth of the window'),
  ('Page Up / Page Down', 'Scroll by a whole window'),
  ('Home / End', 'Start / end of the recording'),
  ('+ / −', 'Shorter / longer time window'),
  ('Ctrl+O', 'Open recording'),
  ('F5', 'Refresh device list'),
  ('Ctrl+B', 'Show or hide the controls panel'),
  ('Ctrl+Page Up / Page Down', 'Previous / next tab'),
  ('Ctrl+W', 'Close tab'),
];

void showHelp(BuildContext context) => showDialog<void>(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Keyboard and mouse'),
    content: SizedBox(
      width: 520,
      child: Table(
        columnWidths: const {0: IntrinsicColumnWidth()},
        children: [
          for (final (k, v) in _help)
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 16, bottom: 6),
                  child: Text(
                    k,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(v),
              ],
            ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
    ],
  ),
);

void showAbout(BuildContext context) => showAboutDialog(
  context: context,
  applicationName: 'hyprview',
  applicationVersion: '0.1.0',
  applicationLegalese:
      'Hyperscanner recording and live stream viewer.\n'
      'Center for Ear-EEG, Aarhus University.',
);
