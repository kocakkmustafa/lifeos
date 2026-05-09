# LifeOS

A comprehensive personal life operating system built with Flutter. Track, analyze, and optimize five key life domains — **Health**, **Finance**, **Education**, **Life**, and **Vehicle** — all from a single offline-first mobile app with AI companion guidance.

## Development Status

All 7 development phases completed (April 2026):

| Phase | Description | Status |
|-------|------------|--------|
| Faz 1 | Temel Stabilizasyon — DB consolidation, domain layer cleanup, router grouping, i18n | Done |
| Faz 2 | Bilimsel Dogrulama — HRV/VO2max normalization, BMR standardization, Monte Carlo, ACWR, Sortino/Calmar | Done |
| Faz 3 | Eksik Moduller — AI Companion, Z-Raporu, Journal, Vehicle, Nutrition DB | Done |
| Faz 4 | Yeni Ozellikler — SWLS, PERMA, OKR, Habit 66-day, Flow State, FSRS | Done |
| Faz 5 | API Entegrasyonlari — HealthKit, Google Fit, wearable sync | Done |
| Faz 6 | UI/UX Yenileme — Glassmorphism, onboarding, dark mode, accessibility | Done |
| Faz 7 | Test ve Yayin Hazirlig — 0 compile errors, integration tests, App Store metadata, privacy policy | Done |

### Build Status (2026-05-10)

| Check | Result |
|-------|--------|
| `flutter analyze` | **0 errors**, 9 warnings (all in test fixtures) |
| `flutter test` (smoke + architecture) | **all green** |
| `flutter build apk --debug` | ✅ |
| `flutter build appbundle --release` | ✅ (61 MB AAB, R8 minified) |
| `flutter build ios --release --no-codesign` | ⚠️ requires iOS 26.4 SDK install in Xcode |

See [`docs/AUDIT_REPORT_2026-05-10.md`](docs/AUDIT_REPORT_2026-05-10.md) for the
full launch-readiness checklist and remaining manual operator tasks.

## Subscription Tiers (v1.1+)

LifeOS ships **free** during v1.0 launch (all features unlocked) and introduces
3 tiers when `PremiumService.kPremiumGatingEnabled` is flipped to `true`:

| Tier | Price (target) | Highlights |
|------|----------------|------------|
| **Free** | ₺0 | 5 modules, 5 active routines, weekly digest, single-domain insights |
| **Plus** | ~₺49/ay or ~₺499/yıl | + AI journal extraction, cross-domain correlation insights, HealthKit/Health Connect, custom themes, unlimited trackers, monthly digest |
| **Pro** | ~₺99/ay or ~₺899/yıl | + AI Companion (sesli Z-Raporu), proactive alerts, multi-agent coaching, advanced analytics, PDF/CSV export, multi-device cloud sync, priority support |

Implementation: `lib/core/services/subscription_service.dart` (StoreKit 2 + Play
Billing v6+ wrapper), `lib/core/services/premium_service.dart` (tier hierarchy),
`lib/features/paywall/paywall_screen.dart` (full-screen modal). "Restore
Purchases" supported (App Store Review Guideline 3.1.1).

## Features

### Health Module (~95%)
- Fitness tracking (workouts, cardio, stretching)
- Nutrition & diet management with calorie tracking
- Sleep analysis & hydration monitoring
- Medication management & supplement tracking
- Unified Health Index (UHI v2) — weighted 0-100 health score
- Smart reminders & recovery analytics
- **Energy Score** — Composite 0-100 gauge (sleep, activity, stress, HRV) with gradient arc
- **Energy Bank Widget** — Custom-painted circular gauge with glow effect, weighted components (Sleep 30%, Activity 25%, Stress 20%, Recovery 15%, Nutrition 10%)
- **Readiness-to-Train Score** — Weighted composite (sleep 30%, HRV 25%, strain 20%, RHR 15%, stress 10%)
- **Enhanced Sleep Score** — 0-100 with duration, efficiency, and consistency components
- **Health Connect / HealthKit Integration** — Permission management and sync controls

### Finance Module (~90%)
- Portfolio management (stocks, ETFs, crypto, real estate)
- Budget tracking (income/expense/savings)
- Debt management with payoff projections
- FIRE projections & Monte Carlo simulations
- Risk scoring (volatility, concentration, liquidity, drawdown)
- Net worth waterfall & performance analytics
- **Budget Rules Engine** — 50/30/20, envelope, and zero-based budgeting with health score
- **Budget Overview Widget** — Progress bars + pie chart breakdown per category
- **Financial Health Panel** — Comprehensive scoring with GlassTheme integration
- **Asset Allocation Chart** — Module-colored pie chart with interactive legend

