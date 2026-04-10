# LifeOS — Claude Code Master Instructions (Unified V1→V5)

> Bu dosya Claude Code'un LifeOS projesindeki TÜM davranışlarını yönetir.
> V1'den V5'e kadar tüm fazları kapsar. Her oturumda otomatik yüklenir.

---

## 🎯 Proje Özeti

**LifeOS** — Flutter tabanlı, local-first AI kişisel yaşam koçu uygulaması.
Kullanıcının tüm yaşam verilerini (uyku, finans, sağlık, alışkanlık, konum, duygu, eğitim) tek bir akıllı katmanda birleştirir.

**Teknoloji stack:**
- Flutter (Dart) — cross-platform mobil
- Drift — local SQLite veritabanı (sqlcipher ile şifreli)
- Riverpod — state yönetimi
- flutter_gemma — on-device Gemma 4 E4B AI
- Clean Architecture — feature-first klasör yapısı
- envied — compile-time environment variables
- flutter_secure_storage — hassas veri saklama

---

## 📋 Görev Sistemi

Yapılacak tüm işler `TASKS_ALL.md` dosyasında sıralı olarak tanımlanmıştır.
Toplam: **386 görev** (V1:43 + V2:41 + V3:42 + V4:92 + V5:168)

### Çalışma Döngüsü

1. `TASKS_ALL.md` dosyasını oku
2. `[ ]` işaretli ilk görevi al
3. Görevi uygula
4. `flutter analyze` + `flutter test` çalıştır
5. Hata varsa düzelt, temizse devam et
6. `TASKS_ALL.md`'de görevi `[x]` olarak işaretle
7. Git commit at (mesaj formatı: `feat(VNUM-ID): açıklama`)
8. `PROGRESS.md`'yi güncelle
9. Bir sonraki göreve geç
10. **Dur koşulları:** `[MANUAL]` etiketli görev gelirse dur ve kullanıcıya bildir

### Dur ve Bildir — Şu Durumlarda DURULMASI ZORUNLU:

- `[MANUAL]` etiketli bir görev
- API key / secret gereksinimi
- App Store / Google Play hesabı gerektiren işlem
- Test cihazı gerektiren işlem
- Kullanıcı onayı gerektiren mimari karar
- Privacy Policy URL yayını

### Manuel Görevler İçin Protokol

Manuel görev sırasına gelindiğinde:
1. **DURMA** — Manuel görevi yapma
2. Manuel görevleri grupla ve kullanıcıya **checklist** olarak sun
3. Kalan otomatik görevlere devam et
4. Tüm otomatik görevler bittikten sonra kalan tüm manuel görevleri listele
5. Son çıktı: `MANUAL_CHECKLIST.md` — kullanıcının yapması gereken her şey

---

## 🏗️ Mimari Kurallar — KESİNLİKLE UYULACAK

### Klasör Yapısı
```
lib/
├── core/
│   ├── constants/          # Boyut, animasyon, renk sabitleri
│   ├── di/                 # Dependency injection
│   ├── env/                # envied ile environment variables
│   ├── error/              # Failure sınıfları
│   ├── theme/              # Glassmorphism UI sistemi
│   ├── utils/              # Haptic, format helpers
│   └── widgets/            # Paylaşılan widgetlar (skeleton, empty_state, error_state)
├── features/
│   ├── onboarding/
│   ├── today/              # Today modülü (AI gate)
│   ├── home/               # Dashboard sistemi + widget library
│   ├── health/             # Sağlık takibi (recovery, nutrition, sleep, workout, hydration)
│   ├── finance/            # Finans (bütçe, net worth, abonelik, yatırım, borç)
│   ├── education/          # Eğitim (pomodoro, kitap, kurs, flashcard)
│   ├── habits/             # Alışkanlık takibi
│   ├── goals/              # Hedef takibi
│   ├── journal/            # Günlük kayıt (ses/video/yazı)
│   ├── vault/              # Kişisel depolama (şifreli)
│   ├── life/               # Yaşam (nefes, şükran, sosyal, detox)
│   ├── ai_coach/           # AI chat + Life Score
│   ├── analytics/          # Korelasyon + öneri motoru
│   └── settings/           # Dil, tema, veri, premium, hakkında
├── shared/
│   ├── ai/                 # Gemma 4 servis katmanı
│   ├── database/           # Drift şema ve DAO'lar
│   ├── notifications/      # Bildirim servisleri
│   ├── nutrition/          # OpenFoodFacts API servisi
│   └── storage/            # Dosya/fotoğraf yönetimi
├── l10n/                   # Çok dil desteği (.arb dosyaları)
└── main.dart
```

