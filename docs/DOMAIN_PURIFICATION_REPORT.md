# Domain Purification — Refactor Report

## Summary

Partial domain purification was implemented. No behavior or DB schema changes were made. The following was completed; remaining work is listed at the end.

---

## A) Audit (completed)

Illegal imports in `lib/domain` and `lib/features/*/domain` were identified:

- **Root domain**: `data/models`, `data/dao`, `data/db`, `core/database`, `drift`, `data/alignment` (concrete repo).
- **Feature domain**: `data/repositories`, `data/models`, `*_impl`, `data/database`, `data/db`.

---

## B/C) Domain models and mapping (partial)

### New domain models

- **`lib/domain/models/core_models.dart`**
  - `UserProfileDto` — immutable read DTO (id, createdAt, updatedAt, deletedAt, name, age, gender, heightCm, weightKg).
  - `AppSettingDto` — immutable read DTO (themeMode, reduceMotion, onboardingCompleted, id).

### Repository interface change

- **`lib/domain/repositories/read/core_read_repository.dart`**
  - Now uses `../../models/core_models.dart` (no `data/`).
  - `getUserProfile(String id)` → `Future<UserProfileDto?>`.
  - `getAppSettings()` → `Future<AppSettingDto?>`.

### Data mappers added

- **`lib/data/mappers/core_mappers.dart`**
  - `UserProfileMapping`: `UserProfile` (Drift) → `UserProfileDto`.
  - `AppSettingMapping`: `AppSetting` (Drift) → `AppSettingDto`.

- **`lib/data/repositories/read/core_read_repository_impl.dart`**
  - Imports domain DTOs and mappers; maps Drift rows to domain DTOs before returning.

---

## D/E) Domain services and aggregators (partial)

### Alignment (purified)

- **Domain**
  - **`lib/domain/alignment/repositories/alignment_repository.dart`** (new): abstract `AlignmentRepository` with `fetchDaySnapshot(String)` and `upsertAlignmentDay(String, ComputedAlignmentDay)` (no Drift types).
  - **`lib/domain/alignment/entities/alignment_reason.dart`**: removed `drift` and `data/database` imports; removed `toCompanion` (mapping moved to data).
  - **`lib/domain/alignment/services/alignment_orchestrator.dart`**: now depends only on `domain/alignment/repositories/alignment_repository.dart`; calls `upsertAlignmentDay(date, computedDay)`.

- **Data**
  - **`lib/data/alignment/alignment_repository_impl.dart`** (new): implements domain `AlignmentRepository`; uses DB and `alignment_mapper`.
  - **`lib/data/alignment/alignment_mapper.dart`** (new): maps `ComputedAlignmentDay` → `AlignmentDaysCompanion`.
  - **`lib/data/alignment/alignment_repository.dart`** (old): removed (replaced by interface + impl).

- **DI**
  - **`lib/app/di/repository_providers.dart`**: added `alignmentRepositoryProvider` → `AlignmentRepositoryImpl(db)`.

### Daily aggregator (purified)

- **`lib/features/today/domain/aggregators/daily_aggregator.dart`**
  - Removed import of `../../data/repositories/daily_repository_impl.dart`.
  - Uses `ref.read(dailyRepositoryProvider)` from `package:lifeos/app/di/today_providers.dart` in `build()`.
- **`lib/app/di/today_providers.dart`**
  - Added `dailyRepositoryProvider` → `DailyRepositoryImpl()`.

---

## F) Provider cleanup

- Alignment and daily repository wiring live in `lib/app/di` (repository_providers, today_providers).
- No new providers were added outside `lib/app/di` for these.

---

## G) Final verification

### Illegal imports in `lib/domain` (after changes)

- **Removed** (no longer import data/core/database/drift/_impl):
  - `lib/domain/alignment/entities/alignment_reason.dart`
  - `lib/domain/alignment/services/alignment_orchestrator.dart`
  - `lib/domain/repositories/read/core_read_repository.dart`
  - `lib/features/today/domain/aggregators/daily_aggregator.dart` (now uses app/di for repo only; no data/_impl).

- **Still present** (to be done in a follow-up):
  - All other `lib/domain/repositories/read|write/*.dart` (still `import '../../../data/models/models.dart'`).
  - `lib/domain/compute/education/education_compute_service.dart` (features/education/data/models).
  - `lib/domain/today/today_builder.dart` (data/dao, data/db).
  - `lib/domain/services/summary_service.dart`, `finance_*.dart`, `ai_finance_query_service.dart` (data/dao, data/db, drift).
  - `lib/domain/entries/entry_writer.dart` (data/db, drift).
  - `lib/domain/today/providers/today_providers.dart` and `lib/domain/summary/summary_providers.dart`: comment-only; no code imports (false positive in pattern).

### Build

- `flutter analyze lib/domain lib/data/alignment lib/data/mappers lib/data/repositories/read/core_read_repository_impl.dart lib/app/di/repository_providers.dart lib/app/di/today_providers.dart` passes for the changed files.
- Pre-existing analyzer errors remain in other files (e.g. `FinanceComputeService` missing methods in `summary_service` / `finance_dashboard_service`).

### Schema and behavior

- No DB schema changes.
- No intentional behavior changes; alignment and daily flow unchanged; core read API now returns domain DTOs (callers of `getUserProfile`/`getAppSettings` must use the new DTOs; no such callers were found in the codebase).

---

## Remaining work (for full purification)

1. **Repository interfaces**  
   Apply the same pattern as `CoreReadRepository` for:
   - health, education, life, finance, cross_module (read and write).
   - Introduce domain DTOs in `lib/domain/models/` (and/or feature-domain models) and mappers in `lib/data/mappers/`; repository interfaces use only domain types; impls map and stay in data.

2. **Domain services that use DB/DAOs**  
   Either:
   - Move to `lib/application` and keep using DB/DAOs there, or
   - Introduce repository interfaces, implement them in data, and have domain services depend only on those interfaces (wired in app/di).

3. **Feature domain**  
   - Replace `data/` and `*_impl` imports in `lib/features/*/domain` with app/di providers and domain (or app/di) models, and add domain interfaces + data impls where needed.

4. **Final rg**  
   After the above:  
   `rg "import.*data/|import.*core/database|import.*drift|import.*_impl" lib/domain` should return no matches (excluding comment-only files).
