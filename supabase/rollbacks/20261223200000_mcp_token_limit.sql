-- Way back from 20261223200000_mcp_token_limit.sql: no limit per day. Not a
-- migration: the CLI never reads this folder. Run it by hand in ONE transaction,
-- then mark the migration as reverted in the history.
drop trigger if exists trg_mcp_tokens_limit_new on mcp_private.tokens;
drop function if exists mcp_private.limit_new_tokens();
