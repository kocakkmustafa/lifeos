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
| Gün Nehri (iPad) | açık/koyu | iPad | yok | KALAN: iPad'de yakalanamadı. iPhone veri klasörü iPad'e kopyalanınca uygulama `/nehir` için "Sayfa bulunamadı" gösterip takıldı (şifreli DB anahtarı keychain'de, kopyalanmadı); temiz kurulum + onboarding araç bütçesine sığmadı. |
| Hafta / Ay yakınlaştırması, Alanlar katmanı, Düzelt | açık/koyu | iPhone/iPad | yok | KALAN: yalnız widget testi kapsamında (mevcut). |

## Bulgular

- **B1 (düşük)** Onay şeridinde "Anladığım" etiketi ile ilk alan satırı bitişik; etiket altına ~4–8 px boşluk gerekir.
- **B2 (yüksek, büyük yazı)** `accessibility-extra-large`: alt çubuk etiketleri kelime ortasından bölünüyor ("Bugü/n", "Keşfe/t", "İçgör/ü"); etiket tek satır + ellipsis ya da ikon+kısa etiket olmalı.
- **B3 (yüksek, büyük yazı)** Aynı ölçekte üst kart (tarih "14 Kasım ..." kısalıyor) + yüzen Anlat/Sor çubuğu + alt çubuk ekranın çoğunu kaplıyor; kaydırılabilir alan ~yarım ekrana iniyor, onay şeridi düğmeleri ilk bakışta erişilemiyor. Yüzen çubuklar büyük yazıda sabit yükseklikli ve içerik alanını yiyor.
- **B4 (bilgi)** Bayrak açıkken onboarding bitişi `/nehir`'e değil `/home` (Bugün) ekranına gidiyor; Nehir yalnız açılışta/derin bağlantıda (`lifeos:///nehir`) görünüyor. Kabul testi için `OnboardingV2` çıkışının hedefi (`context.go('/home')`) Nehir bayrağında gözden geçirilmeli.
- **B5 (bilgi)** iOS sistem öğeleri: ilk metin girişinde klavye öğretici penceresi çıkar; özel şema açılışında "LifeOS ile açılsın mı?" onayı çıkar. Mikrofon/izin diyaloğu çıkmadı.
- **B6 (test boşluğu)** Mevcut testler koyu tema ve onay şeridi + büyük yazıyı kapsamıyordu (harness `ThemeData` vermiyordu; `nehir_yazi_olcegi_test` yalnız çıplak ekranlar). Alt çubuk harness'te yok, B2/B3 widget testiyle yakalanamıyor (yalnız simülatör).

## Test sıkılaştırma

`test/features/nehir/nehir_test_harness.dart`: `pumpNehir(parlaklik:)` eklendi. `nehir_yazi_olcegi_test.dart`: onay şeridi 2.0x (açık/koyu, 360 dar; üç düğme var, taşma yok) ve koyu tema boş gün. 3 ardışık koşu: 15/15. lib değişikliği yok.
