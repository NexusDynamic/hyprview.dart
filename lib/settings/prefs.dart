import 'dart:convert';

import 'package:easy_shared_preferences/easy_shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../display/manchester.dart';
import '../lsl/lsl_types.dart';
import '../model/groups.dart';
import '../model/stream_info.dart';
import '../model/view_settings.dart';

const bool _isWeb = bool.fromEnvironment('dart.library.js_interop');

bool get _isMobile =>
    !_isWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

/// App-wide preferences, saved between sessions with
/// `easy_shared_preferences` (groups mirror the Python viewer's QSettings
/// keys).
class Preferences extends ChangeNotifier {
  EasySettings? _settings;

  ThemeMode themeMode = ThemeMode.system;

  /// Trace line width in px.
  double lineWidth = 1;
  bool antialias = true;

  /// Memory for decoded chunks of open recordings, in MB.
  int cacheMb = defaultCacheMb;

  bool panelVisible = true;
  Map<Kind, KindDefaults> defaults = Map.of(KindDefaults.factory);
  Map<int, PortAssignment> ports = {};
  ManchesterSettings manchester = const ManchesterSettings();

  /// Channel labels decoded as Manchester triggers in new tabs.
  Set<String> manchesterLabels = {};

  /// LSL settings (advanced; the defaults suit most uses).
  LslOptions lsl = const LslOptions();
  List<String> recentFiles = [];
  String? lastDir;
  String? recordDir;

  static int get defaultCacheMb => _isWeb ? 256 : (_isMobile ? 128 : 512);

  static List<SettingsGroup> _groups(SettingsStore store) => [
    SettingsGroup(
      key: 'preferences',
      store: store,
      items: [
        StringSetting(
          key: 'theme',
          defaultValue: ThemeMode.system.name,
          validator: EnumValidator<String>([
            for (final m in ThemeMode.values) m.name,
          ]).validate,
        ),
        DoubleSetting(
          key: 'line_width',
          defaultValue: 1,
          validator: (v) => v > 0 && v <= 5,
        ),
        BoolSetting(key: 'antialias', defaultValue: true),
        IntSetting(
          key: 'cache_mb',
          defaultValue: defaultCacheMb,
          validator: (v) => v >= 16 && v <= 65536,
        ),
      ],
    ),
    SettingsGroup(
      key: 'view',
      store: store,
      items: [BoolSetting(key: 'panel', defaultValue: true)],
    ),
    SettingsGroup(
      key: 'defaults',
      store: store,
      items: [
        for (final kind in Kind.values)
          StringSetting(key: kind.name, defaultValue: ''),
      ],
    ),
    SettingsGroup(
      key: 'manchester',
      store: store,
      items: [
        DoubleSetting(
          key: 'clock_hz',
          defaultValue: 18,
          validator: (v) => v >= 0.5 && v <= 1000,
        ),
        StringSetting(
          key: 'order',
          defaultValue: BitOrder.lsb.name,
          validator: EnumValidator<String>([
            for (final o in BitOrder.values) o.name,
          ]).validate,
        ),
        BoolSetting(key: 'preamble', defaultValue: true),
        StringListSetting(key: 'labels', defaultValue: const []),
      ],
    ),
    SettingsGroup(
      key: 'lsl',
      store: store,
      items: [StringSetting(key: 'options', defaultValue: '{}')],
    ),
    SettingsGroup(
      key: 'files',
      store: store,
      items: [
        StringListSetting(key: 'recent', defaultValue: const []),
        StringSetting(key: 'last_dir', defaultValue: ''),
        StringSetting(key: 'record_dir', defaultValue: ''),
        // Port setup: {"<port>": {"group": ..., "kind": ...,
        // "names": {"<channel>": ...}}}
        StringSetting(key: 'ports', defaultValue: '{}'),
      ],
    ),
  ];

