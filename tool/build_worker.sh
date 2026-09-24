#!/bin/sh
# Compile the .hsd web worker (tool/hsd_worker.dart). Without it the web
# app still works, but indexes recordings on the UI thread, much slower.
#   tool/build_worker.sh                         # web/, for flutter run
#   tool/build_worker.sh build/web/hsd_worker.js # after flutter build web
set -e
out="${1:-web/hsd_worker.js}"
dart compile js -O4 tool/hsd_worker.dart -o "$out"
rm -f "$out.deps"
