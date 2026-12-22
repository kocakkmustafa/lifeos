-- L2-006: bound what one account can store through mcp_register.
--
-- 20261102000000 allows five tokens that are neither revoked nor expired. Two
-- things did not count: how many tokens were registered before, and the sealed
-- snapshot (up to 2 MB) of a token that has expired. Repeating a registration
-- with a very short lifetime therefore stored one more snapshot each time.
--
-- From here on:
--   * a snapshot lives only as long as its token can be used: the owner's next
--     registration removes the ended ones, and an hourly job does it for all;
--   * at most 20 registrations per account in 24 hours, whatever became of them
--     (same error as before: too_many_tokens);
--   * registrations of one account run one after the other, so parallel calls
--     cannot pass the limits together;
--   * a token row and its access log go 90 days after the token ended. The log
--     never shows more than 90 days, so the owner loses nothing visible.
-- Tokens in use are not touched. Signature, rights and error names stay.
-- Way back: supabase/rollbacks/20261222000000_mcp_token_limit_and_purge.sql.

create or replace function public.mcp_register(
  p_token_id text, p_key_sha256 text, p_categories text[], p_label text,
  p_expires_at timestamptz, p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  perform pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(uid::text, 20261222));
  delete from mcp_private.snapshots s using mcp_private.tokens t
    where s.token_id = t.token_id and t.user_id = uid
      and (t.revoked_at is not null or t.expires_at <= now());
  if (select count(*) from mcp_private.tokens
      where user_id = uid and revoked_at is null and expires_at > now()) >= 5
    or (select count(*) from mcp_private.tokens
        where user_id = uid and created_at > now() - interval '24 hours') >= 20 then
    raise exception 'too_many_tokens' using errcode = 'P0001';
  end if;
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at)
  values (p_token_id, uid, p_key_sha256, p_categories, p_label, p_expires_at);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext));
end $$;

-- The rights of 20261102000000, by name (CREATE OR REPLACE keeps them anyway).
revoke all on function public.mcp_register(text,text,text[],text,timestamptz,text,text)
  from public, anon;
grant execute on function public.mcp_register(text,text,text[],text,timestamptz,text,text)
  to authenticated;

-- Returns the number of token rows removed (their access log goes with them).
create function public.purge_mcp_ended_tokens()
returns bigint language plpgsql security invoker set search_path = '' as $$
declare
  v_deleted bigint;
begin
  delete from mcp_private.snapshots s using mcp_private.tokens t
    where s.token_id = t.token_id
      and (t.revoked_at is not null or t.expires_at <= now());
  -- least() ignores a null: a token that was never revoked ended at expires_at.
  delete from mcp_private.tokens t
    where least(t.revoked_at, t.expires_at) < now() - interval '90 days';
  get diagnostics v_deleted = row_count;
  return v_deleted;
end $$;

revoke all on function public.purge_mcp_ended_tokens() from public, anon, authenticated;
grant execute on function public.purge_mcp_ended_tokens() to service_role;

-- Same pattern as 20261203100000: hourly, a notice where pg_cron is missing.
do $$
begin
  if not exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    raise notice 'pg_cron unavailable; purge_mcp_ended_tokens NOT scheduled. Schedule it wherever this database actually runs.';
    return;
  end if;

  create extension if not exists pg_cron;

  if exists (select 1 from cron.job where jobname = 'purge-mcp-ended-tokens') then
    perform cron.unschedule('purge-mcp-ended-tokens');
  end if;

  perform cron.schedule(
    'purge-mcp-ended-tokens',
    '37 * * * *',
    $job$select public.purge_mcp_ended_tokens();$job$
  );
end
$$;
