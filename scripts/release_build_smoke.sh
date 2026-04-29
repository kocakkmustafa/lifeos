#!/usr/bin/env bash
# Release build smoke: ensures the app compiles in release mode.
# Run from repo root: ./scripts/release_build_smoke.sh
# Optional: BUILD_IOS=1 ./scripts/release_build_smoke.sh for iOS.
set -e
cd "$(dirname "$0")/.."
flutter pub get
if [ "${BUILD_IOS:-0}" = "1" ]; then
  flutter build ios --release --no-codesign
else
  flutter build apk --release
fi
echo "Release build smoke: OK"
