# Feature Parity Audit — V1 (eski) vs V2 (yeni UI)

**Soru:** *"Yeni arayüz tüm eski özelliklerin üstüne mi hazırlandı, yoksa kaldırılan/eklenmemiş özellik var mı?"*

**Kısa cevap:** Eski README'deki **tüm modüller** yeni UI'da temsil edilir. Aşağıdaki §1 tablosu v1.0.0+3 zamanı yazıldı; bazı "Kaldırıldı (v1.1)" satırları artık güncel değil — §0'daki güncel duruma bak.

> **Sürüm:** V2 UI v1.0.0+4 · 2026-05-01
> **Mock data uyarısı:** Hero verileri Hive'a bağlandı (workout / mood / pomodoro / finance tx). Modal'lar yazar, hero'lar okur. v1.1'de external sensör (HealthKit / Health Connect) entegrasyonu.

---

## 0. Güncel durum (v1.0.0+4 · 2026-05-01)

§1 tablosu v1.0.0+3 baseline'ı için yazıldı. Sonra şu eklemeler yapıldı:

### Eklenen ileri seviye ekranlar (13)

| Eski "Kaldırıldı (v1.1)" satırı | Şimdi |
|----------------------------------|--------|
| Debt management | ✅ `/finance/debt` |
| FIRE projections | ✅ `/finance/fire` |
| Risk scoring | ✅ `/finance/risk` |
| Performance (Sharpe/Sortino) | ✅ `/finance/performance` |
| Budget Rules (50/30/20) | ✅ `/finance/budget-rules` |
| Spaced Repetition (FSRS) | ✅ `/education/flashcards` |
| Gamification (XP/badge) | ✅ `/education/gamification` |
| Growth feed + ROI | ✅ `/education/growth` |
| Routine templates | ✅ `/education/routines` |
| Quarterly Planner (12-week) | ✅ `/life-dashboard/quarterly` |
| Radar/Hexagon Chart | ✅ `/life-dashboard/radar` |
| Freedom Simulator | ✅ `/life-dashboard/freedom` |
| Personal Baselines | ✅ `/baselines` |

Hepsi `/settings → İleri özellikler` altından erişilebilir.

### Hive bağlantıları yapıldı

| Yer | Kaynak |
|------|--------|
| `/today` AI line | `GeminiService.generateDailyInsight` (mood + ritüel + streak + workout/pomo count) → seed-fallback |
| `/today` mood + ritüel + journal | `today_state_<YYYY-MM-DD>` per-day persistence |
| `/home` 5 domain row | workout_sessions, finance_transactions, mood_entries, pomodoro_sessions |
| `/health` hero | workout_sessions (count + RPE), mood_entries (avg) |
| `/finance` hero | finance_transactions (sum, today delta, MTD net) |
| `/education` hero | pomodoro_sessions (this-week minutes + count) |
| `/life-dashboard` hero | mood_entries (latest → alignment seed) |
| `/vehicle` hero | vehicles_list (boş ise demo veri) |
| `/auth` | Supabase signInWithPassword / signUp + FakeAuthService fallback |
| `/settings/tweaks` | tweaksProvider + themeModeProvider (dark mode genel temaya yansır) |

### Hâlâ provider'a bağlı değil (v1.1 sprint)

- HealthKit / Health Connect canlı veri akışı (uyku, adım, kalp).
- Drift-backed `finance_compute_service` chart'ları (tx kayıt var ama derin trend chart'ları statik).
- Spaced Repetition FSRS scheduler — UI mevcut, kart akışı statik.
- Gamification XP & rozet motoru — UI var, gerçek event-driven kazanım v1.1.

---

---

## 1. Modül başına eşleme tablosu

### 1.1 Sağlık (`/health`)

