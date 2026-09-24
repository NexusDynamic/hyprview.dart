// The web worker that indexes and reads .hsd files off the UI thread (see
// HsdFile.webWorkerUrl in lib/main.dart). Built by tool/build_worker.sh.
import 'package:libhyperscanner/hsd_worker.dart';

void main() => runHsdWorker();
