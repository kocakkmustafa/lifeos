-- The invitation RPC contract (20260923060000) keeps service-role execution,
-- but that grant only ever came from Supabase's legacy default privileges.
-- A fresh replay with automatic Data API grants disabled (and new projects
-- after the 30 October 2026 default change) never receives it. Declare it
-- explicitly; idempotent where the legacy default already granted it.
GRANT EXECUTE ON FUNCTION public.consume_household_invitation(text) TO service_role;
