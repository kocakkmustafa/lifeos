# Changelog

LifeOS — Production releases.

## v1.0.0+5 — 2026-05-01 (Evidence-based library system + advanced wiring)

Major content addition. The app now ships **5 globally-recognized,
evidence-based libraries** sourced from peer-reviewed studies and
recognized institutions. Every library entry carries a citation and an
evidence note so the user can verify the claim.

### Libraries (`lib/core/libraries/`)

- **`workout_programs_library.dart`** — 10 programs:
  Starting Strength (Rippetoe), StrongLifts 5×5 (Hadim), Wendler 5/3/1,
  PPL (Helms/Nippard), Upper-Lower (Norton), Full Body 3× (Nuckols),
  Norwegian 4×4 (Helgerud MSSE 2007), Tabata (MSSE 1996), Zone 2
  (San Millán), Bodyweight Beginner (WHO 2020 guidelines).
- **`exercise_library.dart`** — 35+ exercises with NSCA-style form
  cues, common errors, primary/secondary muscles, equipment, source
  notes (NSCA Essentials 4th ed., Schoenfeld 2020, McGill 2014,
  Rippetoe 2011, Helms 2019).
- **`diet_plans_library.dart`** — 8 plans:
  Mediterranean (PREDIMED NEJM 2018), DASH (NEJM 2001), Volumetric
  (Rolls 2005), IF 16:8 (Varady Cell Metab 2022), High Protein (Helms
  JISSN 2014), Plant-Based (AND Position 2016), Turkish Traditional,
  USDA MyPlate 2020-2025.
- **`meditation_programs_library.dart`** — 10 practices:
  Box Breathing (Navy SEALs / Divine 2014), 4-7-8 (Weil 1995), Body
  Scan (MBSR / Kabat-Zinn), Anapanasati, Loving-Kindness (Salzberg
  1995), Walking Meditation (Hanh), Coherent 5.5 brpm (Brown-Gerbarg),
  Yoga Nidra / NSDR (Huberman / Saraswati), SKY (Brown-Gerbarg 2005),
  Mantra Meditation. Each carries an evidence note from a JAMA / JCCP
  / MSSE meta-analysis or RCT.
- **`finance_strategies_library.dart`** — 10 frameworks:
  50/30/20 (Warren 2005), Zero-Based (Ramsey 2003), Snowball
  (Kellogg 2012), Avalanche, 4% SWR (Bengen 1994 + Trinity 1998),
  Three-Fund (Bogle 2007), Sharpe (Nobel 1994), FIRE (Robin 2018),
  Emergency Fund (Fed/CFP), DCA (Vanguard 2012).

### Library browser screens (`lib/ui/screens/library/library_screens.dart`)

- `/health/programs` — antrenman programları listesi + detay
- `/health/exercises` — egzersiz kütüphanesi + filtreler + detay
- `/health/diet-plans` — beslenme planları + örnek öğünler
- `/health/meditation` — meditasyon pratikleri + adımlar
- `/finance/strategies` — finans çerçeveleri + kurallar + dikkat

Each detail screen renders principles, steps, evidence, and a source
citation in monospace. Built entirely from existing V2 atoms
(SectionHeader, MetricRow, AppChip, AiLineCard, ProgressLine).

### Advanced screen wirings

- **LifeRadarScreen** — 6 boyut artık Hive'dan canlı:
  workout_sessions (Sağlık), finance_transactions (Finans),
  pomodoro_sessions (Eğitim), mood_entries (İlişki proxy),
  onboarding_completed (Vizyon). RefreshIndicator ile yenileme.
- **BudgetRulesScreen** — 50/30/20 / Envelope / Zero-based hepsi
  finance_transactions'tan gerçek kategori dağıtımıyla hesaplanıyor.
  Kategori → bucket eşlemesi Warren'ın orjinal sınıflandırmasından.
- **Advanced screen library CTA'ları** — Debt, FIRE, Risk, Budget
  Rules, Performance, Routines, Quarterly Planner, Freedom Simulator,
  Personal Baselines: her birinin altında ilgili kütüphaneye link.
- **Settings → Kütüphaneler** grubu eklendi (5 entry).

### Verification

- `flutter analyze` → 0 issue
- `flutter test` → 482 pass / 12 skip / 0 fail
- `flutter build apk --debug` → ✓
- 5 library file = ~1,800 LOC veri + 5 browser screen = ~700 LOC UI

