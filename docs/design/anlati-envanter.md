# Anlatı girişi ve mentör altyapısı — kanıtlı envanter

_Kesit: `develop` @ `e15b62c3`, 2026-10-31. Tasarım: `docs/design/anlati-alan-mentor.md`. Yollar repo köküne göre; `dosya:satır` kanıt olarak verilmiştir._

## 1. Bugünkü üç giriş kapısı

| Kapı | Nerede | Ayrıştırma | Alanlar | Onay | AI kapalıyken |
|---|---|---|---|---|---|
| **L3 hızlı kayıt çubuğu** (yalnız metin) | Today, `lib/features/today/widgets/capture_bar.dart` | Deterministik regex + anahtar sözcük, **yalnız TR+EN** (`lib/domain/compute/quick_capture_parser.dart:1-16`) | harcama, gelir, su, uyku, kafein, egzersiz, adım, ruh hâli 1–5 (`:18-28`) | Zorunlu (`capture_confirm_sheet.dart:18-32`) | Çalışır |
| **AI günlük** `/ai-journal` (metin) | `lib/features/today/presentation/screens/ai_journal_entry_screen.dart` | Haiku `journal_extract` (`supabase/functions/ai-gateway/haiku.ts:43-44`) | `health_log` (kalori, makro, su, uyku saati, kardiyo, antrenman/esneme yapıldı mı), `education_log`, `finance_tx`, `life_alignment` | Zorunlu (`AiConfirmationSheet`, `ai_journal_entry_screen.dart:100-114`) | Gizli (`today_screen.dart:262-264`) |
| **Z-Rapor** (ses + metin) | `/brain/z-report`, `lib/features/brain/presentation/z_report_screen.dart` | Ses: OS `speech_to_text` (`voice_recording_service.dart:59-85`). Ayrıştırma: Haiku `metrics_extract` (`haiku.ts:45-46`) | Serbest `metricKind` + domain (health/life/education/vehicle/finance) | Önizleme → seçerek onay → geri alınabilir (`brain_service.dart:140-350`) | Gizli (`today_screen.dart:113-116`, `now_card.dart:56,71`, `settings_screen.dart:119-125`) |

**Gözlemler**

1. Bu üç kapının şeması, kart tasarımı ve yazma yolu birbirinden farklı. Tek şemaya bağlanmaları F0.3/F1'in işi.
2. L3 çubuğunda mikrofon yok (`capture_bar.dart:170-208`); ses yalnız Z-Rapor'da. TTS yok.
3. Günlük metni şifreli olarak kaydediliyor (`today_screen.dart:307-345`), ama `sentiment` ve `extractedItems` alanlarını dolduran kod yok (`journal_entry.dart:5-15`).
4. AI şemasında ruh hâli, enerji, adım, kafein, iş notu ve ilişki notu yok. L3'te ise eğitim, kalori ve not yok.

## 2. Alanlar

| Alan (tasarım) | Bugün | Kanıt |
|---|---|---|
| finance | Geniş modül | `lib/data/database/tables/finance_tables.dart` |
| health / nutrition / exercise | Var | `health_tables.dart`, `daily_entry.dart:82-110` |
| sleep | Var | `health_tables.dart:82`, `daily_entry.dart:93-98` |
| learning | Var | `education_tables.dart` |
| mood | Var (ruh hâli, enerji, kaygı, not, şükran) | `lib/features/brain/mood_brain_controller.dart:57-100` |
| habit | Var | `habit_repository.dart`, `cross_module_tables.dart` |
| **work** | Ayrı alan **yok**; yalnız ruh hâli tetikleyicisi `'work'` ve `ProjectCategory.career` | `mood_tracker_screen.dart:441-448`, `life_models.dart:5` |
| **relationships** | Ayrı alan **yok**; `LifeArea.relationships`, PERMA, tetikleyici `'relationship'` | `life_models.dart:3`, `perma_service.dart:25` |
| note | Günlük | `journal_provider.dart:83` |

## 3. İlişki motoru

- Deterministik Pearson korelasyonu. |r| ≥ 0,85 "güçlü", 0,6–0,85 "aday", minN = 5. Not metni her durumda "korelasyon ≠ nedensellik" der (`lib/features/brain/domain/correlation_candidate.dart:15-62`).
- Tarama, ortak günlerdeki bütün metrik çiftlerini dener (`insight_service.dart:39-80`). Finans metriği `spending` beyin hücresine bağlı (`capture_brain_bridge.dart:41,101`).
- Gösterim: n, r, tarih aralığı, iki mini grafik (`brain_insights_screen.dart:752-790`).
- **Eksik:** gecikmeli korelasyon, güven aralığı, "yetersiz veri" etiketi.

## 4. AI gateway

