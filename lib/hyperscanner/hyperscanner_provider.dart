import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
// signal_viewer still builds its window with package:flutter/material.dart,
// and material_ui widgets need material_ui's own Material ancestor.
// Switch once signal_viewer has moved to material_ui.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:libhyperscanner/libhyperscanner.dart';
import 'package:signal_viewer/signal_viewer.dart';

import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';

import '../serial_ports.dart';
import 'file_session.dart';
import 'live_session.dart';
import 'lsl_outlets.dart';

bool get _isIos => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// The Hyperscanner: its .hsd recordings, the device over serial (live
/// view and recording), and publishing either over LSL.
class HyperscannerProvider extends SourceProvider {
  late final SerialPortProvider serial = platformSerialPorts();
  List<SerialPortInfo> devicePorts = [];
  SerialPortInfo? selectedPort;
  bool connecting = false;

  /// The connected device.
  LiveSession? live;

  /// The live device published over LSL.
  DeviceOutlets? outlets;

  /// A recording being played over LSL.
  RecordingReplay? replay;

  /// Outlets being created (publishing or replay).
  bool _startingOutlets = false;

  /// The recording label counts up every second while recording.
  Timer? _recordTimer;

  void _tickWhileRecording() {
    _recordTimer?.cancel();
    _recordTimer = null;
    if (!(live?.recording ?? false)) return;
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (live?.recording ?? false) {
        notifyListeners();
      } else {
        _tickWhileRecording();
      }
    });
  }

  bool get deviceSupported => serial.isSupported && !_isIos;

  /// The port setup of hyprview before 0.6, by port number.
  static const legacyPortsKey = 'files.ports';

  @override
  List<String> get prefsKeys => const [legacyPortsKey];

  @override
  Future<void> prepare(Preferences prefs) async {
    // Index recordings off the UI thread (tool/build_worker.sh).
    if (kIsWeb) HsdFile.webWorkerUrl = 'hsd_worker.js';
    migratePortSetup(prefs);
  }

  /// Read the port setup of earlier versions as the source setup of the
  /// ports (`hs:<port>`), once.
  static void migratePortSetup(Preferences prefs) {
    final raw = prefs.extra[legacyPortsKey] ?? '';
    if (raw.isEmpty) return;
    try {
      final old = jsonDecode(raw) as Map;
      prefs.sources = {
        for (final e in old.entries)
          'hs:${e.key}': SourceAssignment.fromJson(e.value! as Map),
        ...prefs.sources,
      };
    } catch (_) {
      // Unreadable: drop it.
    }
    prefs.extra[legacyPortsKey] = '';
    prefs.save();
  }

  bool get _streaming => live != null && !live!.stopped;

  @override
  void start() => refreshPorts();

  @override
  void dispose() {
    _recordTimer?.cancel();
    replay?.close();
    outlets?.close();
    super.dispose();
  }

  // -- files ----------------------------------------------------------------

  @override
  List<String> get fileExtensions => const ['hsd'];

  @override
  Future<SourceSession> openFile(PickedFile file) => FileSession.open(
    file.name,
    file.spec,
    path: file.path,
    cacheBytes: app.prefs.cacheMb << 20,
    precision: app.prefs.samplePrecision,
  );

  @override
  String? get blocksFiles =>
      _streaming ? 'Disconnect the device to open recordings' : null;

  // -- device ---------------------------------------------------------------

  Future<void> refreshPorts() async {
    if (!serial.isSupported) return;
    try {
      devicePorts = await serial.listPorts();
      devicePorts.sort(
        (a, b) =>
            (b.isHyperscanner == true ? 1 : 0) -
            (a.isHyperscanner == true ? 1 : 0),
      );
      if (selectedPort == null ||
          !devicePorts.any((p) => p.id == selectedPort!.id)) {
        selectedPort = devicePorts.isEmpty ? null : devicePorts.first;
      }
      notifyListeners();
    } catch (e) {
      app.setStatus('Could not list serial ports: $e');
    }
  }

  Future<void> connect() async {
    if (live != null || connecting) return;
    connecting = true;
    notifyListeners();
    try {
      var port = selectedPort;
      if (serial.requiresUserSelection || port == null) {
        port = await serial.requestPort(where: isHyperscannerPort);
        if (port == null) return;
      }
      app.setStatus(
        'Connecting to ${port.description.isEmpty ? port.id : port.description}…',
      );
      final transport = await serial.open(port);
      final session = await LiveSession.connect(
        transport,
        port.description.isEmpty ? port.id : port.description,
      );
      attachLive(session);
      await refreshPorts();
    } catch (e) {
      app.setError('Could not connect: $e');
    } finally {
      connecting = false;
      notifyListeners();
    }
  }

  /// Show a connected [session] (tabs appear as its ports send data).
  void attachLive(LiveSession session) {
    live = session;
    app.addSession(session);
  }

  Future<void> disconnect() async {
    final session = live;
    if (session == null) return;
    await app.closeSession(session);
    app.setStatus('Disconnected');
  }

  @override
  void sessionClosed(SourceSession session) {
    if (session == live) {
      live = null;
      _tickWhileRecording();
      outlets?.close();
      outlets = null;
    }
    if (session == replay?.file) stopReplay();
    notifyListeners();
  }

  Future<void> toggleRecording() async {
    final session = live;
    if (session == null) return;
    if (session.recording) {
      await session.stopRecording();
      _tickWhileRecording();
      app.setStatus('Recording stopped');
      return;
    }
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final name =
        '${session.config.device.deviceNumber}_${now.year}${two(now.month)}'
        '${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}.hsd';
    try {
      final target = await recordingSink(name, directory: app.prefs.recordDir);
      if (target == null) return;
      final (sink, where) = target;
      session.startRecording(_SinkAdapter(sink));
      _tickWhileRecording();
      app.setStatus('Recording to $where');
    } catch (e) {
      app.setStatus('Could not record: $e');
    }
  }

  // -- LSL ------------------------------------------------------------------

  /// Trigger channels decoded in the tabs of [session], to publish.
  DecodedChannels _decodedOf(SourceSession session) => (
    refs: {
      for (final t in app.tabs)
        if (t.session == session)
          for (final c in t.controller.settings.decoded)
            if (c < t.group.info.channels.length) t.group.info.channels[c],
    },
    settings: app.prefs.manchester,
  );

  /// Publish the live device over LSL, or stop.
  Future<void> toggleForwarding() async {
    final session = live;
    if (outlets != null) {
      await outlets!.close();
      outlets = null;
      app.setStatus('LSL outlet stopped');
      return;
    }
    if (session == null || session.stopped || !lsl.supported) return;
    if (_startingOutlets) return;
    _startingOutlets = true;
    await lsl.prepare();
    try {
      outlets = await DeviceOutlets.start(
        session,
        app.prefs.lsl.outlet,
        decoded: () => _decodedOf(session),
        onError: app.setStatus,
      );
      app.setStatus(
        'Publishing device ${session.config.device.deviceNumber} over LSL '
        '(${outlets!.streamCount} streams)',
      );
    } catch (e) {
      app.setError('Could not publish over LSL: $e');
    } finally {
      _startingOutlets = false;
    }
  }

  /// Play [file] over LSL from [from] seconds, or stop the replay.
  Future<void> toggleReplay(FileSession file, double from) async {
    if (replay != null) {
      final same = replay!.file == file;
      await stopReplay();
      if (same) return;
    }
    if (!lsl.supported || _startingOutlets) return;
    _startingOutlets = true;
    await lsl.prepare();
    app.setStatus('Starting LSL replay of ${file.name}…');
    try {
      final r = await RecordingReplay.start(
        file,
        from: from,
        options: app.prefs.lsl.outlet,
        decoded: _decodedOf(file),
        loop: app.prefs.lsl.replayLoop,
        onError: app.setStatus,
      );
      replay = r;
      r.addListener(() {
        if (replay != r) return;
        if (r.finished) {
          stopReplay();
          app.setStatus('LSL replay of ${file.name} finished');
        } else {
          notifyListeners();
        }
      });
      app.setStatus(
        'Replaying ${file.name} over LSL (${r.streamCount} streams)',
      );
    } catch (e) {
      app.setError('Could not replay ${file.name}: $e');
    } finally {
      _startingOutlets = false;
    }
  }

  Future<void> stopReplay() async {
    final r = replay;
    if (r == null) return;
    replay = null;
    notifyListeners();
    await r.close();
  }

  // -- UI -------------------------------------------------------------------

  bool get _canForward => _streaming;

  /// The recording of the current tab, to replay.
  FileSession? get _replayable {
    final s = app.currentTab?.session;
    return s is FileSession ? s : null;
  }

  /// Replay the current tab's recording from its window, or stop.
  void _toggleReplay() {
    if (replay != null) {
      stopReplay();
      app.setStatus('LSL replay stopped');
      return;
    }
    final file = _replayable;
    if (file == null) return;
    toggleReplay(file, app.currentTab!.controller.t0);
  }

  String _replayLabel() {
    final r = replay;
    if (r == null) return 'Replay over LSL';
    return 'Stop LSL replay (${r.position.toStringAsFixed(0)} / '
        '${r.end.toStringAsFixed(0)} s)';
  }

  String _recordLabel() {
    final since = live?.recordingSince;
    if (since == null) return 'Record…';
    final d = DateTime.now().difference(since);
    String two(int v) => v.toString().padLeft(2, '0');
    return 'Stop recording (${two(d.inHours)}:${two(d.inMinutes % 60)}:'
        '${two(d.inSeconds % 60)})';
  }

  VoidCallback? get _connectOrDisconnect => !deviceSupported || connecting
      ? null
      : (live == null ? connect : disconnect);

  @override
  Map<ShortcutActivator, VoidCallback> get shortcuts => {
    const SingleActivator(LogicalKeyboardKey.f5): refreshPorts,
  };

  @override
  List<ViewerAction> actions(BuildContext context) => [
    if (!_isIos) ...[
      ViewerAction(
        'Device',
        'Refresh',
        shortcut: const SingleActivator(LogicalKeyboardKey.f5),
        onPressed: deviceSupported ? refreshPorts : null,
        wideOnly: true,
      ),
      ViewerAction(
        'Device',
        live == null ? 'Connect' : 'Disconnect',
        onPressed: _connectOrDisconnect,
        wideOnly: true,
      ),
      ViewerAction(
        'Device',
        _recordLabel(),
        onPressed: _streaming ? toggleRecording : null,
        order: 10,
      ),
    ],
    if (lsl.supported) ...[
      ViewerAction(
        'LSL',
        'Publish device',
        narrowLabel: 'Publish device over LSL',
        onPressed: _canForward || outlets != null ? toggleForwarding : null,
        checked: outlets != null,
        order: 10,
      ),
      if (_replayable != null || replay != null)
        ViewerAction(
          'LSL',
          replay != null ? _replayLabel() : 'Replay recording from here',
          narrowLabel: _replayLabel(),
          onPressed: _replayable != null || replay != null
              ? _toggleReplay
              : null,
          icon: replay != null ? Icons.stop : Icons.play_arrow,
          order: 20,
        ),
    ],
  ];

  @override
  List<Widget> toolbarLeading(BuildContext context) {
    if (!deviceSupported) return const [];
    final theme = Theme.of(context);
    final live = this.live;
    return [
      const Text('Source '),
      // Flexible so a narrow window shrinks the picker instead of
      // overflowing the toolbar row.
      Flexible(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: serial.requiresUserSelection
              ? Text(
                  live == null
                      ? 'Choose a port when connecting'
                      : live.portName,
                  style: theme.textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                )
              : DropdownButton<String>(
                  isExpanded: true,
                  isDense: true,
                  value: selectedPort?.id,
                  hint: const Text('No serial ports'),
                  items: [
                    for (final p in devicePorts)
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
                      : (id) {
                          selectedPort = devicePorts.firstWhere(
                            (p) => p.id == id,
                          );
                          notifyListeners();
                        },
                ),
        ),
      ),
      IconButton(
        tooltip: 'Refresh (F5)',
        onPressed: refreshPorts,
        icon: const Icon(Icons.refresh),
      ),
      FilledButton.tonalIcon(
        onPressed: connecting ? null : (live == null ? connect : disconnect),
        icon: Icon(live == null ? Icons.usb : Icons.usb_off),
        label: Text(live == null ? 'Connect' : 'Disconnect'),
      ),
      const SizedBox(width: 8),
    ];
  }

  @override
  List<Widget> toolbar(BuildContext context) {
    final live = this.live;
    return [
      if (lsl.supported) ...[
        if (_canForward) ...[
          const SizedBox(width: 8),
          FilterChip(
            avatar: const Icon(Icons.podcasts, size: 18),
            label: const Text('Publish'),
            tooltip: 'Publish the device\'s ports as LSL streams',
            selected: outlets != null,
            onSelected: (_) => toggleForwarding(),
          ),
        ],
        if (_replayable != null || replay != null) ...[
          const SizedBox(width: 8),
          FilterChip(
            avatar: Icon(
              replay != null ? Icons.stop : Icons.play_arrow,
              size: 18,
            ),
            label: Text(replay != null ? _replayLabel() : 'Replay over LSL'),
            tooltip: replay != null
                ? 'Stop publishing ${replay!.file.name}'
                : 'Publish this recording as LSL streams in real '
                      'time, from the start of the window',
            selected: replay != null,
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
          onPressed: toggleRecording,
          icon: Icon(live.recording ? Icons.stop : Icons.fiber_manual_record),
          label: Text(_recordLabel()),
        ),
      ],
    ];
  }

  @override
  List<Widget> appBarActions(BuildContext context) => [
    if (deviceSupported)
      IconButton(
        tooltip: live == null ? 'Connect' : 'Disconnect',
        onPressed: connecting ? null : (live == null ? connect : disconnect),
        icon: Icon(live == null ? Icons.usb : Icons.usb_off),
      ),
  ];

  @override
  List<Widget> welcome(BuildContext context) {
    if (!deviceSupported) return const [];
    final port = selectedPort;
    return [
      OutlinedButton.icon(
        onPressed: connecting || live != null ? null : connect,
        icon: const Icon(Icons.usb),
        label: Text(
          port == null || serial.requiresUserSelection
              ? 'Connect to a device…'
              : 'Connect to ${port.description.isEmpty ? port.id : port.description}',
        ),
      ),
    ];
  }

  @override
  List<Widget> status(BuildContext context) {
    final theme = Theme.of(context);
    final device = live?.describe() ?? '';
    return [
      if (device.isNotEmpty)
        Text(
          device,
          style: theme.textTheme.bodySmall,
          overflow: TextOverflow.ellipsis,
        ),
      if (outlets != null || replay != null)
        Tooltip(
          message: replay != null
              ? 'Replaying ${replay!.file.name} over LSL'
              : 'Publishing the device over LSL',
          child: const Padding(
            padding: EdgeInsets.only(left: 8),
            child: Icon(Icons.podcasts, size: 14),
          ),
        ),
      if (app.currentTab?.session == live && (live?.recording ?? false))
        const Padding(
          padding: EdgeInsets.only(left: 8),
          child: Icon(Icons.fiber_manual_record, color: Colors.red, size: 14),
        ),
    ];
  }
}

/// A [Sink] as the [StreamSink] the session records to.
class _SinkAdapter implements StreamSink<List<int>> {
  final Sink<List<int>> _sink;
  final _done = Completer<void>();

  _SinkAdapter(this._sink);

  @override
  void add(List<int> data) => _sink.add(data);

  @override
  void addError(Object error, [StackTrace? stackTrace]) {}

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.forEach(add);

  @override
  Future<void> close() async {
    final s = _sink;
    if (s is StreamSink<List<int>>) {
      await s.close();
    } else {
      s.close();
    }
    if (!_done.isCompleted) _done.complete();
  }

  @override
  Future<void> get done => _done.future;
}
