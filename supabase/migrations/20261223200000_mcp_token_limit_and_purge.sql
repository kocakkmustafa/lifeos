-- L2-006: bound what one account can store through external access.
--
-- An account may hold five open tokens at a time. Two things were not bounded:
-- how many tokens it creates over time (every row stays), and the sealed copy
-- (up to 2 MB) of a token that ran out while its owner never asked again.
--
-- From here on:
--   * at most 100 new tokens per account in 24 hours, whatever became of them
--     (a token lasts 15 minutes; same error as the limit of five,
--     too_many_tokens). A trigger on the table
--     holds it, so it covers every function that writes a token, now and later;
--   * an hourly job removes the sealed copy of every token that can no longer
--     be used, and a token row with its access log 90 days after it ended and
--     after its last logged call. The log shows the owner less than 90 days,
--     so nothing visible is lost.
-- Tokens in use are not touched. No function signature or right changes.
-- Way back: supabase/rollbacks/20261223200000_mcp_token_limit_and_purge.sql.

create function mcp_private.limit_new_tokens()
returns trigger language plpgsql security invoker set search_path = '' as $$
begin
  -- The same lock as the writing functions take: parallel writes of one account
  -- are counted one after the other.
  perform ai_gateway_private.consent_lock(new.user_id);
  if (select count(*) from mcp_private.tokens
       where user_id = new.user_id and created_at > now() - interval '24 hours') >= 100 then
    raise exception 'too_many_tokens' using errcode = 'P0001';
  end if;
  return new;
end $$;
revoke all on function mcp_private.limit_new_tokens() from public, anon, authenticated, service_role;

create trigger trg_mcp_tokens_limit_new
  before insert on mcp_private.tokens
  for each row execute function mcp_private.limit_new_tokens();

-- Returns the number of token rows removed (their access log goes with them).
create function mcp_private.purge_ended_tokens()
returns bigint language plpgsql security invoker set search_path = '' as $$
declare
  v_deleted bigint;
begin
  -- A minute after the end: a code exchange that began in time may still be
  -- making its token live.
  delete from mcp_private.snapshots s using mcp_private.tokens t
    where s.token_id = t.token_id
      and (t.revoked_at is not null or t.expires_at <= now() - interval '1 minute');
  -- least() ignores a null: a token that was never revoked ended at expires_at.
  -- A token whose log still shows a call of the last 90 days stays with it.
  delete from mcp_private.tokens t
    where least(t.revoked_at, t.expires_at) < now() - interval '90 days'
      and not exists (select 1 from mcp_private.access_log l
                       where l.token_id = t.token_id and l.at > now() - interval '90 days');
  get diagnostics v_deleted = row_count;
  return v_deleted;
end $$;
revoke all on function mcp_private.purge_ended_tokens() from public, anon, authenticated, service_role;

-- Same pattern as 20261203100000: hourly, a notice where pg_cron is missing.
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; mcp_private.purge_ended_tokens NOT scheduled. Schedule it wherever this database actually runs.';
    return;
  end if;

  create extension if not exists pg_cron;

  if exists (select 1 from cron.job where jobname = 'purge-mcp-ended-tokens') then
    perform cron.unschedule('purge-mcp-ended-tokens');
  end if;

  perform cron.schedule(
    'purge-mcp-ended-tokens',
    '37 * * * *',
    $job$select mcp_private.purge_ended_tokens();$job$
  );
end
$$;
