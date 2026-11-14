# LIFE-QA-05c — Nehir ekran kanıtı (UX-05a/05b/05c)

Tarih: 2026-11-14 · Derleme: `develop` @ a21c8a5c + #280 keychain düzeltmesi (faf8d59c), `flutter build ios --simulator --debug --no-codesign --dart-define=ENABLE_NEHIR=true` · Cihaz: YULA iPhone (iOS 27). Veri: simülatörde yeni/sahte (onboarding "Genel denge", "bugun markete 450 TL"). Görüntüler repoda değil: `scratch/2026-11-14-life-qa-05c-ekran/`.

## Tablo

| Ekran | Tema | Cihaz | Görüntü | Bulgu |
|---|---|---|---|---|
| Gün Nehri omurga (boş gün, rutin kartı, Gün sonu, Anlat/Sor çubuğu) | açık | iPhone | `iphone-acik-nehir-bos.png` | Taşma yok, kontrast okunur. Not: "Onay bekleyen" yokken eşik çizgisi ve boş durum temiz. |
| Anlat/Sor + kayıt onay şeridi (Harcama 450 TL, seçili gün) | açık | iPhone | `iphone-acik-onay-seridi.png` | Hedef tarih kartta açık ("seçili gün"). B1: "Anladığım" başlığı ile "Tür" satırı arasında dikey boşluk neredeyse yok (sıkışık). |
| Aynı | koyu | iPhone | `iphone-koyu-onay-seridi.png` | Kontrast yeterli; kesikli çerçeve ve düğmeler (Onayla/Düzelt/Vazgeç) okunur. B1 aynı. |
| Aynı | açık, `accessibility-extra-large` | iPhone | `iphone-acik-onay-seridi-buyuk-yazi.png` | B2, B3 (aşağıda). |
| Aynı | koyu, `accessibility-extra-large` | iPhone | `iphone-koyu-onay-seridi-buyuk-yazi.png` | B2, B3 (aşağıda). |
| Bugün / Keşfet (bayrak açıkken onboarding sonrası varsayılan hedef) | açık | iPhone | `iphone-acik-bugun.png` | B4. |
| Gün Nehri (boş gün, rutin, Gün sonu, Anlat/Sor) | açık | iPad | `ipad-acik-gun.png` | B7, B8. |
| Hafta görünümü | açık | iPad | `ipad-acik-hafta.png` | B8, B9. |
| Ay görünümü | açık | iPad | `ipad-acik-ay.png` | B9. |
| Alan ekranı (Finans, Gün'deki "Alanlar" çipinden) | açık | iPad | `ipad-acik-alanlar.png` | Nehir dışı Finans ekranı açılıyor; iPad'de tüm içerik sol üstte, ekranın %70'i boş (B7). |
| Arşiv Merkezi (yanlışlıkla; kayıtlı rota/Anlat-Sor çubuğu dokunuşu) | açık/koyu, büyük yazı | iPad | `ipad-koyu-gun.png`, `ipad-koyu-gun-buyuk-yazi.png`, `ipad-acik-gun-buyuk-yazi.png` | Adlarına rağmen Nehir DEĞİL, Arşiv Merkezi; kontrast ve 2.0x yazı temiz (arama alanı, boş durum okunur). |
| Alanlar derin katmanı (alt sayfa: Finans, Sağlık, Eğitim & İş, Yaşam, Varlıklar, Keşfet) | açık | iPad | `ipad-acik-alanlar-katman.png` | Taşma yok. B11. |
| Aynı | koyu | iPad | `ipad-koyu-alanlar-katman.png` | Kontrast iyi, renk şeritleri ayırt edilir. B11. |
| Gün (Nehir) | koyu, `accessibility-extra-large` | iPad | `ipad-koyu-gun-buyuk-yazi.png` | Taşma yok; başlık, rutin kartı, Gün özeti büyür ve okunur; klavye açıkken alt çubuk örtülür (beklenen). iPhone'daki B2/B3 sorunu iPad'de görünmedi (alan geniş). |
| iPad onay şeridi, Düzelt, Hafta/Ay koyu | açık/koyu | iPad | yok | KALAN: iPad'de metin girişi için `mobile_type_keys` WDA ajanı başlatamadı (uygulama ana ekrana düştü); `simctl` yapıştırma desteklemiyor. Onay şeridi/Düzelt yalnız iPhone'da ve widget testinde kanıtlı. |

## Bulgular

- **B1 (düşük)** Onay şeridinde "Anladığım" etiketi ile ilk alan satırı bitişik; etiket altına ~4–8 px boşluk gerekir.
- **B2 (yüksek, büyük yazı)** `accessibility-extra-large`: alt çubuk etiketleri kelime ortasından bölünüyor ("Bugü/n", "Keşfe/t", "İçgör/ü"); etiket tek satır + ellipsis ya da ikon+kısa etiket olmalı.
- **B3 (yüksek, büyük yazı)** Aynı ölçekte üst kart (tarih "14 Kasım ..." kısalıyor) + yüzen Anlat/Sor çubuğu + alt çubuk ekranın çoğunu kaplıyor; kaydırılabilir alan ~yarım ekrana iniyor, onay şeridi düğmeleri ilk bakışta erişilemiyor. Yüzen çubuklar büyük yazıda sabit yükseklikli ve içerik alanını yiyor.
- **B4 (bilgi)** Bayrak açıkken onboarding bitişi `/nehir`'e değil `/home` (Bugün) ekranına gidiyor; Nehir yalnız açılışta/derin bağlantıda (`lifeos:///nehir`) görünüyor. Kabul testi için `OnboardingV2` çıkışının hedefi (`context.go('/home')`) Nehir bayrağında gözden geçirilmeli.
- **B5 (bilgi)** iOS sistem öğeleri: ilk metin girişinde klavye öğretici penceresi çıkar; özel şema açılışında "LifeOS ile açılsın mı?" onayı çıkar. Mikrofon/izin diyaloğu çıkmadı.
- **B6 (test boşluğu)** Mevcut testler koyu tema ve onay şeridi + büyük yazıyı kapsamıyordu (harness `ThemeData` vermiyordu; `nehir_yazi_olcegi_test` yalnız çıplak ekranlar). Alt çubuk harness'te yok, B2/B3 widget testiyle yakalanamıyor (yalnız simülatör).

- **B7 (orta, iPad)** Gün/Hafta/Ay ve Finans alan ekranı iPad 13" genişliğinde tam genişliğe yayılıyor: azami içerik genişliği yok, satırlar ~1000 pt uzuyor, Finans ekranı sol üstte toplanıp ekranın çoğu boş. Nehir için orta sütun (örn. 640–720 pt) önerilir.
- **B8 (düşük)** iPad'de Anlat/Sor çubuğu ve alt çubuk tam genişlikte iki ayrı yüzen çubuk; iPhone'daki sıkışıklık yok ama aralarında çok az boşluk var.
- **B9 (düşük)** Hafta alt başlığı "Hafta özeti •" (küçük harf) ile Ay "Aylık Özet •" (büyük Ö) tutarsız; ikisi de daraltılmış, içerik yokken tek başına kalıyor. Hafta görünümü boş: "Bu hafta kayıt yok" iyi, ama alt yarı tamamen boş.
- **B11 (düşük)** Alanlar alt sayfası iPad'de ~620 pt orta sütunda, alt kenara yapışık; dipnot ekranın en altına çok yakın. iPad'de alt boşluk bırakmak yeterli.
- **B10 (bilgi, yöntem)** Yeniden açılışta uygulama son rotayı geri yüklüyor; `lifeos:///nehir` iOS onayı ("LifeOS ile açılsın mı?") her seferinde çıkıyor; ekran kanıtı için ENABLE_NEHIR derlemesinde Nehir'e giriş yolu belirsiz (B4).

## Test sıkılaştırma

`test/features/nehir/nehir_test_harness.dart`: `pumpNehir(parlaklik:)` eklendi. `nehir_yazi_olcegi_test.dart`: onay şeridi 2.0x (açık/koyu, 360 dar; üç düğme var, taşma yok) ve koyu tema boş gün. 3 ardışık koşu: 15/15. lib değişikliği yok.
