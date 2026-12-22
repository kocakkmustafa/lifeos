-- Way back from 20261222000000_mcp_token_limit_and_purge.sql: the function body
-- of 20261102000000 again, no purge. Not a migration: the CLI never reads this
-- folder. Run it by hand in ONE transaction, then mark the migration as reverted
-- in the history. Rows the purge has removed do not come back.
do $$
begin
  if to_regclass('cron.job') is not null then
    perform cron.unschedule(jobname) from cron.job where jobname = 'purge-mcp-ended-tokens';
  end if;
end
$$;
drop function if exists public.purge_mcp_ended_tokens();

create or replace function public.mcp_register(
  p_token_id text, p_key_sha256 text, p_categories text[], p_label text,
  p_expires_at timestamptz, p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  if (select count(*) from mcp_private.tokens
      where user_id = uid and revoked_at is null and expires_at > now()) >= 5 then
    raise exception 'too_many_tokens' using errcode = 'P0001';
  end if;
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at)
  values (p_token_id, uid, p_key_sha256, p_categories, p_label, p_expires_at);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext));
end $$;
