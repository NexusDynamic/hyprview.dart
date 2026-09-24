import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

import '../model/groups.dart';
import '../model/stream_info.dart';
import '../model/view_settings.dart';
import '../platform/files.dart';
import '../platform/serial.dart';
import '../settings/prefs.dart';
import '../sources/file_session.dart';
import '../sources/live_session.dart';
import '../sources/stream_source.dart';
import 'stream_controller.dart';

/// One tab: a stream group of a recording or of the live device.
class TabEntry {
  final StreamController controller;
  final Object session; // FileSession or LiveSession
  final StreamGroup group;

  TabEntry(this.controller, this.session, this.group);

  String get title {
    final s = session;
    if (s is FileSession) return '${s.name} · ${group.info.name}';
    final live = s as LiveSession;
    return 'HS · ${group.info.name}${live.stopped ? ' (stopped)' : ''}';
  }

  String get tooltip {
    final s = session;
    if (s is FileSession) return s.path ?? s.name;
    return (s as LiveSession).describe();
  }
}

/// Settings a tab had, kept for the session so regrouping or reopening
/// keeps hidden and bad channels (matched by label).
class _Remembered {
  final ViewSettings settings;

  /// Where each channel came from, to map settings onto the new tab's
  /// channels (their names may have changed).
  final List<HsChannelRef> channels;
  _Remembered(this.settings, this.channels);
}

/// Everything open in the app.
class AppState extends ChangeNotifier {
  final Preferences prefs;

  final List<FileSession> files = [];
  LiveSession? live;
  final List<TabEntry> tabs = [];
  int _current = 0;

  String status = '';
  String? error;

  /// Files being opened (name → null while starting).
  final Set<String> opening = {};

  final Map<String, _Remembered> _remembered = {};
  final Map<Object, Set<String>> _portKeys = {};

  late final SerialPortProvider serial = serialPortProvider();
  List<SerialPortInfo> devicePorts = [];
  SerialPortInfo? selectedPort;
  bool connecting = false;

  AppState(this.prefs);

  int get current => tabs.isEmpty ? 0 : _current.clamp(0, tabs.length - 1);

  set current(int i) {
    if (tabs.isEmpty) return;
    _current = i % tabs.length;
    _syncActive();
    notifyListeners();
  }

  TabEntry? get currentTab => tabs.isEmpty ? null : tabs[current];

  void _syncActive() {
    for (var i = 0; i < tabs.length; i++) {
      tabs[i].controller.active = i == current;
    }
  }

  void setStatus(String s) {
    status = s;
    notifyListeners();
  }

  // -- files ----------------------------------------------------------------

  Future<void> openFiles(List<PickedFile> picked) async {
    for (final f in picked) {
      if (!f.name.toLowerCase().endsWith('.hsd')) {
        setStatus('Not an .hsd file: ${f.name}');
        continue;
      }
      opening.add(f.name);
      setStatus('Opening ${f.name}…');
      try {
        final session = await FileSession.open(
          f.name,
          f.spec,
          path: f.path,
          cacheBytes: prefs.cacheMb << 20,
        );
        files.add(session);
        session.addListener(() => _onFileChanged(session));
        if (f.path != null) {
          prefs.addRecent(f.path!);
          final sep = f.path!.contains('\\') ? '\\' : '/';
          prefs.lastDir = f.path!.substring(0, f.path!.lastIndexOf(sep) + 1);
        }
        final before = tabs.length;
        _rebuildTabs(session);
        if (tabs.length > before) current = before;
        setStatus(session.describe());
      } catch (e) {
        error = 'Could not open ${f.name}: $e';
        setStatus(error!);
      } finally {
        opening.remove(f.name);
        notifyListeners();
      }
    }
  }

  void _onFileChanged(FileSession session) {
    if (session.closed) return;
    // New ports can appear while the file is indexed.
    final keys = {for (final p in session.ports) p.key};
    if (!setEquals(keys, _portKeys[session])) _rebuildTabs(session);
    if (currentTab?.session == session) {
      final i = session.index;
      final left = i.remaining;
      status = i.complete
          ? session.describe()
          : '${session.name}: indexing ${(i.progress * 100).toStringAsFixed(0)}%'
                '${left == null ? '' : ' · about ${formatRemaining(left)} left'}';
    }
    notifyListeners();
  }

  // -- live -----------------------------------------------------------------

