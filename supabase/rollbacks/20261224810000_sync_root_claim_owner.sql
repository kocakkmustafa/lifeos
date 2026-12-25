-- Way back of 20261224810000_sync_root_claim_owner.sql. The row rule
-- sync_root_claims_insert_own keeps refusing a claim for another account. No
-- claim, record or wrapper is touched.
begin;
set local lock_timeout = '10s';

drop trigger if exists trg_sync_root_claims_a_owner on public.sync_root_claims;
drop function if exists public.sync_root_claims_owner();

commit;
