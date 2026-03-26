# LifeOS

A comprehensive personal life operating system built with Flutter. Track, analyze, and optimize four key life domains — **Health**, **Finance**, **Education**, and **Life** — all from a single offline-first mobile app.

## Features

### Health Module (~85%)
- Fitness tracking (workouts, cardio, stretching)
- Nutrition & diet management with calorie tracking
- Sleep analysis & hydration monitoring
- Medication management & supplement tracking
- Unified Health Index (UHI v2) — weighted 0-100 health score
- Smart reminders & recovery analytics

### Finance Module (~80%)
- Portfolio management (stocks, ETFs, crypto, real estate)
- Budget tracking (income/expense/savings)
- Debt management with payoff projections
- FIRE projections & Monte Carlo simulations
- Risk scoring (volatility, concentration, liquidity, drawdown)
- Net worth waterfall & performance analytics

### Education Module (~70%)
- Course & study tracking with daily progress
- Focus session timer & deep work analytics
- Skill scoring & gamification badges
- Weekly planning & routine templates
- Growth feed & learning ROI analysis

### Life Module (~65%)
- Long-term goal tracking & alignment scoring
- Daily alignment logs with cross-domain insights
- Character evolution & identity framework
- Vision architecture & strategic planning
- Freedom simulator with life score computation

### Cross-Domain Features
- **Today Screen** — Dynamic daily dashboard with DB-driven cards
- **Journal** — Free-text entries with AI-powered data extraction (Gemini)
- **Analytics** — Cross-module insights, trends, and streak tracking
- **Home Dashboard** — Launchpad with domain summary cards
- **Backup & Restore** — Encrypted database export/import
- **Cloud Sync** — Optional Supabase sync with LWW conflict resolution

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
- **Cache**: Hive (offline-first source of truth)
- **Cloud**: Supabase (optional auth & sync)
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
| `lib/features/` | Feature modules (health, finance, education, life, today, etc.) |
| `test/` | Unit & widget tests |
| `integration_test/` | E2E integration tests |
| `supabase/` | Supabase configuration |

## Security

- Database encrypted with SQLCipher
- Encryption keys stored via Flutter Secure Storage
- HTTPS-only network configuration (iOS & Android)
- All API keys loaded from environment variables (never hardcoded)
- Row Level Security (RLS) enforced on Supabase tables

## License

Private project. All rights reserved.
