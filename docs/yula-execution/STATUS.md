# STATUS — LifeOS (YULA icra durumu)

Güncelleme: 2026-11-08 · Taban: `origin/develop` `5be025f5` (#215 merge). Durum kodları: ana talimat §12.4.

| Bilet | Durum | Kanıt |
|---|---|---|
| AUDIT-01 / LIFE-P0-01 | READY (envanter yazıldı; vault `40 Referanslar/📑 AUDIT-01 — LifeOS (2026-11-08).md`) | develop'a göre `c1853f10`; sonra #215 ile `5be025f5` |
| LIFE-P0-02 | DONE | [#215](https://github.com/kocakkmustafa/lifeos/pull/215) merge `5be025f5`; sözleşme + 28 birim testi; ADR-0001 |
| LIFE-P0-03 | IN_REVIEW (bu PR) | aday ayrıştırıcı (TR+EN), `capture_candidates` (Drift v23), onay servisi, aday tabanlı onay sheet'i; 60 TR + 60 EN altın örnek; ADR-0002 |
| LIFE-P0-04…08 | BACKLOG | LIFE-P0-03'e bağlı |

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
