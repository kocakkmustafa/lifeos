# DECISIONS — LifeOS (YULA icra kararları / ADR)

Kaynak talimat: Dört Ürün Ana Talimatı (2026-11-08) §4, §5. Her karar: bağlam, karar, sonuç, geri alma.

## ADR-0001 — Capture aday + kaynak izi sözleşmesi (LIFE-P0-02)

- **Tarih / durum:** 2026-11-08 · Önerildi (PR incelemesinde kabul edilir).
- **Bağlam:** Mevcut `CapturedEntry` (`lib/domain/compute/quick_capture_parser.dart`) yalnız `type, amount, unit, raw, confident` taşır; kaynak, kaynak başvurusu, onay ve düzenleme izi yoktur. Capture'da fatura/randevu/garanti/dekont türleri yoktur. Aynı dekont iki kez yazılırsa bunu yakalayan bir sözleşme yoktur (AUDIT-01, senaryo 1–2).
- **Karar:**
  1. Yeni saf-Dart sözleşme `lib/domain/capture/capture_candidate.dart`: `CaptureCandidate`, `SourceProvenance`, `EditRecord`, `CandidateKind`, `CaptureSource`, `DuplicateVerdict`, `checkDuplicate`. `domain/` kuralı gereği data/Drift importu yoktur.
  2. Aday onaylanmadan `canPersist` false'tur. Eksik zorunlu alanlı aday (tutarsız gider, tarihsiz fatura/randevu/garanti, `unknown` tür) `confirm` ile onaylanamaz; sessiz düzeltme/uydurma yok.
  3. Kaynak adları `user_manual, import_csv, healthkit, calendar, photo_ocr, parsed_ai` (ana talimat §5.2) sabit `wireName` ile saklanır.
  4. Çift yazma: aynı `source + sourceRef` (boş başvuru "yok" sayılır) için `checkDuplicate` `identicalSource` döner; içerik parmak izi (tür, tutar 2 hane, birim küçük harf, yerel takvim günü; tarihli belge türlerinde ham metin hariç, diğerlerinde Türkçe-güvenli normalize ham metin dahil) aynıysa `possibleTwin` döner ve karar kullanıcıdadır. Aynı belgenin iki ayrı fotoğrafı (farklı hash) bu yüzden olası ikiz olarak yakalanır. UTC verilen an yerel güne çevrilir.
  4b. **Zorunluluk sınırı:** `checkDuplicate` ve `canPersist` yalnız karar verir; bu PR'da hiçbir yazıcıyı zorunlu kılmaz (çağıran yok). "Bakiye iki kez etkilenmez" garantisi, kalıcı katmanın yazım işleminin içinde `checkDuplicate`'i çağırıp `identicalSource`'ta reddetmesiyle LIFE-P0-03'te sağlanır ve orada test edilir. Aynı ref'li iki bekleyen aday ikisi de onaylanabilir; kapı yazım anındaki denetimdir.
  5. `CapturedEntry` değişmez; `CaptureCandidate.fromCapturedEntry` geriye uyumlu köprüdür. `confident == false` → güven 0.4 (< eşik 0.7, "gözden geçir").
  6. Zorunlu alanlar: gider/gelir/su/uyku/kafein/antrenman/adım/ruh hâli için sonlu ve pozitif miktar (ruh hâli 1–5); fatura/randevu/garanti için tarih; `unknown` tür hiç. Fatura ve dekont için tutar **bilinçli olarak isteğe bağlıdır** ("12'sinde internet faturam var"). Reddedilmiş aday ne onaylanır ne düzenlenir. Onay anı `confirmedAt` ile izde saklanır; `canPersist` durum + kullanıcı onayı + onay anı ister. Açık sınırlar: public kurucu ile onay durumu elle kurulabilir (kalıcı katman yalnız `canPersist` kabul eder); aynı günde yalnız saati değişen düzenleme iz yazmaz; bir alan null'a çekilemez.
  7. **Para birimi:** aday para birimi taşımaz; `unit` ayrıştırıcıdan gelir ve "kahve 85 usd" şu an `tl` çıkabilir. Para birimi uyumu (`captureCurrencyMatches`) LIFE-P0-03'te köprülenir; bu PR'da değil.
- **Kapsam dışı (bu PR):** Drift tablosu/migrasyonu, `schemaVersion` artışı, UI değişikliği, `canonical_fact` ve `notification_event` türleri. Gerekçe: şema değişikliği tek başına geri alınması pahalı bir iştir; önce sözleşme testle kilitlenir.
- **Sonraki adım ve geri alma:**
  - Kalıcı yazım, LIFE-P0-03'te ekleneceği tablo `capture_candidates` (kaynak/ref/güven/onay/izi sütunları) ile yeni tablo olarak gelir: eski kayıtlar etkilenmez, `schemaVersion` bir artar, geri alma = tabloyu bırakıp sürümü geri almak (veri yalnız yeni tabloda olduğundan kayıp yoktur). Bu plan LIFE-P0-03 bileti içinde yeniden doğrulanır.
  - Bu PR'ın geri alınması: dosyaları silmek yeterlidir; hiçbir çağıran yoktur (özellik bayrağı gerekmez).
- **Maliyet / veri akışı / izin:** yeni maliyet 0; yeni veri akışı yok; yeni izin yok.
