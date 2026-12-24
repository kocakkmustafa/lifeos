-- Way back of 20261223234500_sync_root_claim.sql: the claims go, no record and
-- no key is touched. An app with L2-123 then stops at the root gate with a
-- server error and writes nothing, so switch the encrypted sync off first.
begin;
set local lock_timeout = '10s';
drop table if exists public.sync_root_claims;
drop function if exists public.sync_root_claims_guard();
commit;
