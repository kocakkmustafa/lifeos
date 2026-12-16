-- LIFE-192: store webhook ledger (public.webhook_events) behind four narrow
-- SECURITY DEFINER RPCs instead of table DML held by the service_role key.
--
-- Veri degistirmez; canliya H1: once goc, sonra islevler. (This migration only
-- creates functions and grants EXECUTE; it changes no row and no table
-- privilege. Apply the migration first, then deploy the Edge Functions. If the
-- functions are still the old version the old table-DML path keeps working.
-- Revoking the table grants is a later, separately verified slice.)
--
-- Security shape (same as delete_account_cleanup_step, #545):
--   * Definer: body runs as the migration role; every name is schema-qualified,
--     search_path is pinned to the empty string, no dynamic SQL.
--   * Only service_role may call them: EXECUTE is revoked from public, anon and
--     authenticated explicitly (Supabase default ACL would grant it).
--   * p_store is 'apple' or 'google'; anything else and an empty event id is
--     22023, never a silent no-op.
--   * Bodies are the literal SQL of the former PostgREST calls. Errors are not
--     caught: 23505 (duplicate store+event_id) and 23503 (user_id FK) reach the
--     caller unchanged, so insertLedgerRow and the 23505 branches in
--     apple-asn-v2 / google-rtdn behave as before.
--   * A per-function database role is NOT part of this slice (YENI-50).
-- supabase/functions/_shared/store_webhook_ledger_rpc_test.ts guards the
-- callers against this file.

create function public.webhook_event_insert(p_store text, p_event_id text, p_user_id uuid, p_original_transaction_id text, p_notification_type text, p_outcome text, p_environment text, p_detail jsonb, p_redrive_payload jsonb)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_store not in ('apple', 'google') or coalesce(p_event_id, '') = '' then
    raise exception 'webhook_event_insert: unknown store or empty event id'
      using errcode = '22023';
  end if;

  insert into public.webhook_events (store, event_id, user_id, original_transaction_id, notification_type, outcome, environment, detail, redrive_payload) values (p_store, p_event_id, p_user_id, p_original_transaction_id, p_notification_type, p_outcome, p_environment, p_detail, p_redrive_payload);
end;
$$;

create function public.webhook_event_outcome(p_store text, p_event_id text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_outcome text;
begin
  if p_store not in ('apple', 'google') or coalesce(p_event_id, '') = '' then
    raise exception 'webhook_event_outcome: unknown store or empty event id'
      using errcode = '22023';
  end if;

  select outcome into v_outcome from public.webhook_events where store = p_store and event_id = p_event_id;
  return v_outcome;
end;
$$;

create function public.webhook_event_release(p_store text, p_event_id text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_store not in ('apple', 'google') or coalesce(p_event_id, '') = '' then
    raise exception 'webhook_event_release: unknown store or empty event id'
      using errcode = '22023';
  end if;

  delete from public.webhook_events where store = p_store and event_id = p_event_id;
end;
$$;

create function public.webhook_event_settle(p_store text, p_event_id text, p_outcome text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_store not in ('apple', 'google') or coalesce(p_event_id, '') = '' then
    raise exception 'webhook_event_settle: unknown store or empty event id'
      using errcode = '22023';
  end if;

  update public.webhook_events set outcome = p_outcome where store = p_store and event_id = p_event_id;
end;
$$;

revoke all on function public.webhook_event_insert(text, text, uuid, text, text, text, text, jsonb, jsonb) from public, anon, authenticated;
grant execute on function public.webhook_event_insert(text, text, uuid, text, text, text, text, jsonb, jsonb) to service_role;
revoke all on function public.webhook_event_outcome(text, text) from public, anon, authenticated;
grant execute on function public.webhook_event_outcome(text, text) to service_role;
revoke all on function public.webhook_event_release(text, text) from public, anon, authenticated;
grant execute on function public.webhook_event_release(text, text) to service_role;
revoke all on function public.webhook_event_settle(text, text, text) from public, anon, authenticated;
grant execute on function public.webhook_event_settle(text, text, text) to service_role;
