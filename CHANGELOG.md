# Changelog

Bu dosya, LifeOS uygulamasının önemli değişikliklerini içerir.

Format [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) standardına dayanır
ve sürümleme [Semantic Versioning](https://semver.org/spec/v2.0.0.html) kurallarını
takip eder.

## [Unreleased]

### Added
- **In-App Purchase altyapısı**: StoreKit 2 (iOS) ve Play Billing v6+ (Android)
  wrapper'ı. `lib/core/services/subscription_service.dart` üzerinden 4 product
  (Plus monthly/yearly, Pro monthly/yearly) yönetimi.
- **3 tier hiyerarşi**: Free, Plus, Pro. `PremiumService.currentTier` ve
  `hasAccess(feature)` API'leri ile feature-bazlı erişim kontrolü.
- **Profesyonel paywall ekranı** (`lib/features/paywall/paywall_screen.dart`):
  - Aylık/yıllık period toggle (yıllıkta %25 indirim badge)
  - Tier kartları (Free, Plus, Pro) — Pro "En Popüler" rozetli
  - Restore Purchases (App Store Review Guideline 3.1.1 uyumlu)
  - Türkçe localization, glass theme uyumu
- **Sentry crash reporting** (`main.dart`):
  - `--dart-define=SENTRY_DSN` ile build-time DSN injection
  - `sendDefaultPii: false` (KVKK/GDPR uyumlu)
  - production'da %20, debug'da %100 trace sample rate
- **Medical disclaimer router gating**: Uygulamayı ilk açan kullanıcı tıbbi
  sorumluluk reddi onayı vermeden başka ekranlara yönlendirilemez.
- GitHub repo profesyonelleştirme:
  - Issue templates (Bug Report, Feature Request, config)
  - Pull Request template
  - CODEOWNERS, dependabot.yml, CONTRIBUTING.md, SECURITY.md, CODE_OF_CONDUCT.md
  - LICENSE (proprietary) ve bu CHANGELOG.md

### Changed
- `PremiumService` tamamen yeniden yazıldı: tek `isPremium` bool yerine
  `PremiumTier` enum (Free/Plus/Pro/Expired) ve feature-bazlı erişim katmanı.
- `paywall_sheet.dart` artık yeni `paywall_screen.dart`'a delegate ediyor —
  geriye dönük uyumluluk korunuyor.
- AndroidManifest.xml'e `com.android.vending.BILLING` izni eklendi.

### Fixed
- **Compile-blocking error** (`lib/features/today/domain/today_controller.dart:195`):
  `import 'package:drift/drift.dart' show Value;` Drift Expression operatör
  extension'larını gizliyordu. Tam Drift import'una geçildi.
- **Router'da unused import**: `medical_disclaimer_screen.dart` import ediliyor
  ama route eklenmemişti — wire edildi.
- Minor unused element / variable temizlikleri:
  - `journal_provider.dart`: unused `now`
  - `perma_service.dart`: unused `avgScore`
  - `health_platform_service_impl.dart`: unused `_isAuthorized`, `_readTypes`
  - `paywall_screen.dart`: unused `premium_service` import

### Security
- Sentry konfigürasyonu PII filtresi ile (`beforeSend` user object'i strip ediyor).

---

## [1.0.0] — 2026-04-23 (önceden release edilmiş)

### Added
- 5 yaşam alanı modülü: Health, Finance, Education, Life, Vehicle
- AI altyapısı: Gemini service, Correlation Engine, Personal Baseline,
  Weekly Digest, Smart Memory, Offline Parse Service
- Offline-first mimari: Drift + SQLCipher local DB, opsiyonel Supabase sync
- Bilimsel servisler: HRV/VO2max normalizasyonu, Monte Carlo (10K), PSQI,
  SWLS/PERMA, OKR, FSRS, ACWR, Mifflin-St Jeor BMR
- 10 dil desteği: TR, EN, AR, DE, ES, FR, JA, KO, PT, RU
- Recovery-aware streak sistemi
- Today screen: dinamik kart-bazlı günlük özet
- Home dashboard: life score gauge, domain summary grid
- Backup & Restore: encrypted database export/import
- 15 Türkçe gamification rozeti
- Material 3 + Glass Theme tasarım sistemi

### Security
- SQLCipher 4 (AES-256) DB encryption
- Hive AES-256 box encryption
- flutter_secure_storage (iOS Keychain / Android Keystore)
- HTTPS-only network policy
- Supabase RLS tüm tablolarda
- Password policy enforcement

---

## Sürüm bağlantıları

[Unreleased]: https://github.com/kocakkmustafa/lifeos/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/kocakkmustafa/lifeos/releases/tag/v1.0.0