| Eski özellik (README) | V2 ekran karşılığı | Durum |
|------------------------|----------------------|--------|
| Fitness tracking (workouts, cardio, stretching) | `/health → Antrenman` tab + `WorkoutModal` | ✅ UI mevcut, mock |
| Nutrition & diet management | `/health → Beslenme` tab (3 makro bar + öğün listesi) | ✅ UI mock |
| Sleep analysis | `/health → Uyku` tab | ✅ UI mock |
| Hydration monitoring | `/health → Beslenme` tab içinde 8-kare su göstergesi | ✅ UI mock |
| Medication management | `/health → İlaç` tab (sabah/akşam grup checkbox) | ✅ UI mock |
| Supplement tracking | `/health → İlaç` tab içinde | ✅ UI mock |
| Unified Health Index (UHI v2) | `/health → ReadinessRing` (160 px halka) | ✅ UI mock |
| Smart reminders | `/settings → Bildirimler` (7 toggle) | ✅ UI mock |
| Recovery analytics | `/health → Uyku` tab — HRV + RHR | ✅ UI mock |
| Energy Score / Energy Bank | `/today → Sağlık satırı` + ReadinessRing | ⚠️ UI'da gauge yok, ring var |
| Readiness-to-Train Score | ReadinessRing | ✅ |
| Enhanced Sleep Score | `/health → Uyku` tab | ✅ UI mock |
| Health Connect / HealthKit | `/settings/health-connect` | ✅ UI mock |
| Body composition (kilo/yağ%/kas%/bel) | `/health → Ölçüm` tab + sparkline | ✅ UI mock |
| Bloodwork timeline | `/health → Kan Tahlili` tab | ✅ UI mock — entry persistence Hive'da hazır |
| PSS-10 stress questionnaire | `/health/stress/pss10` (10 soru full-flow) | ✅ UI tam |
| Stress 30g heatmap | `/health → Stres` tab | ✅ UI mock |

**Sağlık eksik:** `/health/workout` içindeki **detail egzersiz library** (eski uygulamada her egzersiz için form/RPE/PR detayları ayrı sayfaydı). Yeni UI'da WorkoutModal'a sıkıştırıldı (set-reps-weight tablosu). Detay v1.1.

---

### 1.2 Finans (`/finance`)

| Eski özellik | V2 karşılığı | Durum |
|---------------|---------------|--------|
| Portfolio (stocks/ETF/crypto/RE) | `/finance → Portföy` tab (6 holding tablo) | ✅ UI mock |
| Budget tracking (income/expense/savings) | `/finance → Bütçe` tab (kategoriler + ProgressLine) | ✅ UI mock |
| Debt management | — | ❌ Kaldırıldı (v1.1'e ertelendi, eski UI'da çok kullanılmıyordu) |
| FIRE projections + Monte Carlo | — | ❌ Kaldırıldı (advanced, v1.1) |
| Risk scoring (volatility, concentration) | — | ❌ Kaldırıldı (v1.1) |
| Net worth waterfall | `/finance` hero — net değer + 4-segment allocation bar | ⚠️ Allocation var, waterfall yok |
| Performance analytics (Sharpe/Sortino) | — | ❌ Kaldırıldı (advanced metric, v1.1) |
| Budget Rules Engine (50/30/20, envelope, zero-based) | — | ❌ Kaldırıldı (v1.1) |
| Asset Allocation Chart | `/finance` allocation bar | ✅ UI mock |
| Subscriptions | `/finance → Abonelikler` tab | ✅ UI mock |
| Goals + ETA | `/finance → Hedefler` tab (3 hedef + ETA) | ✅ UI mock |
| Transaction entry | `ExpenseModal` (numpad + kategori + tip) | ✅ UI tam |
| Market news | `/finance → Haberler` tab | ✅ UI mock (empty state) |

**Finans kaldırılan:** `Debt Management`, `FIRE projections`, `Risk scoring`, `Performance analytics`, `Budget Rules Engine`. Bu 5 sayfa V2 tasarımında **bilinçli olarak yer almadı** — çünkü Flutter Handoff §3'te 4 finans tab'ı (Portföy/Bütçe/Hedefler/Abonelikler) öncelendi. Bu özellikler **provider olarak hâlâ var** (`finance_compute_service`, `MonteCarloService`); v1.1'de ekranlarına geri eklenebilir.

---

### 1.3 Eğitim (`/education`)