### Education Module (~85%)
- Course & study tracking with daily progress
- Focus session timer & deep work analytics
- Skill scoring & gamification badges
- Weekly planning & routine templates
- Growth feed & learning ROI analysis
- **Pomodoro Timer** — Work/short break/long break modes with animated ring and session counter
- **Tomorrow Plan Widget** — Next-day task planning with priority indicators
- **Weekly Schedule Widget** — Visual schedule with module-colored time blocks

### Life Module (~85%)
- Long-term goal tracking & alignment scoring
- Daily alignment logs with cross-domain insights
- Character evolution & identity framework
- Vision architecture & strategic planning
- Freedom simulator with life score computation
- **Habit Tracker** — Daily/weekly habits with streaks, completion tracking, swipe-to-delete
- **Quarterly Life Planner** — 12-week plans with goals, weekly milestones, and timeline view
- **Radar/Hexagon Chart** — Visual life domain balance with animated transitions
- **Meta Score Panel** — Comprehensive life scoring with module-colored indicators

### Vehicle Module (NEW)
- Multi-vehicle management (name, make, model, year, mileage, fuel type)
- Service reminder tracking with date-based alerts
- Insurance expiry monitoring
- Monthly cost breakdown with category analysis
- Expense tracking (fuel, service, insurance, tax, other)
- Vehicle-specific expense cards with type-based color coding
- Tab-based multi-vehicle dashboard

### AI Companion
- **AI Chat Interface** — Conversational life guidance with voice capability
- **Z-Raporu (Daily Debrief)** — 5-minute voice/text daily summary with auto data distribution
- **Cross-Domain Insights** — AI-generated correlation analysis (sleep→stress→spending chains)
- **Daily Focus AI** — Analyzes all modules and recommends today's priority
- **Quick Action Chips** — "Günlük özet", "Sağlık analizi", "Bütçe durumu", "Hedef takibi"
- Module-aware extraction: Speech/text → AI parsing → automatic tracker routing

### Cross-Domain Features
- **Today Screen** — Full daily command center with quick stats, tasks, habits, mood, insights
- **Journal** — Free-text entries with AI-powered data extraction (Gemini)
- **Analytics** — Cross-module insights, trends, and streak tracking
- **Home Dashboard** — Life score gauge, domain summary grid, quick actions, weekly overview, recent activity
- **Backup & Restore** — Encrypted database export/import
- **Cloud Sync** — Optional Supabase sync with LWW conflict resolution
- **Correlation Engine** — Pearson cross-metric analysis with Turkish insights and 6-hour cache
- **Gamification System** — XP/level/badge progression with 15 Turkish achievements
- **Recovery-Aware Streaks** — Rest/sick/injured days don't break streaks
- **Lifestyle Journal** — Track caffeine, alcohol, screen time, social hours, and stress
- **Weekly Digest** — AI-generated Turkish summaries with highlights and trends
- **Personal Baselines** — 30-day rolling averages with deviation tracking
- **Quick Stats Row** — Energy, streak, tasks, mood at a glance
- **Cross-Domain Insight Cards** — AI-powered correlation visualizations

### Scientific Services (Faz 2)
- **HRV Normalization** — Age-gender RMSSD/SDNN percentile ranking with 6 norm groups
- **VO2max Normalization** — Fitness classification, cardiorespiratory age estimation
- **BMR Calculator** — Mifflin-St Jeor, Harris-Benedict, Katch-McArdle formulas with TDEE
- **Monte Carlo Engine** — Dynamic inflation retirement projections (10,000 simulations)
- **ACWR Service** — Acute:Chronic Workload Ratio for training load management
- **Finance Compute** — Sharpe, Sortino, Calmar ratios for portfolio analytics
- **PSQI Sleep Scoring** — 7-component Pittsburgh Sleep Quality Index
- **SWLS & PERMA** — Validated well-being measurement scales
- **OKR Framework** — Objectives & Key Results with quarterly cycle management
- **Flow State** — Csikszentmihalyi flow measurement with trigger analysis
- **FSRS** — Free Spaced Repetition Scheduler for optimal learning
- **Habit Science** — 66-day milestone tracking with Tiny Habits methodology

## Architecture

Clean Architecture with strict layer isolation:

