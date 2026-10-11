-- Public revoke alone does not remove Supabase's direct anon function grant.
-- Preserve authenticated invitation joins and service-role execution.
BEGIN;
REVOKE EXECUTE ON FUNCTION public.consume_household_invitation(text)
  FROM PUBLIC, anon;

-- Store webhook deduplication is service-only; keep its RLS/no-policy boundary.
REVOKE ALL PRIVILEGES ON TABLE public.webhook_events
  FROM PUBLIC, anon, authenticated;
COMMIT;
