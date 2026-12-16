# AI gateway: expired request record purge, operator note (LIFE-097)

Audience: the backend operator. Every step below that touches production is an H1 (founder-gated) task; this note only describes the path. Nothing here runs by itself.

## What exists

`public.ai_gateway_purge_expired_requests(p_retention interval, p_max_rows integer default 5000) returns integer`
(migration `20261216200000_ai_gateway_request_purge.sql`, contract test `supabase/tests/ai_gateway_request_purge_contract.sql`).

- Deletes at most `p_max_rows` rows of `ai_gateway_private.requests` with `state = 'succeeded'`, `created_at` older than `p_retention`, and no `terminal_receipts` or `manual_reviews` row. Oldest first. Returns how many were deleted.
- Never deletes `pending` or `uncertain` rows (held money, review queue, quarantine, same-text retry block, reconciliation). Never changes `totals`.
- `p_retention` has no default and must be at least 8 days (trial window 7 days + 1 day margin); `p_max_rows` must be 1..50000. Anything else fails with SQLSTATE 22023.
- Only `service_role` can execute it; `anon` and `authenticated` (app users) get 42501.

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