  bool get deviceSupported => serial.isSupported;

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
      setStatus('Could not list serial ports: $e');
    }
  }

  Future<void> connect() async {
    if (live != null || connecting) return;
    connecting = true;
    notifyListeners();
    try {
      var port = selectedPort;
      if (serial.requiresUserSelection || port == null) {
        port = await serial.requestPort();
        if (port == null) return;
      }
      setStatus(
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
      error = 'Could not connect: $e';
      setStatus(error!);
    } finally {
      connecting = false;
      notifyListeners();
    }
  }

  /// Show a connected [session] (tabs appear as its ports send data).
  void attachLive(LiveSession session) {
    live = session;
    session.addListener(() => _onLiveChanged(session));
    setStatus(session.describe());
  }

  void _onLiveChanged(LiveSession session) {
    final keys = {for (final p in session.ports) p.key};
    if (!setEquals(keys, _portKeys[session])) {
      final before = tabs.length;
      _rebuildTabs(session);
      if (before == 0 && tabs.isNotEmpty) current = 0;
    }
    if (currentTab?.session == session) status = session.describe();
    notifyListeners();
  }

  Future<void> disconnect() async {
    final session = live;
    if (session == null) return;
    live = null;
    await session.close();
    setStatus('Disconnected');
    notifyListeners();
  }

  Future<void> toggleRecording() async {
    final session = live;
    if (session == null) return;
    if (session.recording) {
      await session.stopRecording();
      setStatus('Recording stopped');
      return;
    }
    final now = DateTime.now();
    String two(int v) => v.toString().padLeft(2, '0');
    final name =
        '${session.config.device.deviceNumber}_${now.year}${two(now.month)}'
        '${two(now.day)}_${two(now.hour)}${two(now.minute)}${two(now.second)}.hsd';
    try {
      final target = await recordingSink(name, directory: prefs.recordDir);
      if (target == null) return;
      final (sink, where) = target;
      session.startRecording(_SinkAdapter(sink));
      setStatus('Recording to $where');
    } catch (e) {
      setStatus('Could not record: $e');
    }
  }

  // -- tabs -----------------------------------------------------------------

  List<StreamInfo> _ports(Object session) =>
      session is FileSession ? session.ports : (session as LiveSession).ports;

  /// Replace the tabs of [session] with one per stream group.
  void _rebuildTabs(Object session) {
    final ports = _ports(session);
    _portKeys[session] = {for (final p in ports) p.key};
    final groups = buildGroups(ports, prefs.ports);
    final old = [
      for (final t in tabs)
        if (t.session == session) t,
    ];
    for (final t in old) {
      _remember(t);
    }
    final at = old.isEmpty ? tabs.length : tabs.indexOf(old.first);
    tabs.removeWhere((t) => t.session == session);
    final wasCurrent = old.contains(currentTab);
    final entries = [
      for (final g in groups) TabEntry(_controller(session, g), session, g),
    ];
    tabs.insertAll(at.clamp(0, tabs.length), entries);
    for (final t in old) {
      t.controller.dispose();
    }
    if (wasCurrent) _current = at;
    _syncActive();
    notifyListeners();
  }

  StreamController _controller(Object session, StreamGroup g) {
    final StreamSource source = session is FileSession
        ? FileStreamSource(session, g.info)
        : LiveStreamSource(session as LiveSession, g.info);
    final labels = g.info.labels;
    // Settings the tab had earlier in this session win over the defaults
    // from Preferences.
    var settings = (prefs.defaults[g.info.kind] ?? const KindDefaults())
        .toSettings(labels);
    final remembered = _remembered[_rememberKey(session, g)];
    if (remembered != null) {
      final channels = g.info.channels;
      Set<int> map(Set<int> s) => {
        for (final i in s)
          if (i < remembered.channels.length &&
              channels.contains(remembered.channels[i]))
            channels.indexOf(remembered.channels[i]),
      };
      final r = remembered.settings;
      settings = r.copyWith(
        hidden: map(r.hidden),
        bad: map(r.bad),
        refChannels: map(r.refChannels),
        decoded: map(r.decoded),
      );
    } else if (g.info.kind == Kind.event || g.info.irregular) {
      settings = settings.copyWith(
        decoded: {
          for (var i = 0; i < labels.length; i++)
            if (prefs.manchesterLabels.contains(labels[i])) i,
        },
      );
    }
    return StreamController(source, settings, manchester: prefs.manchester);
  }

  String _rememberKey(Object session, StreamGroup g) {
    final prefix = session is FileSession ? 'file:${session.name}' : 'live';
    return '$prefix:${g.info.kind.name}:${g.info.rate}';
  }

  void _remember(TabEntry t) {
    _remembered[_rememberKey(t.session, t.group)] = _Remembered(
      t.controller.settings,
      t.group.info.channels,
    );
  }

  Future<void> closeTab(int i) async {
    if (i < 0 || i >= tabs.length) return;
    final t = tabs.removeAt(i);
    _remember(t);
    t.controller.dispose();
    // Close a session with no tabs left.
    if (!tabs.any((x) => x.session == t.session)) {
      final s = t.session;
      if (s is FileSession) {
        files.remove(s);
        await s.close();
      } else if (s is LiveSession && s == live) {
        await disconnect();
      }
    }
    if (_current >= tabs.length) _current = tabs.length - 1;
    if (_current < 0) _current = 0;
    _syncActive();
    notifyListeners();
  }

  /// Apply a new port setup to every open session. Ports not in [a] (not
  /// open now) keep their setup.
  void setPortAssignments(Map<int, PortAssignment> a) {
    prefs.ports = {...prefs.ports, ...a};
    prefs.save();
    for (final s in [...files, ?live]) {
      _rebuildTabs(s);
    }
  }

  /// Name channel [ref] (e.g. its cap position), or give it its device
  /// label back with an empty [name]. Applies to that channel of every
  /// device, like the rest of the port setup.
  void renameChannel(HsChannelRef ref, String name, StreamInfo port) {
    final a = prefs.ports[ref.port] ?? PortAssignment.defaultFor(port);
    final names = {...a.names};
    if (name.trim().isEmpty) {
      names.remove(ref.channel);
    } else {
      names[ref.channel] = name.trim();
    }
    setPortAssignments({ref.port: a.copyWith(names: names)});
  }

  /// The port (as the device describes it) that channel [ref] belongs to.
  StreamInfo? portOf(HsChannelRef ref) {
    for (final s in [...files, ?live]) {
      for (final p in _ports(s)) {
        if (portIndex(p) == ref.port) return p;
      }
    }
    return null;
  }

  /// Remember the labels decoded as triggers, for new tabs.
  void rememberDecoded(StreamController c) {
    final info = c.info;
    for (var i = 0; i < info.channelCount; i++) {
      if (c.settings.decoded.contains(i)) {
        prefs.manchesterLabels.add(info.labels[i]);
      } else {
        prefs.manchesterLabels.remove(info.labels[i]);
      }
    }
    prefs.save();
  }

  @override
  void dispose() {
    for (final t in tabs) {
      t.controller.dispose();
    }
    for (final f in files) {
      f.close();
    }
    live?.close();
    super.dispose();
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
