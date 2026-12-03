#!/usr/bin/env bash
# LIFE-214 — rust/ paketi için `flutter pub get --enforce-lockfile` (tool/ci_local.sh pubget adımından çağrılır).
#
# Neden: rust/ (LIFE-143, #375) kökten AYRI bir pub paketidir (kendi pubspec.yaml + pubspec.lock). Kökteki
# `flutter pub get` onu çözmez; rust/.dart_tool yokken kökün `flutter analyze`ı rust/hook/build.dart ve
# rust/test/bridge_test.dart'ta flutter_rust_bridge_hooks'u çözemeyip düşer (35 sorun). Temiz bir kopya hep bu durumdadır.
#
# Kullanım: tool/ci_local_rust_pubget.sh <depo kökü>
# rust/pubspec.yaml yoksa (ör. release/1.6.x gibi rust/ öncesi taban) adım hatasız ATLANIR.
# Çıkış: 0 temiz ya da atlandı · 1 pub get ya da kilit farkı düştü · 64 kullanım hatası · 70 kök bulunamadı.
set -u

ROOT="${1:-}"
[ -n "$ROOT" ] || { echo "kullanım: tool/ci_local_rust_pubget.sh <depo kökü>" >&2; exit 64; }
cd "$ROOT" || exit 70

if [ ! -f rust/pubspec.yaml ]; then
  echo "rust/ paketi yok (rust/ öncesi taban): atlandı"
  exit 0
fi

(cd rust && flutter pub get --enforce-lockfile) || exit 1
# Kilit dosyası değişmemeli (kökteki pubget adımıyla aynı kural); depo dışında (sözleşme testi) atlanır.
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  git diff --exit-code -- rust/pubspec.lock || exit 1
fi
echo "rust/ pub get --enforce-lockfile temiz"
