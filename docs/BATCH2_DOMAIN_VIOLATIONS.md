# Batch #2 — Domain layer violations (data / core/database / *_impl / Drift)

Domain must not import: `data/`, `core/database/`, `*_impl`, or any Drift DB class.
Refactor: move DB-dependent logic to data or application; domain uses only pure models and repository interfaces.

---

## lib/domain (root)

| File | Current imports | Action |
|------|-----------------|--------|
| summary/summary_providers.dart | core/database, data/repositories/summary_repository | Move provider wiring to app/di; domain keeps only pure logic. |
| summary/summary_orchestrator.dart | drift, data/database, data/repositories/summary_repository | Move orchestration that touches DB to data or application. |
| summary/services/weekly_summary_calculator.dart | data/database | Move to data or application; domain keeps pure calc or interface. |
| today/providers/today_providers.dart | core/database, data/repositories (onboarding, today_config) | Move provider wiring to app/di. |
| today/services/today_builder_service_v2.dart | drift, data/database, data/repositories | Move to application or data; domain keeps interface/contract. |
| today/today_builder.dart | data/dao, data/db | Move to data or application. |
| today/services/config_integrity_service.dart | drift, data/database | Move to data or application. |
| today/services/completion_evaluators.dart | drift, data/database | Move to data or application. |
| compute/day_closure_service.dart | drift, data/database | Move to data or application. |
| compute/routine_providers.dart | core/database | Move provider wiring to app/di. |
| alignment/services/alignment_orchestrator.dart | data/alignment/alignment_repository | Depend on domain interface; wire impl in app/di. |
| alignment/entities/alignment_reason.dart | drift, data/database | Use domain-only types; remove Drift/DB. |
| services/summary_service.dart | drift, data/db, data/dao | Move to data or application. |
| services/finance_macro_config_service.dart | data/dao | Move to data or application. |
| services/finance_ingestion_service.dart | drift, data/dao, data/db | Move to data or application. |
| services/finance_dashboard_service.dart | data/dao | Move to data or application. |
| services/ai_finance_query_service.dart | data/dao, data/db | Move to data or application. |
| entries/entry_writer.dart | data/db, drift | Move to data or application. |
| repositories/read/*.dart (all) | data/models/models.dart | Interfaces use domain DTOs; data impls map. |
| repositories/write/*.dart (all) | data/models/models.dart | Same: domain interfaces with domain types; data maps. |

---

## lib/features/*/domain

| File | Current imports | Action |
|------|-----------------|--------|
| today/domain/ai_entry_apply_service.dart | data/database | Move to data or application. |
| today/domain/today_controller.dart | core/database | Use repository interface; wire in app/di. |
| today/domain/ai_providers.dart | core/database | Move provider wiring to app/di. |
| today/domain/models/today_builder_models.dart | data/db | Use domain-only types or move to data. |
| today/domain/services/today_compute_service.dart | data/models (daily_entry, plan_models) | Domain DTOs or depend on repo interface. |
| today/domain/providers/health_entry_providers.dart | data/models, data/repositories | Repo from app/di; models via domain DTOs or exports. |
| today/domain/providers/today_viewmodels_provider.dart | data/models | Use domain DTOs or app/di exports. |
| today/domain/providers/plan_providers.dart | data/models | Use domain DTOs or app/di exports. |
| today/domain/aggregators/daily_aggregator.dart | data/repositories/daily_repository_impl | Depend on repository interface; wire in app/di. |
| education/domain/providers/education_dashboard_providers.dart | data/repositories (many) | Use app/di education_providers; no data import. |
| education/domain/providers/education_today_providers.dart | data/models, data/repositories | Repos from app/di; models via domain or exports. |
| education/domain/services/skill_scoring_service.dart | data/models/education_tracker_model | Domain entity or app/di export. |
| education/domain/services/education_sync_service.dart | data/repositories | Use interface; wire in app/di. |
| lifecenter/domain/providers/lifecenter_providers.dart | data/models, data/repositories | Repos from app/di; models from app/di exports. |
| finance/domain/services/finance_compute_service.dart | data/models/finance_models | Domain DTOs or app/di export. |
| finance/domain/providers/finance_today_providers.dart | data/models, data/repositories | Repos from app/di; models from app/di exports. |
| finance/domain/services/summary_service.dart | data/db | Move to data or application. |
| finance/domain/services/ai_access_service.dart | data/db | Move to data or application. |
| health/domain/services/training_analytics_service.dart | data/models/health_timeseries | Domain DTO or app/di export. |
| health/domain/services/nutrition_analytics_service.dart | data/models/health_timeseries | Same. |
| health/domain/services/ai_health_engine.dart | data/models/health_timeseries | Same. |
| health/domain/state/*_management_state.dart (4 files) | data/models (training, routine, nutrition, meds) | Domain state types or app/di exports. |

---

## Implementation order

1. **Provider wiring only** (no DB in domain): summary_providers, today_providers, routine_providers → app/di.
2. **Feature domain providers** that only need repos/models: education_dashboard_providers, education_today_providers, lifecenter_providers, finance_today_providers, health state → use app/di for repos and app/di exports for models.
3. **Domain services that use DB**: move to application or data layer (today_builder_service_v2, config_integrity, completion_evaluators, day_closure, summary_service, finance_*_service, ai_*_service, entry_writer, alignment_orchestrator, summary_orchestrator, weekly_summary_calculator, today_builder, ai_entry_apply, today_controller, ai_providers, etc.).
4. **Repository interfaces**: introduce domain DTOs where interfaces currently use data/models; data impls map.
5. **Aggregators**: daily_aggregator depend on repository interface only; wire impl in app/di.
