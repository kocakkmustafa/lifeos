# Manuel Deploy Görev Listesi — v1.0.0+1

Yazılım tarafı bitti (PR #37). Bu dosya **insan eli** gerektiren
işleri kronolojik sırayla içeriyor. Her madde tamamlanınca kutucuğu
işaretle. Eksik bilgi olduğunda madde başında belirtilmiş.

---

## 1) Apple Developer ortamı

- [ ] **Apple Developer Program üyeliği aktif** (yıllık $99). Yoksa:
      https://developer.apple.com/programs/enroll/ — bireysel hesap 1-2 gün sürebilir.
- [ ] **Xcode → Settings → Accounts** menüsünden Apple ID'ni ekle.
- [ ] Account içinde **Manage Certificates** → "+ Apple Development" ve
      "+ Apple Distribution" sertifikalarını oluştur.
- [ ] Xcode > workspace açık (`open ios/Runner.xcworkspace`):
   - `Runner` target → **Signing & Capabilities** sekmesi
   - "Automatically manage signing" işaretli
   - **Team**: kendi developer team'in seçili
   - Bundle ID: `com.mustafakaankocak.lifeos`
- [ ] **App Store Connect** → My Apps → "+" → New App:
   - Platform: iOS
   - Name: LifeOS
   - Primary language: Turkish
   - Bundle ID: `com.mustafakaankocak.lifeos`
   - SKU: `lifeos-ios-001`

## 2) Google Play Developer ortamı

- [ ] **Google Play Console hesabı** aktif (tek seferlik $25). Yoksa:
      https://play.google.com/console/signup
- [ ] **Android keystore üret** (terminalden, projenin kökünde):
      ```bash
      ./tool/generate_release_keystore.sh
      ```
      İstediği şifreyi belirle ve **password manager'a kaydet**.
      Üretilen iki dosya (`android/upload-keystore.jks` + `android/key.properties`)
      gitignore'da, repo'ya gitmiyor.
      **ÖNEMLİ:** Bu keystore'u kaybedersen Play Store hesabını
      sıfırlamadan güncelleme yayımlayamazsın. Bulut yedeği şart.
- [ ] **Play Console** → Create app:
   - App name: LifeOS
   - Default language: Türkçe
   - App or game: App
   - Free or paid: Free
   - Declaration: developer + ads + content guidelines onayla.

## 3) Sentry projesi

- [ ] https://sentry.io/signup/ — ücretsiz tier yeterli (10k event/ay).
- [ ] **Create Project** → Platform Flutter → name `lifeos`.
- [ ] DSN'i kopyala (formatı: `https://abc@xxx.ingest.sentry.io/yyy`).
- [ ] DSN'i şuralarda kullanılacak:
   - Lokal release build: `--dart-define=SENTRY_DSN=...`
   - GitHub Actions secret: repo → Settings → Secrets → Actions → "+ New" → `SENTRY_DSN`
- [ ] (Opsiyonel) `sentry-cli` ile dSYM upload: yapı sonrası
      ```bash
      sentry-cli upload-dif build/ios/archive/Runner.xcarchive/dSYMs/
      ```
      Bu olmadan crash satır numaraları gözükmez.

## 4) Privacy policy hosting

- [ ] GitHub'da `lifeos-policies` adında **public** repo aç (owner: kocakkmustafa).
- [ ] Lokal `policies-site/` klasörünün içeriğini o repo'ya kopyala:
      ```bash
      cp -r policies-site/. /tmp/lifeos-policies/
      cd /tmp/lifeos-policies
      git init && git add . && git commit -m "init"
      git branch -M main
      git remote add origin git@github.com:kocakkmustafa/lifeos-policies.git
      git push -u origin main
      ```
- [ ] GitHub repo → Settings → Pages → Source: **Deploy from a branch**
      → Branch: `main` / `(root)` → Save.
- [ ] 1-2 dakika bekle, sonra şu URL'leri tarayıcıdan aç ve 200 dön:
   - https://kocakkmustafa.github.io/lifeos-policies/
   - https://kocakkmustafa.github.io/lifeos-policies/privacy.html
   - https://kocakkmustafa.github.io/lifeos-policies/terms.html
   - https://kocakkmustafa.github.io/lifeos-policies/support.html

## 5) Görsel varlıklar (Screenshots + ekstra)

App Store Connect ve Play Console aynı asset'leri farklı boyutlarda ister.

### iOS screenshot boyutları (zorunlu)

- [ ] **6.7" iPhone** (iPhone 15 Pro Max simulator) — 1290×2796 — **min 3, max 10**
- [ ] **6.5" iPhone** (eski simulator) — 1242×2688 — opsiyonel ama önerilir
- [ ] **5.5" iPhone** (iPhone 8 Plus simulator) — 1242×2208 — App Store'a göre hâlâ zorunlu
- [ ] **iPad Pro 12.9" 6th gen** — 2048×2732 — iPad target ediyorsan zorunlu

### Android screenshot boyutları

- [ ] **Phone** — 1080×1920 veya 1080×2340 — min 2, max 8
- [ ] **7" tablet** — 1200×1920 — opsiyonel
- [ ] **10" tablet** — 1920×1200 — opsiyonel
- [ ] **Feature graphic** — 1024×500 — Play Store landing'i için **zorunlu**

### Hangi ekranları çekersin (öneri)

1. Today (Bugün) — greeting + ritüeller
2. Health (Sağlık) — readiness ring + tab'lar
3. Lab Sonuçları — panel detayı + status badge'leri (yeni özellik!)
4. Marker Trend ekranı — reference card + Türkçe yorum
5. Finance dashboard — bütçe + portföy
6. Onboarding persona/streak ekranı
7. Settings — Backup/Export çıktısı

> İpucu: macOS'ta uygulamayı `flutter run -d macos` ile aç, `Cmd+Shift+4`
> ile pencere screenshot al, sonra macOS Preview'da 1290×2796'ya
> resize et. Veya gerçek iOS simulator'da çek (daha doğru oran).

## 6) Apple App Review için ek malzeme

- [ ] **Demo hesabı** (Supabase auth ile login isterse): test e-mail + şifre
- [ ] **Review notes** (App Store Connect → App Review Information):
   - "LifeOS sağlık & finans bilgilerini gösterir; herhangi bir tıbbi
      cihaz değildir, hiçbir teşhis veya tedavi sunmaz. İlk açılışta
      `/disclaimer` ekranında kullanıcı bunu açıkça onaylar.
      Health permission'ları opsiyoneldir (ekran üstünde 'Şimdi değil'
      seçeneği var). Veriler cihazda AES şifreli; cloud sync opt-in
      Supabase aracılığıyla gerçekleşir."
