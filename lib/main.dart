import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:libhyperscanner/libhyperscanner.dart';

import 'hyperscanner/hyperscanner_provider.dart';
import 'lsl/lsl.dart';
import 'lsl/lsl_provider.dart';
import 'settings/prefs.dart';
import 'ui/app_state.dart';
import 'ui/main_window.dart';
import 'ui/widgets/widgets.dart';
import 'viewer/source.dart';

/// Opens the .hsd files given on the command line (desktop).
Future<void> main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Index recordings off the UI thread (tool/build_worker.sh).
  if (kIsWeb) HsdFile.webWorkerUrl = 'hsd_worker.js';
  final prefs = Preferences();
  await prefs.load();
  // Must come before any other LSL call; loads liblsl only if not default.
  try {
    lsl.configure(prefs.lsl.network);
  } catch (e) {
    debugPrint('LSL configuration: $e');
  }
  runApp(HyprviewApp(prefs: prefs, files: args));
}

/// How hyprview presents itself.
const hyprviewConfig = ViewerConfig(
  title: 'hyprview',
  heading: 'Hyperscanner viewer',
  legalese:
      'Hyperscanner recording and live stream viewer.\n'
      'Center for Ear-EEG, Aarhus University.',
  setupName: 'Port setup',
  setupMenu: 'Device',
);

/// What hyprview opens: the Hyperscanner (device and recordings) and LSL.
List<SourceProvider> hyprviewProviders() => [
  HyperscannerProvider(),
  LslProvider(),
];

/// Compact controls with a mouse; full-size touch targets on phones and
/// tablets.
VisualDensity get _density =>
    touchPlatform ? VisualDensity.standard : VisualDensity.compact;

class HyprviewApp extends StatefulWidget {
  final Preferences prefs;
  final List<String> files;

  const HyprviewApp({super.key, required this.prefs, this.files = const []});

  @override
  State<HyprviewApp> createState() => _HyprviewAppState();
}

class _HyprviewAppState extends State<HyprviewApp> {
  late final AppState _state = AppState(
    widget.prefs,
    providers: hyprviewProviders(),
    config: hyprviewConfig,
  );

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.prefs,
      builder: (context, _) => MaterialApp(
        title: hyprviewConfig.title,
        debugShowCheckedModeBanner: false,
        themeMode: widget.prefs.themeMode,
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF2C728E),
          visualDensity: _density,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: const Color(0xFF2C728E),
          brightness: Brightness.dark,
          visualDensity: _density,
        ),
        home: MainWindow(
          state: _state,
          initialFiles: widget.files.where((f) => !f.startsWith('-')).toList(),
        ),
      ),
    );
  }
}
