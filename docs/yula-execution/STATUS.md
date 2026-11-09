# STATUS — LifeOS (YULA icra durumu)

Güncelleme: 2026-11-09 · Taban: `origin/develop` `b3a9bf6b` (#225 merge). Durum kodları: ana talimat §12.4.

| Bilet | Durum | Kanıt |
|---|---|---|
| AUDIT-01 / LIFE-P0-01 | READY (envanter yazıldı; vault `40 Referanslar/📑 AUDIT-01 — LifeOS (2026-11-08).md`) | develop'a göre `c1853f10`; sonra #215 ile `5be025f5` |
| LIFE-P0-02 | DONE | [#215](https://github.com/kocakkmustafa/lifeos/pull/215) merge `5be025f5`; sözleşme + 28 birim testi; ADR-0001 |
| LIFE-P0-03 | DONE | [#216](https://github.com/kocakkmustafa/lifeos/pull/216) merge `9be729fd`; aday ayrıştırıcı (TR+EN), `capture_candidates` (Drift v23), onay servisi, aday tabanlı onay sheet'i; 60 TR + 60 EN altın örnek; ADR-0002 |
| LIFE-P0-04 | DONE | [#217](https://github.com/kocakkmustafa/lifeos/pull/217) merge `fa2eb34d`; Bugün'de en çok 5 öncelik kartı (gerekçe + kaynak sheet'i), aday yoksa kart yok; sahip dönemi + gece yarısı yenileme; tam paket 5685/57 atlandı/0 düştü; ADR-0003. Açık sınır: kullanıcı hedefi (`focusKinds`) üretimde bağlı değil |
| LIFE-QA-01 | IN_REVIEW (bu PR) | `capture_persistent_insight_journey_test` `drain()` koşula bağlandı (`drainUntil`); `test/features/today` `--concurrency=8` 250/250; flake yeniden üretilemedi, düzeltme tasarım gereği |
| LIFE-P0-05 | DONE | [#220](https://github.com/kocakkmustafa/lifeos/pull/220) merge `4c2c1941`; yerel kaynaklı "Kayıtlarımdan sor" (fatura/randevu/garanti, TR+EN, 39 soruluk altın test); ADR-0004 |
| LIFE-P0-04b | DONE | [#221](https://github.com/kocakkmustafa/lifeos/pull/221) merge `00a6cdcd`; onboarding çipleri + Ayarlar "Bugün odak alanları", sahip kapsamlı Hive `todayFocusAreas`; ADR-0005 |
| LIFE-P0-06 | DONE | [#222](https://github.com/kocakkmustafa/lifeos/pull/222) `c0fb9846`, [#223](https://github.com/kocakkmustafa/lifeos/pull/223) `d36056a9`, [#224](https://github.com/kocakkmustafa/lifeos/pull/224) `941b32ec`, [#225](https://github.com/kocakkmustafa/lifeos/pull/225) `b3a9bf6b` (pre-v22 kopya hesap silmede silinir), [#231](https://github.com/kocakkmustafa/lifeos/pull/231) `d15df106` (Map olmayan `data` reddi), [#232](https://github.com/kocakkmustafa/lifeos/pull/232) `3d34d861` (yanlış anahtar → failedCipherMismatch), [#233](https://github.com/kocakkmustafa/lifeos/pull/233) `3a94b23f`; ADR-0006. Karar bekleyen: düz metin fallback değişmedi |
| LIFE-P0-07 | DONE | [#234](https://github.com/kocakkmustafa/lifeos/pull/234) merge `707d6c0d`; alt bar "Keşfet", `/home`'da Health Connect kartının altında 5 lens kartı, 5 persona walkthrough (`walkthrough-LIFE-P0-07.md`); ADR-0007 |
| LIFE-P0-08 | BLOCKED_ACCESS | Gerçek cihaz (iOS+Android ≥2) yok; kurucu cihaz/erişim sağlayınca |
| SEC-LIFE-02 | IN_REVIEW | [#235](https://github.com/kocakkmustafa/lifeos/pull/235) nedensellik dili lint'i (14 dil, 29 test), ihlal yok |
| SEC-LIFE-03 | IN_REVIEW (bu PR) | kaynaksız bulut cevabında tutar uyarısı (`amount_like_text`), ADR-0008 |
| LIFE-P1-01 (dilim 1) | IN_REVIEW (bu PR) | içe aktarmada 20 çift kayıt senaryosu (`import_duplicate_scenarios_test`), kırmızı yok, ADR-0009. Dilim 1 bulgusu, sonraki bilet adayları: mood ezme düzeltmesi; satır bazlı 'yine de ekle'; tür dahil dedup anahtarı |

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