- Model `claude-haiku-5-5` (`haiku.ts:6-10`). Görevler `journal_extract | metrics_extract | ask` (`handler.ts:3`).
- `ask` görevine hiçbir geçmiş ya da kayıt gönderilmiyor (`haiku.ts:41-42`, `brain_service.dart:371-383`).
- Kural: 24 saat × 20 deneme, sonrasında abone başına 20/gün, global tavan yok (`supabase/migrations/20261022000000_ai_gateway_trial_subscriber_no_global_cap.sql`).
- Derleme bayrağı `ENABLE_AI_GATEWAY` varsayılan `false` (`lib/core/config/ai_config.dart:3-6`). Kullanılabilirlik bayrak ve sunucu politikasıyla belirleniyor (`lib/app/di/ai_gateway_providers.dart:63-71`).
- Rıza: develop'ta v1, metin başına (`lib/shared/widgets/ai_text_sharing.dart`). v2 `feat/ai-online-consent-v2` dalında (PR #183).
- Canlı durum: deploy edilmedi (LOS-10).

## 5. Hafıza, mentör, cihaz-içi model — ölü ya da bağlanmamış kod

| Parça | Durum | Kanıt |
|---|---|---|
| `MemoryFact` + `/settings/ai-memory` | Depo ve elle ekleme ekranı var; **hiçbir prompt'a enjekte edilmiyor** | `lib/domain/ai/memory_fact.dart`, `lib/core/services/memory_facts_service.dart` |
| Mentör persona (calm / tough / stoic) | `systemPromptPrefix` hiçbir yerde kullanılmıyor | `lib/core/services/mentor_persona_service.dart` |
| Cihaz-içi Gemma / EmbeddingGemma | 935 satırlık implementasyon var; production'da stub | `flutter_gemma_local_ai_service.dart`, `local_ai_service.dart:139-141`, `main.dart:167-168` |
| Graph-RAG `answer()` | Kod bağlı; embed boş döndüğü için çalışmıyor | `brain_service.dart:385-404`, `graph_rag.dart` |
| `offline_parse_service.dart` | Hiçbir yerden çağrılmıyor | `lib/core/services/offline_parse_service.dart` |
| `on_device_llm_service.dart` (Apple FM köprüsü) | Hiçbir yerden çağrılmıyor | `ios/Runner/OnDeviceLlmBridge.swift:17` |
| `SmartMemoryService` (AI haftalık özet) | Emekli, boş | `lib/features/memory/smart_memory_service.dart:1-5` |
| Haftalık mektup | Deterministik l10n şablonu | `program_weekly_letter.dart:7-16` |

**Mağaza notu:** Apple 2.5.19 (16 Ekim 2026) gizli, uykuda ya da belgelenmemiş özellikleri yasaklıyor. Bu yüzden bağlanmamış ayar ekranları (mentör persona, AI hafıza) ya bağlanmalı ya da gizlenmeli. Mağaza ve inceleme metinlerinde yetenek olarak anlatılmamalı.

## 6. Yerel veri ve güvenlik

- **Şifreli yerel depolama:** Hive AES, 23 kutu (`lib/core/storage/hive_service.dart:151-175`). Drift ve brain SQLite sqlite3mc ile şifreli (`lib/core/database/db_factory.dart:36-80`). Anahtarlar secure storage'da (Keychain/Keystore).
- **Biyometrik uygulama kilidi yok.** `local_auth` bulunamadı.
- **Senkron:** Yalnız `trackers` ve `tracker_entries`; varsayılan kapalı; açacak UI yok. E2EE yolu bayrakla kapalı (`sync_service.dart:218-240`, `encrypted_sync_flags.dart`).
- **Export:** CSV, JSON, doktor PDF.
- **Import:** Daylio, Loop, Fuelio, Drivvo.
- **Hesap silme:** Uygulama içinden; edge `delete-account`.

## 7. Dil

17 ARB dosyası var (14 dil + 3 varyant). L3 sözlüğü yalnız TR ve EN.

## 8. Tasarıma göre eksikler (F1–F5 girdisi)

1. Birleşik şema ve doğrulayıcı (F0.3 başlattı).
2. Tek "anlat" kapısı + mikrofon.
3. `narrative_extract` gateway görevi.
4. Onay kartı v2.
5. Ruh hâli, enerji, iş ve ilişki notu türleri.
6. Günlük metnini isteğe bağlı ayrıştırma.
7. İlişki motoru v2: gecikmeli korelasyon, güven aralığı, yetersiz veri.
8. `MemoryFact`'e `sourceRefs`, `sensitive` ve `lastConfirmedAt` alanları; silme zinciri.
9. Bağlamlı mentör yanıtı ve haftalık AI mektubu.
10. Sunucuya ulaşan rapor kanalı.
11. Biyometrik kilit.
