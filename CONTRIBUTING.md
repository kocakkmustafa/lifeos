# Contributing to LifeOS

LifeOS, kullanıcının tüm yaşam alanlarını tek bir uygulamada birleştirmeyi amaçlayan
**offline-first** bir Flutter mobil uygulamasıdır. Kişisel veri korunması ve
mimari bütünlük öncelikli kurallarımızdır — bu rehberi katkıdan önce okuyun.

## İçindekiler

- [Hızlı başlangıç](#hızlı-başlangıç)
- [Geliştirme akışı](#geliştirme-akışı)
- [Mimari kuralları](#mimari-kuralları)
- [Kod stili](#kod-stili)
- [Testler](#testler)
- [Pull Request süreci](#pull-request-süreci)
- [Commit mesaj formatı](#commit-mesaj-formatı)
- [Sürüm yönetimi](#sürüm-yönetimi)

## Hızlı başlangıç

```bash
# 1. Fork ve clone
git clone git@github.com:<username>/lifeos.git
cd lifeos

# 2. Dependencies
flutter pub get --enforce-lockfile
bash tool/ci_local_rust_pubget.sh "$PWD"   # rust/ ayrı bir pakettir
# Üretilen dosyalar depodadır; Drift/Hive/Freezed modeli değişince: dart run build_runner build

# 3. Çalıştır (ayarsız: bulut kapalı, uygulama tamamen çevrimdışı)
flutter run

# 4. Kendi Supabase projenle (gerekiyorsa)
cp .env.example .env   # SUPABASE_URL ve SUPABASE_ANON_KEY değerlerini yaz
bash scripts/run_device.sh -d <cihaz>   # .env'i okur; `flutter run` kendisi okumaz
# Ayar adlarının tek listesi: tool/policy/build_settings.json (listede olmayan ad derlemeyi durdurur)
```

## Geliştirme akışı

1. Bir issue seç (veya yeni issue aç).
2. `main` branch'inden yeni branch oluştur:
   - `feat/<short-desc>` — yeni özellik
   - `fix/<short-desc>` — bug fix
   - `chore/<short-desc>` — build/CI/deps
   - `refactor/<short-desc>` — davranış değiştirmeyen düzenleme
3. Küçük, atomik commit'ler at (Conventional Commits formatında).
4. PR aç → CI yeşil → review → merge.

## Mimari kuralları

LifeOS **clean architecture** kullanır ve katman ayrımı **CI'da otomatik kontrol
edilir** (`tool/architecture_check.sh` + `.github/workflows/architecture.yml`).

```
lib/
├── app/         # Routing, AppShell, DI composition root
│   └── di/      # ⚠ Tüm provider tanımları sadece burada
├── core/        # DB, services, config, hata yönetimi
├── domain/      # Entities, use cases, repository INTERFACE'leri
│   └── ⚠ Drift, data/, core/database/, *_impl import edilemez
├── data/        # Repository implementasyonları, mappers, datasources
└── features/    # Feature modülleri
    └── <feature>/
        ├── domain/      # entities, services
        ├── data/        # repos, datasources
        └── presentation/ # screens, widgets
```

### Yasak importlar (`lib/domain/` katmanında)

```dart
// ❌ ASLA
import 'package:lifeos/data/...';
import 'package:lifeos/core/database/...';
import 'package:drift/drift.dart';

// ✅ DOĞRU
import 'package:lifeos/domain/repositories/health_repository.dart';
```

CI'daki kural:
```bash
rg "import.*(data/|core/database|drift|_impl)" lib/domain
```
Bu komut **0 satır döndürmelidir.**

## Kod stili

- **Lint kuralları**: `analysis_options.yaml` — `flutter_lints` aktif (sürüm `pubspec.yaml`)
- **Format**: `dart format .`
- **Yorumlar**: WHAT değil WHY. İyi isimlendirilmiş kodun yorum gerektirmesi gerekmez.
- **Dosya başına maksimum**: ~500 satır. Daha fazlaysa böl.
- **Privatelik**: yardımcı fonksiyonlar `_` prefix'i alır.
- **Material 3**: tema sistemi (`GlassTheme`) kullanılır, doğrudan `Color(0xFF...)` yerine.
- **Localization**: hard-coded Türkçe string yok — `lib/l10n/app_*.arb` kullanın.

## Testler

```bash
flutter test                                         # tüm unit + widget testleri
flutter test test/architecture_test.dart             # mimari kontrolleri
flutter test integration_test/ --dart-define=E2E=true # E2E, cihaz ya da simülatör ister; CI koşmaz
```

### Test piramidi

| Katman | Hedef coverage | Notlar |
| --- | --- | --- |
| Pure logic (services, repos, computations) | ~80%+ | unit test, fake repo |
| Widgets / providers | ~60% | widget test + ProviderContainer |
| E2E flows | "happy path" minimum | integration_test |

## Pull Request süreci

1. Branch ismi convention'a uyar.
2. CI yeşil olmalı (`flutter analyze` + `flutter test` + architecture check + smoke build).
3. PR template tam doldurulmalı.
4. Ekran değişikliği varsa **before/after screenshots** ekle.
5. Yeşil CI ve incelemeden sonra, iş emrinin adını verdiği taraf (iş emri yoksa maintainer) normal merge commit ile birleştirir; squash ve rebase yapılmaz. Dağıtım (deploy) ve mağaza işi proje sahibindedir.

### CI yeşili için minimum

- [ ] `flutter analyze --fatal-warnings --no-fatal-infos` → temiz (bilgi satırları düşürmez)
- [ ] `flutter test` → tüm yeşil
- [ ] Architecture check: 0 violation
- [ ] Smoke build (debug APK + AAB stub keystore + iOS no-codesign): 3'ü de yeşil

## Commit mesaj formatı

[Conventional Commits](https://www.conventionalcommits.org/) kullanıyoruz:

```
<type>(<scope>): <subject>

<body>

<footer>
```

| Type | Anlamı |
| --- | --- |
| `feat` | yeni özellik |
| `fix` | bug fix |
| `refactor` | davranış değiştirmeyen kod düzenlemesi |
| `perf` | performans iyileştirmesi |
| `chore` | build, CI, deps |
| `docs` | sadece dokümantasyon |
| `test` | sadece test |
| `style` | formatlama |

Örnekler:

```
feat(paywall): add Premium subscription products

- Free + Premium (monthly / yearly)
- StoreKit 2 + Play Billing wrapper
- Restore Purchases support

Closes #42
```

```
fix(today): resolve Drift Expression operator compile error

`import 'package:drift/drift.dart' show Value` was hiding the
Expression<bool>.& operator extension. Replaced with full import.
```

## Sürüm yönetimi

- **Semantic Versioning** (`MAJOR.MINOR.PATCH+BUILD`)
- `pubspec.yaml`'da `version:` her release commit'inde artırılır
- `CHANGELOG.md` her sürüm için "## [X.Y.Z] — YYYY-MM-DD" başlığıyla güncellenir
- Release branch: `release/vX.Y.Z`
- Tag: `vX.Y.Z` (örn. `v1.0.0`)

## Sorular?

- 💬 GitHub Discussions (henüz aktif değil)
- 📧 [kocakmkaan@gmail.com](mailto:kocakmkaan@gmail.com)
- 🔒 Güvenlik açıkları için: [SECURITY.md](SECURITY.md)
