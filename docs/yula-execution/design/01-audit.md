# LIFE-UX-01 — LifeOS arayüz denetimi (Aşama 1)

Bilet: LIFE-UX-01 · Talimat: `40 Referanslar/📑 Dört Ürün Arayüz ve Deneyim Talimatı (2026-11-09).md` §7 Aşama 1 · Taban: `origin/develop` `777e08d4` (2026-11-09) · Kapsam: yalnız okuma; kod, tema ve renk değişmedi.

Yöntem: kod taraması (dosya:satır atıflı) + iOS simülatöründe çalışan uygulama (§10). README'ye değil koda güvenildi; sapmalar §9'da. Bulunamadı denen şey "kodda arandı, yok" demektir; doğrulanmayanlar §11'de ayrıca listelidir.

## 1. Ekranlar ve rotalar

Kaynak: `lib/app/router.dart`, `lib/app/routes/*.dart`. Yaklaşık 134 rota satırı (`docs/screen-registry.md:3` "137" diyor; küçük fark). `/auth`, `/reset-password`, `/onboarding` dışındaki tüm rotalar `AppShell` içindedir (`router.dart:107-115`).

| Alan | Rota → ekran (dosya:satır) | Amaç |
|---|---|---|
| Açılış / Keşfet | `/home` HomeScreen (`features/home/home_screen.dart:30`) | Health Connect kartı (:100), 5 lens kartı DiscoverLensesSection (:105), alan satırları Sağlık/Finans/Varlık/Eğitim/Yaşam (:117-250). Formu yok, yalnız yönlendirir. |
| Bugün | `/today` TodayScreen (`today/today_screen.dart:28`) | Bileşim :65-118: CaptureBar (:69), TodayPrioritySection (:74, ADR-0003), MemoryAskEntry (:76), TodayDomainPanel (:77), HealthConnect/Cycle (:83-86), TodayRoutinesSection ≤3 (:107), DaySummaryCard (:112). |
| Anlat / Sor | CaptureBar (`today/widgets/capture_bar.dart:465` TextField, :477 onSubmitted, :483 mikrofon); `/ai-journal` AiJournalEntryScreen (`today/presentation/screens/ai_journal_entry_screen.dart:24`); `/quick-add` (`quick_add/quick_add_screen.dart:11`) | Metin/ses → aday kayıt; onay yolu ADR-0002 |
| Beyin | `/brain/insights`, `/brain/z-report` (`brain/presentation/z_report_screen.dart:46`), `/brain/setup`, `/brain/settings`, `/insights/cross-domain` | İçgörü, Z-raporu |
| Zaman | `/weekly` (`weekly/weekly_screen.dart:33`, chevron gezinme :183,204), `/monthly` (PremiumFeatureGate) | Haftalık/aylık özet; **takvim ekranı yok** (§3) |
| Finans | `/finance` (`finance/finance_screen.dart:25`); `/finance/portfolio`, `/budget`, `/goals`, `/quick-entry` (`finance_quick_entry_screen.dart:30`), `/subscriptions` | Gelir-gider, bütçe, hedef, abonelik, portföy |
| Sağlık | `/health` (`health/health_screen.dart:26`); `/health/workout`, `/nutrition`, `/biology`, `/medications`, `/chronic`, `/bloodwork`, `/body-measurements`, `/recovery` (LIFE-212 ile kaldırıldı, 2026-12-13), `/stress-analytics`, `/pss10`, `/timeline`; `/today/health/*` (diyet, su, uyku, program; stres, ilaç, esneme LIFE-212 ile kaldırıldı, 2026-12-13) | Sağlık verisi, günlük kayıtlar |
| Eğitim / iş | `/education` (`education/education_screen.dart:22`); `/education/courses`, `/pomodoro`, `/weekly-plan`, `/weekly-review`, `/history`, `/analytics` (Premium); `/today/education/task/:id` (LIFE-212 ile kaldırıldı, 2026-12-13) | Çalışma planı, ders, görev |
| Yaşam | `/life-dashboard` (`life/life_dashboard_screen.dart:25`); `/life/habits`, `/lifestyle`, `/gratitude`, `/meditation`, `/breathing`, `/quarterly-plan`, `/vision`, `/freedom`, `/character`, `/project`; `/life/goals/new` (`life/screens/goal_setting_screen.dart:15`) | Alışkanlık, hedef, rutin |
| Varlıklar | `/assets` (`assets/screens/assets_list_screen.dart:16`); `/assets/new` (LIFE-212 ile kaldırıldı, 2026-12-13), `/:id`, `/:id/edit` | Araç, cihaz, garanti, bakım |
| Rutin / şablon | `/routines`, `/programs`, `/templates/library`, `/trackers`, `/categories` | Rutin ve program yönetimi |
| Arama | `/search` (`search/search_screen.dart:13`) | Genel arama |
| Hafıza / izin / ayar | `/settings` (`settings/settings_screen.dart:37`); `/settings/ai-memory` (`memory_facts_screen.dart:24`), `/your-data`, `/privacy`, `/backup`, `/export`, `/import`, `/diagnostics`, `/profile`; `/paywall`, `/persona` (LIFE-212 ile kaldırıldı, 2026-12-13), `/legal/*` | Hafıza, veri, yedek, gizlilik |