### Katman Kuralları
- **Data katmanı:** API/DB erişimi, model sınıfları
- **Domain katmanı:** Entity, UseCase, Repository interface
- **Presentation katmanı:** Provider (Riverpod), Screen, Widget
- **Bağımlılık yönü:** Presentation → Domain ← Data
- **AI YALNIZCA Today modülüne yazar.** Diğer modüller AI üretimi almaz.

### Kod Standartları
- Her feature kendi `provider` klasörüne sahip olmalı
- UseCase'ler tek bir iş yapar
- Widget dosyaları 200 satırı geçmemeli — geçerse parçala
- Magic number yok, const kullan
- `flutter analyze` sıfır uyarıyla geçmeli
- `const` constructor mümkün olan her yerde
- `ListView.builder` — her liste için

---

## 🎨 UI/Tasarım Kuralları

**Tema:** Dark Glassmorphism
- Background: `#050810`
- Surface: `rgba(255,255,255,0.03)` - `rgba(255,255,255,0.08)`
- Border: `rgba(255,255,255,0.08)` normal, `rgba(255,255,255,0.18)` active
- Primary accent: `#4ade80` (yeşil)
- Secondary: `#60a5fa` (mavi)
- Tertiary: `#e879f9` (mor)
- Font: Syne (başlık) + DM Mono (body)

**Layout:**
- Thumb-friendly: ana aksiyonlar ekranın alt 2/3'ünde
- Bottom sheet mimarisi: ayarlar/filtreler/detaylar
- Min touch target: 44x44pt
- Skeleton shimmer loading states
- Empty state widget her boş listede
- Dark mode first-class citizen

**Navigation:** Bottom nav bar (5 sekme)
```
Home | Today | Journal | Analytics | Settings
```

**Animation Sabitleri:**
```dart
const kMicroDuration = Duration(milliseconds: 150);
const kStandardDuration = Duration(milliseconds: 300);
const kComplexDuration = Duration(milliseconds: 500);
```

---

## 🔐 Güvenlik Kuralları — KESİNLİKLE UYULACAK

### Yasak Uygulamalar
```dart
// ❌ YASAK — API key kodda
const apiKey = "sk-abc123";
// ❌ YASAK — shared_preferences'ta hassas veri
prefs.setString('token', userToken);
// ❌ YASAK — debug print hassas veri
print("User data: $userData");
// ❌ YASAK — HTTP
http.get(Uri.parse('http://api.example.com'));
```

### Zorunlu Uygulamalar
```dart
// ✅ envied ile compile-time env
@EnviedField(varName: 'API_KEY', obfuscate: true)
static final String apiKey = _Env.apiKey;
// ✅ Secure storage
final storage = FlutterSecureStorage();
await storage.write(key: 'token', value: token);
// ✅ HTTPS her zaman
https.get(Uri.parse('https://api.example.com'));
// ✅ Production'da log yok
if (kDebugMode) { debugPrint("..."); }
```

### Güvenlik Kontrol Listesi (Her commit öncesi)
- `.env` dosyası `.gitignore`'da mı?
- API key kaynak kodda hardcoded değil mi?
- `print()` ve `debugPrint()` kDebugMode ile wrap'li mi?
- HTTP → HTTPS kontrolü yapıldı mı?
- Release build `--obfuscate` ile mi?

