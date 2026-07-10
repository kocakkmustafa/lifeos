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
| Total distinct routes | **132** (was 137; 5 deleted FAZ3.1) |
| ✓ reachable (UI nav source) | 84 |
| ↪ redirect / alias | 14 |
| ◆ dynamic (`:id` via interpolation) | 11 |
| ⚠ **ORPHAN — needs triage** | **23** (was 32; 5 del + /search /trackers /biology /score-detail connected; 3 health stubs flagged for de-mock) |
| 🔒 premium-gated | 4 (`/monthly`, `/health/analytics`, `/education/analytics`, `/ai-journal` — all reachable as of FAZ 1.4) |

**FAZ 1 changes already applied (2026-07-10):** `/health/connect` was **deleted** (it was
a fake integration screen); `/monthly`, `/weekly`, `/ai-journal`, `/health/analytics`,
`/education/analytics` were made **reachable** (were orphan premium/free — R14); the
Vehicle domain (`/vehicle`) is intentionally **hidden** from Home/Today (feature deferred),
so `/vehicle` reachability is by design lower.

**Orphan triage (FAZ 3) — the remaining 27 `ORPHAN - triage` routes below fall into:**
- **✅ Delete (K2) — DONE 2026-07-10 (FAZ3.1):** `/onboarding/{education,finance,health,life}` +
  `/medical-disclaimer` deleted (dead V2-superseded; disclaimer lives in onboarding screen 1, flag-gated).
- **Connect:** `/trackers` (hub; 5-item limit lives here — see paywall), `/search`, `/mood`,
  `/archive`, `/today/*` quick-entries (hydration, meds, finance income/expense/savings),
  the `/health/*` detail hubs (bloodwork, vitals, body-measurements, biology, score-detail).
- **Verify/keep:** `/persona`, `/settings/identity`, `/templates*` (may be reached from
  flows not captured by the literal-grep heuristic — verify before acting).

## Full route table

| Route | Reachability | Gate |
|---|---|---|
| `/` | redirect/alias | — |
| `/ai-journal` | reachable | — |
| `/analytics` | redirect/alias | — |
| `/archive` | ORPHAN - triage | — |
| `/auth` | reachable | — |
| `/brain/insights` | reachable | — |
| `/brain/settings` | reachable | — |
| `/brain/setup` | reachable | — |
| `/brain/z-report` | reachable | — |
| `/categories` | reachable | — |
| `/categories/:id` | dynamic (:id via interpolation) | — |
| `/categories/archived` | ORPHAN - triage | — |
| `/education` | reachable | — |
| `/education-dashboard` | redirect/alias | — |
| `/education/analytics` | reachable | premium |
| `/education/books` | reachable | — |
| `/education/courses` | reachable | — |
| `/education/goals` | ORPHAN - triage | — |
| `/education/habits` | ORPHAN - triage | — |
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
| `/health/bloodwork` | ORPHAN - stub (de-mock before connect, R5) | — |
| `/health/bloodwork/entry` | ORPHAN - triage | — |
| `/health/bloodwork/marker/:id` | dynamic (:id via interpolation) | — |
| `/health/bloodwork/panel/:id` | dynamic (:id via interpolation) | — |
| `/health/body-measurements` | ORPHAN - stub (de-mock before connect, R5) | — |
| `/health/medications` | reachable | — |
| `/health/meds/manage` | reachable | — |
| `/health/nutrition` | reachable | — |
| `/health/nutrition/manage` | reachable | — |
| `/health/pss10` | reachable | — |
| `/health/recovery` | reachable | — |
| `/health/routines/manage` | reachable | — |
| `/health/score-detail` | reachable (health hub, FAZ3) | — |
| `/health/stress-analytics` | reachable | — |
| `/health/timeline` | reachable | — |
| `/health/training/manage` | reachable | — |
| `/health/vitals` | ORPHAN - stub (de-mock before connect, R5) | — |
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
| `/life/daily-summary` | ORPHAN - triage | — |
| `/life/freedom` | reachable | — |
| `/life/goals/new` | reachable | — |
| `/life/gratitude` | reachable | — |
| `/life/habits` | reachable | — |
| `/life/journal` | redirect/alias | — |
| `/life/lifestyle` | ORPHAN - triage | — |
| `/life/lifestyle-journal` | reachable | — |
| `/life/meditation` | reachable | — |
| `/life/project` | reachable | — |
| `/life/quarterly-plan` | reachable | — |
| `/life/vision` | reachable | — |
| `/log/edit` | reachable | — |
| `/monthly` | reachable | premium |
| `/mood` | ORPHAN - triage | — |
| `/onboarding` | reachable | — |
| `/paywall` | reachable | — |
| `/persona` | ORPHAN - triage | — |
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
| `/settings/identity` | ORPHAN - triage | — |
| `/settings/mentor-persona` | reachable | — |
| `/settings/privacy` | reachable | — |
| `/settings/profile` | reachable | — |
| `/templates` | ORPHAN - triage | — |
| `/templates/library` | reachable | — |
| `/templates/library/:domain` | dynamic (:id via interpolation) | — |
| `/templates/play/:id` | dynamic (:id via interpolation) | — |
| `/templates/preview/:id` | dynamic (:id via interpolation) | — |
| `/today` | redirect/alias | — |
| `/today/education/task/:id` | dynamic (:id via interpolation) | — |
| `/today/finance/expense` | ORPHAN - triage | — |
| `/today/finance/income` | ORPHAN - triage | — |
| `/today/finance/savings` | ORPHAN - triage | — |
| `/today/health/diet` | reachable | — |
| `/today/health/hydration` | ORPHAN - triage | — |
| `/today/health/meds` | ORPHAN - triage | — |
| `/today/health/program/cardio` | reachable | — |
| `/today/health/program/stretch` | ORPHAN - triage | — |
| `/today/health/program/workout` | reachable | — |
| `/today/health/sleep` | reachable | — |
| `/today/health/stress` | reachable | — |
| `/today/lifecenter` | ORPHAN - triage | — |
| `/today/mood` | ORPHAN - triage | — |
| `/trackers` | reachable (Settings, FAZ3) | — |
| `/trackers/:id` | dynamic (:id via interpolation) | — |
| `/vehicle` | reachable | — |
| `/weekly` | reachable | premium |
| `/z-raporu` | ORPHAN - triage | — |