## 2. Navigasyon haritası

- **Global alt bar yok.** `lib/app/shell/app_shell.dart:18-102` yalnız oturum kapısı ve çevrimdışı şerit çizer; `router.dart:118` yorumu ("persistent bottom bar on all screens") koda aykırıdır.
- Alt bar ekran başınadır: `LifeMainTabs` (`today/widgets/life_main_tabs.dart:11-23`) → `today`→`/today`, `home`→`/home` (etiket "Keşfet", `app_tr.arb:2456`), `insights`→`/insights/cross-domain`, `me`→`/settings`; çağıranlar `today_screen.dart:59`, `home_screen.dart:93`. Alan ekranları (sağlık, eğitim, yaşam, finans) `LifeBottomTabBar` (`shared/design/atoms.dart:956`) kullanır.
- Yönlendirmeler: `/`→`/home` (:106); `/journal`→`/today` (:121); `/analytics`→`/weekly` (:340); `/finance-dashboard`→`/finance`; `/health-dashboard`→`/health`; `/education-dashboard`→`/education`; `/life`, `/life-center`→`/life-dashboard`; `/vehicle`→`/assets`; `/routines/templates`→`/templates/library`; `/education/habits`→`/life/habits`; `/education/goals`→`/life/goals/new`.
- Onboarding kapısı `router.dart:62-103` (feragatname kabulü, `exitMode`). Bilinmeyen rota `_RouteNotFoundScreen`.
- Kullanım sayıları: `context.push` 104, `context.go` 38, `context.pop` 23, `Navigator.pop` 97. `PopScope`/`WillPopScope` **0**: kaydedilmemiş form korunmuyor.
- Çıkışlar: Home → `/search` (`home_screen.dart:47`), `/monthly` (:64), `/weekly` (:79). Today → `/today/mood` (`today_screen.dart:101`), `/brain/z-report` (:124), `/programs` (:128), `/ai-journal` (:273), `/settings/archive-center` (:362).

## 3. Takvim ve gün gezinmesi

