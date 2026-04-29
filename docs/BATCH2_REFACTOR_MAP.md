# Batch #2 — Import boundary refactor map

## Rule
No file under `presentation/` may import: `data/`, `core/database/`, `*_impl`.
All repository wiring lives in `lib/app/di/`. Presentation depends only on domain, application, view models, and types exposed via `app/di` (re-exports).

## Replacement strategy
- **Repositories:** Provided by providers in `app/di`. Presentation uses `ref.watch(xxxProvider)`; types re-exported from `app/di` so presentation never imports `data/`.
- **Models/DTOs:** Re-exported from `app/di/exports/` so presentation imports `app/di` instead of `data/`.

## File → replacement

| File | Current import | Replacement |
|------|----------------|-------------|
| **Onboarding (4)** | data/models/models.dart | app/di/exports/onboarding_models.dart |
| **Today presentation (9)** | features/today/data/models (daily_entry, plan_models) | app/di/exports/today_models.dart |
| **Lifecenter** | data/models/lifecenter_models | app/di/exports/lifecenter_models.dart |
| **Health presentation (8)** | data/models (health_timeseries, *_model) | app/di/exports/health_models.dart |
| **Finance** | data/models/finance_models | app/di/exports/finance_models.dart |
| **Education providers** | data/repositories/education_* | app/di/education_providers.dart (providers + type re-exports) |
| **Education sheets/screens (4)** | data/models (education_plan, task_entity, tracker, daily_task_progress) | app/di/exports/education_models.dart |

## Composition root (app/di) — implemented
- repository_providers.dart — DB + read/write repo impls (canonical wiring).
- onboarding_providers.dart, dashboard_providers.dart, settings_providers.dart — app services.
- education_providers.dart — Education repo instances + re-exports (including EducationTaskEntityRepository).
- exports/ — Re-exports of data models: onboarding_models, today_models, lifecenter_models, health_models, finance_models, education_models.

application/providers/* now re-export from app/di so existing imports remain valid.
