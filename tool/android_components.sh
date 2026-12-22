#!/usr/bin/env bash
# L2-197 (Y11) — yayın APK'sına giren Android kitaplıklarının izin kaydı. Dolaylı kitaplıklar yalnız çözülmüş
# grafikte görünür; bu yüzden Gradle'a sorulur ve liste tool/component_check.py ile karşılaştırılır.
# `flutter build apk` ardından koşar (android/gradlew ve local.properties'i o üretir). Çıkış: 0 temiz · 1 düştü.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
[ -x android/gradlew ] || { echo "android/gradlew yok: önce flutter build apk --debug" >&2; exit 1; }
out="$(mktemp)"
trap 'rm -f "$out"' EXIT
(cd android && ./gradlew --console=plain -q :app:dependencies --configuration releaseRuntimeClasspath) > "$out"
python3 -I tool/component_check.py --gradle "$out"
