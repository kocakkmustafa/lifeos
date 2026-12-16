-- YENI-72: account deletion also removes the deleted user's id from the
-- store-event ledger's stored payloads (forward only).
--
-- What this migration does: it REDEFINES public.delete_account_cleanup_step
-- (LIFE-192, 20261214010000) with one more step, 'webhook-ledger-identity'.
-- Nothing else. Applying it changes no row: there is no update, delete or
-- insert outside the function body (deletion_cleanup_rpc_test.ts fails if one
-- is added). The new step runs only when the delete-account Edge Function
-- calls it for a user being deleted now.
--
-- Why: webhook_events keeps one row per store event (ON DELETE SET NULL on
-- user_id: the refund/chargeback evidence stays). Auth deletion nulls the
-- user_id column, but `redrive_payload` (the subscriptions row the event tried
-- to write) carries the buyer's id as a JSON key, and `detail` may carry it in
-- an error message. The founder's YENI-45 decision: a deleted user's id is
-- removed from purchase records too.
--
-- The step, run before auth deletion while webhook_events.user_id still names
-- the user:
--   1. every occurrence of the id (any case) in `detail` and `redrive_payload`
--      becomes "[deleted-user]" (the id is hex and dashes, so the JSON text
--      stays valid);
--   2. where `redrive_payload` is an object, its `user_id` key becomes JSON
--      null: the same shape YENI-45 writes for a deleted owner, so a pending
--      redrive replays ownerless instead of failing a uuid cast.
-- Rows of other users and rows already detached (user_id NULL, i.e. users
-- deleted before this step existed) are not touched; cleaning those is a
-- separate, irreversible live-data decision waiting for the founder.
--
-- Deploy order (H1): this migration first, then `delete-account`. The new
-- function deployed alone calls an unknown step: every deletion answers 500
-- and keeps the auth user (safe, but deletion is down until the migration).
-- CREATE OR REPLACE keeps the owner and ACL; the revoke/grant below restate
-- them so a later DROP + CREATE cannot silently reopen EXECUTE.

create or replace function public.delete_account_cleanup_step(p_user uuid, p_step text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if p_user is null then
    raise exception 'delete_account_cleanup_step: user is required'
      using errcode = '22023';
  end if;

  case p_step
    -- consumed_by has an auth.users FK without ON DELETE CASCADE: keep the
    -- other household's consumed invitation, only sever this user's link.
    when 'invitation-consumer' then
      update public.household_invitations set consumed_by = null
       where consumed_by = p_user;
    when 'invitation-inviter' then
      delete from public.household_invitations where invited_by = p_user;
    when 'household-membership' then
      delete from public.household_members where user_id = p_user;
    when 'owned-household' then
      delete from public.households where owner_id = p_user;
    when 'tracker-entries' then
      delete from public.tracker_entries where user_id = p_user;
    when 'trackers' then
      delete from public.trackers where user_id = p_user;
    when 'profile' then
      delete from public.user_profiles where user_id = p_user;
    when 'weekly-insights' then
      delete from public.weekly_insights where user_id = p_user;
    when 'ai-memory' then
      delete from public.ai_memory_facts where user_id = p_user;
    when 'subscriptions' then
      delete from public.subscriptions where user_id = p_user;
    when 'device-health-kit' then
      delete from public.device_health_kit where user_id = p_user;
    -- YENI-72: keep the ledger rows, drop the id from their payloads.
    when 'webhook-ledger-identity' then
      update public.webhook_events
         set detail = regexp_replace(detail::text, p_user::text, '[deleted-user]', 'gi')::jsonb,
             redrive_payload = regexp_replace(redrive_payload::text, p_user::text, '[deleted-user]', 'gi')::jsonb
       where user_id = p_user;
      update public.webhook_events
         set redrive_payload = jsonb_set(redrive_payload, '{user_id}', 'null'::jsonb, false)
       where user_id = p_user and jsonb_typeof(redrive_payload) = 'object';
    else
      raise exception 'delete_account_cleanup_step: unknown step'
        using errcode = '22023';
  end case;
end;
$$;

revoke all on function public.delete_account_cleanup_step(uuid, text) from public, anon, authenticated;
grant execute on function public.delete_account_cleanup_step(uuid, text) to service_role;
