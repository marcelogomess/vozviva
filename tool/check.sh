#!/usr/bin/env bash
# Runs the VozViva quality gate: dependencies, code generation, analysis, tests.
#
# Local SDK:   ./tool/check.sh
# Docker (no local Flutter; same version the project was last built with):
#   docker run --rm -v "$PWD:/src:ro" -v vozviva-pubcache:/root/.pub-cache \
#     ghcr.io/cirruslabs/flutter:3.38.5 bash /src/tool/check.sh --copy
#
# --copy  copies /src to /work first, so the host's .dart_tool and generated
#         files are not overwritten with container paths.
set -uo pipefail

if [[ "${1:-}" == "--copy" ]]; then
  rm -rf /work && mkdir -p /work
  (cd /src && tar --exclude=./build --exclude=./.dart_tool --exclude=./.git \
    --exclude=./android/build --exclude=./android/.gradle -cf - .) | (cd /work && tar xf -)
  cd /work
fi

status=0
step() { echo; echo "===== $*"; }

step "flutter pub get"
flutter pub get || status=1

step "build_runner"
dart run build_runner build --delete-conflicting-outputs || status=1

step "flutter analyze"
flutter analyze || status=1

step "flutter test"
flutter test || status=1

echo
if [[ $status -eq 0 ]]; then echo "ALL CHECKS PASSED"; else echo "CHECKS FAILED"; fi
exit $status
