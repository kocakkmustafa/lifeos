-- LIFEOS-P0-05 — actually run the re-drive.
--
-- 20260820130000 added redrive_failed_subscription_writes(). A recovery
-- function nobody calls recovers nothing, and it would repeat the exact defect
-- the P0-05 review found one level up: isEntitlementVerified existed, was
-- correct, and had zero production consumers, so it asserted a property the
-- app did not have. A dead-letter queue with no drain is the same shape.
--
-- pg_cron rather than an edge-function scheduler: the work is a SQL function
-- and nothing outside the database needs to be reachable — no service-role key
-- in a scheduler config, no HTTP hop that can itself fail, and no second
-- credential to rotate.
--
-- Every five minutes. The store's own retry is measured in minutes, so this
-- deliberately runs at a comparable cadence: the failures it exists for are
-- transient (a database blip during a renewal storm) and recovering them
-- inside the store's own window means most subscribers never notice. The queue
-- is empty almost always and the partial index makes an empty pass cheap.
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    -- Local stacks and CI images without pg_cron must still apply the whole
    -- migration chain, so this degrades to a notice rather than failing the
    -- reset. The function is unaffected and stays callable by hand.
    raise notice 'pg_cron unavailable; webhook re-drive NOT scheduled. Schedule it wherever this database actually runs.';
    return;
  end if;

  create extension if not exists pg_cron;

  -- Unschedule first so re-applying the chain does not stack duplicate jobs.
  if exists (select 1 from cron.job where jobname = 'redrive-failed-subscription-writes') then
    perform cron.unschedule('redrive-failed-subscription-writes');
  end if;

  perform cron.schedule(
    'redrive-failed-subscription-writes',
    '*/5 * * * *',
    $job$select public.redrive_failed_subscription_writes();$job$
  );
end
$$;

-- A backlog that is being retried forever is invisible in the same way the
-- unattributed purchases were: nothing counts it. One query, next to
-- v_unattributed_purchases, so the two questions an operator has after a bad
-- day ("who paid and got nothing" / "what never landed") are both one lookup.
create or replace view public.v_webhook_dead_letters as
  select store,
         event_id,
         user_id,
         original_transaction_id,
         notification_type,
         redrive_attempts,
         redrive_last_error,
         redrive_last_at,
         received_at
    from public.webhook_events
   where outcome = 'dead_letter'
      or (outcome = 'error' and redrive_payload is not null);

comment on view public.v_webhook_dead_letters is
  'Store events that failed to write and have either been given up on (dead_letter) or are still queued for re-drive. Expected to be empty; a non-empty result is an incident, not a bug in this view.';

alter view public.v_webhook_dead_letters set (security_invoker = true);

-- Same revoke v_unattributed_purchases carries, and for the same reason: a
-- newly created object inherits privileges anon must not hold, and RLS cannot
-- restrain TRUNCATE/REFERENCES/TRIGGER because they are table-level. The RLS
-- contract caught this view the moment it was added, which is what that
-- contract is for.
revoke all on public.v_webhook_dead_letters from anon, authenticated;