- Ayrı takvim ekranı **yok**. `table_calendar` yalnız `pubspec.yaml:76`'da bağımlılık; `TableCalendar` kullanımı 0.
- `showDatePicker` 12 dosyada, hep form içinde (ör. `assets/screens/asset_form_screen.dart`, `education/screens/course_form_screen.dart`).
- Haftalık gezinme yalnız `weekly_screen.dart:183,204` (chevron). Bugün'de gün gezinmesi kanıtı zayıf (`today_screen.dart:379` chevron; konumu doğrulanmadı).
- Takvim entegrasyonu (EventKit, CalendarContract, add_2_calendar) kodda **yok**.
- "Görev" için tek bir entity yok: (a) eğitim görevi `domain/models/education/daily_task_progress.dart:7`, Hive kutusu `education_daily_progress` (`education/data/repositories/daily_task_progress_repository.dart:11`), Drift'te değil; (b) `TaskWithProgress` (`domain/compute/education/education_compute_service.dart:28`); (c) Drift `Routines`/`RoutineLogs`, `Programs`/`ProgramDays`.

## 4. Tasarım sistemi (renkler korunur)

Renk tokenları (tasarım çalışmasında **değişmez**; kayıt amaçlı):
- Açık: `lib/shared/design/tokens.dart:22-71` (`LifeTokens`): bgPrimary `#F4F2F7`, bgElevated `#FAF8FD`, line `#E0D9E7`, inkPrimary `#302C3C`, inkSecondary `#62596F`, inkTertiary `#70677D`, accent `#76558F`, accentSoft `#E9DDF2`, success `#49745F`, warning `#8A642C`, danger `#A54555`; alan renkleri: sağlık `#49745F`, finans `#8A642C`, eğitim `#586DA0`, yaşam `#876399`, araç/varlık `#547B88`; accentDark `#C2A6D7`.
- Koyu: `lib/shared/design/semantic_colors.dart:22-53` (`LifePalette`, ThemeExtension :7): bgPrimary karışımı `#141824`, accent `#C3A6E5`, inkPrimary `#EEEAF5`.
- Tipografi `LifeType` (`tokens.dart:115-210`): h1 28, h2 20, hero 36, body 15, caption 13, sectionLabel 11, aiVoice 17, numLarge 36; ağırlıklar 500/600 (`app_theme.dart`). **Font ailesi:** UI'da `fontFamily`/`GoogleFonts.` çağrısı yok; NotoSans (`pubspec.yaml:190-191`) yalnız PDF raporunda (`core/export/doctor_report_service.dart:40-42`); `google_fonts` (:100) bağımlılığı kullanılmıyor → uygulama **platform varsayılan fontunu** kullanıyor.
- Boşluk `tokens.dart:79-86` (4, 8, 12, 16, 22, 32, 48, 64); yarıçap :89-93 (12, 14, 20, 24, 999); hareket :96-97 (120 ms, 200 ms).
- Ortak bileşenler: `shared/design/atoms.dart` (PillNav :19, BottomTabItem :950, LifeBottomTabBar :956, LifeButton :725, LifeTopBar :1060, LifePageScaffold :1135), `hub_sheet.dart` (HubSheetRow :77), `shared/widgets/` (glass_card.dart, glass_button.dart, ai_safety.dart, ai_text_sharing.dart).
- **Glass:** gerçek `BackdropFilter`/`ImageFilter.blur` tek yerde: `shared/design/aurora_glass.dart:37` `LifeGlass` (blur :99). `LifeGlass`/`aurora_glass` 17 dosyada geçer (Bugün `today_screen.dart:96,116`, `home_screen.dart`, `capture_bar.dart`, `memory_ask_section.dart`, `today_domain_panel.dart`, `discover_lenses_section.dart`, `atoms.dart`…). `shared/widgets/glass_card.dart` ve `glass_button.dart` adlarına rağmen **cam değildir**: düz kâğıt kartı, yalnız `tokens.dart` import eder (`glass_card.dart:7-9`: "flat … container", ~80 çağıran için ad korunmuş); `glass_health_card.dart:8` da eski blur'u kaldırmış. Yani cam yüzey Bugün/Keşfet'in ana yüzeylerinde var, uygulamanın geri kalanında (alan ekranları, formlar) düz kartlar baskın.

## 5. Erişilebilirlik

