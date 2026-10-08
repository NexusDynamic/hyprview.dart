import 'package:signal_viewer/signal_viewer.dart';
import 'package:signal_viewer_lsl/signal_viewer_lsl.dart';
import 'package:signal_viewer_serial/signal_viewer_serial.dart';
import 'package:signal_viewer_xdf/signal_viewer_xdf.dart';

import 'hyperscanner/hyperscanner_provider.dart';
import 'serial_ports.dart';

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

/// What hyprview opens: the Hyperscanner first (device and recordings),
/// then XDF recordings, LSL streams, and other serial devices (an OpenBCI
/// Cyton, or anything printing numbers).
List<SourceProvider> hyprviewProviders() => [
  HyperscannerProvider(),
  XdfProvider(),
  LslProvider(),
  SerialStreamProvider(serial: platformSerialPorts()),
];

/// Opens the recordings given on the command line (desktop).
Future<void> main(List<String> args) => runSignalViewer(
  args,
  config: hyprviewConfig,
  providers: hyprviewProviders(),
);
