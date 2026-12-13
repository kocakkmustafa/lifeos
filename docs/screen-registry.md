# Screen / Route Registry (living inventory)

> **Why this file exists (root cause KN2).** LifeOS has 137 routes but far fewer are
> reachable from the UI. Historically, mock/dead/fake screens hid in the orphan
> surface because every audit re-drew the route map from scratch and sampled
> different places. This registry is the single map every audit and every release
> checks against, so nobody has to re-draw it.
>
> **Release rule:** before shipping, every route is either (a) reachable from the UI,
> (b) a deliberate redirect/alias, (c) a dynamic `:id` route reached via interpolation,
> or (d) explicitly marked orphan-with-a-plan. No route may be silently orphan-unknown.

## How to regenerate

```bash
# 1. all route paths
rg -oN "path: '[^']*'" lib/app/router.dart lib/app/routes/*.dart | sed "s/.*path: '//; s/'.*//" | sort -u
# 2. reachability of a route (nav source outside the route-definition files)
rg -l -g '!lib/app/routes/**' -g '!lib/app/router.dart' -g '!*_test.dart' -e "'/the/route'" lib
# 3. premium gate
rg -n "path: '/the/route'" -A3 lib/app/router.dart lib/app/routes/*.dart | rg "PremiumFeatureGate"
```
The `honesty_check.sh` premium-reachability ratchet (check 5) enforces that the
formerly-orphaned premium/paywall routes keep a nav source.

