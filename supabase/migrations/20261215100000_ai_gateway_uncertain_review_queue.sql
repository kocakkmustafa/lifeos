-- LIFE-010: operator review queue for uncertain AI gateway requests.
-- Additive only: two new read-only functions, no table or existing function changes.
--
-- Queue = ai_gateway_private.requests rows with state='uncertain' that have neither
-- terminal_verified_at (reconcile) nor quarantined_at (quarantine): exactly the rows
-- that still block admission (same predicate as ai_gateway_review_status and the
-- requests_pending index). Oldest first.
--
-- Columns: identifiers and money only. No prompt, text, response or digest column.
-- user_id and lease are returned because ai_gateway_reconcile / ai_gateway_quarantine
-- need (p_user, p_request, p_lease); they are identifiers, not personal content.
-- model comes from the policy snapshot taken at admission (billing_snapshot).
--
-- admission_stopped lives on the singleton totals row and can be true while the queue
-- is empty, so it is a separate function. It is never cleared automatically.

create function public.ai_gateway_uncertain_review_queue()
returns table(
  user_id uuid,
  request_id uuid,
  lease uuid,
  task text,
  model text,
  reserved_nano_usd bigint,
  cost_nano_usd bigint,
  created_at timestamptz,
  age_seconds bigint
)
language sql stable security invoker set search_path = '' as $$
  select r.user_id, r.request_id, r.lease, r.task,
         r.billing_snapshot ->> 'model',
         r.reserved_nano_usd, r.cost_nano_usd, r.created_at,
         floor(extract(epoch from (clock_timestamp() - r.created_at)))::bigint
    from ai_gateway_private.requests r
   where r.state = 'uncertain'
     and r.terminal_verified_at is null
     and r.quarantined_at is null
   order by r.created_at, r.request_id;
$$;

create function public.ai_gateway_admission_stopped()
returns boolean
language sql stable security invoker set search_path = '' as $$
  select coalesce((select t.admission_stopped from ai_gateway_private.totals t where t.singleton), false);
$$;

comment on function public.ai_gateway_uncertain_review_queue() is
  'LIFE-010: service_role only. Uncertain, not yet reconciled or quarantined requests. Ids, task, model, money, age. No prompt/text/response.';
comment on function public.ai_gateway_admission_stopped() is
  'LIFE-010: service_role only. totals.admission_stopped; cleared only by manual review, never automatically.';

revoke all on function public.ai_gateway_uncertain_review_queue() from public, anon, authenticated;
revoke all on function public.ai_gateway_admission_stopped() from public, anon, authenticated;
grant execute on function public.ai_gateway_uncertain_review_queue() to service_role;
grant execute on function public.ai_gateway_admission_stopped() to service_role;
