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
status: DONE   # PR #215, develop 5be025f5 (2026-11-08)
```

```yaml
id: LIFE-P0-03
product: lifeos
phase: P0
owner_role: LIFE+UX
review_role: SEC+QA (ayrı alt ajan)
priority_reason: "Çok alanlı doğal dil girdisi ve onaysız kayıt yasağı Bugün/Hafıza'nın (P0-04/05) girdisidir; yeni türler ve yazım anı çift-yazma kapısı burada tamamlanır."
user_outcome: "Kullanıcı 'Kahve 85, su 500, 12 Kasım fatura' yazar; üç ayrı aday görür, tarih belirsizse sorulur, tek onayla yazar; aynı belge/kaynak ikinci kez yazılmaz."
depends_on: [LIFE-P0-02]
repo: "kocakkmustafa/lifeos"
entry_files:
  - lib/domain/capture/capture_candidate_parser.dart
  - lib/domain/capture/capture_candidate_store.dart
  - lib/data/repositories/drift_capture_candidate_store.dart
  - lib/features/today/domain/capture_commit_service.dart
  - lib/features/today/presentation/widgets/capture_confirm_sheet.dart
  - lib/features/today/widgets/capture_bar.dart
scope_in:
  - "aday ayrıştırıcı (TR+EN): ölçüm/finans + fatura/randevu/garanti/dekont, tarih çıkarımı, güven/belirsizlik işaretleri"
  - "kalıcı aday deposu: yeni tablo capture_candidates (Drift v23), sahip ayrımı, yazım anında checkDuplicate, DB benzersiz anahtarı"
  - "onay sheet'i aday tabanlı: tarih/tutar düzeltme, 'tarih gerekli', düşük güven, ikiz sorusu"
  - "para birimi uyumu (captureCandidateCurrencyMatches) tüm partiyi yazımdan önce doğrular"
  - "hesap silme (FinanceOwnerPurge) capture_candidates'i de siler"
  - "60 TR + 60 EN altın örnek"
scope_out:
  - "fatura/dekont onayının finans kaydı yazması (ADR-0002: ayrı, açık adım; LIFE-P1-01)"
  - "yedek/geri yükleme negatif testleri ve cihaz kanıtı (LIFE-P0-06, P0-08)"
  - "Bugün kartı / Hafıza sorguları (P0-04, P0-05)"
acceptance_tests:
  - "§5.4/1: üç aday, onaysız kesin kayıt yok, tarih belirsizse sorulur/işaretlenir"
  - "§5.4/2: aynı kaynak ikinci kez → duplicateSource; ölçüm/finans sink'i bir kez çağrılır"
  - "120 altın örnek (60 TR + 60 EN) ve değişmezler"
  - "v22→v23 göç additive; purge yalnız sahibin adaylarını siler"
negative_tests:
  - "eksik alanlı/onaysız aday hiçbir yere yazılmaz"
  - "para birimi çelişirse HİÇBİR satır yazılmaz"
  - "aşağı akış yazımı patlarsa aday satırı geri alınır"
  - "farklı sahibin aynı kaynak başvurusu çakışmaz"
telemetry: []
security_impact: "Yeni kişisel veri tablosu (ham metin, tutar) yalnız cihazda; owner_ref ile ayrılır; hesap silmede silinir. Yeni ağ akışı yok."
cost_effect_usd_per_month: "0"
rollback: "capture_candidates tablosunu bırak, schemaVersion 22'ye dön (veri yalnız bu tabloda); ayrıştırıcı/sheet değişikliği PR geri alınır"
evidence_required: ["commit SHA", "flutter test sonucu", "analyze", "architecture_check", "reviewer raporu", "CI"]
status: IN_REVIEW
```

