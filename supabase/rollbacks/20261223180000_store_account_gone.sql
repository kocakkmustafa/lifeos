-- Way back of 20261223180000_store_account_gone.sql. No row changes. Deploy the
-- older apple-asn-v2 and google-rtdn first; the present ones bind nothing for a
-- deleted account while the function is missing.
drop function public.store_account_gone(uuid, uuid);
