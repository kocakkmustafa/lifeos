# LifeOS

A privacy-first, offline-first personal life operating system built with Flutter.
Track and improve five life domains — **Health**, **Finance**, **Education**,
**Life**, and **Assets** — from a single app, with a private personal
**knowledge-graph "brain"** that turns your data into actionable, science-backed guidance. Data is
kept on the device by default; the optional online AI goes only through a
server gateway and only with explicit user consent (see Highlights).

```
┌──────────────────────────────────────────────────────────────┐
│  Health   ·   Finance   ·   Education   ·   Life   ·   Assets  │
│                                                              │
│   ┌────────────────────────────────────────────────────┐     │
│   │   Today                Gateway AI (opt-in)         │     │
│   │   Home                 Journal · Z-Report          │     │
│   │   Analytics            Cross-Domain Insights       │     │
│   └────────────────────────────────────────────────────┘     │
│                                                              │
│      Offline-first  ·  Encrypted at rest  ·  14 languages    │
└──────────────────────────────────────────────────────────────┘
```

## Highlights

- **Five integrated life domains** — each with its own dashboard, trackers and
  analytics, all reading the same on-device data.
- **Offline-first**: SQLCipher-encrypted Drift database + AES-256 encrypted
  Hive boxes. Cloud sync is opt-in, conflict-resolved via Last-Write-Wins.
- **Privacy-first AI**: the app holds no AI provider key and makes no direct
  provider calls (`AiConfig.cloudAiEnabled` is a compile-time `false`). Online
  AI is reachable only through the server gateway, behind the compile-time flag
  `ENABLE_AI_GATEWAY` (off by default) and an explicit user-consent flow; models,
  prices and quotas live on the server (`docs/AI_GATEWAY.md`). Without the flag
  or consent, deterministic on-device parsing is used. Crash
  reports run through Sentry with `sendDefaultPii: false` and an explicit
  PII-stripping `beforeSend` hook.
- **Scientific scoring**: HRV, VO2max, PSQI, SWLS, PERMA, OKR, FSRS, ACWR,
  Mifflin–St Jeor BMR/TDEE, Sharpe/Sortino/Calmar — implementations cite the
  paper they come from.
- **Subscriptions** — Free and Premium, backed by StoreKit 2 (iOS) and
  Google Play Billing v6+ (Android), with Restore Purchases.
- **Localisation**: 14 product languages, all complete (`completeLocales` in
  `tool/store_claims.json`; `AppLocale.supported`). `es_419`, `pt_BR` and
  `zh_Hans` are derived aliases, not extra choices (see `l10n.yaml`).
- **Platforms**: Android, iOS and macOS (Flutter).

## Modules

### Health
Fitness, nutrition, sleep, hydration, medication, supplements. Unified
Health Index (UHI), Energy Score gauge, Readiness-to-Train, PSQI-based sleep
scoring, HealthKit / Health Connect ingestion.

### Finance
Portfolio (stocks, ETFs, crypto, real estate), budgets (50/30/20, envelope,
zero-based), debts with payoff projections, FIRE projections, Monte Carlo
retirement simulations, Sharpe / Sortino / Calmar risk metrics, net-worth
waterfall, asset-allocation charts.

### Education
Courses, study tracking, Pomodoro deep-work timer, FSRS spaced repetition,
flow-state classification, weekly schedule, tomorrow plan, growth feed.

### Life
Long-term goal alignment, habit tracker with recovery-aware streaks,
12-week quarterly planner, life-domain radar, character evolution, vision
architecture, gratitude / journal, meta-score panel.

### Assets
Any owned thing worth tracking — vehicles first, but the schema is generic
(warranty, insurance). Due-date engine for service / insurance / inspection,
odometer history, cost breakdown, and an opt-in bridge that turns an asset
expense into a finance entry (never silently, never double-counted).

### Personal Brain (v2)
A private **personal knowledge graph** (cells + edges) that lives entirely on the
device. Routines, mood/energy, sleep, cycle, finances and notes become linked
"cells"; a deterministic correlation engine surfaces cross-domain patterns
("sleep ↔ mood ↔ workout") with **no model required**. The graph and its
correlations stay on the device; the optional "Beyne Sor" answers use the
consent-gated server AI gateway (no on-device model ships). Daily capture through a voice **Z-Report** + meal photos that reconcile
into the graph without double-counting.

### v2 capabilities
- **Natural-language quick capture** — "coffee 45, water 500, slept 8 hours"
  parsed deterministically (no model needed, works on every device) into real
  logs. Nothing is written without an explicit confirmation sheet.
- **Bring your data in** — importers for Fuelio, Drivvo, Daylio and Loop Habit
  Tracker plus generic CSV, with duplicate protection on by default. Journal
  text from Daylio is preserved, not just the mood number.
- **Take your data out** — export from Settings; the app is honest about being
  a place you can leave.
- **Transparency by construction** — every correlation shows its source and
  sample size; the health score explains how it was computed; when the
  encrypted brain database can't be opened, the UI says so instead of claiming
  "encrypted".
