import 'package:flutter/material.dart';

import '../../display/power.dart';
import '../../model/stream_info.dart';
import '../../model/view_settings.dart';
import '../../sources/live_session.dart';
import '../stream_controller.dart';
import '../widgets/widgets.dart';

/// The controls to the right of a plot (or in a sheet on narrow screens).
class ControlsPanel extends StatelessWidget {
  final StreamController controller;
  final VoidCallback? onPortSetup;
  final VoidCallback? onDecoderSettings;
  final bool dark;

  const ControlsPanel({
    super.key,
    required this.controller,
    required this.dark,
    this.onPortSetup,
    this.onDecoderSettings,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _build(context),
    );
  }

  Widget _build(BuildContext context) {
    final c = controller;
    final info = c.info;
    final s = c.settings;
    final theme = Theme.of(context);
    final isEvent = info.kind == Kind.event || info.irregular;
    final unit = prettyUnit(info.unit());
    void set(ViewSettings v) => c.update(v);

    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      children: [
        Text(_summary(c), style: theme.textTheme.bodySmall),
        if (c.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              c.error!,
              style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
            ),
          ),
        if (onPortSetup != null)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onPortSetup,
              icon: const Icon(Icons.settings_input_component, size: 16),
              label: Text(
                'Ports ${_ports(info)} · Port setup…',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        const SizedBox(height: 4),
        const Divider(height: 1),
        Section(
          title: 'Time',
          child: LogSlider(
            value: c.windowS,
            min: minWindowS,
            max: c.live ? liveBufferS : c.maxWindowS,
            suffix: 's',
            onChanged: c.setWindow,
          ),
        ),
        if (!isEvent)
          Section(
            title: 'Amplitude',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<ScaleMode>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                  ),
                  segments: const [
                    ButtonSegment(value: ScaleMode.fixed, label: Text('Fixed')),
                    ButtonSegment(value: ScaleMode.auto, label: Text('Auto')),
                    ButtonSegment(
                      value: ScaleMode.perChannel,
                      label: Text('Per ch.'),
                    ),
                  ],
                  selected: {s.scaleMode},
                  onSelectionChanged: (m) =>
                      set(s.copyWith(scaleMode: m.first)),
                ),
                const SizedBox(height: 6),
                if (s.scaleMode == ScaleMode.perChannel)
                  Text(
                    'Each channel is scaled to fit its lane; see the Scale '
                    'column below.',
                    style: theme.textTheme.bodySmall,
                  )
                else
                  LogSlider(
                    value: c.scaleFor(0),
                    min: 0.1,
                    max: 1e6,
                    suffix: '$unit/div',
                    onChanged: (v) =>
                        set(s.copyWith(scaleMode: ScaleMode.fixed, scale: v)),
                  ),
              ],
            ),
          ),
        Section(title: 'Channels', child: _channels(context)),
        if (!isEvent)
          Section(
            title: 'Signal',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Remove baseline'),
                  value: s.baseline,
                  onChanged: (v) => set(s.copyWith(baseline: v)),
                ),
                if (info.canReference)
                  DropdownButtonFormField<bool>(
                    initialValue: s.reference,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Reference',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: false,
                        child: Text('As recorded'),
                      ),
                      DropdownMenuItem(
                        value: true,
                        child: Text('Average of good channels'),
                      ),
                    ],
                    onChanged: (v) => set(s.copyWith(reference: v)),
                  ),
                if (info.canMean)
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show mean of channels'),
                    value: s.mean,
                    onChanged: (v) => set(s.copyWith(mean: v)),
                  ),
              ],
            ),
          ),
        if (info.filterable)
          Section(
            title: 'Filters',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HzField(
                  label: 'High-pass',
                  value: s.highpass,
                  presets: highpassPresets,
                  onChanged: (v) => set(s.copyWith(highpass: () => v)),
                ),
                const SizedBox(height: 10),
                HzField(
                  label: 'Notch',
                  value: s.notch,
                  presets: notchPresets,
                  onChanged: (v) => set(s.copyWith(notch: () => v)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Live data is filtered causally, recordings zero-phase.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        if (info.filterable)
          Section(
            title: 'Colour',
            initiallyOpen: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Colour by power'),
                  value: s.colour == ColourMode.power,
                  onChanged: (v) => set(
                    s.copyWith(
                      colour: v! ? ColourMode.power : ColourMode.channel,
                    ),
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: s.powerMetric,
                  isDense: true,
                  decoration: const InputDecoration(
                    labelText: 'Measure',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final m in metrics)
                      DropdownMenuItem(value: m, child: Text(metricLabel(m))),
                  ],
                  onChanged: (v) => set(s.copyWith(powerMetric: v)),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PowerStyle>(
                  initialValue: s.powerStyle,
                  isDense: true,
                  decoration: const InputDecoration(
                    labelText: 'Show as',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final p in PowerStyle.values)
                      DropdownMenuItem(value: p, child: Text(p.label)),
                  ],
                  onChanged: (v) => set(s.copyWith(powerStyle: v)),
                ),
                if (s.colour == ColourMode.power &&
                    s.powerMetric != 'rms' &&
                    c.windowS > maxBandWindowS)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      'Zoom in to ${maxBandWindowS.toInt()} s or less for '
                      'band power.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
        if (isEvent)
          Section(
            title: 'Decode triggers',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var ch = 0; ch < info.channelCount; ch++)
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(info.labels[ch]),
                    value: s.decoded.contains(ch),
                    onChanged: (v) => set(
                      s.copyWith(
                        decoded: v!
                            ? {...s.decoded, ch}
                            : ({...s.decoded}..remove(ch)),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: onDecoderSettings,
                    child: const Text('Decoder settings…'),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _ports(StreamInfo info) {
    final ports = info.ports..sort();
    return ports.join(', ');
  }

  String _summary(StreamController c) {
    final info = c.info;
    final s = c.settings;
    final rate = info.irregular ? 'irregular' : '${formatNumber(info.rate)} Hz';
    final parts = <String>[
      '${info.kind.label} · $rate · ${info.channelCount} channels',
      '${c.lanes.length} shown',
      if (s.bad.isNotEmpty)
        'bad: ${[for (final b in s.bad.toList()..sort()) info.labels[b]].join(', ')}',
      if (c.meanMode) 'showing the mean of ${c.averaged.length}',
      if (s.reference && info.canReference) 'average reference',
    ];
    return parts.join('\n');
  }

  Widget _channels(BuildContext context) {
    final c = controller;
    final info = c.info;
    final s = c.settings;
    final perChannel = s.scaleMode == ScaleMode.perChannel;
    final unit = prettyUnit(info.unit());
    const rowH = 30.0;
    final rows = info.channelCount;
    final theme = Theme.of(context);

    Widget header(String t, {double? width, bool expand = false}) {
      final text = Text(t, style: theme.textTheme.labelSmall);
      return expand
          ? Expanded(child: text)
          : SizedBox(width: width, child: text);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            header('Channel', expand: true),
            header('Show', width: 44),
            if (info.badChannels) header('Bad', width: 40),
            if (perChannel) header('Scale', width: 70),
          ],
        ),
        SizedBox(
          height: rowH * (rows < 12 ? rows : 12),
          child: ListView.builder(
            itemCount: rows,
            itemExtent: rowH,
            itemBuilder: (context, ch) {
              final bad = s.bad.contains(ch);
              return Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: BoxDecoration(
                      color: c.laneColor(ch, dark: dark),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      info.labels[ch],
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        decoration: bad ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Checkbox(
                      visualDensity: VisualDensity.compact,
                      value: !s.hidden.contains(ch),
                      onChanged: (v) => c.update(
                        s.copyWith(
                          hidden: v!
                              ? ({...s.hidden}..remove(ch))
                              : {...s.hidden, ch},
                        ),
                      ),
                    ),
                  ),
                  if (info.badChannels)
                    SizedBox(
                      width: 40,
                      child: Checkbox(
                        visualDensity: VisualDensity.compact,
                        value: bad,
                        onChanged: (v) => c.update(
                          s.copyWith(
                            bad: v! ? {...s.bad, ch} : ({...s.bad}..remove(ch)),
                          ),
                        ),
                      ),
                    ),
                  if (perChannel)
                    SizedBox(
                      width: 70,
                      child: Text(
                        '${formatNumber(c.scaleFor(ch))} $unit',
                        style: theme.textTheme.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        Wrap(
          spacing: 4,
          children: [
            TextButton(
              onPressed: () => c.update(s.copyWith(hidden: const {})),
              child: const Text('Show all'),
            ),
            TextButton(
              onPressed: () => c.update(
                s.copyWith(
                  hidden: {for (var i = 0; i < info.channelCount; i++) i},
                ),
              ),
              child: const Text('Hide all'),
            ),
            if (info.badChannels)
              TextButton(
                onPressed: () => c.update(s.copyWith(bad: const {})),
                child: const Text('Clear bad'),
              ),
          ],
        ),
      ],
    );
  }
}
