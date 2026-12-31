# YULAlab — yerel Codex girişi

Önce [bu reponun tek yerel ürün/güvenlik kaynağını](CLAUDE.md) oku. CLAUDE.md içindeki yerel bilgiler Codex ve Claude için aynıdır; teknik yöntemi model seçer, dosya işlem yetkisi üretmez.

Bu bölümler Codex ve diğer kod ajanları içindir; kısa tutulur. Çelişkide CLAUDE.md doğrudur.

## Yığın
- Flutter 3.47.5 (CI'ın sabitlediği sürüm), Dart `>=3.12.0 <4.0.0` · durum yönetimi: Riverpod (`flutter_riverpod`).
- Depolama: Hive (`hive_ce`) offline-first kaynak; Drift + SQLCipher; Supabase (`supabase_flutter`) opsiyonel bulut senkronu.
- Kurulum: `flutter pub get --enforce-lockfile` · Analiz: `flutter analyze --fatal-warnings --no-fatal-infos` · Test: `flutter test --reporter compact` (CI satırları, `.github/workflows/ci.yml`).
- Mimari kapısı (CI, `architecture.yml`): `bash tool/architecture_check.sh`. Katman kuralı: `lib/domain/` data katmanını ve Drift'i import etmez; DI yalnız `lib/app/di/`.

## Kurallar
- **Minimal diff:** yalnız istenen dosyalara dokun; biçimlendirme ya da yeniden adlandırma turu yapma.
- Yerelleştirme: metinler `lib/l10n/app_*.arb` (şablon `app_en.arb`, ayarlar `l10n.yaml`); anahtar adı camelCase ve özellik önekli (`brainSetupSkipButton`). Ürün dili 14'tür (`AppLocale.supported`); `es_419`, `pt_BR`, `zh_Hans` türetilmiş takma adlardır, ayrı dil seçeneği değildir. Ekledikten sonra `flutter gen-l10n`; yeni anahtarı tüm dillere ekle, çeviri yoksa İngilizce bırak. Katalog üretimi kapısı: `python3 tool/generate_catalog_locales.py --app-root . --check`.
- Testler: `test/` altında (`test/domain`, `test/features`, `test/core` …); yeni davranışa test ekle; mevcut testi silme ya da atlatma.
- Bitirmeden: analiz ve test temiz olmalı; çıktının son 5 satırını rapora koy.
- Dal akışı: iş dalı → PR → main (sürüm dalları `release/*`). Değişiklik, yeşil CI ve incelemeden sonra iş emrinin adını verdiği tarafça normal merge commit ile birleştirilir; iş emri ad vermiyorsa ajan birleştirmez. Deploy ve mağaza işi proje sahibindedir.

## Dokunulmaz (yalnız açık talimatla)
- Sır dosyaları (`.env*`, anahtarlar, `~/.secrets`, `~/.appstoreconnect`), imzalama ve fastlane yapılandırması.
- `supabase/migrations/` ve `supabase/functions/` (Edge Function deploy'u kurucu onayı ister), `ai_gateway_private.policy` (fiyat ve kota).
- AI bayrağı `ENABLE_AI_GATEWAY` (`lib/core/config/ai_config.dart`): varsayılanı değiştirme.
- Mağaza ürün kimlikleri (`lifeos.premium.monthly`, `lifeos.premium.yearly`), fiyat, abonelik, mağaza meta verisi ve sürüm numarası (`pubspec.yaml` `version`).
- Burun Farkı ve Iron Bank.