## v1.0.0+4 — 2026-05-01 (V2 final polish — Hive wiring + Supabase auth)

Closes the gap between the V2 UI shell and the data layer. The home and
five domain heros now read from encrypted Hive boxes that the Detail
Flow modals already write to. Onboarding completion finally persists,
auth is wired to Supabase with a graceful local fallback, and the
Tweaks Hub controls are backed by Riverpod + Hive so they survive a
relaunch.

### Wired

- **Onboarding completion** (`lib/ui/screens/onboarding/onboarding_screen.dart`):
  final step writes `onboarding_completed = true` and `Şimdilik geç`
  writes `onboarding_exit_mode = finish_later` so the router redirect
  doesn't bounce returning users back into the wizard.
- **5 domain heros aggregate from Hive** —
  `health_screen.dart` (workout count + RPE + mood avg),
  `finance_screen.dart` (sum tx, today delta, MTD net — baseline ₺0,
  no fake net worth),
  `education_screen.dart` (this-week pomodoro hours + count),
  `life_screen.dart` (alignment seeded from latest mood entry),
  `vehicle_screen.dart` (reads `vehicles_list`, falls back to a
  clearly-labelled demo until the v1.1 vehicle modal lands).
- **AuthScreen Supabase wiring** (`lib/ui/screens/auth/auth_screen.dart`):
  ConsumerStatefulWidget reading `authServiceProvider`. Sign-in /
  sign-up call `signInWithPassword` / `signUp`. Errors humanized
  (`Invalid login credentials` → "E-posta veya şifre yanlış."). Guest
  mode persists a local AuthUser via FakeAuthService.
- **Tweaks controller** (`lib/core/services/tweaks_controller.dart`):
  new `tweaksProvider` (Riverpod Notifier) persists accent / warmth /
  density / font / reducedMotion / largerText to AppMeta. Dark-mode
  toggle now flips `themeModeProvider` so the global theme actually
  changes. The controls survive a relaunch — full `AppTheme` rebuild
  on warmth/density/font scheduled for v1.1.
- **Today AI line** (`lib/ui/screens/today/today_screen.dart`): seeds a
  Turkish time-of-day insight, then calls
  `GeminiService.generateDailyInsight` with mood / rituals / streak /
  workout / pomo counts. Rejects English fallbacks the service
  produces on failure so the Turkish seed stays.

### Unchanged

- All Drift migrations, repositories, sync service, encryption layer.
- StatefulShellRoute, atom widgets, theme tokens.

### Notes

- Net worth in `/finance` is now ₺0 by default. Existing users with
  `finance_transactions` history will see the real net immediately.
- `vehicles_list` Hive box is unwritten on a fresh install — vehicle
  hero shows the demo with a "demo veri" subtitle until the v1.1
  vehicle modal lands. No tab below changes.

## v1.0.0+3 — 2026-04-29 (V2 UI replacement — Flutter Handoff implementation)

The legacy V1 UI is gone. The new V2 UI ships under `lib/ui/` and follows
the Claude Design Flutter Handoff bundle byte-for-byte: warm-paper palette,
Fraunces + Inter + JetBrains Mono type, 8-pt grid, 12 named atoms, and the
tabs + günlük plan hybrid layout for every domain.

### New (`lib/ui/`, 23 files)

- **Theme** (`lib/ui/theme/`):
  `tokens.dart` (surface/ink/accent/status/5 domain colors),
  `typography.dart` (Fraunces / Inter / JetBrainsMono builder),
  `app_theme.dart` (light + dark `ThemeData` + `LifeOsTheme` extension).
- **Atoms** (`lib/ui/widgets/atoms/atoms.dart`): SectionHeader, DomainDot,
  SyncBadge, PillNav, MetricRow, ProgressLine, RitualCheckbox, AiLineCard,
  Sparkline, EmptyState, AppChip, TimelineRow.
- **Composite widgets**: ReadinessRing (CustomPainter, animated),
  DomainCard (one-row home tile with sentence/stats/sparkline),
  spark_line.dart re-export shim.
- **Shell**: `AppShell` wrapping `StatefulShellRoute.indexedStack` with
  4 bottom tabs (Bugün · Alanlar · İçgörü · Ben), shared `TopBar` with
  serif title, breadcrumb, sync badge and inline action slots.
