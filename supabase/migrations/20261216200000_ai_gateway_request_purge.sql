-- LIFE-097: purge of expired AI gateway request records (preparation only).
-- Additive only: one new function and its EXECUTE grant. No table, index,
-- policy or existing function changes; NO data is deleted by this migration.
-- Nothing schedules the function here: wiring it to a scheduler (pg_cron or
-- other) is a separate founder/H1 step, together with the retention period.
--
-- Retention: no written period exists yet (LIFE-080 legal package). The caller
-- MUST pass p_retention; there is no default.
--
-- What may be deleted: rows of ai_gateway_private.requests with
--   state = 'succeeded' and created_at older than p_retention, and with no
--   terminal_receipts / manual_reviews row (those are audit records; deleting
--   the request would cascade into them).
-- What is never deleted: 'pending' (money held in totals) and 'uncertain'
--   (open review queue, quarantine, same-text retry block, reconciliation).
--
-- Floor 8 days: admission counts rows back at most over the trial window
-- (trial_hours <= 168 h = 7 days; daily limit 1 day; rate limit 60 s), plus
-- one day of margin. A shorter retention could reopen a used trial or daily
-- allowance. This floor is a safety bound, not the retention period.
--
-- Batch: at most p_max_rows (1..50000, default 5000) per call, oldest first,
-- FOR UPDATE SKIP LOCKED so a concurrent settle/reserve is never waited on.
-- totals (held/spent money) are never recomputed from rows, so deleting rows
-- does not change the budget counters. The all-time view
-- ai_gateway_private.v_request_counters_by_plan does shrink after a purge (it
-- sums rows); totals stays the source for lifetime spend. See
-- docs/AI_GATEWAY_REQUEST_PURGE.md.

create function public.ai_gateway_purge_expired_requests(
  p_retention interval,
  p_max_rows integer default 5000
) returns integer
language plpgsql security invoker set search_path = '' as $$
declare
  v_cutoff timestamptz;
  v_deleted integer;
begin
  if p_retention is null or p_retention < interval '8 days' then
    raise exception 'retention must be at least 8 days'
      using errcode = '22023';
  end if;
  if p_max_rows is null or p_max_rows < 1 or p_max_rows > 50000 then
    raise exception 'p_max_rows must be between 1 and 50000'
      using errcode = '22023';
  end if;
  v_cutoff := clock_timestamp() - p_retention;
  -- The interval comparison above counts a month as 30 days, while the
  -- subtraction uses calendar months: check the real cutoff as well
  -- (e.g. '-1 year 368 days' compares as 8 days but cuts only ~2 days back).
  if v_cutoff > clock_timestamp() - interval '8 days' then
    raise exception 'retention must be at least 8 days'
      using errcode = '22023';
  end if;

  with victims as (
    select r.user_id, r.request_id
      from ai_gateway_private.requests r
     where r.state = 'succeeded'
       and r.created_at < v_cutoff
       and not exists (select 1 from ai_gateway_private.terminal_receipts t
                        where t.user_id = r.user_id and t.request_id = r.request_id)
       and not exists (select 1 from ai_gateway_private.manual_reviews m
                        where m.user_id = r.user_id and m.request_id = r.request_id)
     order by r.created_at, r.request_id
     limit p_max_rows
     for update of r skip locked
  )
  delete from ai_gateway_private.requests d
   using victims v
   where d.user_id = v.user_id
     and d.request_id = v.request_id
     and d.state = 'succeeded';
  get diagnostics v_deleted = row_count;
  return v_deleted;
end;
$$;

comment on function public.ai_gateway_purge_expired_requests(interval, integer) is
  'LIFE-097: service_role only. Deletes at most p_max_rows succeeded AI request rows older than p_retention (>= 8 days, no default), without receipt/review rows. Returns the count. Not scheduled here.';

revoke all on function public.ai_gateway_purge_expired_requests(interval, integer) from public, anon, authenticated;
grant execute on function public.ai_gateway_purge_expired_requests(interval, integer) to service_role;
