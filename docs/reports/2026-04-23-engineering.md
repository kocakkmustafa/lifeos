# LifeOS Engineering — 2026-04-23

| Field | Value |
|---|---|
| Run start | 2026-04-22T21:02:30Z |
| Git HEAD | dd5efc7 |
| Branch | develop |
| WARN (dirty tree) | 1 |
| Mode | READ-ONLY (WARN=1) |
| Audit coverage | Backend · Frontend · Database · DevOps |

---

## Executive Summary

| Audit | Status | Critical | Recommendations |
|---|---|---|---|
| 🔧 Backend | 🟡 | 0 | Add Gemini retry/backoff + Sentry/Crashlytics wiring |
| 🎨 Frontend | 🔴 | 2 | Replace hardcoded `Color(0x...)` with Theme tokens; raise a11y `Semantics` coverage |
| 🗄️ Database | 🔴 | 3 | Consolidate 3 `app_database.dart` copies; resume Supabase migrations (>70 days stale); add `created_at/updated_at/FK` to schema |
| ⚙️ DevOps | 🟡 | 1 | Add `workflow_dispatch` + nightly schedule; author `ios/ExportOptions.plist` before iOS release |

**Overall Engineering Health:** 🔴
**PRs Opened:** 0 (WARN=1 → read-only)
**Next Priority:** Database (schema drift + duplication is the highest-risk item)

> Run environment note: `gh` CLI is not installed on the host, so CI-run history (`gh run list`), secret count (`gh secret list`), and PR automation were skipped. Findings use static repo evidence only.

---

## 🔧 1. Backend Engineering

**Status:** 🟡 Yellow

**Findings**

- Service layer is 30 files / ~4,875 LOC. Four files exceed the 400-LOC "god object" threshold: `category_providers.dart` (638), `sync_service.dart` (499), `weekly_digest_service.dart` (475), `gemini_service.dart` (412). None are >1,000 LOC yet, but `category_providers.dart` keeps creeping up.
- `lib/core/services/supabase_service.dart` is a 45-line stub with 4 try/catch blocks — it is effectively a thin passthrough; real Supabase logic lives in `sync_service.dart` and the repositories. Consider renaming or removing the stub to avoid confusion.
- `gemini_service.dart` has a 30-second `TimeoutException` guard on all four endpoints, but **no 429 / rate-limit handling, no retry, no exponential backoff**. Non-200 responses are either thrown or silently return `null` / a fallback string.
- No `connectivity_plus` usage found anywhere in `lib/` → the app has no explicit offline-mode detection at the service layer. The offline story is carried entirely by Hive/Drift reads + `sync_service` + `conflict_resolver` (593 LOC, monolithic).
- Error architecture is thin: only one domain error (`AiServiceException`) in `lib/core/errors/`. `lib/core/error/error_handler.dart` still contains the TODO comment `"In a real app, we would log this to a service like Sentry or Firebase Crashlytics"` — external error reporting is **not wired**.

**Critical:** none (no prod-blocking regressions this run)

**Recommendation (next week):** Wire Sentry (or Firebase Crashlytics) into `ErrorHandler.handle` behind a feature flag, and add an exponential-backoff wrapper for 429/5xx on Gemini calls — the two changes together close the biggest gaps with <1 day of work.

---

## 🎨 2. Frontend Engineering

**Status:** 🔴 Red

**Findings**

- Feature surface: 548 `.dart` files under `lib/features/`. Widget mix is healthy — 39 `StatefulWidget` vs 157 `StatelessWidget` (~20% stateful) and **177 `ConsumerWidget / ConsumerStatefulWidget`** → Riverpod coverage is strong.
- **🔴 Autodispose is effectively unused.** Only 2 matches for `autoDispose` across the whole `lib/` tree. Any provider that holds Gemini responses, Supabase streams, or nav-scoped state is leaking memory until app restart. Expect subtle memory growth on long sessions.
- **🔴 Accessibility coverage is well below threshold.** `Semantics(` appears only 2 times and `semanticLabel / semanticsLabel` only 6 times across the entire `lib/` tree (target ≥50). The app is not screen-reader ready.
- **Hardcoded `Color(0x...)` = 489 occurrences** vs `Theme.of(context)` = 53. That's a ~9:1 ratio of hardcoded to themed colors → dark-mode and brand-token drift are essentially guaranteed. `brand-guidelines`/`theme-factory` sweep is overdue.
- ListView usage: 34 `ListView.builder/.separated` (lazy) vs 54 non-builder `ListView(` calls. Several non-builder lists are likely rendering static option lists (acceptable), but a sampling pass is worth it — long non-builder lists in scroll views will jank on low-end Androids.
- Assets are fine: `assets/` is 40 KB total (well under the 10 MB warn threshold). `assets/brand/` is only a README, so branding is still code-based (via `Color(0x…)`) — reinforcing the theming finding.

**Critical**
- `autoDispose` absent → provider leak risk.
- `Semantics` < 20 → a11y failure for screen readers.

**Recommendation (next week):** Open a focused PR that (a) audits the top 5 most-used providers and adds `.autoDispose`, (b) introduces `AppColors` / `ThemeExtension` tokens and codemods the 50 highest-usage `Color(0x…)` sites, and (c) adds `Semantics` wrappers to the 10 primary CTAs (bottom nav, FAB, primary buttons, charts).