---

## 🤖 Gemma 4 Entegrasyon Kuralları

```dart
// Gemma 4 yalnızca GemmaService üzerinden erişilir
// lib/shared/ai/gemma_service.dart
// Prompt max 2000 token, Yanıt max 500 token
// Her çağrı try/catch, Fallback: offline mode mesajı
```

**Yasak:** Gemma'yı doğrudan widget/screen'den çağırma.
**Zorunlu:** GemmaService → UseCase → Provider → Widget zinciri.
**Lazy init:** İlk AI feature kullanıldığında yükle, app açılışında değil.

---

## 🗄️ Veritabanı Kuralları

- Drift şema değişikliği = migration zorunlu
- Tüm timestamp'lar UTC
- Soft delete kullan (isDeleted flag)
- Ham metrik verileri ASLA silinmez
- Özetler immutable (oluşturulunca değiştirilemez)
- sqlcipher ile veritabanı şifreleme (V5 FAZ 2'de)
- Sık sorgulanan alanlara index ekle

---

## 🌍 Çok Dil Sistemi

```
lib/l10n/
├── app_tr.arb    (Türkçe — template)
├── app_en.arb    (English)
├── app_ar.arb    (Arabic — RTL)
├── app_de.arb    (Deutsch)
├── app_es.arb    (Español)
├── app_fr.arb    (Français)
├── app_pt.arb    (Português)
├── app_ja.arb    (日本語)
├── app_ko.arb    (한국어)
└── app_ru.arb    (Русский)
```

Kurallar:
- Tüm hardcoded string → `AppLocalizations.of(context)!.key`
- RTL: `EdgeInsetsDirectional` kullan
- Tarih/sayı: `intl` paketi ile locale-aware format

---

## 🔀 Git Workflow

```bash
# Commit formatı:
git commit -m "feat(V{versiyon}-{ID}): açıklama"
git commit -m "fix(V{versiyon}-{ID}): hata açıklaması"
git commit -m "refactor(V{versiyon}): açıklama"

# Branch stratejisi:
main      → stable release
dev       → aktif geliştirme
feature/* → her faz/özellik için
```

---

## 🚀 Deploy Kuralları

### Build Komutları
```bash
# Android release (AAB — Play Store zorunlu)
flutter build appbundle --release --obfuscate --split-debug-info=debug_info/

# iOS release
flutter build ipa --release --obfuscate --split-debug-info=debug_info/

# Boyut analizi
flutter build appbundle --analyze-size --target-platform android-arm64
```

### 2026 Gereksinimleri
- Android: targetSdk 35, compileSdk 35, AAB formatı, Play App Signing
- iOS: iOS 26 SDK, PrivacyInfo.xcprivacy, Account deletion flow
- Her ikisi: Privacy Policy URL, Data Safety/Privacy Labels

---

## 🛑 Yasak Operasyonlar

- `rm -rf` komutlarını çalıştırma
- `.env` veya secret dosyalarına dokunma
- `pubspec.yaml`'daki mevcut dependency'leri silme
- Test dosyalarını silme
- `main` branch'e force push
- HTTP endpoint kullanma
- API key/secret'ı source code'a hardcode etme

---

## 🆘 Hata Yönetimi

1. `flutter analyze` hatası → düzelt, geç
2. Test hatası → debug, düzelt, tekrar çalıştır
3. Dependency conflict → `flutter pub deps` analiz et, çöz
4. Gemma yükleme hatası → graceful fallback yaz
5. Build hatası → hata mesajını logla, basit versiyona düş
6. **Çözülemeyen hata:** `BLOCKED.md`'e yaz, sonraki göreve geç

---

*Bu dosya LifeOS'un beynidir. Kaan × Claude Code.*
