import 'package:signal_viewer/signal_viewer.dart';
import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';
import 'package:signal_viewer_xdf/signal_viewer_xdf.dart';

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

/// What hyprview opens: the Hyperscanner (device and recordings), XDF
/// recordings and LSL streams.
List<SourceProvider> hyprviewProviders() => [
  HyperscannerProvider(),
  XdfProvider(),
  LslProvider(),
];

/// Opens the recordings given on the command line (desktop).
Future<void> main(List<String> args) => runSignalViewer(
  args,
  config: hyprviewConfig,
  providers: hyprviewProviders(),
);
