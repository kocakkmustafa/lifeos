# Store Release Checklist — LifeOS v1.0

> Detaylı talimat için `docs/DEPLOY_GUIDE.md` dosyasına bakın. Bu dosya hızlı pre-flight kontrol listesidir.

## Pre-flight (her release öncesi)

### Code health
- [ ] `flutter clean && flutter pub get`
- [ ] `flutter analyze` → 0 issue
- [ ] `flutter test` → tüm yeşil
- [ ] Release smoke build → `./scripts/release_build_smoke.sh`
- [ ] Versioning bump: `pubspec.yaml` version → `CHANGELOG.md` güncel

### Branding & Assets
- [ ] App icon set güncel (iOS 1024×1024 + Android 512×512)
- [ ] Feature graphic (1024×500) hazır — Play Store
- [ ] Screenshots çekildi (en az 4 ekran × her cihaz boyutu)

### Privacy / Compliance
- [ ] Privacy Policy canlı: https://kocakkmustafa.github.io/lifeos-policies/privacy.html
- [ ] Terms of Service canlı: https://kocakkmustafa.github.io/lifeos-policies/terms.html
- [ ] Settings → Privacy ekranında policy linkleri çalışıyor
- [ ] iOS `ITSAppUsesNonExemptEncryption = false` (export compliance)
- [ ] Android `usesCleartextTraffic = false` (HTTPS-only)
- [ ] iOS `Runner/PrivacyInfo.xcprivacy` mevcut + `plutil -lint` temiz (Apple May 2024 zorunlu)
- [ ] Medikal disclaimer ekranı `/disclaimer` ilk açılışta çıkıyor; kabul edilmeden ana ekran açılmıyor
- [ ] Sentry DSN `--dart-define=SENTRY_DSN=...` build script'inde geçiliyor (production)
- [ ] Sentry'de event geliyor (debug build + crash test ile doğrulandı)

### iOS Signing
- [ ] Apple Developer Team ID Xcode'da seçili
- [ ] Provisioning profile current (App Store distribution)
- [ ] Bundle ID `com.mustafakaankocak.lifeos`
- [ ] `ios/ExportOptions.plist` mevcut

### Android Signing
- [ ] `android/app/key.properties` dolu (gitignore)
- [ ] `android/app/key.jks` mevcut
- [ ] Application ID `com.mustafakaankocak.lifeos`
- [ ] versionCode artırılmış (`pubspec.yaml` build number)

### Premium / Monetization (v1.0)
- [ ] `PremiumService.kPremiumGatingEnabled = false` (v1.0 launch)
- [ ] `PremiumService.kDevMode = false` (production)
- [ ] Tüm 8 premium feature `_freeFeatures` set'inde

### Permissions
- [ ] iOS Info.plist usage description'ları TR-uyumlu
- [ ] Android manifest health permissions tam
- [ ] App ilk açılışta gereksiz izin istemiyor (HealthKit/Camera/Mic opsiyonel)

## Build Komutları

```bash
# Android release
flutter build appbundle --release \
  --dart-define=GEMINI_API_KEY=$GEMINI_API_KEY \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# iOS release (macOS gerekli)
flutter build ipa --release \
  --export-options-plist=ios/ExportOptions.plist \
  --dart-define=GEMINI_API_KEY=$GEMINI_API_KEY \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# macOS release
flutter build macos --release
```

## Smoke Test (5–10 dakika, her release sonrası)

- [ ] App açılır, splash + onboarding gösterilir
- [ ] Auth ekranı responsive (login/signup)
- [ ] Home dashboard 5 alan satırı görünür
- [ ] Today screen — quick add chips çalışıyor
- [ ] Bir health log girişi (kilo veya öğün) DB'ye yazıldı
- [ ] Bir finance işlem girişi yazıldı
- [ ] Settings → Privacy → Policy linkleri tarayıcıda açıldı
- [ ] Settings → Backup & Restore çalışıyor (export → CSV/JSON)
- [ ] Tema toggle (light/dark) çalışıyor
- [ ] Logout + re-login fluent
- [ ] App killed → re-open → state korunuyor

## Submit

### iOS (TestFlight → App Store)
1. Xcode → Product → Archive
2. Distribute App → App Store Connect → Upload
3. App Store Connect → TestFlight → Internal Testers
4. App Store Connect → Submit for Review

### Android (Internal → Production)
1. Play Console → Release → Internal testing → Upload AAB
2. Internal testers test
3. Promote to Closed Testing → Open Testing → Production

## Post-Submit

- [ ] App Review status takip et
- [ ] User feedback channel (e-posta) açık
- [ ] Crash dashboard kontrolü (Sentry v1.1)
- [ ] İlk 7 gün rating + review takibi
