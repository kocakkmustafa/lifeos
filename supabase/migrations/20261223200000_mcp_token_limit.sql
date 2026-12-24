-- L2-006: bound how many tokens one account creates through external access.
--
-- An account may hold five open tokens at a time, but every token row stays
-- until the retention job removes it (20261223170000), so the number created
-- over time was not bounded. From here on at most 100 new tokens per account in
-- 24 hours, whatever became of them (a token lasts 15 minutes; same error as the
-- limit of five, too_many_tokens). A trigger on the table holds it, so it covers
-- every function that writes a token, now and later. Tokens in use are not
-- touched; no function signature or right changes.
-- Way back: supabase/rollbacks/20261223200000_mcp_token_limit.sql.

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