- Birleşik durum: `features/settings/appearance_preferences.dart:111-125` `AppearanceScope`: `reduceMotion = disableAnimations || prefs.reduceMotion || native.reduceMotion`; `reduceGlass = prefs.reduceGlass || native.reduceTransparency`; `highContrast` aynı yerde. Tüketiciler: `shared/design/aurora_glass.dart:18-26`, `brain/presentation/twin.dart:125`. Yüksek kontrast temaları `app/app.dart:187-190`, `app/private_data_boundary.dart:93-96`. `HiveService.readReduceMotion` (`hive_service.dart:1464`) lib'de çağrılmıyor.
- `Semantics(` lib'de 36 satır; 19 test dosyası `ensureSemantics`/`SemanticsHandle` kullanır.
- Metin ölçeği (`MediaQuery.textScalerOf`) elle ele alınan yerler: `today_domain_panel.dart:93,318`, `education_screen.dart:620`, `pomodoro_screen.dart:186,204`, `atoms.dart:972,1088` (alt bar ve üst bar), `routine_detail_screen.dart:851`, `finance_quick_entry_screen.dart:475,564`; uygulama genelinde ölçek sınaması/testi yok.
- Kalın metin: yalnız `pomodoro_screen.dart:197` (`MediaQuery.boldTextOf`). `accessibleNavigation`: yalnız `aurora_glass.dart:27` ve reduceMotion'a bağlı. Kontrast ölçümü/testi yok.

## 6. Veri kaynakları

- Drift: 43 tablo, `lib/data/database/app_database.dart:23-68`, `schemaVersion 23` (:85); tanımlar `lib/data/database/tables/`. Gruplar: sağlık (HealthProfiles, HealthDailyLogs, WorkoutPrograms/Exercises, DietTargets, HydrationTargets, SleepTargets, SupplementLists), eğitim (EducationProfiles, Courses, StudyPrograms, StudyDailyLogs), finans (FinanceProfiles, FinanceTransactions, PortfolioSnapshots, FinanceBudgets, FinanceGoals, Subscriptions, Assets), varlık (PhysicalAssets, AssetMaintenanceRecords, AssetReminders), yaşam/hedef (LifeProfiles, LongTermGoals, GoalProgressLogs, DailyAlignmentLogs), rutin/program (Routines, RoutineLogs, Programs, ProgramDays, ProgramEnrollments), günlük/özet (DailyEntries, DailyStatus, WeeklySummaries, MonthlySummaries, Legacy*), ayar (UserProfiles, AppSettings, OnboardingStates, TodayCardConfigs), aday (CaptureCandidates, AlignmentDays).
- Şifreleme: sqlite3mc derleme hook'u (`pubspec.yaml:161-170`); `core/database/encrypted_db_migrator.dart:53-56` (`cipher='sqlcipher'`, `legacy=4`); Hive AES `core/storage/hive_service.dart:124-126,222-234`, `core/security/hive_encryption_service.dart:35`.
- Sync: Supabase (`pubspec.yaml:47`), `core/services/supabase_service.dart`, `core/sync/encrypted_sync_repository.dart:348`.
- Sağlık: `health/integrations/health_sync_provider.dart`; Android yalnız READ (`AndroidManifest.xml:26-35`); iOS "YAZMAZ" (`ios/Runner/Info.plist:92`).
- AI: istemci `core/services/ai_gateway.dart:76`, uç `app/di/ai_gateway_providers.dart:20`, sunucu `supabase/functions/ai-gateway/haiku.ts:59` (Anthropic Haiku 5.5). **Varsayılan kapalı** `core/config/ai_config.dart:3-6`; `docs/AI_GATEWAY.md:3-4`: registry boş, policy disabled, bütçe NULL. Yerel: `flutter_gemma` (`pubspec.yaml:125-126`), `brain/integrations/flutter_gemma_local_ai_service.dart`; çevrimdışı ayrıştırıcı `core/services/offline_parse_service.dart`.
- Bildirim `awesome_notifications` (`notification_service.dart`, `routine_notification_service.dart:36`); widget `home_widget` + `ios/LifeOSWidget/LifeOSTodayWidget.swift`; ses `speech_to_text`, `record` (`z_raporu/domain/services/voice_recording_service.dart`).

