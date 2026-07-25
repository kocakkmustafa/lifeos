# CLAUDE.md — LifeOS (Flutter app)

Offline-first kişisel yaşam işletim sistemi. Vizyon/karar bağlamı: `../VENTURE.md` + workspace defterleri (`../workspace/`).

## Komutlar

```bash
flutter pub get               # bağımlılıklar
flutter analyze               # lint / statik analiz
flutter test                  # unit + widget testleri
flutter test integration_test/ --dart-define=E2E=true  # entegrasyon testleri
flutter run --dart-define=E2E=true   # E2E modunda çalıştır
flutter build apk             # Android APK
flutter build macos --release # macOS release
dart run build_runner build   # Freezed/JsonSerializable/Hive/Drift modelleri değişince
```

## Mimari — katman izolasyonu SIKI (CI: `tool/architecture_check.sh`)

| Katman | Yol | Kural |
|---|---|---|
| App / DI | `lib/app/` | Composition root — implementasyon örneklemesine izinli TEK yer; DI yalnız `lib/app/di/` |
| Core | `lib/core/` | Servisler, config, DB, hata yönetimi, ortak widget'lar |
| Domain | `lib/domain/` | Entity + use case — **data katmanından ve Drift'ten import YASAK** |
| Data | `lib/data/` | Repository'ler, data source'lar |
| Features | `lib/features/` | Özellik modülleri (auth, brain, finance, health, routines, programs, today...) |

**Depolama:** Hive = offline-first kaynak-of-truth; Supabase = opsiyonel bulut sync (Last-Write-Wins). DB: Drift + SQLCipher.
**State:** Riverpod.

## Proje kuralları
- Ana geliştirme dalı **develop** (main değil). Commit/push öncesi kurucuya sor.
- v2 program defterleri: `../workspace/PROGRESS.md` + `DEFTER.md` — oturuma başlarken OKU.
- iOS build iCloud tuzağı: `build/` symlink → `~/lifeos_buildout` (bkz. vault `30 Deneyimler`).
