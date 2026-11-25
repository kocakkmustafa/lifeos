# STATUS — LifeOS (YULA icra durumu)

Güncelleme: 2026-11-13 · Taban: `origin/develop` `a225213a` (#253 merge). Durum kodları: ana talimat §12.4.

| Bilet | Durum | Kanıt |
|---|---|---|
| AUDIT-01 / LIFE-P0-01 | READY (envanter yazıldı; vault `40 Referanslar/📑 AUDIT-01 — LifeOS (2026-11-08).md`) | develop'a göre `c1853f10`; sonra #215 ile `5be025f5` |
| LIFE-P0-02 | DONE | [#215](https://github.com/kocakkmustafa/lifeos/pull/215) merge `5be025f5`; sözleşme + 28 birim testi; ADR-0001 |
| LIFE-P0-03 | DONE | [#216](https://github.com/kocakkmustafa/lifeos/pull/216) merge `9be729fd`; aday ayrıştırıcı (TR+EN), `capture_candidates` (Drift v23), onay servisi, aday tabanlı onay sheet'i; 60 TR + 60 EN altın örnek; ADR-0002 |
| LIFE-P0-04 | DONE | [#217](https://github.com/kocakkmustafa/lifeos/pull/217) merge `fa2eb34d`; Bugün'de en çok 5 öncelik kartı (gerekçe + kaynak sheet'i), aday yoksa kart yok; sahip dönemi + gece yarısı yenileme; tam paket 5685/57 atlandı/0 düştü; ADR-0003. Açık sınır: kullanıcı hedefi (`focusKinds`) üretimde bağlı değil |
| LIFE-QA-01 | DONE | [#218](https://github.com/kocakkmustafa/lifeos/pull/218) merge `9b51ac71`; `capture_persistent_insight_journey_test` `drain()` koşula bağlandı (`drainUntil`); `test/features/today` `--concurrency=8` 250/250; flake yeniden üretilemedi, düzeltme tasarım gereği |
| LIFE-P0-05 | DONE | [#220](https://github.com/kocakkmustafa/lifeos/pull/220) merge `4c2c1941`; yerel kaynaklı "Kayıtlarımdan sor" (fatura/randevu/garanti, TR+EN, 39 soruluk altın test); ADR-0004 |
| LIFE-P0-04b | DONE | [#221](https://github.com/kocakkmustafa/lifeos/pull/221) merge `00a6cdcd`; onboarding çipleri + Ayarlar "Bugün odak alanları", sahip kapsamlı Hive `todayFocusAreas`; ADR-0005 |
| LIFE-P0-06 | DONE | [#222](https://github.com/kocakkmustafa/lifeos/pull/222) `c0fb9846`, [#223](https://github.com/kocakkmustafa/lifeos/pull/223) `d36056a9`, [#224](https://github.com/kocakkmustafa/lifeos/pull/224) `941b32ec`, [#225](https://github.com/kocakkmustafa/lifeos/pull/225) `b3a9bf6b` (pre-v22 kopya hesap silmede silinir), [#231](https://github.com/kocakkmustafa/lifeos/pull/231) `d15df106` (Map olmayan `data` reddi), [#232](https://github.com/kocakkmustafa/lifeos/pull/232) `3d34d861` (yanlış anahtar → failedCipherMismatch), [#233](https://github.com/kocakkmustafa/lifeos/pull/233) `3a94b23f`; ADR-0006. Karar bekleyen: düz metin fallback değişmedi |
| LIFE-P0-07 | DONE | [#234](https://github.com/kocakkmustafa/lifeos/pull/234) merge `707d6c0d`; alt bar "Keşfet", `/home`'da Health Connect kartının altında 5 lens kartı, 5 persona walkthrough (`walkthrough-LIFE-P0-07.md`); ADR-0007 |
| LIFE-P0-08 | BLOCKED_ACCESS | Gerçek cihaz (iOS+Android ≥2) yok; kurucu cihaz/erişim sağlayınca |
| SEC-LIFE-02 | DONE | [#235](https://github.com/kocakkmustafa/lifeos/pull/235) merge `89f73c3f`; nedensellik dili lint'i (14 dil, 29 test), ihlal yok |
| SEC-LIFE-03 | DONE | [#236](https://github.com/kocakkmustafa/lifeos/pull/236) merge `777e08d4`; kaynaksız bulut cevabında tutar uyarısı (`amount_like_text`), ADR-0008 |
| LIFE-P1-01 (dilim 1) | DONE | [#240](https://github.com/kocakkmustafa/lifeos/pull/240) merge `56917891`; içe aktarmada 20 çift kayıt senaryosu (`import_duplicate_scenarios_test`), kırmızı yok, ADR-0009. Dilim 1 bulgusu, sonraki bilet adayları: mood ezme düzeltmesi; satır bazlı 'yine de ekle'; tür dahil dedup anahtarı |
| SEC-LIFE-01 | DONE | [#237](https://github.com/kocakkmustafa/lifeos/pull/237) merge `c893c0da`; AI gateway rıza yok = ağ çağrısı 0; sunucu log sızıntı testi |
| LIFE-P1-01b | DONE | [#242](https://github.com/kocakkmustafa/lifeos/pull/242) merge `2ced1dfc`; Daylio içe aktarımı elle girilmiş mood değeri/notunu ezmez |
| LIFE-P1-01c | DONE | [#244](https://github.com/kocakkmustafa/lifeos/pull/244) merge `5d5388e4`; "yine de ekle" satır bazlı |
| LIFE-P1-01d | DONE | [#246](https://github.com/kocakkmustafa/lifeos/pull/246) merge `85940a16`; tür dahil dedup anahtarı + sayaçlı dedup |
| LIFE-P1-01e | DONE | [#249](https://github.com/kocakkmustafa/lifeos/pull/249) merge `4559ad5e`; PDF metin çıkarma (`pdf_graphics`, ağsız); ADR-0010 |
| LIFE-UX-01 | DONE | [#238](https://github.com/kocakkmustafa/lifeos/pull/238) merge `7a17150a`; arayüz denetimi ve zihinsel model |
| LIFE-UX-02 | DONE | [#239](https://github.com/kocakkmustafa/lifeos/pull/239) merge `c41a98a1`; arayüz konseptleri ve matris |
| LIFE-UX-03 | DONE | [#241](https://github.com/kocakkmustafa/lifeos/pull/241) merge `8e7e10ec`; ADR-D01 ve 04-design (Gün Nehri hibrit) |
| LIFE-UX-04 | DONE | [#243](https://github.com/kocakkmustafa/lifeos/pull/243) merge `838c8759`; Gün Nehri etkileşimli prototip (`ENABLE_NEHIR` arkasında, varsayılan kapalı) |
| LIFE-UX-05a | DONE | [#245](https://github.com/kocakkmustafa/lifeos/pull/245) merge `40dddcdd`; Gün Nehri çekirdeği |
| LIFE-UX-05b | DONE | [#247](https://github.com/kocakkmustafa/lifeos/pull/247) merge `8bd72fc9`; takvim gün↔hafta, tarih atlama, ay ızgarası |
| LIFE-UX-05c | DONE | [#248](https://github.com/kocakkmustafa/lifeos/pull/248) merge `fabedce1`; Anlat/Sor onay şeridi + Düzelt yazım yolu |
| LIFE-UX-05d | IN_REVIEW | kalıcı bekleyen taslak: Drift v23→v24 (`pending_capture_drafts`, additive; kurucu kararı 2026-11-21 "Onayla, şimdi yapılsın"); taslak kayıt DEĞİLDİR, onay/ret satırı siler, hesap silme temizler; PR bağlantısı PR açılınca |
| LIFE-UX-05c2 | IN_REVIEW | Hızlı kayıt su çipleri doğrudan yazmaz; kalıcı bekleyen taslak (Algılandı) açar, onay şeritte (Project kararı 2026-11-23); 05d üstüne yığılı; 7 rota çipi form açar, değişmedi |
| LIFE-UX-05g | BLOCKED_POLICY | v2 üreticileri ADR-D02 şemasına bağlı (tanım ayrı karar bekler) |
| LIFE-UX-05e | DONE | [#250](https://github.com/kocakkmustafa/lifeos/pull/250) merge `e1a13abe`; Alanlar derin katmanı (`ENABLE_NEHIR` arkasında) |
| LIFE-UX-05f | DONE | [#252](https://github.com/kocakkmustafa/lifeos/pull/252) merge `adb82f86`; Değişimler (W9) + erişilebilirlik/golden sertleştirme |
| LIFE-UX-05g-txt | DONE | [#253](https://github.com/kocakkmustafa/lifeos/pull/253) merge `a225213a`; README/ARB 'Gemini' sağlayıcı metni |
| LIFE-QA-flake (nehir anlat/sor) | DONE | [#251](https://github.com/kocakkmustafa/lifeos/pull/251) merge `ac8634b0`; özdeş aday satır kimliği çakışması kararlı sıra ekiyle giderildi |
| dependabot go_router 18.1.3 | DONE | [#226](https://github.com/kocakkmustafa/lifeos/pull/226) merge `36a4cb2e` |
| dependabot in_app_purchase 3.3.1 | DONE | [#227](https://github.com/kocakkmustafa/lifeos/pull/227) merge `31d959ec` |
| dependabot hive_ce_generator 1.12.1 | DONE | [#228](https://github.com/kocakkmustafa/lifeos/pull/228) merge `a56b4e81` |
| dependabot record 7.1.2 | DONE | [#230](https://github.com/kocakkmustafa/lifeos/pull/230) merge `4e495a40` |
| dependabot sentry_flutter 10 | IN_REVIEW | #229 kapatıldı: sentry_flutter 10 SwiftPM ister; LIFE-IOS-01 [#254](https://github.com/kocakkmustafa/lifeos/pull/254) birleşti, yerine LIFE-IOS-02 [#256](https://github.com/kocakkmustafa/lifeos/pull/256) |
| LIFE-IOS-01 | DONE | [#254](https://github.com/kocakkmustafa/lifeos/pull/254) merge `75fb1c42`; SwiftPM geçişi. Dayanak: pubspec `flutter.config.enable-swift-package-manager: true` + Flutter xcodeproj göçü; `home_widget` ve `printing` CocoaPods'ta kaldı (hibrit) |
| STATUS.md docs güncellemesi | DONE | [#255](https://github.com/kocakkmustafa/lifeos/pull/255) merge `a21c8a5c` |
| LIFE-IOS-02 | IN_REVIEW | [#256](https://github.com/kocakkmustafa/lifeos/pull/256) sentry_flutter 10; CI GitHub Actions faturalamasında bloklu; gizlilik kapısı `traceLifecycle=static`; 1.6.2'ye girmez |
| Release 1.6.2+31 | IN_REVIEW | [#257](https://github.com/kocakkmustafa/lifeos/pull/257) `release/1.6.2` → `main`; aynı CI engeli; yerel analyze + architecture_check + tam test 6249 geçti (bu CI değildir) |

## Neyin canlı olduğu (`CONFIRMED_PRODUCTION` verilmedi)
- iOS 1.6.1 (30): App Store'da onaylı, yayın bekliyor (`PENDING_DEVELOPER_RELEASE`, ASC API okuması 2026-11-07/08); canlı sürüm 1.6.0.
- Play: alpha kanalında 1.6.1 (30) `completed`; production boş.
- Bu PR develop'ta kalır; mağaza sürümüne girmesi ayrı release PR ve kurucu onayıyla. Durum: `IMPLEMENTED`, `DEPLOYED` değil.

## LIFE-P0-03 — kullanıcıya görünen davranış
- Hızlı kayıt (Bugün): "Kahve 85, su 500, 12 Kasım fatura" → üç ayrı aday; tarih belirsizse "tarih gerekli" ya da "kontrol et"; tek onay; onaysız hiçbir kesin kayıt yok.
- Yeni türler: fatura, randevu, garanti, dekont/fiş. Bunlar yalnız aday deposuna yazılır; finans kaydı DEĞİLDİR (ADR-0002/5).
- Aynı kaynak ikinci kez yazılmaz; olası ikiz (belge/fiş) kullanıcıya sorulur; para birimi çelişirse hiçbir satır yazılmaz.
- Şema: v22 → v23 (yeni tablo, additive). Hesap silme bu tabloyu da siler.

## Testler
- Hedef: `flutter test test/domain/capture test/data/repositories test/features/today` yeşil (golden 120 örnek + değişmezler + davranış; depo 12; onay servisi 13; sheet 16; gezi testleri).
- Tam `flutter test` (yerel, paralel): 5659 geçti, 57 atlandı, 2 düştü: `capture_persistent_insight_journey_test` (2 test). Ayrı koşuda ve `test/features/today` dizi koşusunda yeşil; devir notundaki bilinen yük-bağımlı kararsızlık ailesi. Taban (develop) üzerinde karşılaştırma yapılmadı. Kesin sonuç CI.
- `flutter analyze --fatal-warnings --no-fatal-infos` 0; `tool/architecture_check.sh` temiz.

## Bilinen açıklar
- Cihaz kanıtı (gerçek cihaz offline/erişilebilirlik) LIFE-P0-08'e kalır; yedek/geri yükleme bu tabloyu LIFE-P0-06'da sınanacak.
- ADR-0002 "açık sınırlar" (elle düzeltilen satır çipi, "kaydedildi" sayısı, kısmi sink hatası, sürüm düşürme).
- Apple abonelik (`lifeos.premium.*`) durumu araçla okunamadı; ASC Console bakışı gerekir.