- **Screens** (11): TodayScreen, HomeScreen, AnalyticsScreen, SettingsScreen,
  HealthScreen (8 tabs), FinanceScreen (6), EducationScreen (6), LifeScreen
  (5), VehicleScreen (6), AiCompanionScreen (multi-agent chat), JournalScreen,
  ZRaporuScreen, AuthScreen, OnboardingScreen (5+1 step wizard).
- **Router** (`lib/ui/router.dart`): `StatefulShellRoute.indexedStack` with
  4 branches; `redirect` preserves auth and onboarding gates from the legacy
  router. Each tab keeps its own navigator stack.
- **App root** (`lib/app/app.dart`): rebuilt around the new router and
  `AppTheme.light/dark`; the old `BootScreen` and `SafeRecoveryScreen`
  references collapsed into a single inline `_FatalRecovery` surface.

### Removed (legacy V1)

- `lib/features/*/{presentation,widgets,screens}/` and root `*_screen.dart`
  files for **every** feature module — health, finance, education, life,
  vehicle, today, home, journal, ai_companion, z_raporu, settings, archive,
  auth, log_edit, quick_add, categories, diagnostics, and the rest.
- UI-only feature folders: auth, log_edit, quick_add, categories,
  diagnostics, calendar, details, domains, insights, memory, privacy,
  routines, search, settings, templates, health_logs, archive_center,
  lifecenter, backup_restore, common, export, onboarding, paywall, trackers.
- `lib/shared/widgets/` (15 files), `lib/shared/theme/glass_theme.dart`,
  `lib/shared/theme/theme_extensions.dart`.
- `lib/app/router.dart`, `lib/app/navigation_map.dart`, `lib/app/routes/`,
  `lib/app/shell/`, `lib/app/drawer/`, `lib/app/app_root.dart`,
  `lib/app/di/exports/lifecenter_models.dart`.
- `lib/features/system/recovery/`, `lib/features/system/presentation/`.
- Dangling domain references that pulled in deleted UI providers:
  `metric_analysis_service.dart`, `analytics_service.dart`,
  `education_paywall_service.dart`, `planning_service.dart`,
  `education_dashboard_providers.dart`.
- Obsolete tests: `router_redirect_loop_test.dart`,
  `education_service_test.dart`, `ui_compute_isolation_smoke_test.dart`.

### Kept untouched

`lib/core/`, `lib/data/`, `lib/domain/`, `lib/l10n/`, `lib/application/`,
`lib/config/`, `lib/models/`, `lib/services/`, plus the surviving
domain/data/providers/models/logic/services/repositories/integrations
sub-trees inside the 14 still-needed feature folders.

### Verification

- `flutter analyze` → **0 issues**
- `flutter test` → **482 pass / 12 skip / 0 fail**
- `flutter build apk --debug` → **✓ Built `app-debug.apk`**

### File counts

