# AI gateway: expired request record purge, operator note (LIFE-097)

Audience: the backend operator. Every step below that touches production is an H1 (founder-gated) task; this note only describes the path. Nothing here runs by itself.

## What exists

`public.ai_gateway_purge_expired_requests(p_retention interval, p_max_rows integer default 5000) returns integer`
(migration `20261216200000_ai_gateway_request_purge.sql`, contract test `supabase/tests/ai_gateway_request_purge_contract.sql`).

- Deletes at most `p_max_rows` rows of `ai_gateway_private.requests` with `state = 'succeeded'`, `created_at` older than `p_retention`, and no `terminal_receipts` or `manual_reviews` row. Oldest first. Returns how many were deleted.
- Does not delete `released` rows either (L2-113: ended before the paid call, no cost; at most 60 per account and day).
- Never deletes `pending` or `uncertain` rows (held money, review queue, quarantine, same-text retry block, reconciliation). Never changes `totals`.
- `p_retention` has no default and must be at least 8 days (trial window 7 days + 1 day margin); `p_max_rows` must be 1..50000. Anything else fails with SQLSTATE 22023.
- The 8-day floor is checked twice: on the interval itself and on the real calendar cutoff (an interval like `-1 year 368 days` compares as 8 days but would cut only 2-3 days back; it is refused).
- Only `service_role` can execute it; `anon` and `authenticated` (app users) get 42501.

## What a purge changes besides the rows

- The daily and monthly budget does not change: `spend_days` keeps what the deleted rows cost (L2-113).
- `ai_gateway_private.v_request_counters_by_plan` sums `requests` rows over all time. After a purge its request counts and reserved/cost sums drop, while `totals.spent_nano_usd` stays. That is expected, not a money mismatch: do not reconcile "spent = sum of rows" after a purge. If a per-plan usage history is wanted, save that view's output before each purge.
- Idempotency of a purged `request_id` ends with its row: if the same id arrived again after the retention, `reserve` would treat it as a new request (and a late `settle` for it returns false). The app makes a new UUID per call and never retries automatically, so this only matters for a replay older than the retention.
- The 8-day floor assumes the trial window is at most 168 hours (the `policy.trial_hours` check). If that check is ever widened, raise the floor in the same migration.
- There is no index on `created_at` alone; each batch scans the table. Fine at today's size; if a batch hits a statement timeout, use a smaller `p_max_rows` (a timed-out batch rolls back, nothing is half deleted).

## Open decision

The retention period is not written anywhere yet (LIFE-080 legal package). It must be decided before the function is scheduled. Do not pick one in code.

## H1 order

1. Apply the migration. On its own it changes nothing: no data is deleted, no job is scheduled.
2. Before the first real purge: take a backup of `ai_gateway_private.requests` and try a restore (K6 condition of LIFE-097); write both record paths in the ticket.
3. Dry count with the chosen retention (read only):
   ```sql
   select count(*) from ai_gateway_private.requests r
    where r.state = 'succeeded' and r.created_at < clock_timestamp() - interval '<retention>'
      and not exists (select 1 from ai_gateway_private.terminal_receipts t where (t.user_id, t.request_id) = (r.user_id, r.request_id))
      and not exists (select 1 from ai_gateway_private.manual_reviews m where (m.user_id, m.request_id) = (r.user_id, r.request_id));
   ```
4. One manual run as `service_role`, repeated until it returns 0; write each count as an info line:
   ```sql
   select public.ai_gateway_purge_expired_requests(interval '<retention>', 5000);
   ```
5. Scheduling (pg_cron or other) is a separate step, decided by the founder together with the retention period. It is not part of this migration.

## Rollback

Dropping the function (`drop function public.ai_gateway_purge_expired_requests(interval, integer);`) removes the capability; deleted rows come back only from the backup taken in step 2.
