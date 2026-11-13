# LifeOS

A privacy-first, offline-first personal life operating system built with Flutter.
Track and improve five life domains — **Health**, **Finance**, **Education**,
**Life**, and **Assets** — from a single app, with a private, **on-device AI
"brain"** that turns your data into actionable, science-backed guidance — your
data never leaves the device.

```
┌──────────────────────────────────────────────────────────────┐
│  Health   ·   Finance   ·   Education   ·   Life   ·   Assets  │
│                                                              │
│   ┌────────────────────────────────────────────────────┐     │
│   │   Today                On-Device AI                │     │
│   │   Home                 Journal · Z-Report          │     │
│   │   Analytics            Cross-Domain Insights       │     │
│   └────────────────────────────────────────────────────┘     │
│                                                              │
│      Offline-first  ·  Encrypted at rest  ·  EN + TR complete │
└──────────────────────────────────────────────────────────────┘
```

## Highlights

- **Five integrated life domains** — each with its own dashboard, trackers and
  analytics, all reading the same on-device data.
- **Offline-first**: SQLCipher-encrypted Drift database + AES-256 encrypted
  Hive boxes. Cloud sync is opt-in, conflict-resolved via Last-Write-Wins.
- **Privacy-first AI**: all AI inference runs on device (Gemma); cloud AI is
  disabled at compile time (`ENABLE_CLOUD_AI=false` by default) and would
  require an explicit user-consent flow before ever being enabled. Crash
  reports run through Sentry with `sendDefaultPii: false` and an explicit
  PII-stripping `beforeSend` hook.
- **Scientific scoring**: HRV, VO2max, PSQI, SWLS, PERMA, OKR, FSRS, ACWR,
  Mifflin–St Jeor BMR/TDEE, Sharpe/Sortino/Calmar — implementations cite the
  paper they come from.
- **Subscriptions** — Free, Plus, Pro tiers backed by StoreKit 2 (iOS) and
  Google Play Billing v6+ (Android), with Restore Purchases.
- **Localisation, stated honestly**: the UI is **complete in English and
  Turkish**. Eight further locales (Arabic, German, Spanish, French, Japanese,
  Korean, Portuguese, Russian) ship with partial translations and fall back to
  English for anything not yet translated — a deliberate, documented policy
  (see the header of `l10n.yaml`), not an accident.
- **Cross-platform**: Android, iOS, macOS, Linux, Windows, web (Flutter
  multi-target build pipeline).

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

### On-Device Brain (v2)
A private **personal knowledge graph** (cells + edges) that lives entirely on the
device. Routines, mood/energy, sleep, cycle, finances and notes become linked
"cells"; a deterministic correlation engine surfaces cross-domain patterns
("sleep ↔ mood ↔ workout") with **no model required**, while a local **Gemma**
model ("Beyne Sor") gives personalised, on-device answers via GraphRAG — zero data
egress. Daily capture through a voice **Z-Report** + meal photos that reconcile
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
└── features/   37 feature modules (health, finance, education, life,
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

- Flutter stable channel (tested on Flutter 3.41+, Dart 3.11+)
- Xcode 15+ (iOS / macOS builds)
- Android Studio (Android builds, SDK 36, min 26)

### Install

```bash
git clone git@github.com:kocakkmustafa/lifeos.git
cd lifeos
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Run

LifeOS reads its secrets through `--dart-define` flags. Copy `.env.example`
for the canonical list.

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
  point stays hidden. Store builds that ship online AI must pass
  `--dart-define=ENABLE_AI_GATEWAY=true` (or `"ENABLE_AI_GATEWAY": "true"` in
  the `--dart-define-from-file` JSON). See `docs/AI_GATEWAY.md`.

### E2E mode

```bash
flutter run --dart-define=E2E=true
flutter test integration_test/ --dart-define=E2E=true
```

`E2E=true` skips real auth + cloud calls, ideal for screen recordings and
deterministic UI tests.

### Build

```bash
flutter build apk --release
flutter build appbundle --release
flutter build ios --release
flutter build macos --release
```

### Test

```bash
flutter analyze
flutter test
flutter test integration_test/ --dart-define=E2E=true
```

CI runs all three on every PR and main push (`.github/workflows/ci.yml`,
`.github/workflows/architecture.yml`).

## Subscriptions

| Tier | Highlights |
|------|------------|
| **Free** | Core trackers across the 5 domains, manual entry, weekly digest, single-domain insights |
| **Plus** | + AI journal extraction, cross-domain correlation insights, HealthKit / Health Connect ingest, custom themes, monthly digest |
| **Pro** | + on-device AI brain (voice Z-Report + "Beyne Sor"), proactive alerts, advanced analytics, PDF / CSV export, multi-device cloud sync, priority support |

Product IDs (live on App Store Connect and Play Console):

- `com.mustafakaankocak.lifeos.plus.monthly`
- `com.mustafakaankocak.lifeos.plus.yearly`
- `com.mustafakaankocak.lifeos.pro.monthly`
- `com.mustafakaankocak.lifeos.pro.yearly`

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
  and Turkish; other locales fall back to English (see Localisation above).
- **Privacy policy & Terms of Service** — published at
  https://kocakkmustafa.github.io/lifeos-policies/ and linked in Settings.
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
| `lib/features/` | 37 feature modules |
| `lib/l10n/` | ARB translation files (10 locales) |
| `test/` | Unit & widget tests |
| `integration_test/` | E2E integration tests |
| `supabase/migrations/` | Production schema migrations + RLS policies |
| `docs/` | Privacy policy, Terms of Service, store metadata, schema |

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the development workflow,
architecture rules, commit conventions, and PR process.

## License

See [LICENSE](LICENSE) — proprietary, all rights reserved.
