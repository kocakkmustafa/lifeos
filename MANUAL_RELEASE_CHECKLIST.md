# MANUAL_RELEASE_CHECKLIST.md

> Bu dosya Kaan'in manuel olarak yapmasi gereken tum adimlari icerir.
> Otomatik fazlar tamamlandi. Asagidaki adimlari sirayla yap.

---

## 1. Hesaplar ve Odemeler

- [ ] Apple Developer Program kayit ($99/yil) — onay 24-48 saat
- [ ] Google Play Developer kayit ($25 tek seferlik) — onay 24-48 saat
- [ ] RevenueCat hesabi (premium icin)

## 2. API Key'ler (.env.prod dosyasina)

- [ ] OpenWeatherMap API key
- [ ] Spotify Client ID + Secret (opsiyonel)
- [ ] RevenueCat iOS + Android key
- [ ] Sentry/Crashlytics DSN (onerilen)

## 3. Gorsel Asset'ler

- [ ] App icon 1024x1024 PNG → `assets/icon/icon.png`
- [ ] Adaptive icon foreground 432x432 → `assets/icon/icon_foreground.png`
- [ ] Icon olusturma: `flutter pub run flutter_launcher_icons`
- [ ] Feature graphic (Android) 1024x500
- [ ] iPhone 6.7" screenshots x 5 (pazarlama metinleriyle)
- [ ] iPhone 6.5" screenshots x 5
- [ ] Android phone screenshots x 5
- [ ] (opsiyonel) Promosyon videosu 30sn

## 4. Yasal Yayin

- [ ] `docs/privacy-policy-tr.md` gozden gecir, [TARIH], [AD SOYAD], [EMAIL] doldur
- [ ] `docs/terms-of-service-tr.md` ayni sekilde doldur
- [ ] GitHub Pages ac → `https://kocakkmustafa.github.io/lifeos/privacy` URL'ini al
- [ ] Settings ekranindaki URL'leri dogrula (lib/features/settings/presentation/screens/settings_screen.dart)

## 5. Signing

- [ ] Android upload keystore olustur:
  ```bash
  keytool -genkey -v -keystore ~/lifeos-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
  ```
- [ ] `android/key.properties` dosyasini olustur (`key.properties.example`'dan kopyala, gercek degerlerle doldur)
- [ ] Keystore dosyasini GUVENLI yedekle (kaybedersen app guncellenemez!)
- [ ] iOS: Apple Developer hesabiyla Xcode'da otomatik signing ayarla

## 6. Build Test

- [ ] `bash scripts/build_release.sh` calistir
- [ ] Android AAB basarili mi?
- [ ] iOS IPA basarili mi?

## 7. Store Listings

- [ ] App Store Connect → yeni app olustur (bundle ID: com.lifeos.app)
- [ ] Google Play Console → yeni app olustur
- [ ] Tum metinleri yukle (`docs/store-listing/` icindekiler)
- [ ] Tum screenshot'lari yukle
- [ ] Kategori: Health & Fitness
- [ ] Yas siniflandirmasi formunu doldur
- [ ] Google Play Data Safety formu doldur (`docs/DATA_SAFETY.md` rehber)
- [ ] App Privacy Labels (iOS) doldur

## 8. Test Sureci

- [ ] TestFlight'a build yukle (Xcode → Archive → Distribute)
- [ ] Internal test grubu olustur, en az 3 cihazda 5 gun test
- [ ] Play Console Internal Test track'ine AAB yukle, 5 cihazda 5 gun test
- [ ] Bulunan bug'lari `BUGS.md`'e yaz, Claude Code'a duzelttir

## 9. Submit

- [ ] App Store: "Submit for Review" → ortalama 24-48 saat onay
- [ ] Play Store: Internal → Closed → Open → Production sirasi
- [ ] Reddedilirse hata mesajini oku, duzelt, tekrar gonder
- [ ] Onaylaninca: yayin tarihi belirle

## 10. Launch Sonrasi

- [ ] Crashlytics'i aktif izlemeye al
- [ ] Ilk 100 kullanicinin davranisini izle
- [ ] Store yorumlarina 24 saat icinde cevap ver
- [ ] Ilk hata duzeltme update'ini 1 hafta icinde planla

---

**Tahmini sure:** Manuel adimlar 1-2 hafta, Store onay 1-2 hafta ek.
