# BACKLOG — LifeOS (YULA icra biletleri)

Tek indeks vault'ta: `10 Holding/📋 YULA İcra Backlog.md`. Burada yalnız repo içi bilet tanımı (ana talimat §4 formatı).

```yaml
id: LIFE-P0-02
product: lifeos
phase: P0
owner_role: ARCH+SEC (LIFE uygular)
review_role: SEC (ayrı alt ajan; PR yazarı kendi işinin denetçisi olmaz)
priority_reason: "Capture'da kaynak/onay/çift-yazma sözleşmesi yok; Sor, Bugün ve Hafıza (P0-03/04/05) buna dayanır."
user_outcome: "Kullanıcı onaylamadığı hiçbir kayıt kalıcı olmaz; aynı belge iki kez yüklenince ikiz uyarısı alır. (Bakiyenin iki kez etkilenmemesi yazım anındaki denetimdir: LIFE-P0-03, ADR-0001 madde 4b.)"
depends_on: [LIFE-P0-01]
repo: "kocakkmustafa/lifeos"
entry_files:
  - lib/domain/compute/quick_capture_parser.dart
  - lib/domain/capture/capture_candidate.dart
  - lib/features/today/domain/quick_capture_apply_service.dart
  - lib/domain/ai/memory_fact.dart
  - lib/features/brain/domain/reconciliation.dart
scope_in:
  - "capture_candidate + source_provenance sözleşmesi (saf Dart) ve testleri"
  - "yeni türler: bill, appointment, warranty, receipt"
  - "çift yazma kapısı (identicalSource / possibleTwin)"
  - "ADR-0001 (migrasyon ve geri alma planı)"
scope_out:
  - "Drift tablosu / migrasyon / schemaVersion (LIFE-P0-03)"
  - "UI (Sor yüzeyi, önizleme), ayrıştırıcıya yeni türleri öğretmek"
  - "canonical_fact, notification_event türleri"
acceptance_tests:
  - "onaysız aday canPersist=false; onay sonrası true"
  - "tutarsız gider, tarihsiz fatura/randevu/garanti, unknown tür onaylanamaz"
  - "aynı source+sourceRef ikinci kez: identicalSource"
  - "aynı içerik, ref yok: possibleTwin; farklı tutar/gün: none"
  - "CaptureType'ın her değeri CandidateKind'e eşlenir"
negative_tests:
  - "reddedilen aday onaylanamaz"
  - "onaylanmamış/reddedilmiş kayıtlar ikiz sayılmaz"
  - "düzenleme onayı sıfırlar"
telemetry: []
security_impact: "Yeni veri akışı yok. Aday ham metni içerir; günlüklere yazılmaz (bu PR günlük eklemez)."
cost_effect_usd_per_month: "0; yeni ücretli servis yok"
rollback: "dosyaları sil (çağıran yok); kalıcı yazım LIFE-P0-03'te yeni tablo ile gelir"
evidence_required: ["commit SHA", "flutter test sonucu", "analyze", "architecture_check", "reviewer raporu"]
status: IMPLEMENTING
```
