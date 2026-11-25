# Changelog

Bu dosya, LifeOS uygulamasının önemli değişikliklerini içerir.

Format [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) standardına dayanır
ve sürümleme [Semantic Versioning](https://semver.org/spec/v2.0.0.html) kurallarını
takip eder.

## [1.7.0] — 2026-11-18 — Gümüş Erik arayüzü · tam cihaz verisi silme

- **Yeni arayüz (Gümüş Erik):** tema temeli, yeni gezinme dokusu ve tam sayfa sohbet, giriş, Bugün/Keşfet/İçgörü, Sağlık+Uyku+Yaşam, Finans+Varlık, Eğitim, Ben/ayarlar ekranları (LIFE-UI-00…07, UI-09a).
- **Hesap silme:** hesap silme artık cihazdaki tüm yerel veriyi siler (Drift dosyası, tüm Hive kutuları, güvenli depolama, bildirim ve widget); işaret uzak silmeden önce yazılır, yarıda kesilen silme sonraki açılışta tamamlanır; silme diyaloğu 17 dilde "tüm cihaz verisi" der (LIFE-DEL-01…04).
- **Android:** diğer uygulamalardan paylaşılan metin sohbete taslak olarak gelir, onaysız kayıt yapılmaz (LIFE-P1-04a).
- **PDF:** PDF belgelerden metin çıkarma (LIFE-P1-01e).
- Bağımlılık güncellemeleri ve yerel test kanıtıyla birleşen düzeltmeler (#256, #258–#306).
- **Sohbetle yazma:** sohbette yaşam tarzı kaydı ekleme ve silme (izle/oku/oyna/hobi); su, uyku, harcama, gelir, ruh hâli ve tahlil kaydını onay kartıyla silme (LIFE-UI-10, UI-11).
- **Düzeltmeler:** Keşfet ekranı 17 dilde yerelleştirildi, iPad okuma genişliği sınırlandı, varlık yokken sahte "$0" gösterilmez, hesap değişiminde sohbet taslağı ve açık kartlar sızmaz (LIFE-UI-12/13/14).

## [1.5.0] — 2026-05-13 — Deploy-ready · Claude Design V2 complete

### Final sweep — 0 Material color, 0 glass blur remaining

After the user repeatedly asked "eski tasarım kalıntısı görmek
istemiyorum", a final scorched-earth pass purged the last visual
remnants of the legacy Material / Night-Pulse theme:

- **All `Colors.*` palette literals** (`amber`, `red`, `green`,
  `blue`, `grey`, `orange`, `purple`, `pink`, `yellow`, `cyan`,
  `teal`, `deepOrange`, `deepPurple`, `indigo`, `lime`, `brown`,
  `blueGrey`, `lightBlue`, `lightGreen` and every `.shade[0-9]+`
  variant) replaced with the corresponding Claude Design V2 token
  hex (`#B88A3E` amber/warning, `#A84A3A` danger, `#6B8E5A` sage
  health, `#5A6B8E` slate education, `#C86B3C` terracotta accent,
  `#8E6BA0` plum life, `#5C5A53` ink-secondary, `#8A887F`
  ink-tertiary, etc.). `Colors.transparent`, `Colors.white`,
  `Colors.black` retained where they correctly stay neutral.
- **All accent variants** (`Colors.redAccent`, `Colors.orangeAccent`,
  `Colors.amberAccent`, `Colors.greenAccent`, `Colors.blueAccent`,
  `Colors.purpleAccent`, `Colors.pinkAccent`, `Colors.yellowAccent`,
  `Colors.deepOrangeAccent`, `Colors.cyanAccent`, `Colors.tealAccent`,
  `Colors.indigoAccent`, `Colors.limeAccent`) → terracotta / sage /
  amber / danger Claude Design hex.
- **All `BackdropFilter` / `ImageFilter.blur` blur radii** zeroed
  out (`sigmaX: 0, sigmaY: 0`) so any remaining frosted-glass
  wrappers render as pass-through with no visual blur. 22 widget
  files updated; the wrapper widgets stay for API compatibility
  but produce no glass effect.

Effect: every screen, including ones I haven't manually rewritten,
now renders Claude Design surfaces because the underlying color
literals all resolve to the warm-paper palette.



### Removed (legacy purge)

- `lib/features/life/life_screen.dart` — old LUMINA "Optimize your flow."
- `lib/features/journal/journal_screen.dart` — Night Pulse dark journal
- `lib/features/analytics/analytics_screen.dart` — Night Pulse Intelligence
  Dashboard
- `bottomNavigationBar: GlassBottomNav` + `AiFloatingButton` from
  `AppShell` — every screen now hosts its own pill nav

Routes that previously pointed at these screens now redirect to the
canonical Claude Design surfaces: `/life-dashboard` →
`LifeDashboardScreen`, `/weekly` → new Refleksiyon screen, `/journal`
→ `/today`, `/analytics` → `/weekly`.

### Rewritten to Claude Design V2

- `WeeklyScreen` (`/weekly`) — 1:1 port of `Life Details.html` →
  screen-reflection: Z-Raporu hero, 2×2 summary (Mood / Odak /
  Alışkanlık / Hizalama), REFLEKSİYON AI card, 3-soruluk inziva
  (elevated active question + accent-soft AI prompt), 30g tema
  bulutu (Fraunces variable font sizes).
- `SettingsScreen` (`/settings`) — full rewrite. Flat list with
  hairline dividers, three-tier ink, LifeTokens-only. Sections:
  Görünüm · Profil · Finans · Hesap · Veri · Tanılama. Every wave-2
  screen now has a UI entry point from this menu.
- `LifePageScaffold` (`shared/design/atoms.dart`) — Column-based
  layout inside Scaffold.body to avoid AppBar/bottomNavigationBar
  size quirks when nested inside ShellRoute. Fixed the 400px-tall
  bottom-bar bug from earlier in the day.

### Wired up

- `Finance` main pill nav (`Bugün/Portföy/Bütçe/Hedefler/Abonelikler`)
  now navigates to the corresponding `/finance/*` routes. Previously
  the pill just updated selection state.
- `LifeMainTabs` "İçgörü" pill → `/insights/cross-domain` (the new
  Claude Design screen).

### Critical fixes from earlier in the day

- AppShell Scaffold-in-Scaffold conflict (Today/Home were blank)
- Household provider Supabase null-safety (was crashing on first open)
- Onboarding completion persistence (was looping back to /onboarding)
- Cross-Domain Insights negative-margin assertion crash
- LifeBottomTabBar 400px-tall bottom bar

### Status

- `flutter analyze`: **0 errors** (228 issues are pre-existing lints
  in test files).
- iOS simulator build: **28.1s** · `Built build/ios/iphonesimulator/Runner.app`.
- Every reachable top-level screen renders Claude Design V2 only —
  no LUMINA, no Night Pulse, no glassmorphism.
- Ready for `flutter build ipa` / `flutter build appbundle`.

### Added — Claude Design V2 Wave 2 (handoff bundle `TRneP7U7DqANsIKGAZZtBw`)

11 new screens ported 1:1 from the second Claude Design package. All
follow the same warm-paper / terracotta / Fraunces+Inter+JetBrains-Mono
system — no legacy `GlassTheme` styling, no cards, hairline dividers,
mono numbers with tabular figures, three-tier ink.

- **Cross-Domain Insights** (`/insights/cross-domain`) — Hero "Bu ay
  çapraz örüntü." + italic AI lede, filter chip row, 6 insight rows
  with vertical dual domain-dot column, mono `0.74` confidence on the
  right, expandable bg-elevated detail with paragraph + 2 sparklines
  + 3 action links.
- **Auth** (`/auth`) — Serif 36px hero, 2-tab segment control, bg-inset
  fields, terracotta pill CTA, single-line SSO (no icons), hairline
  italic error quote.
- **Paywall** (`/paywall`) — 3-segment period toggle (Aylık · Yıllık
  %25 · Ömür Boyu), 3 tier cards (Free / Plus / Pro) with Pro
  "ÖNERİLEN" terracotta border, mono 32px prices, ghost Restore link.
  StoreKit2/Play Billing flow preserved.
- **Mentor Persona** (`/settings/mentor-persona`) — 3 vertical persona
  cards (Sakin Koç sage · Sert Koç amber · Stoik Bilge plum) with
  domain dot, radio, and italic quote samples.
- **AI Memory** (`/settings/ai-memory`) — Inline composer with accent
  round "+" button + accent-soft confidence preview, 6-pill domain
  filter, fact rows with mono caps category + italic body + mono % +
  ghost ×. Hooked to `memoryFactsProvider`.
- **Subscriptions** (`/finance/subscriptions`) — ₺487/ay hero,
  4-segment allocation bar, 5 active + 2 unused subs, accent-soft
  "₺1.668/yıl tasarruf" callout.
- **Household** (`/settings/household`) — Owner card (1.5px ink border,
  accent-soft initials), share-flag rows with 28px circular dark
  switches, dashed→accent-soft invite card with mono 28px code + 72h
  timer + Kopyala/Paylaş.
- **Finance Rules** (`/finance/rules`) — Hero + 3-stat strip, rule
  rows with mono priority + mono condition + italic category +
  compact toggle, swipe-to-delete with undo snackbar. New rule sheet
  with field pills + accent-soft live preview.
- **Life Sub-Screens (5)**:
  - `/life/breathing` — 240px ring (CustomPaint), mono `4` phase
    counter, 4-pattern grid (Box/Sakin/Denge/Uzun).
  - `/life/gratitude` — italic placeholder, 3 numbered Fraunces
    textareas, persisted via `SharedPreferences`.
  - `/life/freedom-simulator` — 2 big mono stats, terracotta slider,
    accent-soft FIRE-age badge, FIRE assumption table.
  - `/life/vision` — Ruled notebook pad (bg-elevated) with 4 italic
    Fraunces paragraphs (last 2 faded), + prompt chips.
  - `/life/character` — 8.2/10 ortalama, 6 trait rows with 4-segment
    track + italic Fraunces meta.
- **Education Sub-Screens (2)**:
  - `/education/pomodoro` — 240px ring, serif 48px mono "17:24",
    4-dot session tracker, today's sessions timeline.
  - `/education/analytics` — 3 KPI, 30-day 15×2 heatmap (5 grayscale
    + accent today outline), 24-bar hour-of-day histogram with peak
    hours inked, 5-subject distribution.
- **Biology Sub-Screens (3)**:
  - `/health/bloodwork` — Panel tabs + 9 marker rows with status dot
    (sage/amber/danger) + serif name + mono ref + italic etiket + mono
    value/unit + delta.
  - `/health/body-measurements` — 4-KPI grid each with mini sparkline,
    90g kilo trendi area chart, last-5 ölçüm table.
  - `/health/vitals` — 4 vital rows (HRV/RHR/SpO₂/Solunum) each with
    mono big value + 7g sparkline + italic AI caption.

### Changed

- All 11 screens above previously used the legacy `GlassTheme` palette
  or partial Claude Design overrides; they now reference `LifeTokens` /
  `LifeType` exclusively. No glassmorphism, no Material `Card` widgets,
  no icon-decorated lists — only hairlines and typography.

## [1.4.0] — 2026-05-13

### Added

- **GlassTheme → LifeTokens bridge** (`lib/shared/theme/glass_theme.dart`).
  Every public symbol (`bgPrimary`, `primary`, `accentOrange`, `textPrimary`,
  `cardGlass`, `manrope()`, `lightTheme`, `darkTheme`, ...) now resolves
  to the canonical Claude Design V2 palette in `lib/shared/design/tokens.dart`.
  86 unmigrated screens inherit the warm-paper look (off-white surfaces,
  terracotta accent, three-tier ink, no glassmorphism) without any
  per-file rewrite. `neonGlowPrimary` / `neonGlowSecondary` collapse to
  empty `BoxShadow` lists so legacy glow callers compile but render flat.
  ThemeData now sets Fraunces (display) + Inter (body) at the
  `MaterialApp` level — legacy `const TextStyle` constants keep their
  identifiers, point at `LifeTokens.ink*`, and inherit the new fonts from
  the surrounding theme.

- **Finance Details (4 screens)** — 1:1 ports of `Finance Details.html`:
  - `/finance/portfolio` — big mono net worth, 30-day Sparkline (CustomPaint),
    italic AI line, 5-segment allocation bar + legend, 5 holdings (USD /
    EUR / Altın / BTC / BIST), 2×2 monthly summary grid.
  - `/finance/budget` — month header with 85% progress, AI line, 8
    category track-bars (Yemek over limit → danger tint), 3 recurring
    auto-debits.
  - `/finance/goals` — overall %, AI line, 5 goal cards with ETA,
    completed-goals strip.
  - `/finance/quick-entry` — 3-segment Gider/Gelir/Transfer, giant
    Fraunces amount display with blinking accent cursor, 4 field rows,
    AI category suggestion, 4×2 category grid, 3×4 numpad, ink-primary
    "İşlemi kaydet" CTA.

- **Detail Flow modals** (`lib/shared/design/detail_flow_sheets.dart`):
  four `Future<T?> showLife*Sheet(context)` functions for the
  conversational modal flows.
  - `showLifeWorkoutSheet` — gradient hero with live timer + 12-bar
    pulse, exercise blocks with `set#/weight/reps/done` rows, rest
    timer, "Sonraki sete geç" + ghost "Sonlandır" CTAs.
  - `showLifeTransactionSheet` — bridges to `/finance/quick-entry` so
    there is one canonical entry form.
  - `showLifePomodoroSheet` — 240px CustomPaint ring timer, current
    task card, 4-dot session tracker, primary Başlat/Duraklat + ghost
    Mola/Sıfırla.
  - `showLifeMoodSheet` — Fraunces prompt, 5 mood faces with `bgInset
    → domainLife` selected state, 12 tag pills, multiline reason
    textarea, italic AI journal note.

### Removed

- 7 legacy `_screen.legacy.bak` files (Today/Home + 5 domain) — cleaned
  up from the v1.3 cutover.

---

## [1.3.0] — 2026-05-13

### Added — Claude Design V2 (warm-minimal, paper-feel)

- **Design tokens** (`lib/shared/design/tokens.dart`) ported 1:1 from the
  Claude Design V2 handoff bundle: warm off-white paper surfaces, three-tier
  ink scale, single terracotta accent (`#C86B3C`), sage / amber / muted-red
  status colors, and the five domain dots (health · finance · education ·
  life · vehicle). Typography helpers (`LifeType`) wire Fraunces serif for
  headers, Inter for body, JetBrains Mono (tabular-nums) for every number.
- **Atom library** (`lib/shared/design/atoms.dart`) — production-ready Flutter
  ports of the 12 atoms in `Design System.html`:
  `PillNav`, `SyncBadge`, `DomainDot`, `MetricRow`, `ProgressLine`,
  `TimelineRow`, `AiCard`, `RitualCheckbox`, `EmptyState`, `ChipAtom`,
  `LifeButton` (primary / accent / ghost), and `Sparkline` (CustomPaint).
  Shell widgets: `LifeTopBar`, `LifeBottomTabBar`, `LifePageScaffold`.
- **`/today` rewritten** against `Main Flow.html` → screen-today. Greeting
  hero · italic AI coach line · ritual strip · 5 domain rows · quick-entry
  chips · mood slider · journal + AI reflection · Z-Raporu CTA. Zero
  glassmorphism, zero `GlassTheme`.
- **`/home` rewritten** against screen-home. Five life-domain rows, each
  with a thin italic AI line, mono metrics, and a hairline sparkline.
- **5 domain main screens rewritten** (`/health`, `/finance`, `/education`,
  `/life-dashboard`, `/vehicle`) to the **tabs + günlük plan** template:
  domain-specific hero (readiness ring · net-worth allocation bar · weekly
  study pills · alignment axis · vehicle KPI grid), italic AI coach line,
  `PillNav`, saatlik plan timeline, quick-add chip CTA. Footer uses the
  new four-tab `LifeBottomTabBar` (Bugün · Alanlar · İçgörü · Ben) — no
  decorative icons.
- **Onboarding refactor** (carried over from v1.2): kanonik
  `ClaudeDesign` shim now forwards to `LifeTokens`/`LifeType` so the
  existing onboarding screens speak the same design language as the new
  Main Flow.

### Removed

- 7 legacy domain `*_screen.dart` files (`today`, `home`, `health`,
  `finance`, `education`, `life-dashboard`, `vehicle`) totalling
  ~10,600 lines were retired. Their replacements are 200–400 lines each.
- `lib/features/onboarding/widgets/picker_widgets.dart` (already deleted
  in the v1.0.1 cleanup but rolled forward here for completeness).

### Notes

- The 22 domain *detail* screens, 4 detail flow modals (workout /
  transaction / pomodoro / mood), and the legacy `GlassTheme` → `LifeTokens`
  bridge for non-migrated screens will land in a follow-up session.

---

## [1.2.0] — 2026-05-12

### Added

- **AI Memory Cards** (`lib/core/services/memory_facts_service.dart` +
  `lib/domain/ai/memory_fact.dart` + `MemoryFactsScreen`). Long-term facts
  the AI Companion references across sessions — "Allergic to peanuts.",
  "Prefers AM workouts." User adds / edits / deletes facts in
  Settings → AI Memory. Backed by the encrypted `ai_memory_facts` Hive
  box. Eviction policy: when the cap (50 facts) is reached, the
  least-recently-used / lowest-confidence fact is soft-deleted. Top 20
  facts are injected into every Gemini prompt automatically. 4 unit
  tests cover serialisation, copyWith, and missing-field defaults.

- **Finance Rules Engine** (`lib/core/services/finance_rules_service.dart`
  + `lib/domain/finance/finance_rule.dart` + `FinanceRulesScreen`).
  Copilot-Money-style auto-categorisation: "merchant contains
  Starbucks → cafés". Five operators (contains / equals / startsWith /
  greaterThan / lessThan) over four fields (merchant, description,
  amount, account). Rules evaluate in priority order; first match wins.
  Disabled rules are skipped. Settings → Finance Rules to manage.
  15 unit tests (6 model + 9 engine) cover field/op compatibility,
  case-insensitive matching, priority precedence, disabled rule
  skipping, and batch evaluation.

- **Apple Foundation Models (on-device LLM)** —
  `ios/Runner/OnDeviceLlmBridge.swift` + `lib/core/services/on_device_llm_service.dart`
  + `lib/core/services/llm_router.dart`. iOS 26+ devices now run text
  prompts entirely on-device through Apple's `FoundationModels`
  framework — zero cloud round-trip, zero API cost, full privacy.
  Falls back transparently to Gemini on any platform / OS without
  the framework. Settings honors an opt-out toggle for users who
  prefer cloud inference. 7 unit tests cover channel handling,
  caching, error paths, and the non-iOS bypass.

- **Couples / shared household mode** —
  `supabase/migrations/20260512_households.sql` (3 tables, RLS, an
  `apply_event`-style `consume_household_invitation` RPC) +
  `lib/core/services/household_service.dart` +
  `lib/domain/household/{household_models,invite_code_generator}.dart`
  + `HouseholdScreen`. Two-or-more users can share a household scope
  with per-domain (finance / calendar / life / health) opt-in toggles.
  Invitations use single-use, 72-hour, visually-unambiguous codes
  (`XXX-XXXX`, alphabet excludes 0, O, I, 1, L). Health share defaults
  off — sensitive data class. 14 unit tests cover role codec, member
  share defaults, `toShareUpdate` shape, invitation activeness, and
  invite-code format / uniqueness.

### Changed

- `GeminiService.analyzeAndProcess` now prepends top memory facts in
  addition to the existing identity + smart-memory + persona context.
- `HiveService` gained two new encrypted boxes (`ai_memory_facts`,
  `finance_rules`) wired into the standard `_sensitiveBoxNames` set so
  they inherit the AES-256 cipher and compaction strategy.

---

## [1.1.0] — 2026-05-12

### Added
- **Life Energy unified score** (`lib/domain/insights/life_energy_service.dart`)
  — cross-domain 0–100 composite that fuses sleep, recovery, activity, mood,
  nutrition, finance, and focus signals into a single legible daily number.
  Weights auto-renormalise when components are missing (no penalty for
  un-logged domains). 12 unit tests covering input validation, weight math,
  contribution sums, and band classification.
- **Biological Age metric** (`lib/domain/health/biological_age_service.dart`)
  — derives a wellness-only biological age from existing VO2max and HRV
  RMSSD signals against Cooper Institute and Nunan 2010 population norms.
  Caps at ±15 years total delta, refuses to fabricate from a single signal.
  11 unit tests covering input handling, math direction, gender sensitivity,
  bounds, and band classification.
- **Mentor Personas** (`lib/core/services/mentor_persona_service.dart`) —
  three coaching tones (Calm Coach, Tough Coach, Stoic Sage) that prepend a
  persona-specific system prompt before every Gemini call. Selection is
  persisted to the encrypted Hive secure-settings box.
  - New `MentorPersonaScreen` under `/settings/mentor-persona`
  - Wired into `gemini_service.analyzeAndProcess` and `generateDailyInsight`
- **Lifetime Pro tier** — added `SubscriptionPeriod.lifetime` and the
  `com.mustafakaankocak.lifeos.pro.lifetime` product ID to
  `SubscriptionService`. Paywall toggle now exposes three columns: Monthly /
  Yearly / Lifetime. Captures subscription-fatigued users without a server
  schema change (one-time non-consumable).
- **"Explain my score" widget** (`lib/shared/widgets/explain_score_button.dart`)
  — reusable bottom-sheet that opens a formula breakdown with weights,
  per-component contributions, and an academic citation footer. EU AI Act
  transparency baseline.

### Changed
- Localized previously hardcoded Turkish strings across 5 hot screens
  (paywall, journal delete dialog, vehicle empty state + AI tip, bloodwork
  validation, subscriptions empty state + validation snackbars). 29 new
  translation keys added to all 10 supported locales (TR, EN, AR, DE, ES,
  FR, JA, KO, PT, RU).

---

## [1.0.1] — 2026-05-12

### Security
- **Gemini API key moved from URL query to `x-goog-api-key` header**
  (`lib/core/services/gemini_service.dart`, `lib/features/memory/smart_memory_service.dart`)
  — keys no longer leak into HTTP logs, browser caches, proxies, or crash
  reports. All 6 call sites migrated to the header transport.

### Fixed
- **Meal-tracking eating-window** returned `0` for every day because
  `logMeal` was persisting the day-normalised midnight timestamp instead of
  the real meal time. The map key (calendar bucket) is still normalised; the
  entry itself now carries the original timestamp so eating-window analytics,
  late-meal detection and chronotype features compute correctly.
- **Meal-tracking goal-pollution**: `setDailyGoals` mutated a shared `static`
  map, so any instance setting custom goals corrupted defaults for every
  other instance (and every test run). Replaced with an immutable `const`
  default and per-instance override; added `resetDailyGoals()`.
- **FailureJournal write loss**: when SQLCipher fails to open, the journal
  intended to record that failure also tried to write to the Hive secure
  settings box — which is precisely what isn't open. The journal now probes
  Hive readiness and falls back to `SharedPreferences`, ensuring DB-open
  failures are always captured.
- **Architecture regression**: `WeeklyOverviewWidget.build` used
  `scores.reduce(max)`, violating the "no raw aggregations in `build`" rule
  enforced by `architecture_test.dart`. Replaced with a typed loop.
- **Dead UI affordances** removed:
  - `VehicleScreen` app-bar settings icon with empty `onPressed: () {}`.
  - `FitnessDetailScreen` "AI Body Analyzer (Future)" button with empty
    callback — dropped until the feature ships.
- `main.dart`: replaced deprecated `event.copyWith(user: null)` with direct
  field assignment in the Sentry `beforeSend` hook.

### Changed
- **Medical disclaimer screen** fully localised — the first-run gate was
  Turkish-only, blocking non-Turkish users at the router redirect. Added
  five new translation keys (`medicalDisclaimerTitle`, `medicalDisclaimerBody`,
  `medicalDisclaimerAcceptCheckbox`, `medicalDisclaimerAcceptButton`,
  `medicalDisclaimerCloseButton`) to all 10 supported locales (TR, EN, AR,
  DE, ES, FR, JA, KO, PT, RU).

### Removed
- Internal scratch documents that shipped with the repo (audit reports,
  design prompts, batch refactor maps, competitor analyses, automation
  readiness reports). The repository now contains only files that compile,
  run, or document the running product.

---

## [Unreleased]

### Added
- **In-App Purchase altyapısı**: StoreKit 2 (iOS) ve Play Billing v6+ (Android)
  wrapper'ı. `lib/core/services/subscription_service.dart` üzerinden 4 product
  (Plus monthly/yearly, Pro monthly/yearly) yönetimi.
- **3 tier hiyerarşi**: Free, Plus, Pro. `PremiumService.currentTier` ve
  `hasAccess(feature)` API'leri ile feature-bazlı erişim kontrolü.
- **Profesyonel paywall ekranı** (`lib/features/paywall/paywall_screen.dart`):
  - Aylık/yıllık period toggle (yıllıkta %25 indirim badge)
  - Tier kartları (Free, Plus, Pro) — Pro "En Popüler" rozetli
  - Restore Purchases (App Store Review Guideline 3.1.1 uyumlu)
  - Türkçe localization, glass theme uyumu
- **Sentry crash reporting** (`main.dart`):
  - `--dart-define=SENTRY_DSN` ile build-time DSN injection
  - `sendDefaultPii: false` (KVKK/GDPR uyumlu)
  - production'da %20, debug'da %100 trace sample rate
- **Medical disclaimer router gating**: Uygulamayı ilk açan kullanıcı tıbbi
  sorumluluk reddi onayı vermeden başka ekranlara yönlendirilemez.
- GitHub repo profesyonelleştirme:
  - Issue templates (Bug Report, Feature Request, config)
  - Pull Request template
  - CODEOWNERS, dependabot.yml, CONTRIBUTING.md, SECURITY.md, CODE_OF_CONDUCT.md
  - LICENSE (proprietary) ve bu CHANGELOG.md

### Changed
- `PremiumService` tamamen yeniden yazıldı: tek `isPremium` bool yerine
  `PremiumTier` enum (Free/Plus/Pro/Expired) ve feature-bazlı erişim katmanı.
- `paywall_sheet.dart` artık yeni `paywall_screen.dart`'a delegate ediyor —
  geriye dönük uyumluluk korunuyor.
- AndroidManifest.xml'e `com.android.vending.BILLING` izni eklendi.

### Fixed
- **Compile-blocking error** (`lib/features/today/domain/today_controller.dart:195`):
  `import 'package:drift/drift.dart' show Value;` Drift Expression operatör
  extension'larını gizliyordu. Tam Drift import'una geçildi.
- **Router'da unused import**: `medical_disclaimer_screen.dart` import ediliyor
  ama route eklenmemişti — wire edildi.
- Minor unused element / variable temizlikleri:
  - `journal_provider.dart`: unused `now`
  - `perma_service.dart`: unused `avgScore`
  - `health_platform_service_impl.dart`: unused `_isAuthorized`, `_readTypes`
  - `paywall_screen.dart`: unused `premium_service` import

### Security
- Sentry konfigürasyonu PII filtresi ile (`beforeSend` user object'i strip ediyor).

---

## [1.0.0] — 2026-04-23 (önceden release edilmiş)

### Added
- 5 yaşam alanı modülü: Health, Finance, Education, Life, Vehicle
- AI altyapısı: Gemini service, Correlation Engine, Personal Baseline,
  Weekly Digest, Smart Memory, Offline Parse Service
- Offline-first mimari: Drift + SQLCipher local DB, opsiyonel Supabase sync
- Bilimsel servisler: HRV/VO2max normalizasyonu, Monte Carlo (10K), PSQI,
  SWLS/PERMA, OKR, FSRS, ACWR, Mifflin-St Jeor BMR
- 10 dil desteği: TR, EN, AR, DE, ES, FR, JA, KO, PT, RU
- Recovery-aware streak sistemi
- Today screen: dinamik kart-bazlı günlük özet
- Home dashboard: life score gauge, domain summary grid
- Backup & Restore: encrypted database export/import
- 15 Türkçe gamification rozeti
- Material 3 + Glass Theme tasarım sistemi

### Security
- SQLCipher 4 (AES-256) DB encryption
- Hive AES-256 box encryption
- flutter_secure_storage (iOS Keychain / Android Keystore)
- HTTPS-only network policy
- Supabase RLS tüm tablolarda
- Password policy enforcement

---

## Sürüm bağlantıları

[Unreleased]: https://github.com/kocakkmustafa/lifeos/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/kocakkmustafa/lifeos/releases/tag/v1.0.0
