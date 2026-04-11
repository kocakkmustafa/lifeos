#!/bin/bash
set -e

echo "=== LifeOS Release Build ==="
echo ""

echo "[1/6] Cleaning..."
flutter clean

echo "[2/6] Getting dependencies..."
flutter pub get

echo "[3/6] Running code generation..."
dart run build_runner build --delete-conflicting-outputs

echo "[4/6] Running analyze..."
flutter analyze --fatal-infos --fatal-warnings

echo "[5/6] Building Android AAB..."
flutter build appbundle --release \
  --obfuscate \
  --split-debug-info=debug_info/android

echo "[6/6] Building iOS IPA..."
flutter build ipa --release \
  --obfuscate \
  --split-debug-info=debug_info/ios

echo ""
echo "=== Build Complete ==="
echo "Android AAB: build/app/outputs/bundle/release/app-release.aab"
echo "iOS IPA: build/ios/ipa/*.ipa"
echo "Debug symbols: debug_info/"
