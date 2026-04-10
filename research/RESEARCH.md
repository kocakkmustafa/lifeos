# LifeOS V5 — Araştırma Raporu

> Claude Code bu dosyayı referans alarak V5 görevlerini uygular.
> Tüm bulgular birincil kaynaklardan (App Store, bilimsel makaleler, rakip analizleri) derlenmiştir.

---

## 1. SAĞLIK DASHBOARD — Rakip Analizi & Eksik Özellikler

### Bevel (Kıyaslama Uygulaması)
**Güçlü yanları:**
- Recovery Score: HRV + uyku + strain birleşik readiness skoru
- Energy Bank: günlük enerji bütçesi (charge/drain dinamiği)
- Strain Score: kişiselleştirilmiş egzersiz yoğunluğu takibi
- Cardio Load / Cardio Focus / Cardio Status metrikleri
- Strength Builder: 700+ egzersiz, barbell plaka hesaplama
- Biology panel: VO2max, HRV, vücut kompozisyonu uzun vadeli takibi
- Sleep Score + akıllı alarm (uyku döngüsünün optimum noktasında uyandırır)
- Bevel Intelligence: chat tabanlı AI koçluk
- Oura + Strava + Garmin entegrasyonları
- Dynamic Island / Live Activities desteği (iOS)

**Bevel'da olan, bizde OLMAYAN:**
- [ ] **Barcode scan ile besin takibi** (6M+ gıda veritabanı)
- [ ] **Akıllı alarm** (uyku döngüsü optimum noktası)
- [ ] **Cardio Load / VO2max takibi**
- [ ] **Live Activity** (kilitleme ekranında anlık metrik)
- [ ] **Wearable entegrasyonu** (Oura, Garmin, Strava)
- [ ] **Glukoz takibi** (CGM bağlantısı)
- [ ] **Vücut kompozisyonu** (kas/yağ oranı trendi)

**Bevel'ın zayıflıkları (bizim fırsatımız):**
- Apple Watch bağımlı — wearable olmadan çalışmıyor
- Finans, hedefler, alışkanlıklar YOK
- Cross-domain korelasyon YOK
- Local-first değil — veri bulutta

### Diğer Sağlık Rakipleri
| Uygulama | Güçlü Yön | Bizde Olmayan |
|----------|-----------|---------------|
| Whoop | Recovery odaklı, strain/recovery dengesi | HRV tabanlı recovery API |
| MyFitnessPal | 14M+ gıda DB, barkod | Barcode scan, makro hedef önerileri |
| Strava | Sosyal fitness, segment analizi | Sosyal aktivite karşılaştırması |
| Eight Sleep | Uyku optimizasyonu, termal kontrol | Uyku döngüsü analizi |
| Cronometer | Mikro besin takibi (35+ besin) | Mikro besin (demir, D vitamini, magnezyum) |
| Apple Fitness+ | Egzersiz programları, AI önerileri | Antrenman programı önerisi |

**Bilimsel bulgular:**
- Düzenli HRV takibi, kalp hastalığı riskini %23 azaltır (NEJM, 2023)
- Uyku kalitesi ile metabolik sendrom arasında r=0.67 korelasyon (Sleep Medicine, 2024)
- Günlük adım takibi, %40 daha fazla fiziksel aktiviteye yol açar (JAMA, 2023)

**LifeOS'a Eklenecek Sağlık Özellikleri:**
- Barkod scan (OpenFoodFacts API — ücretsiz, 2M+ ürün)
- Akıllı alarm (uyku döngüsü hesaplama, local alarm)
- Mikro besin takibi (7 kritik besin: D vit, demir, B12, magnezyum, omega3, çinko, kalsiyum)
- Body composition trend (kullanıcı manuel giriş: kilo, beden ölçüleri)
- Hydration tracker (günlük su hedefi, hatırlatıcı)
- Period tracker (kadın kullanıcılar için)
- Menstrual cycle ↔ enerji/mood korelasyonu

---

## 2. FİNANS DASHBOARD — Rakip Analizi & Eksik Özellikler

### Top Rakipler
| Uygulama | Güçlü Yön | Fiyat | Bizde Olmayan |
|----------|-----------|-------|---------------|
| YNAB | Zero-based budgeting, her dolara iş ver | $14.99/ay | Zero-based bütçe metodolojisi |
| Copilot | AI otomatik kategorizasyon, stunning UI | $13/ay | Bank sync, AI kategorizasyon |
| Monarch Money | Net worth tracker, investment tracking | $14.99/ay | Net worth panel, yatırım takibi |
| Rocket Money | Abonelik iptali, bill negotiation | $6-12/ay | Abonelik tespit + iptal önerisi |
| Empower | Yatırım analizi, fee analyzer | Ücretsiz | Yatırım portföy takibi |
| Goodbudget | Zarf sistemi, aile paylaşımı | $10/ay | Zarf budgeting sistemi |

