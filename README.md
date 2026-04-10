# LifeOS

**Local-first AI Personal Life Coach**

LifeOS is a Flutter-based mobile application that unifies all aspects of your personal life — health, finance, education, habits, journal, and analytics — into a single intelligent layer powered by on-device AI.

---

## Features

| Module | Description |
|--------|-------------|
| **Health** | Sleep, workout, nutrition, hydration, and recovery tracking |
| **Finance** | Budget dashboard, net worth, subscriptions, investments, debt |
| **Education** | Pomodoro timer, book log, course tracker, flashcards |
| **Habits** | 90-day contribution grid with streak tracking |
| **Goals** | Goal CRUD with progress milestones |
| **Journal** | Text, voice, and video diary with AI narratives |
| **AI Coach** | On-device Gemma 4 chat with 30-day context window |
| **Life Score** | Weighted composite score across 6 life domains |
| **Analytics** | Correlation engine, trend analysis, predictive insights |
| **Vault** | Encrypted personal document storage |
| **Routines** | Morning/evening routine builder |
| **Dashboard** | Customizable widget-based home screen |

---

## Tech Stack

- **Flutter** (Dart) — Cross-platform mobile
- **Drift** — Local SQLite database with SQLCipher encryption
- **Riverpod** — State management and dependency injection
- **Gemma 4** — On-device AI via flutter_gemma
- **Clean Architecture** — Feature-first folder structure with strict layer isolation

---

## Architecture

```
+------------------------------------------------------+
|                   Presentation Layer                  |
|   Screens / Widgets / Providers (Riverpod)           |
+------------------------------------------------------+
          |                            ^
          v                            |
+------------------------------------------------------+
|                    Domain Layer                       |
|   Entities / Use Cases / Repository Interfaces       |
+------------------------------------------------------+
          ^                            ^
          |                            |
+-------------------+    +-----------------------------+
|    Data Layer     |    |       Shared Services       |
| Repos / Sources   |    | AI (Gemma) / DB (Drift)    |
| API Clients       |    | Notifications / Storage     |
+-------------------+    +-----------------------------+
```

**Dependency rule:** Presentation -> Domain <- Data. The domain layer has zero dependencies on data or framework layers.

---

## Getting Started

### Prerequisites

- Flutter SDK >= 3.22
- Dart >= 3.5
- Android Studio or Xcode

### Setup

```bash
# Clone the repository
git clone https://github.com/your-org/lifeos.git
cd lifeos

# Install dependencies
flutter pub get

# Run code generation (Drift, Freezed, JsonSerializable)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Run tests
flutter test

# Static analysis
flutter analyze
```

### Environment Variables

Copy `.env.example` to `.env` and fill in required values. Environment variables are loaded at compile time via the `envied` package. Never commit `.env` to version control.

---

## Project Structure

```
lib/
├── core/                 # Constants, DI, env, error, theme, utils, widgets
├── features/
│   ├── ai_coach/         # AI chat interface
│   ├── analytics/        # Correlation and trend analysis
│   ├── education/        # Pomodoro, books, courses, flashcards
│   ├── finance/          # Budget, net worth, subscriptions
│   ├── goals/            # Goal tracking
│   ├── habits/           # Habit tracking with contribution grid
│   ├── health/           # Sleep, workout, nutrition, hydration
│   ├── home/             # Dashboard with widget library
│   ├── journal/          # Diary entries (text/voice/video)
│   ├── life/             # Breathing, gratitude, social, detox
│   ├── onboarding/       # 5-step onboarding flow
│   ├── routines/         # Morning/evening routines
│   ├── settings/         # Language, theme, data, premium
│   ├── today/            # Daily check-in and reflection
│   └── vault/            # Encrypted personal storage
├── shared/
│   ├── ai/               # Gemma 4 service layer
│   ├── database/         # Drift schema and DAOs
│   ├── notifications/    # Notification services
│   ├── nutrition/        # OpenFoodFacts API
│   └── storage/          # File and photo management
├── l10n/                 # Localization (.arb files, 10 languages)
└── main.dart
```

---

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