- **Study logs that are actually written** — Pomodoro sessions and AI-parsed
  study time land in the same canonical table the analytics read, so the paid
  analytics screen can actually fill.

### Cross-Domain
Today command center, encrypted backup / restore, optional Supabase cloud
sync, correlation engine (Pearson with Turkish narratives, 6-hour cache),
gamification (15 achievements, XP/level), personal 30-day baselines,
weekly AI digest, quick-stats row.

## Architecture

```
lib/
├── app/        Composition root, router, shell, DI
├── core/       DB, services, config, security, integrity, storage, sync
├── domain/     Pure entities, repository interfaces, compute services
├── data/       Drift tables, DAOs, repository implementations
└── features/   Feature modules (health, finance, education, life,
                vehicle, today, ai_companion, z_raporu, journal, ...)
```

Architectural rules are enforced in CI by `tool/architecture_check.sh`
(also as a unit test in `test/architecture_test.dart`):

- The presentation layer must never `import 'package:lifeos/data/...';`
- Pure domain calculators must never depend on the Flutter SDK
- Widgets must never run raw `.fold` / `.reduce` aggregations inside `build`
  — all aggregation lives in providers or compute services

**Stack**

| Layer | Choice |
|-------|--------|
| State | Flutter Riverpod |
| Local DB | Drift ORM + SQLCipher |
| Local cache | Hive (AES-256 via `HiveEncryptionService`) |
| Cloud | Supabase (event-sourcing, RLS on every user-facing table) |
| AI | Supabase `ai-gateway` Edge Function (Claude Haiku), consent-gated; on-device `OfflineParseService` fallback |
| Routing | GoRouter with shell routes + redirect-based first-run gating |
| Observability | Sentry (DSN injected at build time, opt-out by default) |
| Payments | `in_app_purchase` (StoreKit 2 + Play Billing v6+) |

## Getting Started

### Prerequisites

- Flutter 3.47.5, the version CI pins (`.github/workflows/ci.yml`); it brings Dart 3.13
- `rustup`; the exact Rust version and its targets stand in
  `rust/crate/rust-toolchain.toml` and are fetched with the first build
- Xcode with the iOS 16 SDK or newer and CocoaPods (iOS / macOS builds)
- Android Studio with JDK 25, SDK 37 and the NDK named in
  `android/app/build.gradle.kts` (Android builds; the app runs from SDK 26)
- Python 3.12 or newer, for the scripts under `tool/`
- For the local gate (`tool/ci_local.sh`): ripgrep and Node, without which it fails;
  gitleaks, osv-scanner and cargo-deny, without which it is incomplete
- Only for work on the server: PostgreSQL 17 or newer (`initdb` and `psql`), Deno,
  the Supabase CLI and Docker (`supabase/local/README.md`)

### Install

```bash
git clone git@github.com:kocakkmustafa/lifeos.git
cd lifeos
flutter pub get --enforce-lockfile
bash tool/ci_local_rust_pubget.sh "$PWD"   # rust/ is a package of its own
```

Generated files are tracked. After a change to a Drift table, a Hive or a
Freezed model run `dart run build_runner build`, after a change to
`lib/l10n/app_*.arb` run `flutter gen-l10n`, and commit what they change.
Without the second line above `flutter analyze` reports errors in `rust/`.
Whoever takes over the project goes on with [docs/HANDOVER.md](docs/HANDOVER.md).

### Run

LifeOS reads its public addresses and keys through `--dart-define`. The list of
all names is `tool/policy/build_settings.json`; a name outside it stops the build.

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://<your-project>.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=<your_anon_key> \
  --dart-define=SENTRY_DSN=<your_sentry_dsn>
