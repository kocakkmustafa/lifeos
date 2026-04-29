# LifeOS — Production Deploy Guide

**Hedef:** App Store + Google Play Store v1.0.0 (build 3) sürümü.
**Repo durumu:** v1.0 launch hazır. UI yenilemesi (Claude Design çıktısı) tamamlandığında screenshot'lar çekilip submit edilebilir.

---

## 1. Mevcut Hazırlık Durumu — Özet

| Alan | Durum | Notlar |
|------|-------|--------|
| Code build (debug) | ✅ Geçti | `flutter build apk --debug` OK |
| Code build (release smoke) | ✅ CI'da geçer | `android_release_smoke` + `ios_release_smoke --no-codesign` workflow'da |
| `flutter analyze` | ✅ 0 issue | `--fatal-warnings` ile CI gate var |
| `flutter test` | ✅ Geçti | Unit + widget test |
| Premium gating | ✅ Disabled (v1.0) | `kPremiumGatingEnabled = false`, tüm feature'lar free tier'da |
| iOS bundle ID | ✅ `com.mustafakaankocak.lifeos` | Info.plist + project.pbxproj uyumlu |
| Android applicationId | ✅ `com.mustafakaankocak.lifeos` | build.gradle.kts + Kotlin source path uyumlu |
| Android signing | 🟡 Keystore var (`android/app/key.jks`) | `key.properties` Mustafa elle dolduracak |
| iOS signing | 🟡 Otomatik (Xcode-managed) | DEVELOPMENT_TEAM + provisioning profile App Store Connect'te |
| iOS ExportOptions.plist | ✅ `ios/ExportOptions.plist` | App Store distribution config |
| Privacy + Terms hosting | 🟡 Site iskelet hazır | Mustafa `lifeos-policies` repo açıp Pages enable edecek |
| App Store metadata | ✅ Hazır | Subtitle 28 char, gerçek URL'ler, doğru Cloud Sync wording |
| Play Store metadata | ✅ Hazır | Aynı |
| Permission rationale | ✅ TR-tutarlı | iOS Info.plist + Android manifest |
| L10n | ✅ 10 dil × 49 anahtar senkron | tr, en, de, fr, es, pt, ru, ar, ja, ko |
| Sentry | 🟡 Hook hazır, paket eklenmedi | `docs/SENTRY_SETUP.md` v1.1 aktivasyon talimatı |
| Screenshots | ⏳ UI yenilenmesi sonrası | Claude Design çıktısı bittikten sonra |
| Feature graphic (1024×500) | ⏳ Sonra | Marketing assets ile |
| Promotional video | ⏳ Sonra | Opsiyonel |

> 🟡 = Mustafa'nın elle yapacağı adım. ⏳ = Sonradan, UI bağımlı.

---

## 2. Mustafa'nın Elle Yapması Gereken Adımlar

### 2.1 Privacy + Terms Sitesi (CRITICAL — submission'dan önce)

```bash
# 1. lifeos-policies repo aç (GitHub)
gh repo create kocakkmustafa/lifeos-policies --public --description "Privacy & terms for LifeOS" --confirm

# 2. Site içeriğini push et
gh repo clone kocakkmustafa/lifeos-policies ~/Documents/lifeos-policies
cp -R policies-site/. ~/Documents/lifeos-policies/
cd ~/Documents/lifeos-policies
git add -A
git commit -m "Initial site"
git push origin main

# 3. GitHub Pages aktive et:
# Settings → Pages → Source: Deploy from a branch → main / (root) → Save

# 4. Doğrulama (1-2 dakika sonra)
curl -sI https://kocakkmustafa.github.io/lifeos-policies/privacy.html | head -1   # HTTP/2 200
curl -sI https://kocakkmustafa.github.io/lifeos-policies/terms.html | head -1     # HTTP/2 200
curl -sI https://kocakkmustafa.github.io/lifeos-policies/support.html | head -1   # HTTP/2 200
```

**Detay:** `policies-site/README.md` içinde tam yönerge.

### 2.2 Apple Developer Setup

