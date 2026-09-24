import 'package:signal_viewer/signal_viewer.dart';
import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';

import 'hyperscanner/hyperscanner_provider.dart';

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

/// Opens the .hsd files given on the command line (desktop).
Future<void> main(List<String> args) => runSignalViewer(
  args,
  config: hyprviewConfig,
  providers: hyprviewProviders(),
);
