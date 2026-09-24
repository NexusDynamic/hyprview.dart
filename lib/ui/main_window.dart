import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/view_settings.dart';
import '../platform/files.dart';
import '../settings/prefs.dart';
import '../sources/file_session.dart';
import '../sources/live_session.dart';
import '../sources/lsl_session.dart';
import 'app_state.dart';
import 'dialogs/dialogs.dart';
import 'dialogs/lsl_dialogs.dart';
import 'panel/controls_panel.dart';
import 'panel/quick_bar.dart';
import 'plot/overview_strip.dart';
import 'plot/stream_plot.dart';
import 'plot/trace_painter.dart';
import 'stream_controller.dart';
import 'widgets/widgets.dart';

/// Narrower than this, the controls panel moves into a bottom sheet and the
/// menu bar into an app bar.
const _narrow = narrowWidth;

bool get _isIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

bool get _isApple =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS);

class MainWindow extends StatefulWidget {
  final AppState state;
  final List<String> initialFiles;

  const MainWindow({
    super.key,
    required this.state,
    this.initialFiles = const [],
  });

  @override
  State<MainWindow> createState() => _MainWindowState();
}

class _MainWindowState extends State<MainWindow> {
  bool _dropHover = false;
  Timer? _recordTimer;

  AppState get app => widget.state;
  Preferences get prefs => app.prefs;