- [ ] **Contact info**: email + telefon (Apple sadece dahili kullanır)
- [ ] **Export Compliance**: `ITSAppUsesNonExemptEncryption = false`
      Info.plist'te zaten ayarlı, ek beyanat gerektirmez.

## 7) Build & submit

### iOS — TestFlight'a yükleme

```bash
flutter build ipa --release \
  --dart-define=SENTRY_DSN=https://your-key@xxx.ingest.sentry.io/yyy \
  --dart-define=SENTRY_ENVIRONMENT=production \
  --dart-define=GEMINI_API_KEY=... \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...

# IPA dosyasının yolu: build/ios/ipa/lifeos.ipa
# Yükle:
xcrun altool --upload-app \
  -f build/ios/ipa/lifeos.ipa \
  --type ios \
  --apiKey YOUR_KEY \
  --apiIssuer YOUR_ISSUER

# (veya) Transporter.app GUI ile sürükle-bırak yükle.
```

- [ ] App Store Connect → TestFlight → build geldi mi (10-30 dk)
- [ ] Internal testing'e ekle → iPhone'unda dene
- [ ] Beta tester davet et (5-10 kişi)
- [ ] Feedback'leri 1-2 hafta topla
- [ ] App Store Review'a submit (Apple ortalama 24-48 saat)

### Android — Internal testing track'e yükleme

```bash
flutter build appbundle --release \
  --dart-define=SENTRY_DSN=... \
  --dart-define=SENTRY_ENVIRONMENT=production \
  --dart-define=GEMINI_API_KEY=... \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...

# AAB dosya yolu: build/app/outputs/bundle/release/app-release.aab
```

- [ ] Play Console → Internal testing → Create new release → AAB upload
- [ ] Release notes'u `docs/google_play_metadata.md`'den kopyala
- [ ] Internal testers list (Google grup veya e-mail listesi)
- [ ] Test feedback sonra Closed beta → Open beta → Production
- [ ] Data safety formu doldur (zaten metadata'da hazır)

## 8) Post-launch (ilk 1 hafta)

- [ ] Sentry dashboard her gün kontrol — crash rate %1 üzerine çıkmamalı
- [ ] App Store Connect → Crashes — Apple'ın kendi crash log'ları
- [ ] Play Console → Vitals → ANR & crash rate
- [ ] Kullanıcı yorumlarını oku, yanıtla (özellikle 1-2 yıldız)
- [ ] App Analytics (Apple) + Play Console retention/installs
- [ ] Hot fix gerekirse `1.0.1+1` ile cycle başla

---

## Hızlı eşleştirme — neyi nereden çekersin

| İhtiyacın | Dosya |
|-----------|-------|
| App Store description / keywords | `docs/app_store_metadata.md` |
| Play Store description / data safety | `docs/google_play_metadata.md` |
| Pre-flight checklist | `docs/STORE_RELEASE_CHECKLIST.md` |
| Sentry kurulum detay | `docs/SENTRY_SETUP.md` |
| Tam deploy guide | `docs/DEPLOY_GUIDE.md` |
| Bilinen sorunlar | `docs/KNOWN_ISSUES.md` |

---

**Son güncelleme:** v1.0.0+1 deploy hardening (PR #37)