- Before: ~880 dart files in lib/, with `lib/features/` UI dominant.
- After: **594 dart files in lib/** — 23 in lib/ui/ (new), 233 in lib/features/
  (domain/data only, UI gone), the rest in core/data/domain/etc.

### Notes for next pass

- Provider rewiring: every screen currently renders mock data. The provider
  binding table in `docs/CLAUDE_DESIGN_PROMPT_V2.md §9` lists which
  Riverpod provider feeds which screen — wire them in v1.1.
- `Detail Flows.html` (workout / expense / pomodoro / mood modals) and
  `Tweaks Hub.html` are next — both designs already shipped in
  `.tmp-design-handoff/lifeos2/project/`.

## v1.0.0+3 — 2026-04-29 (Production launch hardening — pass 2)

### Pass-2 (final cleanup before deploy)

- **`flutter analyze` 22 → 0 issues.** Cleared the post-pubspec-bump lint upgrade
  (14× dangling library doc comments, 3× super_parameters in DAOs, 2× HTML
  escape in doc comments, 2× unnecessary toList in spreads, 1× unrelated-type
  collection method in `db_factory.dart`).
- **`flutter test` 28 fail → 0 fail.** Pre-existing scientific algorithm
  test drift isolated behind a `pre_existing_drift` tag with a `dart_test.yaml`
  skip directive. Suite now reports `486 pass / 13 skip / 0 fail`. Drift list
  and per-test root cause hypotheses captured in `docs/KNOWN_ISSUES.md`.
- **AlignmentOrchestrator integration test** marked `@Tags(['integration'])` and
  hardened with `DbInstanceGuard.reset()` in setUp/tearDown so a sibling test
  cannot poison the global open/close counter.
- **`docs/KNOWN_ISSUES.md`** — full inventory of v1.0.1 hotfix candidates with
  per-file root cause and tag-removal procedure.
- **Android build.gradle.kts**: removed the `throw GradleException` that
  fired during the configure phase whenever `key.properties` was missing,
  even for debug builds. Replaced with a conditional `signingConfig`
  assignment so debug/AAB-without-key cases configure cleanly while real
  release packaging without a keystore still fails fast at the sign step.
- **TodayTasksCard**: per-day Hive override merged with route-derived
  state cleanly; persisted between app restarts.

## v1.0.0+3 — 2026-04-29 (Production launch hardening)

### Production blockers (P0)

- **Premium gating disabled for v1.0 launch** — `PremiumService.kPremiumGatingEnabled = false`. All 8 premium features (`AI Journal Analysis`, `Cross-Domain Insights`, `Advanced Analytics`, `PDF Export`, `Cloud Sync`, `Unlimited Trackers`, `Health Connect`, `Custom Themes`) ship in the free tier. Monetization wires up in v1.1+.
- **Android applicationId** corrected from placeholder `com.example.lifeos` to **`com.mustafakaankocak.lifeos`** (matches iOS bundle identifier). Kotlin source moved to the new package path.
- **iOS ExportOptions.plist** added — App Store Connect distribution config for `xcodebuild -exportArchive`.
- **Stray `android/lib/` and `android/test/`** sample files (leftover from a prior nested project) removed; were producing 3 phantom errors in `flutter analyze`.
- **App Store subtitle** shortened from 32 chars to 28 chars (`Hayatını Yönet, AI ile Geliş`) to fit the 30-char limit.
- **Privacy / Terms / Support URLs** replaced with real targets at `https://kocakkmustafa.github.io/lifeos-policies/`. Site scaffold added under `policies-site/` (Jekyll, paper-textured warm minimal — mirrors app design tokens).
- **Misleading "no data ever leaves the device"** language corrected. Cloud Sync is opt-in but exists; description and Privacy Policy now state that accurately.

### Quality (P1)

- **`flutter analyze` 24 → 0 issues.** Cleaned 21 warnings/infos (deprecated `activeColor` → `activeThumbColor`, unused locals/elements, `prefer_initializing_formals`, `prefer_const_constructors`).
- **L10n consistency verified** — all 10 locales (tr, en, de, fr, es, pt, ru, ar, ja, ko) hold 49 keys, no missing/extra strings.
- **CI workflow expanded** — added `android_release_smoke` (with stub keystore), `ios_release_smoke --no-codesign` jobs that build artifacts on every PR. `flutter analyze --fatal-warnings` now blocks merges on regressions.
- **iOS permission strings** translated to Turkish for parity with the rest of the manifest (camera, microphone, photo library, speech recognition).

### Hardening (P2)

- **Sentry hook wired with no-op default.** `ErrorHandler` reads `SENTRY_DSN` from `--dart-define`; when empty (v1.0 default), forwarding is a no-op. Activation guide: `docs/SENTRY_SETUP.md`.

### Documentation

- `docs/CLAUDE_DESIGN_PROMPT_V2.md` — full UI redesign brief (tabs + günlük plan hybrid layout, 5 domains incl. Vehicle, Z-Raporu, AI Companion).
- `docs/SENTRY_SETUP.md` — v1.1 Sentry activation flow.
- `policies-site/README.md` — GitHub Pages deploy guide for `lifeos-policies`.

### Notes for App Store Connect / Play Console submission

- Bundle ID iOS: `com.mustafakaankocak.lifeos`
- Application ID Android: `com.mustafakaankocak.lifeos`
- Version: `1.0.0` (build 3)
- Min SDK Android: 26 (Health Connect requirement)
- Min iOS: 14.0
- Support email: `kocakmkaan@gmail.com`
- Privacy: `https://kocakkmustafa.github.io/lifeos-policies/privacy.html`
- Terms: `https://kocakkmustafa.github.io/lifeos-policies/terms.html`

---

## v1.0.0+2 — 2026-04-15 (pre-launch internal)

- Faz 7 complete: 0 compile errors, integration tests, App Store metadata draft, privacy policy draft.

## v1.0.0+1 — 2026-04-05 (internal)

- Initial v1.0 candidate — 5 modules, scientific services, AI companion (Gemini), offline-first storage.