  @override
  void initState() {
    super.initState();
    app.refreshPorts();
    final picked = [for (final p in widget.initialFiles) ?fileAtPath(p)];
    if (picked.isNotEmpty) app.openFiles(picked);
    // The recording label counts up every second.
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (app.live?.recording ?? false) setState(() {});
    });
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    super.dispose();
  }

  Future<void> _open() async {
    if (app.live != null && !(app.live!.stopped)) {
      app.setStatus('Disconnect the device to open recordings');
      return;
    }
    final files = await pickHsdFiles(initialDirectory: prefs.lastDir);
    if (files.isNotEmpty) await app.openFiles(files);
  }

  void _onDrop(List<PickedFile> files) {
    if (app.live != null && !app.live!.stopped) {
      app.setStatus('Disconnect the device to open recordings');
      return;
    }
    app.openFiles(files);
  }

  Future<void> _portSetup() async {
    final ports = [for (final f in app.files) ...f.ports, ...?app.live?.ports];
    final unique = {for (final p in ports) p.key: p}.values.toList();
    if (unique.isEmpty) return;
    final result = await showPortSetup(context, unique, prefs.ports);
    if (result != null) app.setPortAssignments(result);
  }

  Future<void> _renameChannel(StreamController c, int ch) async {
    // Names belong to the device's ports (Port setup), not LSL streams.
    if (app.currentTab?.session is LslSession) return;
    final info = c.info;
    final ref = info.channels[ch];
    final port = app.portOf(ref);
    if (port == null) return;
    final name = await askValue<String>(
      context,
      title: 'Name ${info.deviceLabel(ch)}',
      initial: info.renamed(ch) ? info.labels[ch] : '',
      parse: (t) => t.trim(),
      hint:
          'E.g. its cap position (Cz). Used for port ${ref.stream} of every '
          'device; empty for the device label. All names: Port setup.',
      keyboardType: TextInputType.text,
    );
    if (name != null) app.renameChannel(ref, name, port);
  }

  Future<void> _decoderSettings(StreamController c) async {
    final result = await showDecoderSettings(context, prefs.manchester);
    if (result == null) return;
    prefs.manchester = result;
    await prefs.save();
    for (final t in app.tabs) {
      t.controller.manchester = result;
    }
  }

  // -- LSL ------------------------------------------------------------------

  void _lslStreams() => showLslStreams(context, app);

  bool get _canForward => app.live != null && !app.live!.stopped;

  /// The recording of the current tab, to replay.
  FileSession? get _replayable {
    final s = app.currentTab?.session;
    return s is FileSession ? s : null;
  }

  /// Replay the current tab's recording from its window, or stop.
  void _toggleReplay() {
    final r = app.replay;
    if (r != null) {
      app.stopReplay();
      app.setStatus('LSL replay stopped');
      return;
    }
    final file = _replayable;
    if (file == null) return;
    app.toggleReplay(file, app.currentTab!.controller.t0);
  }

  String _replayLabel() {
    final r = app.replay;
    if (r == null) return 'Replay over LSL';
    return 'Stop LSL replay (${r.position.toStringAsFixed(0)} / '
        '${r.end.toStringAsFixed(0)} s)';
  }

  List<Widget> _lslMenuItems() => [
    MenuItemButton(onPressed: _lslStreams, child: const Text('View streams…')),
    MenuItemButton(
      onPressed: _canForward || app.outlets != null
          ? app.toggleForwarding
          : null,
      leadingIcon: Icon(
        app.outlets != null ? Icons.check_box : Icons.check_box_outline_blank,
        size: 18,
      ),
      child: const Text('Publish device'),
    ),
    MenuItemButton(
      onPressed: _replayable != null || app.replay != null
          ? _toggleReplay
          : null,
      leadingIcon: Icon(
        app.replay != null ? Icons.stop : Icons.play_arrow,
        size: 18,
      ),
      child: Text(
        app.replay != null ? _replayLabel() : 'Replay recording from here',
      ),
    ),
    const Divider(),
    MenuItemButton(
      onPressed: () => showLslSettings(context, app),
      child: const Text('Settings…'),
    ),
  ];

  void _togglePanel() {
    prefs.panelVisible = !prefs.panelVisible;
    prefs.save();
  }

  String _recordLabel() {
    final since = app.live?.recordingSince;
    if (since == null) return 'Record…';
    final d = DateTime.now().difference(since);
    String two(int v) => v.toString().padLeft(2, '0');
    return 'Stop recording (${two(d.inHours)}:${two(d.inMinutes % 60)}:'
        '${two(d.inSeconds % 60)})';
  }

  // -- keyboard -------------------------------------------------------------

  Map<ShortcutActivator, VoidCallback> _shortcuts() {
    final c = app.currentTab?.controller;
    SingleActivator ctrl(LogicalKeyboardKey k) => _isApple
        ? SingleActivator(k, meta: true)
        : SingleActivator(k, control: true);
    return {
      ctrl(LogicalKeyboardKey.keyO): _open,
      const SingleActivator(LogicalKeyboardKey.f5): app.refreshPorts,
      ctrl(LogicalKeyboardKey.keyB): _togglePanel,
      ctrl(LogicalKeyboardKey.keyW): () => app.closeTab(app.current),
      const SingleActivator(LogicalKeyboardKey.pageDown, control: true): () =>
          app.current = app.current + 1,
      const SingleActivator(LogicalKeyboardKey.pageUp, control: true): () =>
          app.current = app.current - 1,
      if (c != null) ...{
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            c.scrollBy(0.1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            c.scrollBy(-0.1),
        const SingleActivator(LogicalKeyboardKey.pageDown): () => c.scrollBy(1),
        const SingleActivator(LogicalKeyboardKey.pageUp): () => c.scrollBy(-1),
        const SingleActivator(LogicalKeyboardKey.home): () =>
            c.scrollTo(c.source.start),
        const SingleActivator(LogicalKeyboardKey.end): () =>
            c.scrollTo(c.source.end),
        const SingleActivator(LogicalKeyboardKey.equal): () => c.stepWindow(-1),
        const SingleActivator(LogicalKeyboardKey.add): () => c.stepWindow(-1),
        const SingleActivator(LogicalKeyboardKey.numpadAdd): () =>
            c.stepWindow(-1),
        const SingleActivator(LogicalKeyboardKey.minus): () => c.stepWindow(1),
        const SingleActivator(LogicalKeyboardKey.numpadSubtract): () =>
            c.stepWindow(1),
      },
    };
  }

  // -- build ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([app, prefs]),
      builder: (context, _) {
        final narrow = MediaQuery.sizeOf(context).width < _narrow;
        final body = Column(
          children: [
            if (!narrow) _menuBar(),
            if (!narrow) _toolbar(),
            Expanded(child: _tabsArea(narrow)),
            _statusBar(),
          ],
        );
        return CallbackShortcuts(
          bindings: _shortcuts(),
          child: Focus(
            autofocus: true,
            child: fileDropTarget(
              onDrop: _onDrop,
              onHover: (h, _) => setState(() => _dropHover = h),
              child: Scaffold(
                appBar: narrow ? _appBar() : null,
                body: Stack(
                  children: [
                    body,
                    if (_dropHover)
                      Positioned.fill(
                        child: DropOverlay(
                          message: app.live != null && !app.live!.stopped
                              ? 'Disconnect the device to open recordings'
                              : 'Drop .hsd recordings to open them',
                          ok: app.live == null || app.live!.stopped,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _deviceMenuItems() => [
    MenuItemButton(
      shortcut: const SingleActivator(LogicalKeyboardKey.f5),
      onPressed: app.deviceSupported ? app.refreshPorts : null,
      child: const Text('Refresh'),
    ),
    MenuItemButton(
      onPressed: !app.deviceSupported || app.connecting
          ? null
          : (app.live == null ? app.connect : app.disconnect),
      child: Text(app.live == null ? 'Connect' : 'Disconnect'),
    ),
    MenuItemButton(
      onPressed: app.tabs.isEmpty ? null : _portSetup,
      child: const Text('Port setup…'),
    ),
    MenuItemButton(
      onPressed: app.live == null || app.live!.stopped
          ? null
          : app.toggleRecording,
      child: Text(_recordLabel()),
    ),
  ];

  Widget _menuBar() {
    SingleActivator ctrl(LogicalKeyboardKey k) => _isApple
        ? SingleActivator(k, meta: true)
        : SingleActivator(k, control: true);
    return Row(
      children: [
        Expanded(
          child: MenuBar(
            style: const MenuStyle(
              elevation: WidgetStatePropertyAll(0),
              padding: WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: 4),
              ),
            ),
            children: [
              SubmenuButton(
                menuChildren: [
                  MenuItemButton(
                    shortcut: ctrl(LogicalKeyboardKey.keyO),
                    onPressed: _open,
                    child: const Text('Open recording…'),
                  ),
                  if (supportsPaths)
                    SubmenuButton(
                      menuChildren: [
                        for (final path in prefs.recentFiles)
                          if (fileAtPath(path) != null)
                            MenuItemButton(
                              onPressed: () =>
                                  app.openFiles([fileAtPath(path)!]),
                              child: Text(path),
                            ),
                      ],
                      child: const Text('Open recent'),
                    ),
                  const Divider(),
                  MenuItemButton(
                    onPressed: () => showPreferences(context, prefs),
                    child: const Text('Preferences…'),
                  ),
                  if (!kIsWeb)
                    MenuItemButton(
                      shortcut: ctrl(LogicalKeyboardKey.keyQ),
                      onPressed: () => SystemNavigator.pop(),
                      child: const Text('Quit'),
                    ),
                ],
                child: const Text('File'),
              ),
              if (!_isIos)
                SubmenuButton(
                  menuChildren: _deviceMenuItems(),
                  child: const Text('Device'),
                ),
              if (app.lslSupported)
                SubmenuButton(
                  menuChildren: _lslMenuItems(),
                  child: const Text('LSL'),
                ),
              SubmenuButton(
                menuChildren: [
                  MenuItemButton(
                    shortcut: ctrl(LogicalKeyboardKey.keyB),
                    onPressed: _togglePanel,
                    leadingIcon: Icon(
                      prefs.panelVisible
                          ? Icons.check_box
                          : Icons.check_box_outline_blank,
                      size: 18,
                    ),
                    child: const Text('Show controls panel'),
                  ),
                  MenuItemButton(
                    shortcut: const SingleActivator(
                      LogicalKeyboardKey.pageDown,
                      control: true,
                    ),
                    onPressed: app.tabs.length < 2
                        ? null
                        : () => app.current = app.current + 1,
                    child: const Text('Next tab'),
                  ),
                  MenuItemButton(
                    shortcut: const SingleActivator(
                      LogicalKeyboardKey.pageUp,
                      control: true,
                    ),
                    onPressed: app.tabs.length < 2
                        ? null
                        : () => app.current = app.current - 1,
                    child: const Text('Previous tab'),
                  ),
                ],
                child: const Text('View'),
              ),
              SubmenuButton(
                menuChildren: [
                  MenuItemButton(
                    onPressed: () => showHelp(context),
                    child: const Text('Keyboard and mouse'),
                  ),
                  MenuItemButton(
                    onPressed: () => showAbout(context),
                    child: const Text('About'),
                  ),
                ],
                child: const Text('Help'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _toolbar() {
    final theme = Theme.of(context);
    final live = app.live;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          if (app.deviceSupported && !_isIos) ...[
            const Text('Source '),
            SizedBox(
              width: 320,
              child: app.serial.requiresUserSelection
                  ? Text(
                      live == null
                          ? 'Choose a port when connecting'
                          : live.portName,
                      style: theme.textTheme.bodySmall,
                    )
                  : DropdownButton<String>(
                      isExpanded: true,
                      isDense: true,
                      value: app.selectedPort?.id,
                      hint: const Text('No serial ports'),
                      items: [
                        for (final p in app.devicePorts)
                          DropdownMenuItem(
                            value: p.id,
                            child: Text(
                              '${p.isHyperscanner == true ? '★ ' : ''}'
                              '${p.description.isEmpty ? p.id : '${p.description} (${p.id})'}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: live != null
                          ? null
                          : (id) => setState(
                              () => app.selectedPort = app.devicePorts
                                  .firstWhere((p) => p.id == id),
                            ),
                    ),
            ),
            IconButton(
              tooltip: 'Refresh (F5)',
              onPressed: app.refreshPorts,
              icon: const Icon(Icons.refresh),
            ),
            FilledButton.tonalIcon(
              onPressed: app.connecting
                  ? null
                  : (live == null ? app.connect : app.disconnect),
              icon: Icon(live == null ? Icons.usb : Icons.usb_off),
              label: Text(live == null ? 'Connect' : 'Disconnect'),
            ),
            const SizedBox(width: 8),
          ],
          OutlinedButton.icon(
            onPressed: _open,
            icon: const Icon(Icons.folder_open),
            label: const Text('Open'),
          ),
          if (app.lslSupported) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: _lslStreams,
              icon: const Icon(Icons.hub_outlined),
              label: const Text('LSL'),
            ),
            if (_canForward) ...[
              const SizedBox(width: 8),
              FilterChip(
                avatar: const Icon(Icons.podcasts, size: 18),
                label: const Text('Publish'),
                tooltip: 'Publish the device\'s ports as LSL streams',
                selected: app.outlets != null,
                onSelected: (_) => app.toggleForwarding(),
              ),
            ],
            if (_replayable != null || app.replay != null) ...[
              const SizedBox(width: 8),
              FilterChip(
                avatar: Icon(
                  app.replay != null ? Icons.stop : Icons.play_arrow,
                  size: 18,
                ),
                label: Text(
                  app.replay != null ? _replayLabel() : 'Replay over LSL',
                ),
                tooltip: app.replay != null
                    ? 'Stop publishing ${app.replay!.file.name}'
                    : 'Publish this recording as LSL streams in real '
                          'time, from the start of the window',
                selected: app.replay != null,
                showCheckmark: false,
                onSelected: (_) => _toggleReplay(),
              ),
            ],
          ],
          if (live != null && !live.stopped) ...[
            const SizedBox(width: 8),
            FilledButton.icon(
              style: live.recording
                  ? FilledButton.styleFrom(backgroundColor: Colors.red)
                  : null,
              onPressed: app.toggleRecording,
              icon: Icon(
                live.recording ? Icons.stop : Icons.fiber_manual_record,
              ),
              label: Text(_recordLabel()),
            ),
          ],
          const Spacer(),
          IconButton(
            tooltip: 'Preferences',
            onPressed: () => showPreferences(context, prefs),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _appBar() => AppBar(
    title: const Text('hyprview'),
    actions: [
      IconButton(
        tooltip: 'Open recording',
        onPressed: _open,
        icon: const Icon(Icons.folder_open),
      ),
      if (app.deviceSupported && !_isIos)
        IconButton(
          tooltip: app.live == null ? 'Connect' : 'Disconnect',
          onPressed: app.connecting
              ? null
              : (app.live == null ? app.connect : app.disconnect),
          icon: Icon(app.live == null ? Icons.usb : Icons.usb_off),
        ),
      PopupMenuButton<String>(
        onSelected: (v) {
          switch (v) {
            case 'record':
              app.toggleRecording();
            case 'ports':
              _portSetup();
            case 'lsl':
              _lslStreams();
            case 'lsl_publish':
              app.toggleForwarding();
            case 'lsl_replay':
              _toggleReplay();
            case 'lsl_settings':
              showLslSettings(context, app);
            case 'prefs':
              showPreferences(context, prefs);
            case 'help':
              showHelp(context);
            case 'about':
              showAbout(context);
          }
        },
        itemBuilder: (_) => [
          if (app.live != null && !app.live!.stopped)
            PopupMenuItem(value: 'record', child: Text(_recordLabel())),
          if (app.tabs.isNotEmpty)
            const PopupMenuItem(value: 'ports', child: Text('Port setup…')),
          if (app.lslSupported) ...[
            const PopupMenuItem(value: 'lsl', child: Text('LSL streams…')),
            if (_canForward || app.outlets != null)
              CheckedPopupMenuItem(
                value: 'lsl_publish',
                checked: app.outlets != null,
                child: const Text('Publish device over LSL'),
              ),
            if (_replayable != null || app.replay != null)
              PopupMenuItem(value: 'lsl_replay', child: Text(_replayLabel())),
            const PopupMenuItem(
              value: 'lsl_settings',
              child: Text('LSL settings…'),
            ),
          ],
          const PopupMenuItem(value: 'prefs', child: Text('Preferences…')),
          const PopupMenuItem(value: 'help', child: Text('Keyboard and mouse')),
          const PopupMenuItem(value: 'about', child: Text('About')),
        ],
      ),
    ],
  );

  Widget _tabsArea(bool narrow) {
    if (app.tabs.isEmpty) return _welcome();
    final tab = app.currentTab!;
    return Column(
      children: [
        _tabStrip(),
        Expanded(child: _tabView(tab, narrow)),
      ],
    );
  }

  Widget _tabStrip() {
    final theme = Theme.of(context);
    return Container(
      height: touchPlatform ? 44 : 36,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: app.tabs.length,
        itemBuilder: (context, i) {
          final t = app.tabs[i];
          final selected = i == app.current;
          return Tooltip(
            message: t.tooltip,
            waitDuration: const Duration(milliseconds: 600),
            child: GestureDetector(
              // Middle click closes the tab.
              onTertiaryTapUp: (_) => app.closeTab(i),
              child: InkWell(
                onTap: () => app.current = i,
                child: Container(
                  padding: const EdgeInsets.only(left: 12, right: 2),
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.surfaceContainerHighest
                        : null,
                    border: Border(
                      bottom: BorderSide(
                        color: selected
                            ? theme.colorScheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        t.title,
                        style: TextStyle(
                          fontWeight: selected ? FontWeight.w600 : null,
                          fontSize: 13,
                        ),
                      ),
                      IconButton(
                        iconSize: touchPlatform ? 18 : 14,
                        visualDensity: touchPlatform
                            ? VisualDensity.standard
                            : VisualDensity.compact,
                        tooltip: 'Close',
                        onPressed: () => app.closeTab(i),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  PlotStyle _style(BuildContext context) => PlotStyle(
    dark: Theme.of(context).brightness == Brightness.dark,
    fontFamily: Theme.of(context).textTheme.bodySmall?.fontFamily,
    lineWidth: prefs.lineWidth,
    antialias: prefs.antialias,
  );

  Widget _tabView(TabEntry tab, bool narrow) {
    final c = tab.controller;
    final style = _style(context);
    final showPanel = !narrow && prefs.panelVisible;
    final plot = Column(
      children: [
        QuickBar(
          key: ObjectKey(c),
          controller: c,
          trailing: IconButton(
            tooltip: showPanel ? 'Hide controls' : 'All controls',
            onPressed: narrow ? () => _showPanelSheet(tab) : _togglePanel,
            icon: Icon(showPanel ? Icons.chevron_right : Icons.tune),
          ),
        ),
        Expanded(
          child: StreamPlot(
            key: ObjectKey(c),
            controller: c,
            style: style,
            onRename: tab.session is LslSession
                ? null
                : (ch) => _renameChannel(c, ch),
          ),
        ),
        if (!c.live) OverviewStrip(controller: c, style: style),
        if (!c.live) _scrollRow(c),
      ],
    );
    if (!showPanel) return plot;
    return Row(
      children: [
        Expanded(child: plot),
        const VerticalDivider(width: 1),
        SizedBox(width: 320, child: _panel(tab)),
      ],
    );
  }

  Widget _panel(TabEntry tab) {
    final lslStream = tab.session is LslSession
        ? (tab.session as LslSession).inlet.stream
        : null;
    return ControlsPanel(
      key: ObjectKey(tab.controller),
      controller: tab.controller,
      dark: Theme.of(context).brightness == Brightness.dark,
      // Port setup is for the device's ports; text markers need no decoding.
      onPortSetup: lslStream == null ? _portSetup : null,
      onDecoderSettings: lslStream?.format.isString ?? false
          ? null
          : () {
              _decoderSettings(tab.controller);
              app.rememberDecoded(tab.controller);
            },
      onSaveDefaults: () => _saveDefaults(tab),
    );
  }

  /// Make a tab's settings what new tabs of its kind start with.
  Future<void> _saveDefaults(TabEntry tab) async {
    final c = tab.controller;
    prefs.defaults = {
      ...prefs.defaults,
      c.info.kind: KindDefaults.of(c.settings, c.info.labels),
    };
    await prefs.save();
  }

  void _showPanelSheet(TabEntry tab) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.7,
      child: _panel(tab),
    ),
  );

  Widget _scrollRow(StreamController c) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final start = c.source.start;
        final end = c.source.end;
        final span = end - start - c.windowS;
        return Padding(
          padding: const EdgeInsets.only(left: 76, right: 8),
          child: Row(
            children: [
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: span <= 0 ? 0 : ((c.t0 - start) / span).clamp(0, 1),
                    onChanged: span <= 0
                        ? null
                        : (f) => c.scrollTo(start + f * span),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${c.t0.toStringAsFixed(1)} / ${end.toStringAsFixed(1)} s',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _welcome() {
    final theme = Theme.of(context);
    final port = app.selectedPort;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.show_chart,
                size: 56,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text('Hyperscanner viewer', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _open,
                icon: const Icon(Icons.folder_open),
                label: const Text('Open recording…'),
              ),
              if (app.deviceSupported && !_isIos) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: app.connecting || app.live != null
                      ? null
                      : app.connect,
                  icon: const Icon(Icons.usb),
                  label: Text(
                    port == null || app.serial.requiresUserSelection
                        ? 'Connect to a device…'
                        : 'Connect to ${port.description.isEmpty ? port.id : port.description}',
                  ),
                ),
              ],
              if (app.lslSupported) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _lslStreams,
                  icon: const Icon(Icons.hub_outlined),
                  label: const Text('View an LSL stream…'),
                ),
              ],
              if (app.opening.isNotEmpty) ...[
                const SizedBox(height: 24),
                const LinearProgressIndicator(),
                const SizedBox(height: 6),
                Text('Opening ${app.opening.join(', ')}…'),
              ],
              const SizedBox(height: 24),
              Text(
                'Or drop .hsd files anywhere in this window.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusBar() {
    final theme = Theme.of(context);
    final tab = app.currentTab;
    double? progress;
    String device = '';
    final s = tab?.session;
    if (s is FileSession && !s.index.complete) progress = s.index.progress;
    if (app.live != null) device = app.live!.describe();
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              app.status,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (progress != null) ...[
            SizedBox(
              width: 120,
              child: LinearProgressIndicator(value: progress),
            ),
            const SizedBox(width: 8),
          ],
          if (device.isNotEmpty)
            Text(
              device,
              style: theme.textTheme.bodySmall,
              overflow: TextOverflow.ellipsis,
            ),
          if (app.outlets != null || app.replay != null)
            Tooltip(
              message: app.replay != null
                  ? 'Replaying ${app.replay!.file.name} over LSL'
                  : 'Publishing the device over LSL',
              child: const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Icon(Icons.podcasts, size: 14),
              ),
            ),
          if (s is LiveSession && s.recording)
            const Padding(
              padding: EdgeInsets.only(left: 8),
              child: Icon(
                Icons.fiber_manual_record,
                color: Colors.red,
                size: 14,
              ),
            ),
        ],
      ),
    );
  }
}
