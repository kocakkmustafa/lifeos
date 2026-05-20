# LifeOS Deploy Runbook

**v1.5.0** · **14 Mayıs 2026**

Bu doküman App Store / Google Play submission için adım adım kılavuzdur. Sırayla uygula.

---

## Faz 1 — Supabase Backend (30 dk)

### 1.1 Yeni Supabase Projesi Oluştur (LifeOS Production)

`kocakmkaan@gmail.com's Project` şu an INACTIVE. Yeni bir production projesi öneriyorum:

1. https://supabase.com/dashboard/new → "New Project"
2. Name: `lifeos-prod`
3. Region: `eu-central-1` (Frankfurt — GDPR + düşük gecikme TR için)
4. Password: güçlü bir şifre kaydet (1Password/Bitwarden'a)
5. Plan: **Free** (başlangıç için) — sonra Pro'ya geç

### 1.2 Migration'ları Apply Et

Yeni projede SQL Editor'a sırayla yapıştır + run:

```bash
# Sıra ÖNEMLİ — bağımlılık var
1. supabase/migrations/20260131_mvp_trackers_rls.sql
2. supabase/migrations/20260212_secure_rls.sql
3. supabase/migrations/20260512_households.sql
4. supabase/migrations/20260514_cascade_delete_user.sql  ← YENİ
```

Alternatif (CLI varsa):
```bash
cd /Users/mustafakaankocak/Documents/YULAlab-AI/Projects/Apps/LifeOS
supabase link --project-ref <your-project-ref>
supabase db push
```

### 1.3 Edge Function Deploy

```bash
cd supabase
supabase functions deploy delete-account
supabase functions deploy apple-asn-v2  # (zaten varsa)
supabase functions deploy google-rtdn   # (zaten varsa)
```

### 1.4 Dashboard Ayarları (Manuel)

**Database → SSL Configuration:**
- [ ] "Enforce SSL Connections" → **ON** (b5)

**Database → Network Restrictions** (b7):
- [ ] Eğer mobile-only app ise, bırakabilirsin (mobile IP'ler değişken)
- Eğer admin paneli varsa, sadece o IP'leri whitelist'le

**Auth → Settings:**
- [ ] "Confirm email" → **ON** (a2)
- [ ] "Enable signups" → ON
- [ ] "Minimum password length" → 8

**Auth → SMTP Settings** (e2):
- [ ] Resend / SendGrid / AWS SES hesap aç
- [ ] Custom SMTP host + port + creds gir
- [ ] Sender email: `noreply@yulalab.com` (domain bağlı olmalı)
- [ ] Test mail gönder

**Auth → URL Configuration:**
- Site URL: `https://lifeos-legal.vercel.app`
- Redirect URLs: `io.supabase.lifeos://reset-password`, `https://lifeos-legal.vercel.app/auth/callback`

**Authentication → Multi-Factor Authentication:**
- [ ] MFA için seçenek aç (opsiyonel ama önerilen)

### 1.5 Advisor Kontrolleri

**Dashboard → Advisors → Security Advisor** (b6):
- [ ] Tüm kırmızı uyarıları sıfırla (RLS missing, function search_path vb.)

**Dashboard → Advisors → Performance Advisor** (d6):
- [ ] Missing index uyarılarını incele, gerekenler için CREATE INDEX

**Dashboard → Logs → API** (d4):
- [ ] Son 24 saat'te 500/403 hatası var mı kontrol et

### 1.6 Account MFA (b8)

Supabase hesabında:
- [ ] Settings → Security → Enable 2FA (Authenticator app)

---

## Faz 2 — Static Web Pages (15 dk)

### 2.1 GitHub Pages

LifeOS repo'da `docs/legal/` klasörü hazır. GitHub Pages aktif et:

1. GitHub → `kocakkmustafa/lifeos` → Settings → Pages
2. Source: **Deploy from branch**
3. Branch: `main` · Folder: `/docs`
4. Save
5. Birkaç dakika sonra:
   - Privacy: `https://kocakkmustafa.github.io/lifeos/legal/`
   - Terms: `https://kocakkmustafa.github.io/lifeos/legal/terms.html`

### 2.2 Custom Domain (opsiyonel)

`lifeos.app` domain'in varsa:
1. GitHub Pages → Custom domain → `lifeos.app`
2. DNS provider'da CNAME → `kocakkmustafa.github.io`
3. Settings'te HTTPS enforce

### 2.3 Mail Sender Domain (e3, e4)

`noreply@yulalab.com` için:
1. Resend → Domains → Add Domain → `yulalab.com` (zaten eklendi)
2. DNS provider'da SPF + DKIM kayıtlarını ekle
3. mail-tester.com'a test mail gönder → 10/10 hedefle

---

## Faz 3 — Build Configuration (10 dk)

### 3.1 Build Secrets

LifeOS'in CI workflow'unu güncellemek için GitHub Secrets ekle:

`kocakkmustafa/lifeos` → Settings → Secrets and variables → Actions → New secret:

| Secret Name | Value |
|-------------|-------|
| `SUPABASE_URL` | `https://<project-ref>.supabase.co` |
| `SUPABASE_ANON_KEY` | anon key (NOT service_role!) |
| `GEMINI_API_KEY` | Google AI Studio'dan al |
| `SENTRY_DSN` | sentry.io → Project → Settings → Client Keys |

### 3.2 Local Build (test için)

```bash
cd /Users/mustafakaankocak/Documents/YULAlab-AI/Projects/Apps/LifeOS

# Sentry DSN ile build
flutter build macos --release \
  --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ... \
  --dart-define=GEMINI_API_KEY=AIza... \
  --dart-define=SENTRY_DSN=https://...@sentry.io/...
```

### 3.3 iOS Release Build

```bash
flutter build ipa --release \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=... \
  --dart-define=GEMINI_API_KEY=... \
  --dart-define=SENTRY_DSN=...
```

Bu komut `build/ios/ipa/lifeos.ipa` üretir.

### 3.4 Android Release Build

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=... \
  # ... same dart-defines
```

`build/app/outputs/bundle/release/app-release.aab` üretir.

---

## Faz 4 — TestFlight + Internal Testing (45 dk)

### 4.1 Apple Developer Account

1. https://developer.apple.com/account → $99/yıl üyelik
2. Identifiers → App IDs → New (`com.mustafakaankocak.lifeos`)
3. Capabilities: Push Notifications, HealthKit, In-App Purchase

### 4.2 App Store Connect

1. https://appstoreconnect.apple.com → My Apps → +
2. New App:
   - Platform: iOS
   - Name: LifeOS
   - Primary Language: Turkish
   - Bundle ID: `com.mustafakaankocak.lifeos`
   - SKU: `lifeos-001`

### 4.3 In-App Purchase Ürünleri

App Store Connect → LifeOS → In-App Purchases → + (Subscription Group: `LifeOS Premium`):

| Product ID | Type | Price |
|------------|------|-------|
| `com.mustafakaankocak.lifeos.plus.monthly` | Auto-Renewable Subscription | $8.90/month |
| `com.mustafakaankocak.lifeos.pro.monthly`  | Auto-Renewable Subscription | $17.90/month |

Notlar:
- Yearly ve lifetime SKU'ları v1.5.0 ile kaldırıldı. Tek dönem: aylık.
- Subscription Group adı: **LifeOS Premium** (her iki SKU aynı grupta — Apple
  tier upgrade/downgrade akışını kendi yönetir).
- Pro tier'ı paywall'da "ÖNERİLEN" badge ile öne çıkıyor.
- Reference Name: `LifeOS Plus Monthly` ve `LifeOS Pro Monthly`.
- Display Name (TR): `LifeOS Plus — Aylık`, `LifeOS Pro — Aylık`.
- Display Name (EN): `LifeOS Plus — Monthly`, `LifeOS Pro — Monthly`.

### 4.4 Upload Build to TestFlight

```bash
# Xcode Organizer ile veya:
xcrun altool --upload-app -f build/ios/ipa/lifeos.ipa \
  --type ios \
  --apiKey <KEY_ID> \
  --apiIssuer <ISSUER_ID>
```

TestFlight'ta build görünene kadar 15-30 dk bekleyebilir.

### 4.5 Internal Testing

1. TestFlight → Internal Testing → New Group
2. Email'ler ekle (kendi + test ekibi)
3. Build seç → Distribute
4. iOS cihazda TestFlight app'inden install

---

## Faz 5 — App Store Submission (30 dk)

`docs/store/APP_STORE_CONNECT.md` dosyasında her şey hazır:

1. App Information → kopyala yapıştır
2. Pricing → Free (premium IAP içinde)
3. App Privacy → Privacy Nutrition Label sorularını yanıtla
4. Age Rating → form (doc'ta hazır)
5. Version Information → description, keywords, screenshots
6. App Review Information → demo hesap + notes
7. **Submit for Review**

Apple review süresi: ortalama 24-48 saat.

---

## Faz 6 — Google Play Console (45 dk)

### 6.1 Google Play Developer Account

1. https://play.google.com/console → $25 lifetime
2. Account verification (kimlik + adres)

### 6.2 New App

1. Create app → LifeOS
2. Default language: Turkish
3. App or game: App
4. Free or paid: Free

### 6.3 App Content (Mandatory Forms)

- [ ] Privacy Policy URL ekle: `https://kocakkmustafa.github.io/lifeos/legal/`
- [ ] App access (test hesabı varsa: demo@yulalab.com / DemoLifeOS2026!)
- [ ] Ads → No
- [ ] Content rating questionnaire (yaklaşık Apple'a benzer)
- [ ] Target audience → 13+
- [ ] Data safety → benzer Apple Privacy Label

### 6.4 Subscriptions

Monetize → Subscriptions → Create:
- Same 3 products as Apple

### 6.5 Upload AAB

1. Production → Create new release
2. Upload `app-release.aab`
3. Release notes (Turkish) yapıştır
4. Review → Start rollout

Google review: ~1-3 gün.

---

## Faz 7 — Production Smoke Tests (30 dk)

Production'a deploy ettikten sonra:

### 7.1 Mail flow
- [ ] Yeni hesap → confirmation mail geliyor mu?
- [ ] mail-tester.com → 10/10
- [ ] Spam'e düşmüyor mu?

### 7.2 Auth flow
- [ ] Sign up → email confirm → sign in çalışıyor
- [ ] Şifremi unuttum → mail geliyor → reset link çalışıyor
- [ ] Sign out + tekrar sign in

### 7.3 Subscription flow
- [ ] Sandbox hesapla satın al
- [ ] Webhook (apple-asn-v2 / google-rtdn) tetiklenmiş mi (Edge Function logs)
- [ ] PremiumService.tier değişti mi (Settings'te kontrol)
- [ ] Restore Purchases çalışıyor mu

### 7.4 Account delete
- [ ] Hesap sil → "SİL" yaz → onayla
- [ ] Edge Function logs'ta hata yok
- [ ] Aynı email ile tekrar kayıt olabiliyor (cascade temizlendi)

### 7.5 Offline davranış
- [ ] WiFi kapat → uygulama crash etmiyor
- [ ] Banner görünüyor "Çevrimdışı..."
- [ ] WiFi aç → veriler sync oluyor

### 7.6 Data isolation
- [ ] Hesap A oluştur → tracker ekle
- [ ] Hesap B ile aynı cihazda giriş yap → A'nın verilerini göremiyor

---

## EK: Yararlı komutlar

```bash
# Build durumunu kontrol
flutter doctor -v

# Bağımlılık güncelleme (dikkatli kullan)
flutter pub upgrade --major-versions

# iOS build cache temizle
cd ios && pod deintegrate && pod install && cd ..

# Android build cache temizle
cd android && ./gradlew clean && cd ..

# Tam temizlik
flutter clean && flutter pub get
```

---

## Bloker durumda checklist

- **Apple build reddedilirse:** Review Notes'a demo hesap ekledin mi? Privacy URL aktif mi? Restore Purchases görünüyor mu?
- **Google build reddedilirse:** Privacy Policy URL aktif mi? Target API level güncel mi?
- **Build fail:** Sentry DSN env'i geçirdin mi? `.env` dosyası lokalde var mı?
- **Supabase RLS hatası:** `auth.uid()` policy'leri kontrol et, Edge Function service_role kullanıyor mu?

İletişim: kocakmkaan@gmail.com