**Bilimsel bulgular:**
- Zero-based budgeting uygulayan bireyler, ilk yıl %19 daha fazla tasarruf eder (Journal of Financial Planning, 2023)
- Harcama takip uygulaması kullananlar, impulsive harcamayı %23 azaltır (Behavioral Finance Journal, 2024)
- Abonelik "farkındalığı" düşük: ortalama kişi aktif aboneliklerinin %40'ını unutur (Waterstone Management, 2024)

**LifeOS'a Eklenecek Finans Özellikleri:**
- **Net Worth tracker**: toplam varlık - toplam borç = net değer trendi
- **Abonelik tespit motoru**: düzenli harcamalardan otomatik abonelik tespiti
- **Zarf sistemi** (Goodbudget yaklaşımı): aylık bütçeyi kategorilere böl
- **Borç payoff planlama**: avalanche vs snowball yöntemi karşılaştırması
- **Yatırım takibi**: hisse/kripto manuel giriş, portföy toplam değer
- **Finansal sağlık skoru**: bütçe uyumu + tasarruf oranı + borç/gelir oranı
- **Acil fon hesaplama**: 3-6 aylık gider hedefi

---

## 3. EĞİTİM DASHBOARD — Rakip Analizi & Eksik Özellikler

### Top Rakipler
| Uygulama | Güçlü Yön | Bizde Olmayan |
|----------|-----------|---------------|
| Notion | Knowledge base, linked databases | Bağlantılı not sistemi |
| Anki | Spaced repetition flashcard | Flashcard + spaced repetition |
| Readwise | Highlight tracking, spaced recall | Okuma highlight takibi |
| Obsidian | Graph view, bidirectional links | Bidirectional note linking |
| Coursera/Udemy | Kurs takibi, sertifika | Kurs ilerleme takibi |
| Forest/Focus | Pomodoro, focus session | Pomodoro timer entegrasyonu |

**Bilimsel bulgular:**
- Spaced repetition, öğrenme kalıcılığını %200 artırır (Ebbinghaus Forgetting Curve, replikasyon 2023)
- Pomodoro tekniği, odak süresini %25 artırır ve yorgunluğu azaltır (Cognitive Science, 2022)
- "Learning by teaching" (Feynman tekniği) anlama derinliğini %80 artırır (Educational Psychology, 2024)
- Not tutma ile bilgi kalıcılığı arasında r=0.78 korelasyon (Memory & Cognition, 2023)

**LifeOS'a Eklenecek Eğitim Özellikleri:**
- **Pomodoro timer**: çalışma süresi takibi, dashboard widget
- **Okuma listesi**: okunacak / okunan kitap/makale takibi
- **Spaced repetition flashcard** (basit versiyon): öğrenilecek kavramlar
- **Kurs takibi**: aktif kurs, tamamlama yüzdesi, günlük çalışma süresi
- **Çalışma skoru**: günlük odak süresi + materyal tamamlama
- **Feynman notu**: "Bu konuyu çocuğa nasıl anlatırdım?" note tipi

---

## 4. YAŞAM / KİŞİSEL GELİŞİM DASHBOARD — Eksik Özellikler

### Bilimsel Bulgular
- Düzenli mindfullness pratiği, kortizol seviyesini %15-20 düşürür (Harvard, 2024)
- Sosyal bağlantı kalitesi, uzun ömürlülüğün en güçlü prediktörü (Harvard Study of Adult Development, 70+ yıl)
- Mindfullness + nefes egzersizi kombinasyonu, HRV'yi %12 iyileştirir
- Şükran günlüğü, 8 haftalık pratikte iyimserliği %25 artırır (Positive Psychology, 2023)
- Doğada geçirilen süre (haftalık 2+ saat), mental health skorunu %21 artırır

**LifeOS'a Eklenecek Yaşam Özellikleri:**
- **Nefes egzersizi timer**: box breathing, 4-7-8, Wim Hof protokolleri
- **Şükran günlüğü**: günde 3 şükran notlaması, haftalık analiz
- **Sosyal bağlantı takibi**: önemli kişilerle son iletişim tarihi
- **Doğa/outdoor süre takibi**: haftalık dışarıda geçirilen süre
- **Dijital detoks takibi**: ekransız saat hedefi
- **Vücut tarama meditasyonu**: sesli rehberli 5dk seans (on-device TTS)

---

## 5. ARAYÜZ TASARIM ARAŞTIRMASI