```
lib/
├── app/          # Composition root, routing, shell
├── core/         # Infrastructure (DB, services, config, error handling)
├── domain/       # Entities, repositories, compute services (no framework deps)
├── data/         # Repository implementations, Drift ORM, DAOs
└── features/     # Feature modules (UI, providers, screens)
```

**Key technologies:**
- **State Management**: Flutter Riverpod
- **Database**: Drift ORM with SQLCipher encryption
- **Cache**: Hive with AES-256 encryption (offline-first source of truth)
- **Cloud**: Supabase V3 event-sourcing (23 tables, RLS, apply_event RPC)
- **AI**: Google Gemini (journal analysis, metric extraction)
- **Navigation**: GoRouter with shell routes

## Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- Dart SDK
- Android Studio / Xcode (for mobile builds)

### Setup

```bash
# Clone the repository
git clone git@github.com:kocakkmustafa/lifeos.git
cd lifeos

# Install dependencies
flutter pub get

# Run code generation (required after model changes)
dart run build_runner build
```

### Environment Configuration

LifeOS uses `--dart-define` for sensitive configuration. Copy `.env.example` for reference:

```bash
# Run with all services configured
flutter run \
  --dart-define=GEMINI_API_KEY=your_gemini_key \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your_anon_key

# Run in E2E test mode (fake auth, no cloud)
flutter run --dart-define=E2E=true
```

### Build

```bash
flutter build apk                    # Android APK
flutter build appbundle              # Android App Bundle
flutter build ios                    # iOS
flutter build macos --release        # macOS
```

## Testing

```bash
# Unit & widget tests
flutter test

# Integration tests
flutter test integration_test/ --dart-define=E2E=true

# Static analysis
flutter analyze
```

## Cloud Sync (Supabase)

LifeOS uses an offline-first architecture:
- **Hive** is the local source of truth
- **Supabase** provides optional cloud sync
- Sync uses Last-Write-Wins (LWW) conflict resolution
- Deletes are soft (`deleted_at` timestamp)
- Background sync runs at 1-minute intervals when enabled

Configure Supabase via `--dart-define` flags (see Environment Configuration above).

## Project Structure

| Directory | Purpose |
|-----------|---------|
| `lib/app/` | App shell, router, DI composition root |
| `lib/core/` | Database, services, config, error handling |
| `lib/domain/` | Domain models, repository interfaces, compute |
| `lib/data/` | Repository implementations, Drift tables, DAOs |
| `lib/features/` | Feature modules (health, finance, education, life, vehicle, today, ai_companion, z_raporu, etc.) |
| `test/` | Unit & widget tests |
| `integration_test/` | E2E integration tests |
| `supabase/` | Supabase configuration |

## Observability

LifeOS ships with **Sentry** crash reporting (privacy-first):

- DSN injected at build time via `--dart-define=SENTRY_DSN=<dsn>`
- Empty DSN → Sentry disabled (CI / local-dev clean)
- `sendDefaultPii: false` (KVKK / GDPR compliant)
- `beforeSend` strips `event.user` before transmission
- Production trace sample rate: 20% (debug: 100%)

Wider PII filtering happens in `core/integrity/failure_journal.dart` before
anything reaches the Sentry pipeline. See [`SECURITY.md`](SECURITY.md) for the
coordinated disclosure policy.

## Compliance

- **Medical disclaimer modal** — first-run gating in router redirect
  (Apple HIG + Play Health policy)
- **Privacy Policy & Terms of Service** — published at
  https://kocakkmustafa.github.io/lifeos-policies/ and linked from Settings
- **Data export-on-delete** — KVKK Madde 11 / GDPR Article 20
  (tracked in [#49](https://github.com/kocakkmustafa/lifeos/issues/49))

## Security

- Database encrypted with SQLCipher (Drift ORM)
- **Hive boxes encrypted with AES-256** — keys stored via Flutter Secure Storage, automatic migration from unencrypted boxes
- **Password policy enforcement** — minimum 8 chars, uppercase, lowercase, digit, special char with real-time strength meter
- HTTPS-only network configuration (iOS & Android)
- All API keys loaded from environment variables (never hardcoded)
- Row Level Security (RLS) enforced on all 23 Supabase tables
- V3 event-sourcing schema with `apply_event` RPC for atomic updates

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for development workflow, architecture
rules, commit format, and PR process. Security disclosures: [SECURITY.md](SECURITY.md).

## License

See [LICENSE](LICENSE). Proprietary, all rights reserved.