**Heuristic caveat:** "reachable" = a string-literal nav source exists. Two classes
show `reach=0` but are NOT true orphans: **redirect/alias** routes (they `redirect:`
to a real screen) and **dynamic `:id`** routes (reached via interpolation like
`context.push('/routines/$id')`, which a literal grep can't see). Those are labelled
distinctly below. Only the **`ORPHAN - triage`** rows are genuinely unreachable.

## Summary (2026-07-10)

| Class | Count |
|---|---|
| Total distinct routes | **131** (137 −5 FAZ3.1 −1 /health/vitals redundant) |
| ✓ reachable (UI nav source) | 84 |
| ↪ redirect / alias | 14 |
| ◆ dynamic (`:id` via interpolation) | 11 |
| ⚠ **ORPHAN — needs triage** | **22** (5+1 deleted; /search /trackers /biology /score-detail connected; 2 health stubs pending de-mock) |
| 🔒 premium-gated | 4 (`/monthly`, `/health/analytics`, `/education/analytics`, `/ai-journal` — all reachable as of FAZ 1.4) |

**FAZ 1 changes already applied (2026-07-10):** `/health/connect` was **deleted** (it was
a fake integration screen); `/monthly`, `/weekly`, `/ai-journal`, `/health/analytics`,
`/education/analytics` were made **reachable** (were orphan premium/free — R14); the
Vehicle domain (`/vehicle`) is intentionally **hidden** from Home/Today (feature deferred),
so `/vehicle` reachability is by design lower.

**Orphan triage (FAZ 3) — FINAL decisions (2026-07-10):**
- **✅ Deleted (K2):** `/onboarding/{education,finance,health,life}` + `/medical-disclaimer`
  (dead V2-superseded; disclaimer in onboarding screen 1, flag-gated). `/health/vitals`
  (redundant — `/health/biology` already renders `vitalsProvider`).
- **✅ Connected (R5-verified honest):** `/search` (Home), `/trackers` (Settings),
  `/health/biology` + `/health/score-detail` (health hub), `/health/body-measurements` (health hub —
  **DE-MOCKED**: now a ConsumerWidget reading `bodyMeasurementsProvider` with loading/error/empty/
  data states + widget test locking honest empty vs real render), `/health/bloodwork` (health hub —
  **DE-MOCKED**: added a `getBloodworkEntries()` read to the repo + `bloodworkEntriesProvider`;
  screen resolves each logged `{markerId,value,date}` against the `kBloodMarkers` catalog with status
  dots + ref ranges, add-entry FAB → `/health/bloodwork/entry`; 3 widget tests incl. unknown-marker
  skip). **All health-stub de-mocks now DONE — no reachable-mock health screens remain.**
- **📌 Documented as INTENTIONAL deep-link / low-value tail (belgele):** the remaining ~20 routes
  are *distinct* screens (not redundant, not necessarily stubs) that are deliberately deep-link-only
  — surfacing all of them would clutter the main UI for rarely-used views. Investigated status:
  `/mood` (honest mood-history — **connect-candidate** if a future release wants a mood-trends entry),
  `/categories/archived` (only archived-categories view — connect-candidate from Categories),
  `/archive`→CalendarPage, `/templates`→UniversalTemplateScreen (≠ `/templates/library`), `/persona`
  (user-persona ≠ mentor-persona), `/settings/identity`, `/education/goals`+`/habits`,
  `/life/daily-summary`+`/lifestyle`, `/today/*` quick-entries (redundant with main-domain logging).
  None are dead/redundant *duplicates* → not deleted; left as deep-link surface per design (C4).

## Full route table

| Route | Reachability | Gate |
|---|---|---|
| `/` | redirect/alias | — |
| `/ai-journal` | reachable | — |
| `/analytics` | redirect/alias | — |
| `/archive` | orphan · deep-link (triaged FAZ3) | — |
| `/auth` | reachable | — |
| `/brain/insights` | reachable | — |
| `/brain/settings` | reachable | — |
| `/brain/setup` | reachable | — |
| `/brain/z-report` | reachable | — |
| `/categories` | reachable | — |
| `/categories/:id` | dynamic (:id via interpolation) | — |
| `/categories/archived` | orphan · deep-link (triaged FAZ3) | — |
| `/education` | reachable | — |
| `/education-dashboard` | redirect/alias | — |
| `/education/analytics` | reachable | premium |
| `/education/books` | reachable | — |
| `/education/courses` | reachable | — |
| `/education/goals` | orphan · deep-link (triaged FAZ3) | — |
| `/education/habits` | orphan · deep-link (triaged FAZ3) | — |
| `/education/history` | reachable | — |
| `/education/pomodoro` | reachable | — |
| `/education/quarterly-plan` | redirect/alias | — |
| `/education/routines` | reachable | — |
| `/education/weekly-plan` | reachable | — |
| `/education/weekly-review` | reachable | — |
| `/finance` | reachable | — |
| `/finance-dashboard` | redirect/alias | — |
| `/finance/budget` | reachable | — |
| `/finance/goals` | reachable | — |
| `/finance/portfolio` | reachable | — |
| `/finance/quick-entry` | reachable | — |
| `/finance/subscriptions` | reachable | — |
| `/health` | redirect/alias | — |
| `/health-dashboard` | redirect/alias | — |
| `/health/analytics` | reachable | premium |
| `/health/biology` | reachable (health hub, FAZ3) | — |
| `/health/bloodwork` | ✅ connected (health hub) · de-mocked + widget-tested | — |
| `/health/bloodwork/entry` | ✅ reachable (bloodwork FAB) + marker_detail | — |
| `/health/bloodwork/marker/:id` | dynamic (:id via interpolation) | — |
| `/health/bloodwork/panel/:id` | dynamic (:id via interpolation) | — |
| `/health/body-measurements` | ✅ connected (health hub) · de-mocked + widget-tested | — |
| `/health/medications` | reachable | — |
| `/health/meds/manage` | reachable | — |
| `/health/nutrition` | reachable | — |
| `/health/nutrition/manage` | reachable | — |
| `/health/pss10` | reachable | — |
| `/health/recovery` | reachable (LIFE-212 ile kaldırıldı, 2026-12-13) | — |
| `/health/routines/manage` | reachable | — |
| `/health/score-detail` | reachable (health hub, FAZ3) | — |
| `/health/stress-analytics` | reachable | — |
| `/health/timeline` | reachable | — |
| `/health/training/manage` | reachable | — |
| `/health/workout` | reachable | — |
| `/home` | redirect/alias | — |
| `/insights/cross-domain` | reachable | — |
| `/journal` | redirect/alias | — |
| `/legal/privacy` | reachable | — |
| `/legal/terms` | reachable | — |
| `/life` | redirect/alias | — |
| `/life-center` | redirect/alias | — |
| `/life-dashboard` | reachable | — |
| `/life/breathing` | reachable | — |
| `/life/character` | reachable | — |
| `/life/daily-summary` | orphan · deep-link (triaged FAZ3) | — |
| `/life/freedom` | reachable | — |
| `/life/goals/new` | reachable | — |
| `/life/gratitude` | reachable | — |
| `/life/habits` | reachable | — |
| `/life/journal` | redirect/alias | — |
| `/life/lifestyle` | orphan · deep-link (triaged FAZ3) | — |
| `/life/lifestyle-journal` | reachable | — |
| `/life/meditation` | reachable | — |
| `/life/project` | reachable | — |
| `/life/quarterly-plan` | reachable | — |
| `/life/vision` | reachable | — |
| `/log/edit` | reachable | — |
| `/monthly` | reachable | premium |
| `/mood` | orphan · deep-link (triaged FAZ3) | — |
| `/onboarding` | reachable | — |
| `/paywall` | reachable | — |
| `/persona` | orphan · deep-link (triaged FAZ3) (LIFE-212 ile kaldırıldı, 2026-12-13) | — |
| `/programs` | reachable | — |
| `/programs/:id` | dynamic (:id via interpolation) | — |
| `/quick-add` | reachable | — |
| `/recommend` | reachable | — |
| `/reset-password` | reachable | — |
| `/routines` | reachable | — |
| `/routines/:id` | dynamic (:id via interpolation) | — |
| `/routines/:id/edit` | dynamic (:id via interpolation) | — |
| `/routines/insights` | reachable | — |
| `/routines/new` | reachable | — |
| `/routines/templates` | redirect/alias | — |
| `/search` | reachable (Home top-bar, FAZ3) | — |
| `/settings` | reachable | — |
| `/settings/ai-memory` | reachable | — |
| `/settings/archive-center` | reachable | — |
| `/settings/backup` | reachable | — |
| `/settings/diagnostics` | reachable | — |
| `/settings/export` | reachable | — |
| `/settings/finance-rules` | reachable | — |
| `/settings/health-logs` | reachable | — |
| `/settings/household` | reachable | — |
| `/settings/identity` | orphan · deep-link (triaged FAZ3) | — |
| `/settings/mentor-persona` | reachable | — |
| `/settings/privacy` | reachable | — |
| `/settings/profile` | reachable | — |
| `/templates` | orphan · deep-link (triaged FAZ3) | — |
| `/templates/library` | reachable | — |
| `/templates/library/:domain` | dynamic (:id via interpolation) | — |
| `/templates/play/:id` | dynamic (:id via interpolation) | — |
| `/templates/preview/:id` | dynamic (:id via interpolation) | — |
| `/today` | redirect/alias | — |
| `/today/education/task/:id` | dynamic (:id via interpolation) (LIFE-212 ile kaldırıldı, 2026-12-13) | — |
| `/today/finance/expense` | orphan · deep-link (triaged FAZ3) | — |
| `/today/finance/income` | orphan · deep-link (triaged FAZ3) | — |
| `/today/finance/savings` | orphan · deep-link (triaged FAZ3) | — |
| `/today/health/diet` | reachable | — |
| `/today/health/hydration` | reachable (Sağlık ana ekranı, LIFE-148) | — |
| `/today/health/meds` | orphan · deep-link (triaged FAZ3) (LIFE-212 ile kaldırıldı, 2026-12-13) | — |
| `/today/health/program/cardio` | reachable | — |
| `/today/health/program/stretch` | orphan · deep-link (triaged FAZ3) (LIFE-212 ile kaldırıldı, 2026-12-13) | — |
| `/today/health/program/workout` | reachable | — |
| `/today/health/sleep` | reachable | — |
| `/today/health/stress` | reachable (LIFE-212 ile kaldırıldı, 2026-12-13) | — |
| `/today/lifecenter` | orphan · deep-link (triaged FAZ3) | — |
| `/today/mood` | orphan · deep-link (triaged FAZ3) | — |
| `/trackers` | reachable (Settings, FAZ3) | — |
| `/trackers/:id` | dynamic (:id via interpolation) | — |
| `/vehicle` | reachable | — |
| `/weekly` | reachable | premium |
| `/z-raporu` | orphan · deep-link (triaged FAZ3) | — |
