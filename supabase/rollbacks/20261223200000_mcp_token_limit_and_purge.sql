-- Way back from 20261223200000_mcp_token_limit_and_purge.sql: no limit per day,
-- no purge. Not a migration: the CLI never reads this folder. Run it by hand in
-- ONE transaction, then mark the migration as reverted in the history. Rows the
-- purge has removed do not come back.
do $$
begin
  if to_regclass('cron.job') is not null then
    perform cron.unschedule(jobname) from cron.job where jobname = 'purge-mcp-ended-tokens';
  end if;
end
$$;
drop trigger if exists trg_mcp_tokens_limit_new on mcp_private.tokens;
drop function if exists mcp_private.limit_new_tokens();
drop function if exists mcp_private.purge_ended_tokens();