## 7. Çalışan kullanıcı akışları, manuel giriş ve ürün kararları

Simülatörde (§10) ve kodda doğrulanan akışlar:
1. **Açılış:** `initialLocation '/home'` (`router.dart:59`) → Keşfet; alt bardan Bugün/İçgörü/Ben'e geçiş (`LifeMainTabs`).
2. **Keşfet → alan:** lens kartı → alan ekranı (ör. Finans, kendi iç sekmeleriyle); geri okuyla Keşfet'e döner.
3. **Bugün → yakala:** CaptureBar'a metin/ses → aday kayıt → kullanıcı onayı → kalıcı kayıt (ADR-0001/0002); hızlı giriş çipleri ve +250/+500 ml düğmeleri doğrudan kayıt açar/yazar.
4. **Sor:** Bugün'de "Kayıtlarımdan sor" ve İçgörü'de "Kayıtlarına sor": yanıt yalnız onaylı kayıtlardan, kaynak gösterilir, çevrimdışı çalışır (ADR-0004).
5. **İçgörü:** çapraz örüntüler; ≥5 ortak gün olmadan boş durum.
6. **Ayarlar (Ben):** tema, "Camı azalt", "Hareketi azalt", profil, odak alanları, hafıza, veri/yedek/dışa aktarma.
7. **Takvim/zaman:** Keşfet takvim simgesi → Premium kilitli Aylık Özet; Bugün'de gün gezinmesi yok.
Dolu veriyle akışlar (rutin, öncelik kartı, bütçe) doğrulanmadı.

- Home'da form/TextField/FAB **yok** (yalnız yönlendirir). Bugün'de iki giriş: CaptureBar (`capture_bar.dart:465`) ve gün sonu günlüğü TextField (`today_screen.dart:248`, minLines 3).
- Manuel formlar derindedir: `quick_add_screen.dart:11`, `log_edit/log_edit_screen.dart`, `finance_quick_entry_screen.dart:30`, `habits_screen.dart:10`, `course_form_screen.dart`, `routines/smart_routine_builder_screen.dart`, `goal_setting_screen.dart:15`, `AssetFormScreen`, `bloodwork_entry_screen.dart`.
- ADR (`docs/yula-execution/DECISIONS.md`): 0001 Capture aday + kaynak izi (:5); 0002 aday kalıcı yazımı ve onay yolu (:24); 0003 Bugün öncelik kartları (:41); 0004 hafıza sorguları (:55); 0005 Bugün odak alanları (:67); 0006 yedek/geri yükleme/silme/anahtar (:80); 0007 Keşfet lensleri (:91); 0008 kaynaksız tutar uyarısı (:104). Odak seçici `today/widgets/today_focus_picker.dart:15`, `settings/today_focus_screen.dart`.

## 8. Testler

- `test/`: 473 `*_test.dart` (klasörler app, core, data, domain, features, platform, security, shared, l10n…); `integration_test/`: 6 dosya (ai_gateway_native, app, cross_domain, manual_editor_native, manual_records_native, manual_restore_native).
- Görüntü (golden) testi **0** (`matchesGoldenFile` yok); isimde "golden" olan 2 dosya metin tabanlıdır (`capture_candidate_parser_golden_test.dart`, `memory_golden_test.dart`). Metin ölçeği/kontrast testi yok.
- Son koşu (`STATUS.md`): 5659 geçti, 57 atlandı, 2 düştü (yerel paralel koşu).

## 9. README ≠ kod