1. **Apple Developer Program** kaydı — `https://developer.apple.com/programs/` ($99/yıl).
2. **App Store Connect** proje:
   - Yeni uygulama → Bundle ID: `com.mustafakaankocak.lifeos`
   - Tip: iOS App
   - Birincil dil: Türkçe (Turkey)
   - SKU: `lifeos-001`
3. **Certificates, Identifiers & Profiles:**
   - App ID: `com.mustafakaankocak.lifeos` register
   - Capability: HealthKit, Background Modes (yoksa eklenecek)
   - Provisioning Profile: App Store distribution
4. **Xcode signing:**
   - `ios/Runner.xcworkspace` aç → Signing & Capabilities
   - Team: Mustafa Kaan Koçak
   - Automatic signing ON
   - Bundle ID: `com.mustafakaankocak.lifeos`
   - HealthKit capability ekle

### 2.3 Google Play Developer Setup

1. **Google Play Console** hesabı — `https://play.google.com/console` ($25 tek seferlik).
2. **Yeni app** oluştur:
   - İsim: LifeOS
   - Default language: Türkçe (TR)
   - Type: App
   - Free / Paid: Free (v1.0)
3. **Upload key (App Signing):**
   - Yeni keystore üretin (zaten elimizde `android/app/key.jks` var, 2.7KB).
   - `keytool -list -v -keystore android/app/key.jks` → SHA1/SHA256 fingerprint çıkar.
   - Play Console → App Signing → Upload key.
