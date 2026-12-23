# AI gateway: expired request record purge, operator note (LIFE-097, L2-140)

Audience: the backend operator. Every step below that touches production is an H1 (founder-gated) task; this note only describes the path. The migration `20261223170000` schedules the hourly job, so applying it is that step.

## What exists

`public.ai_gateway_purge_expired_requests(p_retention interval, p_max_rows integer default 5000) returns integer`
(migrations `20261216200000_ai_gateway_request_purge.sql` and `20261223170000_server_record_retention.sql`, contract tests `supabase/tests/ai_gateway_request_purge_contract.sql` and `supabase/tests/server_record_retention_contract.sql`).

- Deletes at most `p_max_rows` rows of `ai_gateway_private.requests` with `created_at` older than `p_retention` that are no longer open: `succeeded`, `released`, and `uncertain` once closed (`closed_at`), matched with a provider receipt (`terminal_verified_at`) or reviewed (`quarantined_at`). Their `terminal_receipts` and `manual_reviews` rows go with them. Oldest first. Returns how many were deleted.
- Never deletes an open row: `pending`, or `uncertain` without any of the three time stamps. Open rows are due ten minutes after admission and are closed by the next five-minute run or the next admission (`20261223120000`). The condition is read again under the row lock. Never changes `totals`.
- `p_retention` has no default and must be at least 8 days (trial window 7 days + 1 day margin); `p_max_rows` must be 1..50000. Anything else fails with SQLSTATE 22023.
- The 8-day floor is checked twice: on the interval itself and on the real calendar cutoff (an interval like `-1 year 368 days` compares as 8 days but would cut only 2-3 days back; it is refused).
- Only `service_role` can execute it; `anon` and `authenticated` (app users) get 42501.
- The period is 12 months. The hourly job `purge-expired-server-records` calls it with `public.server_record_period('ai_requests')`; all kinds of server records: `docs/RECORD_RETENTION.md`.

## What a purge changes besides the rows

- The daily and monthly budget does not change: `spend_days` keeps what the deleted rows cost (L2-113).
- `ai_gateway_private.v_request_counters_by_plan` sums `requests` rows over all time. After a purge its request counts and reserved/cost sums drop, while `totals.spent_nano_usd` stays. That is expected, not a money mismatch: do not reconcile "spent = sum of rows" after a purge. If a per-plan usage history is wanted, save that view's output before each purge.
- Idempotency of a purged `request_id` ends with its row: if the same id arrived again after the retention, `reserve` would treat it as a new request (and a late `settle` for it returns false). The app makes a new UUID per call and never retries automatically, so this only matters for a replay older than the retention.
- The 8-day floor assumes the trial window is at most 168 hours (the `policy.trial_hours` check). If that check is ever widened, raise the floor in the same migration.
- There is no index on `created_at` alone; each batch scans the table. Fine at today's size; if a batch hits a statement timeout, use a smaller `p_max_rows` (a timed-out batch rolls back, nothing is half deleted).

## Order

1. Before the first run: take a backup of `ai_gateway_private.requests` and try a restore (K6 condition of LIFE-097).
2. Dry count, nothing kept: `begin;`, run the file `20261223170000_server_record_retention.sql`, `select * from public.server_records_overdue(interval '0');`, `rollback;` (the schedule rolls back with it). Each kind counts the rows the job will remove; the kinds with a dot count the rows that go with them: `ai_requests.receipts` and `ai_requests.reviews` (the receipt and review rows of the due AI requests), `mcp_tokens.access_log` and `mcp_tokens.snapshots` (the log rows and snapshots of the due tokens). Only the `mcp_tokens` ones can count a row twice: every `mcp_tokens.snapshots` row is also in `mcp_snapshots`, and a log row older than 90 days is in both `mcp_tokens.access_log` and `mcp_access_log`. `cron_run_details` counts the old runs of pg_cron's own run log the job will remove (never the newest or newest successful run of a job).
3. Apply `20261223170000_server_record_retention.sql`. It schedules the job (minute 41 of every hour); the first run takes what is due, 5,000 rows of each kind per hour.
4. Run it once by hand as `service_role` and read the answer; `server_records_overdue(interval '0')` must then show only what the next runs will take.

## Rollback

`supabase/rollbacks/20261223170000_server_record_retention.sql` stops the job and brings back the purge of `20261216200000` (succeeded rows only, never scheduled). Dropping the function (`drop function public.ai_gateway_purge_expired_requests(interval, integer);`) removes the capability; deleted rows come back only from the backup of step 1.