| README / yorum | Kod | Sonuç |
|---|---|---|
| `README.md:135` "AI: Google Gemini" | Gemini çağrısı yok; bulut Anthropic Haiku (`haiku.ts:59`), varsayılan kapalı. Ek: 14 dilde `onboardingConsentAiTitle` metni "queries are sent to Google Gemini" der (örnek `lib/l10n/app_localizations_en.dart:4227`); anahtarın `lib/l10n` dışında kullanımı bulunamadı (ölü metin; ekranda gösterildiği doğrulanmadı) | Yanlış (README ve olası rıza metni) |
| `README.md:257` "HealthKit (read + write)" | `Info.plist:92` "YAZMAZ (read-only)" | Çelişki |
| `README.md:29,79-80` tüm AI cihazda (Gemma), "Beyne Sor" | `flutter_gemma` bağımlılığı var; model dosyası/indirme yolu doğrulanmadı | Doğrulanmadı |
| `README.md:132` "SQLCipher" | sqlite3mc + `legacy=4` uyumluluk modu | Kısmen |
| `router.dart:118` "persistent bottom bar" | `app_shell.dart` yalnız çevrimdışı şerit | Yorum sapmış |
| `docs/screen-registry.md:3` "137 rota" | ~134 | Küçük fark |
| README "37 feature modules" | `lib/features/` 37 klasör | Uyumlu |

## 10. Çalışan uygulama ve ekran görüntüleri

Derleme: `flutter build ios --simulator --debug` (worktree `wt-life-ux-01`, develop `777e08d4`), cihaz `LifeOS Review 18 Pro` (iOS 27.0, 402×874 pt), uygulama boş veri durumunda (taze kayıt, Premium yok). Görüntüler `scratch/2026-11-09-life-ux-01/` altındadır (repo dışı kanıt):

| # | Dosya | Ekran | Gözlem |
|---|---|---|---|
| 1 | `01-kesfet-acik.png` | Keşfet (`/home`), açık | Üst şerit: "5 alan · 9 Kas" + arama, takvim, kitap simgeleri; Health Connect kartı; 5 lens kartı (Yaşam, Finans, Sağlık, Eğitim & İş, Varlıklar); alt bar Bugün · Keşfet · İçgörü · Ben |
| 2 | `02-bugun-acik.png` | Bugün (`/today`), açık | Tarih şeridi (yalnız metin), "+" düğmesi, 5 alan çipi, CaptureBar ("Yaz gitsin: kahve 45, su 500, …", mikrofon, belge, gönder), 4 hızlı giriş çipi (+ kilo, + öğün, + işlem, + pomodoro), "Kayıtlarımdan sor", Su kartı (0 / 2500 ml, +250/+500 ml düğmeleri), Uyku kartı ("Henüz uyku kaydı yok") |
| 3 | `03-icgoru-acik.png` | İçgörü (`/insights/cross-domain`), açık | "Çapraz örüntüler." boş durumu (≥5 ortak gün gerekir), "Şablonla başla", "Kayıtlarına sor" (yanıt yalnız onaylı kayıtlardan, kaynak altta, çevrimdışı), "teşhis/yatırım tavsiyesi değildir" notu |
| 4 | `04-ben-ayarlar-acik.png` | Ben (`/settings`), açık | Dil, tema (Sistem/Açık/Koyu), **"Camı azalt"** ve **"Hareketi azalt"** anahtarları, Profil: Kimliğin, Bugün odak alanları, Koçluk… |
| 5 | `05-ben-ayarlar-koyu.png` | Ben, koyu | Koyu tema geçişi |
| 6 | `06-bugun-koyu.png` | Bugün, koyu | Aynı bileşim, koyu palet |
| 7 | `07-kesfet-koyu.png` | Keşfet, koyu | Aynı bileşim, koyu palet |
| 8 | `08-kesfet-takvim-simgesi-aylik-ozet-premium-koyu.png` | Keşfet üst şeridindeki **takvim simgesi** → `/monthly` | "Aylık Özet · Premium" kilidi ve "Yükselt": takvim simgesi takvim değil, Premium kilitli aylık özete gider |
| 9 | `09-finans-bugun-koyu.png` | Alanlar · Finans (`/finance`), koyu | "Net değer $0,00", segmentler Bugün · Portföy · Bütçe · Hedefler · Ab…, "Bugün için işlem yok", "+ İşlem / Şablon ekle"; Alanlar'ın kendi sekmeli iç gezinmesi |