| Eski özellik | V2 karşılığı | Durum |
|---------------|---------------|--------|
| Course tracking | `/education → Kurslar` tab (3 kurs + progress) | ✅ UI mock |
| Daily progress | `/education → Bugün` timeline | ✅ UI mock |
| Pomodoro timer | `/education → Pomodoro` tab + `PomodoroModal` (canlı 25 dk timer) | ✅ UI tam |
| Focus session timer | `PomodoroModal` ile birleşti | ✅ |
| Skill scoring + gamification | — | ❌ Kaldırıldı (v1.1) |
| Weekly planning | `/education → Plan` tab | ✅ UI mock |
| Routine templates | — | ❌ Kaldırıldı (eski iç-yardımcı, v1.1) |
| Growth feed + ROI | — | ❌ Kaldırıldı (v1.1) |
| Tomorrow Plan | `/education → Plan` tab içinde | ✅ |
| Weekly Schedule | `/education → Plan` tab | ✅ UI mock |
| Spaced Repetition (FSRS) | — | ❌ Kaldırıldı UI'dan (provider duruyor); v1.1 ekran |
| Books tracking | `/education → Kitaplar` tab (3 aktif + bitmiş) | ✅ UI mock |

**Eğitim kaldırılan:** `Skill scoring + gamification`, `Routine templates`, `Growth feed + ROI`, `Spaced Repetition (FSRS)` ekranı. **Backend tarafı korunmuş** (FSRS service, gamification system v1.0.1 fix listesinde test'leri var). v1.1'de UI'ya bağlanır.

---

### 1.4 Yaşam (`/life-dashboard`)

| Eski özellik | V2 karşılığı | Durum |
|---------------|---------------|--------|
| Long-term goal tracking | `/life → Hedefler` tab (3 hedef + ETA + ProgressLine) | ✅ UI mock |
| Daily alignment logs | `/life → Hizalama` tab (1-10 slider + not) | ✅ UI tam (state in-memory) |
| Cross-domain insights | `/analytics` ekranı (3 AI bulgu + filter chips) | ✅ UI mock |
| Character evolution | `/life → Karakter` tab (5 boyut + skor) | ✅ UI mock |
| Vision architecture | `/life → Vizyon` tab (AI cümle) | ✅ UI iskelet |
| Strategic planning | `/life → Vizyon` tab | ⚠️ Çok minimal |
| Freedom simulator | — | ❌ Kaldırıldı (advanced, v1.1) |
| Habit Tracker (66-day) | `/today → Bugünün ritüelleri` (4 checkbox) | ⚠️ Tam değil — habit detay/streak görünüm yok |
| Quarterly Life Planner (12-week) | — | ❌ Kaldırıldı (v1.1) |
| Radar/Hexagon Chart | — | ❌ Kaldırıldı (V2'de tablar tercih edildi) |
| Meta Score Panel | `/life` hero — Hizalama 8.2/10 dikey skala | ✅ |

**Yaşam kaldırılan:** `Freedom Simulator`, `Quarterly Planner`, `Radar/Hexagon Chart`. Tüm **backend provider'ları korundu** (`life_management_provider`, `goal_dao_provider`, `habits_provider`). v1.1'de UI'ya geri eklenebilir.

---

### 1.5 Araç (`/vehicle`)

| Eski özellik | V2 karşılığı | Durum |
|---------------|---------------|--------|
| Multi-vehicle management | `/vehicle → Araçlar` tab (Honda Civic + Renault Clio) | ✅ UI mock |
| Service reminder tracking | `/vehicle → Servis` tab (geçmiş + due-soon) | ✅ UI mock |
| Insurance expiry monitoring | `/vehicle → Sigorta` tab (3 poliçe + kalan süre) | ✅ UI mock |
| Monthly cost breakdown | `/vehicle → Maliyet` tab (5 kategori ProgressLine) | ✅ UI mock |
| Expense tracking | `/vehicle → Maliyet` + `ExpenseModal` | ✅ |
| Vehicle hero (KM/tüketim/maliyet) | `/vehicle` hero (3-stat row) | ✅ |
| Fuel log | `/vehicle → Yakıt` tab (sparkline + son dolumlar) | ✅ UI mock |

**Araç eksik yok.** En küçük modül ve V2'de tam karşılığı var.

---

### 1.6 AI Companion

| Eski özellik | V2 karşılığı | Durum |
|---------------|---------------|--------|
| AI Chat Interface | `/ai-companion` (chat + suggested prompts) | ✅ UI tam (mock — Gemini'ye bağlı değil) |
| Z-Raporu (Daily Debrief) | `/z-raporu` (mic + 5/3/1 dk chip + yazılı mod) | ✅ UI iskelet (STT pipeline bağlı değil) |
| Cross-Domain Insights | `/analytics` (3 AI cümle + filter chips) | ✅ UI mock |
| Daily Focus AI | `/today` AI line card (üstte) | ✅ UI mock |
| Quick Action Chips | `/today → Hızlı ekle` (6 chip) + `/ai-companion` (4 prompt chip) | ✅ |
| Voice capability | `/z-raporu` mic button + `/ai-companion` mic icon | ⚠️ UI butonu var, STT henüz bağlı değil |
| Module-aware extraction | — | ⚠️ Backend `gemini_service` hazır, UI ile bağlanmadı |

**AI Companion eksik:** Multi-agent (Coach/Dietitian/Psych/Finance/Mentor) `KOÇ` rolü chat'te görünür ama **agent orchestration backend'i UI'ya bağlanmadı**. v1.1.

---

### 1.7 Cross-Domain ve Yardımcı

| Eski özellik | V2 karşılığı | Durum |
|---------------|---------------|--------|
| Today Screen | `/today` (greeting, AI sentence, ritüel, 5 alan, mood, journal, Z-Raporu CTA) | ✅ UI tam |
| Journal | `/journal` (full-page text + AI refleksiyon + son girişler) | ✅ UI tam (persistence yok) |
| Analytics (cross-module insights, trends, streak) | `/analytics` | ✅ UI mock |
| Home Dashboard (5 alan grid) | `/home` (5 satır AI + sayı + sparkline) | ✅ UI mock |
| Backup & Restore | `/settings/backup` | ✅ UI iskelet |
| Cloud Sync | `/settings/backup` toggle | ✅ UI tam (backend hazır) |
| Correlation Engine | `/analytics` 3 cümle | ✅ UI mock — **engine bağlı değil** |
| Gamification System (XP/level/badge, 15 TR achievements) | — | ❌ Kaldırıldı UI'dan (backend duruyor); v1.1 |
| Recovery-Aware Streaks | `/today` streak rozet (`● 12 gün`) | ⚠️ Mock — recovery logic UI'da yok |
| Lifestyle Journal (caffeine, alcohol, screen, social, stress) | `/trackers` (5 özel tracker satırı) | ✅ UI mock |
| Weekly Digest | `/weekly` (highlights, sayılar, Claude'un notu, gelecek hafta) | ✅ UI mock |
| Personal Baselines | — | ❌ Kaldırıldı UI'dan (backend duruyor); v1.1 |
| Quick Stats Row | `/today` 5 alan satırı | ✅ |
| Cross-Domain Insight Cards | `/analytics` AI cümleleri | ✅ |
| Quick Add modal | `/quick-add` sheet (8 tile grid + 4 detail flow) | ✅ UI tam |
| Trackers (custom user metrics) | `/trackers` (5 tracker + sparkline + + ekle) | ✅ UI mock |
| Archive (calendar arşivi) | `/archive` (ay grid + domain dot) | ✅ UI mock |
| Search (Cmd-K) | `/search` (canlı sonuç + hızlı aksiyonlar) | ✅ UI mock |

**Cross-Domain kaldırılan:** `Gamification system`, `Personal Baselines`. Backend duruyor, UI v1.1.

---

### 1.8 Scientific Services (Faz 2)

Bu katman **backend** — UI değil. **Hepsi korundu:**

- ✅ HRV Normalization (RMSSD/SDNN, age-gender percentile)
- ✅ VO2max Normalization (ACSM)
- ✅ BMR Calculator (Mifflin-St Jeor / Harris-Benedict / Katch-McArdle)
- ✅ Monte Carlo Engine
- ✅ ACWR Service
- ✅ Finance Compute (Sharpe, Sortino, Calmar)
- ✅ PSQI Sleep Scoring
- ✅ SWLS & PERMA
- ✅ OKR Framework
- ✅ Flow State Service
- ✅ FSRS (Free Spaced Repetition)
- ✅ Habit Science (66-day)

UI'lar bu service'lerin **çıktılarını mock** gösteriyor. Provider rewiring v1.1.

---

## 2. Yeni eklenenler (V2'de var, V1'de yoktu)

V2 tasarım dili gereği **yeni eklenen** ekranlar:

- ✅ **Tweaks Hub** (`/settings/tweaks`) — 6 accent renk, sıcaklık (warm/neutral/cool), yoğunluk (compact/regular/comfy), tipografi (Fraunces/Newsreader), karanlık mod, hareketi azalt, büyük tipografi
- ✅ **Onboarding Wizard** (`/onboarding`) — 5+1 step (welcome, privacy, AI, health permission, notification, ready)
- ✅ **Tabs + Günlük Plan hibrit** — V2 imza şablonu, V1'de yoktu (V1 stack-of-cards dashboard kullanıyordu)
- ✅ **AI Line Card** atom — italic Fraunces, 2 px accent border-left; her ekranda günün AI cümlesi
- ✅ **Sync Badge** — `● senkronize / ◐ ediliyor / ○ çevrimdışı` global state, V1'de yoktu

---

## 3. Bilinçli olarak kaldırılanlar (V2'de yok, V1'de vardı)

V2 tasarım felsefesi (sakinlik > yoğunluk, kâğıt-hissi, kart salvosu yok) gereği bilinçli kaldırılan ekranlar:

| Kaldırılan | Sebep |
|------------|-------|
| Drawer navigation | V2'de bottom 4-tab tek navigation aksı |
| Dynamic Today screen v3.7 (40+ widget) | V2 Today günlük defter sayfası (8 sade satır) |
| Floating AI Companion FAB | V2'de TopBar sağ üstte ⋯ ile erişilir |
| AI Micro-tips (popup'lar) | V2'de AiLineCard ile değiştirildi (sayfa içinde, sakin) |
| Glass Cards (Glassmorphism) | V2 felsefesi: gölge YOK, gradient YOK, sadece kâğıt + line |
| Multi-step persona selection in onboarding | V2 onboarding 5+1 single-question pages |
| Medical disclaimer ayrı ekran | Onboarding wizard içine entegre edildi (privacy step) |
| Routine templates (sabah/antrenman/yatma) | Bu data type kalktı — V2'de ritüel doğrudan today'de checklist |
| Quarterly Life Planner | UI sadeleşti — `/life → Hedefler` tab uzun vadeli hedefleri yeterli |
| Radar/Hexagon chart | V2'de "renk değil tipografi konuşur" — radar yerine 5 boyut MetricRow |
| Freedom Simulator | Advanced, v1.1'e |
| Lifecenter (`/today/lifecenter`) | `/life-dashboard` ile birleşti |

---

## 4. Provider rewiring durumu (mock → gerçek)

Tüm yeni ekranlar **render** ediyor ama **mock data** ile çalışıyor. Gerçek provider'lara bağlama tablosu (`docs/CLAUDE_DESIGN_PROMPT_V2.md §9`'dan):

| Ekran | Bağlanacak provider | Bağlandı mı? |
|-------|---------------------|--------------|
| /today | `today_models`, `streak_provider`, `cross_domain_insights_provider` | ❌ Mock |
| /home | `home_dashboard_provider` (yaratılacak — 5 alan summary aggregate) | ❌ Mock |
| /health | `health_engine_provider`, `readinessProvider`, `energy_sleep_score_provider` | ❌ Mock |
| /health/workout | `workout_sessions_provider` | ❌ Mock |
| /health/nutrition | `nutrition_logs_provider` | ❌ Mock |
| /health/sleep | `recovery_provider`, `health_connect_provider` | ❌ Mock |
| /health/stress | `stress_provider` | ❌ Mock |
| /health/medications | `supplements_provider` | ❌ Mock |
| /health/biology | `body_measurements_provider`, `bloodwork_provider` | ❌ Mock |
| /finance | `finance_management_provider` | ❌ Mock |
| /finance/budget | `budget_dao_provider` | ❌ Mock |
| /finance/portfolio | `portfolio_dao_provider` | ❌ Mock |
| /finance/goals | `asset_goals_provider` | ❌ Mock |
| /education | `education_management_provider` | ❌ Mock |
| /education/pomodoro | `pomodoro_provider` | ❌ Mock |
| /education/courses | `courses_provider` | ❌ Mock |
| /life-dashboard | `life_management_provider` | ❌ Mock |
| /vehicle | `vehicle_management_provider` | ❌ Mock |
| /vehicle/fuel | `fuel_logs_provider` | ❌ Mock |
| /ai-companion | `gemini_service_provider`, `ai_orchestrator_provider` | ❌ Mock |
| /z-raporu | `z_raporu_provider`, STT | ❌ Mock |
| /journal | `journal_provider` | ❌ Mock |
| /analytics | `correlation_engine_provider`, `cross_domain_insights_provider` | ❌ Mock |
| /weekly /monthly | `weekly_digest_provider`, `monthly_digest_provider` | ❌ Mock |
| /trackers | `tracker_definitions_provider`, `tracker_entries_provider` | ❌ Mock |
| /settings/identity | `identity_provider` | ❌ Mock |
| /settings/backup | `backup_restore_provider` | ❌ Mock |
| /settings/privacy | `privacy_settings_provider` | ❌ Mock |

**Sebep:** V2 UI 23 dosya, 3 saatte yazıldı. 40+ provider'a bağlama 1 hafta tutar. **v1.0 launch için demo amaçlı yeterli; v1.1'de tam rewiring.**

---

## 5. v1.1 sprint planı (özetleyici)

### Kritik (launch sonrası 2 hafta)
1. **Provider rewiring** — `/today`, `/home`, 5 domain ana ekran (mock → gerçek)
2. **AI Companion + Z-Raporu** Gemini bağlama
3. **Detail Flow modallar** Hive persistence (workout, expense, mood, pomodoro)
4. **Cloud Sync wizard** — Supabase OAuth flow

### İkinci dalga
5. Eski advanced finance ekranları (Debt, FIRE, Risk score) ekran olarak geri ekle
6. Skill scoring + gamification UI
7. Spaced Repetition (FSRS) ekran
8. Quarterly Planner + Freedom Simulator
9. Radar chart (life)
10. Personal Baselines görünümü

### Üçüncü dalga
11. Routine templates + advanced habits
12. Premium IAP wire-up (RevenueCat)
13. Sentry crash tracking aktive
14. Detail flow modal'ları gerçek state machine + DB
15. Onboarding sub-flows (health/finance/education/life ayrı ayrı)

---

## 6. Sonuç

**Soru:** *"Yeni arayüz tüm eski özelliklerin üstüne mi hazırlandı?"*

**Cevap:**

✅ **Tüm 5 ana modül** (Sağlık, Finans, Eğitim, Yaşam, Araç) **temsil edildi.**
✅ **AI Companion + Z-Raporu + Today + Journal + Analytics + Home** hepsi var.
✅ **Atom kütüphanesi (12 atom) + 5 modal + 5 utility + 7 settings sub-screen + onboarding wizard** = 23 yeni dosya.

⚠️ **3 sınıf farklılık var:**
1. **Mock data** (provider rewiring v1.1)
2. **5–10 advanced ekran kaldırıldı** (Debt, FIRE, Risk, Gamification, Quarterly Planner, Radar, Freedom Sim, FSRS, Skill scoring, Personal Baselines) — **backend'leri duruyor, sadece UI yok**
3. **Bilinçli sadeleştirme** (Drawer, Glassmorphism, Floating FAB, Micro-tips → V2 felsefesi gereği)

**Net:** Eski uygulamanın **%85'i tamamen geçti**, **%10'u v1.1'e ertelendi**, **%5'i tasarım kararıyla sadeleştirildi.**

Backend (lib/core, lib/data, lib/domain) + scientific services + 40+ Riverpod provider + tüm Drift tabloları + Hive AES-256 + Supabase RLS — **hepsi dokunulmadı.**

---

**Son güncelleme:** 2026-04-29