  Future<void> load() async {
    try {
      final store = SettingsStore();
      final settings = EasySettings(store: store);
      for (final g in _groups(store)) {
        settings.register(g);
      }
      await settings.init();
      _settings = settings;
    } catch (_) {
      return; // no storage available: keep defaults
    }
    final s = _settings!;
    // Each value on its own: one that cannot be read keeps its default
    // without losing the others.
    void read(void Function() f) {
      try {
        f();
      } catch (_) {}
    }

    read(
      () =>
          themeMode = ThemeMode.values.byName(s.getString('preferences.theme')),
    );
    read(() => lineWidth = s.getDouble('preferences.line_width'));
    read(() => antialias = s.getBool('preferences.antialias'));
    read(() => cacheMb = s.getInt('preferences.cache_mb'));
    read(() => panelVisible = s.getBool('view.panel'));
    for (final kind in Kind.values) {
      read(() {
        final raw = s.getString('defaults.${kind.name}');
        if (raw.isEmpty) return;
        defaults[kind] = KindDefaults.fromJson(
          jsonDecode(raw) as Map<String, Object?>,
          KindDefaults.factory[kind]!,
        );
      });
    }
    read(() {
      final m = jsonDecode(s.getString('files.ports')) as Map<String, Object?>;
      ports = {
        for (final e in m.entries)
          int.parse(e.key): PortAssignment(
            (e.value! as Map)['group'] as String,
            Kind.values.byName((e.value! as Map)['kind'] as String),
            names: {
              for (final n
                  in (((e.value! as Map)['names'] as Map?) ?? const {}).entries)
                int.parse(n.key as String): n.value as String,
            },
          ),
      };
    });
    read(
      () => manchester = ManchesterSettings(
        clockHz: s.getDouble('manchester.clock_hz'),
        order: BitOrder.values.byName(s.getString('manchester.order')),
        preamble: s.getBool('manchester.preamble'),
      ),
    );
    read(() => manchesterLabels = s.getStringList('manchester.labels').toSet());
    read(
      () => lsl = LslOptions.fromJson(
        jsonDecode(s.getString('lsl.options')) as Map<String, Object?>,
      ),
    );
    read(() => recentFiles = List.of(s.getStringList('files.recent')));
    read(() => lastDir = _nonEmpty(s.getString('files.last_dir')));
    read(() => recordDir = _nonEmpty(s.getString('files.record_dir')));
    notifyListeners();
  }

  static String? _nonEmpty(String s) => s.isEmpty ? null : s;

  Future<void> save() async {
    notifyListeners();
    final s = _settings;
    if (s == null) return;
    await s.setMultiple({
      'preferences.theme': themeMode.name,
      'preferences.line_width': lineWidth,
      'preferences.antialias': antialias,
      'preferences.cache_mb': cacheMb,
      'view.panel': panelVisible,
      for (final e in defaults.entries)
        'defaults.${e.key.name}': jsonEncode(e.value.toJson()),
      'manchester.clock_hz': manchester.clockHz,
      'manchester.order': manchester.order.name,
      'manchester.preamble': manchester.preamble,
      'manchester.labels': manchesterLabels.toList(),
      'lsl.options': jsonEncode(lsl.toJson()),
      'files.recent': recentFiles,
      'files.last_dir': lastDir ?? '',
      'files.record_dir': recordDir ?? '',
      'files.ports': jsonEncode({
        for (final e in ports.entries)
          '${e.key}': {
            'group': e.value.group,
            'kind': e.value.kind.name,
            if (e.value.names.isNotEmpty)
              'names': {
                for (final n in e.value.names.entries) '${n.key}': n.value,
              },
          },
      }),
    });
  }

  void addRecent(String path) {
    recentFiles.remove(path);
    recentFiles.insert(0, path);
    if (recentFiles.length > 8) recentFiles.removeRange(8, recentFiles.length);
    save();
  }

  void restoreDefaults() {
    themeMode = ThemeMode.system;
    lineWidth = 1;
    antialias = true;
    cacheMb = defaultCacheMb;
    defaults = Map.of(KindDefaults.factory);
  }
}