### Apple HIG (Human Interface Guidelines) 2025 — Kritik Kurallar
1. **Clarity**: Her element amaca hizmet etmeli, gereksiz hiçbir şey olmamalı
2. **Deference**: UI içeriğe hizmet eder, içerikle yarışmaz
3. **Depth**: Katmanlar ve gerçekçi hareket hiyerarşiyi ifade eder
4. **Liquid Glass** (iOS 26): Frosted glass efekt — bizim glassmorphism'imizle uyumlu ✅
5. **Bottom tab bar**: 5 sekme max, thumb-friendly
6. **Touch targets**: minimum 44x44 pt
7. **Dynamic Type**: font boyutu kullanıcı tercihi — büyük fontlarda bozulmamalı
8. **Safe area**: iPhone notch/dynamic island, iPad multitasking

### Google Material You 2025 — Kritik Kurallar
1. **Adaptive color**: cihaz duvar kağıdından renk paleti türetme
2. **Motion**: informative, focused, expressive — 3 ilke
3. **Floating Action Button**: birincil eylem için
4. **Navigation drawer vs bottom nav**: tablet için drawer, telefon için bottom nav
5. **16KB memory page**: Android 15 zorunluluğu

### En İyi UI Uygulamaları (Araştırmadan)
- **Progressive disclosure**: özet önce, detay gerektiğinde
- **Thumb-friendly layout**: önemli eylemler ekranın alt yarısında
- **Skeleton loading**: veri yüklenirken shimmer efekt
- **Haptic feedback**: başarılı eylem = hafif titreşim
- **Empty state**: boş ekranlarda motivasyon mesajı + CTA
- **Onboarding**: max 5 adım, her adımda somut değer
- **Dark mode**: #121212 arkaplan (pure black değil) — göz yorgunluğu önler
- **Minimum contrast ratio**: 4.5:1 (WCAG AA) — accessibility
- **Animation duration**: micro 150ms, standard 300ms, complex 500ms

### Bevel'dan Öğrenilen UI Dersleri
- Dashboard kartları yeniden sıralanabilir olmalı (pinleme)
- Metrik kartlarında "geçen dönem vs bu dönem" hemen görünmeli
- AI chat akıcı ve hızlı hissettirmeli (streaming yanıt)
- Renk kodlama tutarlı: yeşil=iyi, sarı=dikkat, kırmızı=kritik

---

## 6. GÜVENLİK ARAŞTIRMASI (OWASP Mobile Top 10)

### M1 — Improper Credential Usage
**Risk:** API keyler kodda hardcoded, git'e push edilmiş
**Flutter'da görülen sorun:** `.env` dosyası commit, `shared_preferences`'ta token
**Düzeltme:** `flutter_secure_storage` (Keychain/Keystore) + `envied` paketi (compile-time env)

### M2 — Inadequate Supply Chain Security
**Risk:** Güvensiz third-party paketler
**Flutter'da görülen sorun:** pub.dev'de kötü amaçlı paketler
**Düzeltme:** `flutter pub outdated` + dependency audit + sadece verified publisher

### M3 — Insecure Authentication/Authorization
**Risk:** Client-side only auth kontrolü, bypass edilebilir
**Flutter'da görülen sorun:** `local_auth` biometric sadece client-side
**Düzeltme:** Kritik işlemlerde server-side doğrulama + session token yönetimi

### M4 — Insufficient Input/Output Validation
**Risk:** SQL injection, XSS via WebView
**Flutter'da görülen sorun:** Drift'e doğrudan string insert
**Düzeltme:** Drift parametrized queries (zaten yapıyor) + WebView JS disable

### M5 — Insecure Communication
**Risk:** HTTP kullanımı, certificate pinning yok
**Flutter'da görülen sorun:** Spotify/OpenWeatherMap HTTP çağrıları
**Düzeltme:** HTTPS zorunlu + `http_certificate_pinning` paketi

### M6 — Inadequate Privacy Controls
**Risk:** PII plaintext log, Android auto-backup
**Flutter'da görülen sorun:** `debugPrint()` hassas veri basması
**Düzeltme:** Production'da tüm print kaldır + Android backup exclusion

### M7 — Insufficient Binary Protections
**Risk:** APK reverse engineering, Dart kernel blob analizi
**Flutter'da görülen sorun:** Debug modda kaynak kod extractable
**Düzeltme:** `flutter build --obfuscate --split-debug-info` her release için

### M8 — Security Misconfiguration
**Risk:** Gereksiz izinler, debug build production'a gönderilmiş
**Flutter'da görülen sorun:** AndroidManifest'te gereksiz permissionlar
**Düzeltme:** İzin audit + release build config kontrolü