---

## 🗄️ 3. Database & Data Engineering

**Status:** 🔴 Red

**Findings**

- **🔴 Three parallel `app_database.dart` trees** exist: `lib/core/database/app_database.dart`, `lib/data/database/app_database.dart`, and `lib/data/db/app_database.dart`. Each has its own generated `.g.dart`. This is a major schema-duplication / drift risk — migrations applied to one tree won't reflect in the others, and the `build_runner` output will differ between them. Must consolidate.
- 56 `@DataClassName` annotations across 10 `tables/*.dart` files (core + data duplicates) → table model count reasonable, but spread across both `lib/core/database/tables/` and `lib/data/database/tables/` with overlapping names (`finance_tables.dart`, etc.). Confirm this is not defining the same table twice.
- `app_database.g.dart` last modified **2026-04-02** — 21 days ago. Not yet critical, but any new table changes since then are not reflected in generated code. Run `dart run build_runner build --delete-conflicting-outputs` after consolidation.
- SQLCipher encryption is properly wired: `db_factory.dart` + `encrypted_db_migrator.dart` apply `PRAGMA key = '${escapeSqlCipherKey(encryptionKey)}'`; the key is fetched through `encryption_key_manager.dart` which uses `flutter_secure_storage`. No hardcoded keys found. ✅
- **🔴 Supabase migration drift:** only 2 migration files total, both dated 2026-02-12 or earlier — **>70 days since the last migration** despite active feature work. Either migrations are being applied out-of-band (risk: untracked schema changes) or the project has shipped schema-less features.
- **🔴 Data-integrity gaps in migrations:** 0 `REFERENCES` (no foreign keys), 0 `deleted_at` (no soft-delete), 0 `created_at` / `updated_at` columns. Only 4 `CREATE INDEX` and 12 `CREATE POLICY` across both files. Indexing on `user_id / created_at / status` is not enforced at schema level.

**Critical**
- 3 duplicated `app_database.dart` trees.
- Migration drift >70 days.
- Zero FK / audit / soft-delete columns in migrations.

**Recommendation (next week):** Block the dup — pick `lib/core/database/` as canonical, delete `lib/data/database/` and `lib/data/db/` copies, regen `.g.dart`, and land a migration `20260423_add_audit_columns.sql` that adds `created_at timestamptz default now()`, `updated_at timestamptz`, `deleted_at timestamptz`, + `REFERENCES` + covering indexes to the top-5 user-scoped tables.

---

## ⚙️ 4. DevOps & Infra

**Status:** 🟡 Yellow

**Findings**

- Workflows present: `ci.yml` (analyze + test + `flutter build apk` + macOS build) and `architecture.yml` (runs `tool/architecture_check.sh` as PR gate). Both trigger on `push` + `pull_request` only — **no `schedule:` (nightly) and no `workflow_dispatch:` (manual trigger)**. Ops visibility on inactive branches is zero.
- `gh` CLI is not installed on the host, so CI run history, success rate over the last 5 runs, and `gh secret list` could not be queried. Flag for the operator: either install `gh` in the scheduled-task image or expose CI status through a different channel.
- Android release readiness: `android/app/build.gradle.kts` defines `signingConfigs { release { ... } }` with a hard-fail `GradleException` if `android/app/key.properties` is missing. `key.properties` is **not** in the repo (expected — it should live on CI secrets / local dev only). `proguard-rules.pro` exists. ✅ in principle; verify `key.properties` is in GitHub Secrets before release.
- **🟡 iOS release is not fully wired:** `ios/Runner/Runner.entitlements` exists (HealthKit + `group.app.lifeos`), `ios/Podfile.lock` is checked in. **But `ios/ExportOptions.plist` is missing** → any App Store Connect upload via `xcodebuild -exportArchive` will fail. Add this file before the next TestFlight push.
- macOS build step is present in `ci.yml` but is non-blocking / informational; no platform-specific signing config detected.
- `pubspec.yaml`: 145 lines, ~53 dependencies. Same file content as HEAD~1 (no pubspec churn in the last commit).
- `.env.example` declares 4 keys: `GEMINI_API_KEY`, `GEMINI_MODEL`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`. These are passed via `--dart-define` per the example — good, they are not committed to source.
- `build/` directory is 5.0 GB on disk — housekeeping note only; does not affect CI since `build/` is gitignored, but the developer machine will run out of space eventually.

**Critical**
- `ios/ExportOptions.plist` missing → iOS release upload blocked.

**Recommendation (next week):** Add `workflow_dispatch` to both workflows (zero-risk, enables manual reruns), add a `schedule: cron: '0 3 * * *'` nightly run that executes `flutter analyze` + `flutter test` on `develop`, and create `ios/ExportOptions.plist` (App Store method, `DEVELOPMENT_TEAM` from secrets).

---

## Notes

- Run operated in **READ-ONLY** mode (44 uncommitted files on `develop` at start of run). No branches created, no PRs opened.
- `flutter build --analyze-size` is weekly (Sundays); today is Thursday → **SKIP** per spec.
