# LifeOS Architecture

## Overview

LifeOS follows Clean Architecture with feature-first organization. The codebase enforces strict layer isolation where dependencies always point inward toward the domain layer.

## Layer Diagram

```
+============================================================+
|                    PRESENTATION LAYER                       |
|  +-----------+  +------------+  +------------------------+ |
|  |  Screens  |  |  Widgets   |  |  Providers (Riverpod)  | |
|  +-----------+  +------------+  +------------------------+ |
+========================|===================================+
                         | depends on
+========================v===================================+
|                      DOMAIN LAYER                          |
|  +-----------+  +------------+  +------------------------+ |
|  | Entities  |  | Use Cases  |  | Repository Interfaces  | |
|  +-----------+  +------------+  +------------------------+ |
+====^=======================^===============================+
     | implements             | implements
+====|===========+  +========|===============================+
|  DATA LAYER    |  |      SHARED SERVICES                   |
|  +----------+  |  |  +---------+  +----------+  +-------+  |
|  | Repos    |  |  |  | Gemma 4 |  | Drift DB |  | Notif |  |
|  | Sources  |  |  |  | Service |  | (SQLite) |  | Store |  |
|  | API      |  |  |  +---------+  +----------+  +-------+  |
|  +----------+  |  |                                         |
+================+  +=========================================+
```

## Dependency Rule

```
Presentation  -->  Domain  <--  Data
                     ^
                     |
               Shared Services
```

- **Presentation** depends on Domain (use cases, entities)
- **Data** implements Domain interfaces (repository contracts)
- **Domain** has zero dependencies on other layers
- **Shared Services** provide cross-cutting infrastructure

## Feature Structure

Each feature module follows a consistent internal structure:

```
lib/features/{feature_name}/
├── data/
│   ├── models/              # Data transfer objects
│   ├── repositories/        # Repository implementations
│   └── sources/             # Local/remote data sources
├── domain/
│   ├── entities/            # Business objects
│   ├── repositories/        # Repository interfaces
│   └── usecases/            # Single-responsibility use cases
└── presentation/
    ├── providers/           # Riverpod providers
    ├── screens/             # Full-screen pages
    └── widgets/             # Feature-specific widgets
```

## Data Flow

### Read Operation
```
Widget -> Provider -> UseCase -> Repository (interface)
                                      |
                                Repository (impl) -> DataSource -> Drift DB
```

### Write Operation
```
Widget -> Provider -> UseCase -> Repository (interface)
                                      |
                                Repository (impl) -> DataSource -> Drift DB
                                                                      |
                                                            SQLCipher encrypted
```

## Gemma 4 AI Integration

AI is accessed exclusively through the `GemmaService` in `lib/shared/ai/`. Direct access from widgets or screens is prohibited.

### Call Chain
```
Widget -> Provider -> UseCase -> GemmaService -> flutter_gemma
```

### Constraints
- **Prompt limit:** 2000 tokens max
- **Response limit:** 500 tokens max
- **Lazy initialization:** Model loads on first AI feature use, not at app startup
- **Error handling:** Every call wrapped in try/catch with offline fallback
- **Scope:** AI writes only to the Today module. Other modules do not receive AI-generated content.

## State Management

Riverpod manages all application state. Provider types used:

| Type | Usage |
|------|-------|
| `Provider` | Computed/derived values |
| `StateNotifierProvider` | Complex mutable state |
| `FutureProvider` | Async data fetching |
| `StreamProvider` | Real-time data streams |

All dependency wiring lives in `lib/core/di/`.

## Database

- **Drift ORM** with SQLCipher encryption
- All timestamps stored as UTC
- Soft delete pattern (isDeleted flag) for all records
- Raw metric data is never deleted
- Schema changes require explicit migrations
- Frequently queried fields are indexed

## Navigation

Bottom navigation bar with 5 tabs:

```
Home  |  Today  |  Journal  |  Analytics  |  Settings
```

Detail views and configuration use bottom sheets.