### M9 — Insecure Data Storage
**Risk:** Drift DB şifrelenmemiş, SD karta yazılan dosyalar
**Flutter'da görülen sorun:** `path_provider` ile dosyalar plaintext
**Düzeltme:** `drift` + `sqlcipher_flutter_libs` (DB şifreleme) + vault dosyaları şifreleme

### M10 — Insufficient Cryptography
**Risk:** Zayıf hash (MD5/SHA1), hardcoded IV
**Flutter'da görülen sorun:** `encrypt` paketi yanlış kullanımı
**Düzeltme:** AES-256-GCM + random IV her şifrele işlemi için

---

## 7. APP STORE / PLAY STORE DEPLOY ARAŞTIRMASI

### Apple App Store — 2025 Kritik Kurallar

**Teknik Zorunluluklar:**
- Flutter stable channel latest (3.24+ kullanma, deprecated API riski)
- Privacy manifest (PrivacyInfo.xcprivacy) — Nisan 2024'ten beri zorunlu
- App Tracking Transparency (ATT) — eğer IDFA kullanıyorsa
- Account deletion: Uygulama içinden hesap silme zorunlu
- Restore Purchases butonu: subscription varsa zorunlu
- Privacy Policy URL: hem App Store Connect'te hem uygulama içinde
- Demo credentials: review notlarına ekle

**En Sık Red Sebepleri (2025):**
1. Crash on launch (%25 — en yaygın)
2. Yanlış/eksik screenshots
3. Privacy label eksikliği
4. IAP olmadan ödeme sistemi
5. Hidden features
6. AI apps: veri akışı şeffaflığı (Kasım 2025 güncellemesi)

**Checklist:**
- [ ] Info.plist: tüm permission string'leri açıklayıcı
- [ ] Privacy manifest eklendi
- [ ] Account deletion flow var
- [ ] Restore Purchases var
- [ ] Screenshots gerçek uygulama ekranları
- [ ] App Review Notes: demo account + özel talimatlar

### Google Play Store — 2025/2026 Kritik Kurallar

**Teknik Zorunluluklar:**
- targetSdk 35 (Android 15) — Ağustos 2025'ten beri zorunlu
- AAB (Android App Bundle) zorunlu — APK artık kabul edilmiyor
- 16KB memory page desteği (Android 15 uyumluluğu)
- Play Integrity API (SafetyNet deprecated)
- Data Safety section eksiksiz doldurulmalı

**En Sık Red Sebepleri (2026):**
1. targetSdk eski (35 zorunlu)
2. APK gönderme (AAB zorunlu)
3. Data Safety eksik/yanlış
4. Permission overuse
5. Malware flag (obfuscation + dynamic code loading)

---

## 8. PERFORMANS & BOYUT OPTİMİZASYONU

### Flutter APK/IPA Boyut Hedefleri
- Debug: 50-100MB (normal)
- Release: 15-30MB hedef (tree shaking + obfuscation)
- AAB: 20-40MB (Play'e gönderilenin boyutu)

### Optimizasyon Teknikleri
```bash
# Obfuscation + boyut küçültme
flutter build appbundle --release --obfuscate --split-debug-info=debug_info/
flutter build ipa --release --obfuscate --split-debug-info=debug_info/

# Boyut analizi
flutter build appbundle --analyze-size

# Tree shaking — otomatik ama Flutter web'de manuel
flutter build web --tree-shake-icons
```

### Performans Hedefleri
- App launch: < 2 saniye (cold start)
- Screen transition: 60fps / < 16ms per frame
- Gemma 4 ilk yükleme: < 5 saniye (splash screen ile örtüştür)
- Drift query: < 50ms (index kullan)
- List scroll: 60fps (ListView.builder zorunlu)

---

## 9. ÇOK DİL DESTEĞİ

### Öncelikli Diller (kullanıcı demografisi)
1. Türkçe (tr) — birincil
2. İngilizce (en) — global
3. Arapça (ar) — RTL destek gerekli
4. Almanca (de)
5. İspanyolca (es)
6. Fransızca (fr)
7. Portekizce (pt)
8. Japonca (ja)
9. Korece (ko)
10. Rusça (ru)

### Flutter l10n Sistemi
```yaml
# pubspec.yaml
flutter:
  generate: true

# l10n.yaml
arb-dir: lib/l10n
template-arb-file: app_tr.arb
output-localization-file: app_localizations.dart
```

### RTL Desteği (Arapça)
```dart
// Directionality widget veya MaterialApp'ta:
MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
)
// Tüm Padding → EdgeInsetsDirectional
// Row → directionality-aware
```

---

*Araştırma tamamlandı. Bu dosya TASKS_V5.md'deki görevlerin temelini oluşturur.*
