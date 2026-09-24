import 'package:libhyperscanner/libhyperscanner.dart';

import 'serial_stub.dart' if (dart.library.io) 'serial_io.dart' as platform;

/// The serial port provider for this platform: the library's built-in one
/// on desktop and web, USB serial on Android, none on iOS.
SerialPortProvider serialPortProvider() => platform.serialPortProvider();