4. **`android/app/key.properties` doldur** (gitignore'da):
   ```
   storePassword=<gerçek-şifre>
   keyPassword=<gerçek-şifre>
   keyAlias=<alias-adı>     # genelde "upload"
   storeFile=key.jks
   ```

### 2.4 GitHub Secrets (CI release pipeline için)

GitHub repo → Settings → Secrets and variables → Actions:

| Secret | Değer | Kullanan |
|--------|-------|----------|
| `ANDROID_KEYSTORE_BASE64` | `base64 -i android/app/key.jks` çıktısı | Android signed release CI |
| `ANDROID_KEY_PROPERTIES` | `key.properties` dosyasının base64'lü içeriği | Android signed release CI |
| `APPSTORE_API_KEY_ID` | App Store Connect API Key ID | iOS upload CI |
| `APPSTORE_API_ISSUER_ID` | API Issuer ID | iOS upload CI |
| `APPSTORE_API_PRIVATE_KEY` | API Private Key (.p8 base64'lü) | iOS upload CI |
| `GEMINI_API_KEY` | Google AI Studio API key | Production build inject |
| `SUPABASE_URL` | Supabase project URL | Production build inject |
| `SUPABASE_ANON_KEY` | Supabase anon key | Production build inject |

> CI workflow şu an manuel: signed release job v1.1'de eklenecek. Şimdilik release build local Mac'te yapılır.

### 2.5 Screenshots

UI yenilemesi (Claude Design 9 teslim) tamamlandıktan sonra:

**iOS gerekli boyutlar:**
- iPhone 6.7" (1290×2796) — iPhone 14 Pro Max
- iPhone 6.5" (1242×2688) — iPhone 11 Pro Max
- iPad 12.9" (2048×2732)

**Android:**
- Phone (1080×1920 minimum, en az 2 görsel)
- 7-inch tablet (1024×600)
- 10-inch tablet (1280×800)

**Önerilen ekranlar (V2 design'a göre):**
1. /today — Günün akışı
2. /home — 5 alan satırı
3. /health — Tabs + günlük plan
4. /finance — Net değer + portföy
5. /education — Pomodoro
6. /life — Hizalama
7. /vehicle — Yakıt + servis
8. /ai-companion — Multi-agent chat

---

## 3. Build & Submit Komutları

### 3.1 Android — Release App Bundle

```bash
# Pre-flight (lokal smoke)
flutter clean
flutter pub get
flutter analyze
flutter test

# Production build
flutter build appbundle --release \
  --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY" \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"

# Çıktı:
ls build/app/outputs/bundle/release/app-release.aab

# Upload (manuel — Play Console → Release → Production)
# Veya CLI:
# bundletool install-apks ...
```

### 3.2 iOS — App Store Connect

```bash
# Pre-flight
flutter clean
flutter pub get

# Production build (creates .xcarchive)
flutter build ipa --release \
  --export-options-plist=ios/ExportOptions.plist \
  --dart-define=GEMINI_API_KEY="$GEMINI_API_KEY" \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"

# Çıktı:
ls build/ios/ipa/LifeOS.ipa

# Upload to TestFlight
xcrun altool --upload-app \
  --type ios \
  --file build/ios/ipa/LifeOS.ipa \
  --apiKey "$APPSTORE_API_KEY_ID" \
  --apiIssuer "$APPSTORE_API_ISSUER_ID"
```

### 3.3 macOS — Mac App Store (opsiyonel, v1.1+)

Mac App Store submission ayrı provisioning gerektirir. v1.0'da kapsam dışı.

---

## 4. Release Akışı (TestFlight + Internal Testing)

### Step 1: Internal release
- iOS: TestFlight Internal Testers (max 100 kişi)
- Android: Internal testing track (manuel email davet)

**Süre:** 24 saat içinde gözden geçirilir.

### Step 2: External / Beta
- iOS: TestFlight External Testers (max 10K kişi, App Review gerekir, 1-2 gün)
- Android: Closed testing → Open testing

**Süre:** 1-3 gün.

### Step 3: Production
- iOS: App Store Review (24-48 saat tipik, ilk gönderim daha uzun)
- Android: Production release (genelde 1-3 gün)

---

## 5. Post-Launch Checklist (ilk 7 gün)

### Gün 0 (launch günü)
- [ ] Crash report'ları kontrol et (Sentry varsa, yoksa dashboard'lar)
- [ ] App Store Connect / Play Console review status
- [ ] İlk 10 kullanıcının uygulamayı açtığını doğrula (Supabase logs)
- [ ] Privacy/Terms URL'leri canlı erişilebilir mi

### Gün 1-3
- [ ] User feedback channel (e-posta) yanıtla
- [ ] App Store/Play Store rating dağılımı
- [ ] Negatif review'larda ortak şikayet var mı (örn. permission rationale yetersiz)
- [ ] Crash-free user oranı %99+ olduğunu doğrula

### Gün 4-7
- [ ] Hotfix gerekiyor mu (v1.0.1 versionCode bump)
- [ ] v1.1 roadmap güncelle (Sentry aktivasyonu, premium gating, screenshot'lar A/B)

---

## 6. v1.1 İçin Erteliyor Olduklarımız

| Madde | Sebep | Tahmini effort |
|-------|-------|----------------|
| Sentry / crash tracking | Binary lean, hesap yok | 30 dk (`docs/SENTRY_SETUP.md`) |
| Premium IAP wire-up | Monetization önce ürün | 1-2 hafta (RevenueCat + App Store + Play Console) |
| Bloodwork DAO (Drift table) | UI yenilemesi sonrası | 4-6 saat |
| Today task toggle (DB-backed) | UI yenilemesi sonrası | 2-3 saat |
| Pomodoro ambient sound | Asset gerekiyor | 1-2 saat (asset üret + playback) |
| Mac App Store | Provisioning ayrı | 1 gün |

---

## 7. Acil Durum / Rollback

**Production'da kritik bug bulunursa:**

1. **App Store:** "Reject this binary" → yeni build yükle. Tipik 30 dk.
2. **Play Store:** Yeni release halt → yeni AAB yükle. Tipik 1 saat.
3. **Hotfix versiyon:** `pubspec.yaml` build number bump (1.0.0+3 → 1.0.0+4), CHANGELOG güncelle.
4. **Hotfix branch:** `claude/hotfix-v1.0.1` → fix → PR → merge → tag v1.0.1 → re-deploy.

---

## 8. İletişim Kanalları

| Konu | Kanal |
|------|-------|
| Genel destek | kocakmkaan@gmail.com |
| Crash / kritik bug | E-posta başlığı: "URGENT" |
| Apple Developer / App Store | https://developer.apple.com/contact/ |
| Google Play | https://support.google.com/googleplay/android-developer |
| Sentry / izleme | (v1.1 sonra) |

---

**Son güncelleme:** 2026-04-29 — v1.0.0+3 hardening complete.
