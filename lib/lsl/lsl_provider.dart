import 'dart:async';

import 'package:flutter/material.dart';

import '../sources/lsl_session.dart';
import '../ui/dialogs/lsl_dialogs.dart';
import '../viewer/source.dart';
import 'lsl.dart';

/// Streams received over LSL, one tab each; finds them on the network.
class LslProvider extends SourceProvider {
  /// Streams on the network, while the LSL dialog looks for them.
  List<LslStreamDescription> streams = [];
  LslDiscovery? _discovery;
  Timer? _discoveryTimer;

  /// Streams being connected to, by key.
  final Set<String> connecting = {};

  bool get supported => lsl.supported;

  /// Look for LSL streams until [stopDiscovery], updating [streams].
  Future<void> startDiscovery() async {
    if (!lsl.supported || _discovery != null) return;
    await lsl.prepare();
    try {
      _discovery = lsl.discover();
    } catch (e) {
      app.setStatus('Could not look for LSL streams: $e');
      return;
    }
    Future<void> poll() async {
      final d = _discovery;
      if (d == null) return;
      try {
        final found = await d.streams();
        if (_discovery != d) return;
        found.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        streams = found;
        notifyListeners();
      } catch (e) {
        app.setStatus('Could not look for LSL streams: $e');
      }
    }

    await poll();
    _discoveryTimer = Timer.periodic(const Duration(seconds: 1), (_) => poll());
  }

  void stopDiscovery() {
    _discoveryTimer?.cancel();
    _discoveryTimer = null;
    _discovery?.close();
    _discovery = null;
    streams = [];
  }

  /// The open sessions receiving LSL streams.
  Iterable<LslSession> get sessions => app.sessions.whereType<LslSession>();

  /// Whether the stream [key] is open in a tab.
  bool isOpen(String key) => sessions.any((s) => s.key == key);

  /// Receive [stream] in a new tab.
  Future<void> connect(LslStreamDescription stream) async {
    if (isOpen(stream.key) || !connecting.add(stream.key)) return;
    notifyListeners();
    app.setStatus('Connecting to ${stream.name}…');
    try {
      final session = await LslSession.open(stream, app.prefs.lsl.inlet);
      app.addSession(session);
    } catch (e) {
      app.setError('Could not connect to ${stream.name}: $e');
    } finally {
      connecting.remove(stream.key);
      notifyListeners();
    }
  }

  /// Save LSL settings. Network settings apply after a restart.
  Future<void> setOptions(LslOptions o) async {
    app.prefs.lsl = o;
    await app.prefs.save();
  }

  @override
  void dispose() {
    stopDiscovery();
    super.dispose();
  }

  // -- UI -------------------------------------------------------------------

  @override
  List<ViewerAction> actions(BuildContext context) => [
    if (supported) ...[
      ViewerAction(
        'LSL',
        'View streams…',
        narrowLabel: 'LSL streams…',
        onPressed: () => showLslStreams(context, this),
      ),
      ViewerAction(
        'LSL',
        'Settings…',
        narrowLabel: 'LSL settings…',
        onPressed: () => showLslSettings(context, this),
        order: 100,
        divider: true,
      ),
    ],
  ];

  @override
  List<Widget> toolbar(BuildContext context) => [
    if (supported) ...[
      const SizedBox(width: 8),
      OutlinedButton.icon(
        onPressed: () => showLslStreams(context, this),
        icon: const Icon(Icons.hub_outlined),
        label: const Text('LSL'),
      ),
    ],
  ];

  @override
  List<Widget> welcome(BuildContext context) => [
    if (supported)
      OutlinedButton.icon(
        onPressed: () => showLslStreams(context, this),
        icon: const Icon(Icons.hub_outlined),
        label: const Text('View an LSL stream…'),
      ),
  ];
}
