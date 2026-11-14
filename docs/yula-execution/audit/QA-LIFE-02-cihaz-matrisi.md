# QA-LIFE-02 — Cihaz matrisi (simülatör/emülatör kısmı)

Tarih: 2026-11-14 · Kaynak: develop `a21c8a5c` (1.6.1) · Gerçek cihaz yok; yalnız simülatör/emülatör. Gerçek-cihaz kabulü (iOS+Android ≥2 gerçek cihaz) hâlâ AÇIK; LIFE-P0-08 BLOCKED_ACCESS ile aynı sınır.
Ekran görüntüleri: `/Users/mustafakaankocak/Developer/YULAlab-AI/scratch/2026-11-14-qa-life-02/` (repo dışı).

## Cihazlar
- iPhone: YULA iPhone, iPhone 18 Pro Max sim, iOS 27.0
- iPad: YULA iPad, iPad Pro 13" M5 sim, iOS 27.0
- Android: YULA_API_37_2 emülatör, sdk_gphone16k_arm64, Android 17 (API 37)

## Kayıt tablosu
Sonuç: ✅ geçti · ❌ bulgu · GC = gerçek-cihaz-gerekli / tamamlanamadı

| Senaryo | iPhone | iPad | Android emülatör |
|---|---|---|---|
| Büyük yazı (iOS accessibility-XXXL / Android font_scale 2.0) | ❌ B-1 · `iphone-03-buyuk-yazi-hata-ekrani.png` | GC (ana ekranlara girilemedi; `ipad-02-buyuk-yazi-hata-ekrani.png` yalnız hata ekranı, incelenmedi) | ❌ B-3 (Bugün/Alanlar/Ben taşmadı; alt sekme "Insights" bölündü) · `android-02..04-*.png` |
| İzin reddi | GC (uygulama açılmıyor, B-0) | GC (B-0) | ❌ B-2 mikrofon · kamera GC (görünür geri bildirim doğrulanamadı) · `android-08/09/10-*.png` |
| Uçak modu | GC (B-0) | GC (B-0) | ✅ "Offline — your changes are being saved locally" bandı, çökme yok · `android-11-ucak-modu-ben.png` |
| Yedek / geri yükleme | GC (B-0) | GC (B-0) | Yedek ✅ (JSON dışa aktarma, yol gösterildi) · Geri yükleme GC (veri silme+geri yükleme tur sınırında tamamlanamadı) · `android-13/14-*.png` |

Özet (12 hücre): ✅ 2 (Android uçak modu, Android yedek alma — geri yükleme hariç) · ❌ 3 · GC 7.

## Bulgular
- **B-0 (iOS, ortam/olası yapı)**: Simülatörde kurulu build (`Runner.app`, 1.6.1 (30)) her iki iOS cihazda açılışta "Veritabanı açılamadı / güvenlik anahtarına erişemiyor" hata ekranı veriyor; "Tekrar dene" düzelmiyor. Büyük olasılıkla simülatör build'inde keychain erişimi yok (`keychain-access-groups` entitlement'ı sim imzasında). Uygulama içi akışlara girilemedi → iOS izin/uçak/yedek senaryoları yapılamadı. Öneri: keychain'li sim build ile (ya da gerçek cihazda) tekrar. Repro: `xcrun simctl launch <udid> com.mustafakaankocak.lifeos`.
- **B-1 (iOS, büyük yazı)**: Hata ekranı XXXL'de başlık kelime ortasında bölünüyor ("Veritaba/nı açılam/adı."), açıklama metni kesiliyor, "Tekrar dene" düğmesi ekranın dışında kalıyor ve kaydırma yok → kullanıcı çıkışsız kalır. Repro: `xcrun simctl ui <udid> content_size accessibility-extra-extra-extra-large`, uygulamayı aç.
- **B-2 (Android, mikrofon reddi)**: Z-Rapor (Ben > Z-Report) > "Start recording" → sistem izin penceresi → "Don't allow" (izin USER_FIXED, granted=false). Sonrasında ekran "Stop recording / Recording" durumunda kalıyor; reddi anlatan mesaj yok, kayıt yokken kayıt var gibi görünüyor. Repro: `adb shell pm revoke com.mustafakaankocak.lifeos android.permission.RECORD_AUDIO`, Z-Report > Start recording > Don't allow.
- **B-3 (Android, büyük yazı 2.0)**: Alt sekme çubuğunda "Insights" iki satıra bölünüyor ("Insight/s"). Diğer ekranlar taşmadı.
- **Yedek kapsamı (bilgi)**: Yedek şifrelenmemiş JSON, yalnız cihaz içinde (`app_flutter/lifeos_backups/`); ekranın kendi uyarısıyla tam yedek değil.

## Açık kalan (gerçek cihaz / sonraki tur)
iOS ≥2 gerçek cihazda dört senaryonun tamamı; Android gerçek cihazda dört senaryo; Android'de kamera reddi, yedek→veri sil→geri yükle döngüsü; iPad büyük yazı ana ekranları.