```

Any unset key is gracefully degraded:

- AI unavailable or no consent → on-device `OfflineParseService` parses entries.
- No `SUPABASE_URL` → cloud sync stays off, app is fully offline.
- No `SENTRY_DSN` → crash reporting is disabled (CI / local dev friendly).
- No `ENABLE_AI_GATEWAY=true` → online AI is compiled out and every AI entry
  point stays hidden. In a debug build pass
  `--dart-define=ENABLE_AI_GATEWAY=true` to try it. A release build takes the
  value from `tool/policy/build_settings.json` and stops on another one. See
  `docs/AI_GATEWAY.md`.

### E2E mode

```bash
flutter run --dart-define=E2E=true
flutter test integration_test/ --dart-define=E2E=true
```

`E2E=true` skips real auth + cloud calls, ideal for screen recordings and
deterministic UI tests.

### Build

Every switch, build setting and hidden route stands in one list,
`tool/policy/build_settings.json`, with its expected value for debug, smoke,
closed test and store. Gradle and the Xcode phase "Run Script" compare a build
with it and stop before the app is compiled when a setting is missing, unknown or
wrong. A debug build needs no setting. A release build needs the settings file of
its channel; addresses and public keys come from the environment
(`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SENTRY_DSN`). For a store build,
`SUPABASE_ANON_KEY` must hold a key of the new publishable kind
(`sb_publishable_…`); the setting keeps its name:

```bash
python3 -I tool/build_settings.py write --channel store --out build/settings.json
flutter build appbundle --release --dart-define-from-file=build/settings.json
flutter build ipa --release --dart-define-from-file=build/settings.json
```

Use `store` for every package that may reach the public store, also when testers
get it first; `closed_test` is for packages that stay with testers. A release
compilation that is only a test, without signing:

```bash
LIFEOS_UNSIGNED_PREPARATION=1 flutter build appbundle --release --dart-define=BUILD_ENV=smoke
flutter build ios --release --no-codesign --dart-define=BUILD_ENV=smoke
```

A new switch goes into the list in the same change:
`python3 -I tool/build_settings.py source` fails when the list and the code
differ. A switch that stays off in the store also gets an entry in `store_off`:
what holds it, why, until when. The macOS project has no such stop; only its CI command is checked.

### Test

```bash
flutter analyze --fatal-warnings --no-fatal-infos
flutter test
flutter test integration_test/ --dart-define=E2E=true   # needs a device or simulator
```

CI runs the first two on every PR and main push, with the gates of
`.github/workflows/architecture.yml` and `.github/workflows/gate-extras.yml`.
No job runs `integration_test/`. `bash tool/ci_local.sh` runs the same checks on
this machine (`--quick` leaves out the tests and builds).

## Subscriptions

The only product family sold in the stores is Premium. Prices live in the
stores; the app shows the store price. Feature gating is defined in
`lib/core/services/premium_service.dart`, where the older Plus/Pro gate tiers
(`PremiumTier.plus` / `.pro`) remain for restore and compatibility only.

Product IDs for new sales (`SubscriptionService`):

- `lifeos.premium.monthly`
- `lifeos.premium.yearly`

Earlier tier product IDs are kept only in a restore/migration registry and are
never offered for purchase.

"Restore Purchases" is supported in line with App Store Review Guideline
3.1.1.

## Security

- Database encrypted at rest with **SQLCipher 4** (AES-256) via Drift.
- All Hive boxes containing user data encrypted with **AES-256** keys held
  in the platform keystore (`flutter_secure_storage`).
- **Password policy**: minimum 8 chars, uppercase, lowercase, digit, special
  char, with a real-time strength meter.
- **HTTPS-only**: iOS ATS enabled, Android `usesCleartextTraffic="false"`.
- All API keys loaded through `--dart-define`; **never hardcoded**.
- AI requests go through the `ai-gateway` Edge Function with the user's
  session token — provider keys stay server-side, never in the app, URLs,
  logs, or crash traces.
- Row Level Security enforced on every user-facing Supabase table.
- Event-sourcing schema with an atomic `apply_event` RPC; sync uses signed
  Last-Write-Wins with soft deletes (`deleted_at`).

See [SECURITY.md](SECURITY.md) for the coordinated disclosure policy.

## Compliance

- **Medical disclaimer** — first-run modal gated by the router; the user
  cannot reach app content without accepting it. Fully translated in English
  and Turkish and the other supported locales (see Localisation above).
- **Privacy policy** — published at https://yulalab.com/privacy/lifeos and
  linked in Settings.
- **KVKK Madde 11 / GDPR Article 20** — user-initiated data export and
  account deletion flow ships in Settings.
- **Apple PrivacyInfo** — declared API categories: FileTimestamp, DiskSpace,
  SystemBootTime, UserDefaults.
- **iOS permission strings** — camera, microphone, photo library, speech
  recognition, HealthKit (read + write), Face ID.

## Cloud Sync

LifeOS is offline-first. The local SQLCipher + Hive store is always the
source of truth. When the user enables sync in Settings:

- A background sync runs at one-minute intervals (with jitter and adaptive
  back-off on failure).
- Soft deletes (`deleted_at`) propagate so deletions are recoverable for the
  retention window.
- All RPC traffic terminates at Supabase RLS — there is no admin / service-
  role pathway from the app.

## Observability

Sentry is wired in with privacy-first defaults:

- DSN supplied via `--dart-define=SENTRY_DSN=...`. Empty DSN → Sentry off.
- Production trace sample rate `0.2`; debug `1.0`.
- `sendDefaultPii: false`; `beforeSend` clears `event.user` before transmit.
- Wider PII filtering lives in `lib/core/integrity/failure_journal.dart`
  before any record reaches Sentry.

## Project Structure

| Directory | Purpose |
|-----------|---------|
| `lib/app/` | App shell, router, DI composition root |
| `lib/core/` | DB, services, config, error handling, security, integrity |
| `lib/domain/` | Pure domain models, repository interfaces, compute |
| `lib/data/` | Repository implementations, Drift tables, DAOs |
| `lib/features/` | Feature modules |
| `lib/l10n/` | ARB translation files (14 languages and three aliases) and the code made from them |
| `test/` | Unit & widget tests |
| `integration_test/` | E2E integration tests |
| `supabase/migrations/` | Production schema migrations + RLS policies |
| `docs/` | Privacy policy, Terms of Service, store metadata, schema |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the development workflow,
architecture rules, commit conventions, and PR process.

## License

See [LICENSE](LICENSE) — proprietary, all rights reserved.