Doğrudan gözlemler (kodla tutarlı):
- Bugün ilk ekranında **manuel giriş yüzeyi baskın**: CaptureBar, 4 "+" hızlı giriş çipi, "+" düğmesi, +250/+500 ml düğmeleri. Saat/yer/etkinlik, "tamamlananlar", "acil olanlar" ve "bugün ne değişti" bölümü boş veride görünmüyor (rutin ve öncelik kartları yalnız veri varsa gelir, `today_screen.dart:74,107`; dolu veriyle ayrıca doğrulanmadı).
- Bugün'de takvim yok; tarih yalnız başlık metni. Keşfet'teki takvim simgesi Premium kilitli aylık özete gider; talimat §3.2-B (günlük/haftalık/aylık gezinme, tarihe atlama) karşılığı yok.
- Cam yüzey: Bugün/Keşfet kartları yarı saydam, alt bar yüzen kapsül; blur yalnız `LifeGlass`'ta (`aurora_glass.dart`), onu Bugün/Keşfet ana yüzeyleri kullanır; `GlassCard` adlı bileşen cam değil düz karttır (§4). "Camı azalt" ve "Hareketi azalt" anahtarları Ayarlar'da mevcut (`AppearanceScope`, §5).
- Finans para birimi simgesi `$` (cihaz yerelinden bağımsız gözüktü; para birimi kaynağı doğrulanmadı).
- Alan ekranları kendi iç sekmelerini kullanır (Finans: Bugün/Portföy/Bütçe/Hedefler/Abonelik); Bugün ve Keşfet'ten farklı bir gezinme kalıbıdır.
- Not: simülatörde 1.6.1 (30) mağaza derlemesi yerine develop derlemesi çalıştırıldı; Keşfet ve lens kartları develop'a özgüdür (P0-07).

## 11. Yayın durumu, teknik sınırlar ve doğrulanamayanlar

- **Yayın (2026-11-09, `📊 Durum & Mağaza Panosu`):** iOS 1.6.1 (30), AI kapalı: `PENDING_DEVELOPER_RELEASE`, canlı 1.6.0. Android 1.6.1 (30): Play alpha `completed`; production/beta boş. develop'ta P0-02…07, SEC-LIFE-02/03 var, mağaza sürümünde yok. `ai-gateway` v3 canlı, çok turlu mentör E2E (409 `review_required`) açık.
- **Teknik sınırlar:** cihaz kanıtı eksik (LIFE-P0-08 BLOCKED_ACCESS); ADR-0002 açık sınırları (elle düzeltilen satır çipi, "kaydedildi" sayısı, kısmi sink hatası, sürüm düşürme); `EncryptedBoxOpener` düz metin fallback'i karar bekliyor; Hive'da kalan veri (eğitim görevi ilerlemesi) Drift'e taşınmamış; Android yalnız sağlık READ; takvim entegrasyonu yok.
- **Doğrulanamayanlar:** Ayarlar geri akışı; öncelik kartı üst sınırı kodda (`take(5)`) bulunamadı, yalnız STATUS'ta; dolu veriyle Bugün/Keşfet görünümü (simülatör boş veri durumundaydı); mağaza 1.6.1 (30) ile develop arasındaki ekran farkı (yalnız develop çalıştırıldı); `onboardingConsentAiTitle` metninin ekranda gösterilip gösterilmediği.
- Bugün'de `TodayFocusPicker` çağrısı **yok**; yalnız `onboarding_v2_screen.dart:568` ve `settings/today_focus_screen.dart:52`'de çağrılır (odak alanları Ayarlar/Onboarding'den seçilir).
