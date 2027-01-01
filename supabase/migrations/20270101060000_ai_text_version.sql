-- The consent text for the AI says where a text is processed in new words
-- (ai-text-v3). An answer to an older text stays as proof and opens nothing.
-- Additive; way back: supabase/rollbacks/20270101060000_ai_text_version.sql
--
-- The record a request is checked against (ai_gateway_private.consents) holds the
-- version it was given for; the gateway names its own version there, so this file
-- and the gateway can go live in either order.

-- Must equal ConsentPurpose in lib/domain/consent/consent.dart
-- (test/core/privacy/consent_server_record_test.dart).
create or replace function ai_gateway_private.consent_is_current(p_purpose text, p_text text, p_scope integer)
returns boolean language sql immutable set search_path = '' as $$
  select (p_purpose, p_text, p_scope) in (
    ('ai_transfer', 'ai-text-v3', 1),
    ('health', 'health-v2', 2),
    ('ai_health', 'ai-health-v1', 1),
    ('crash_report', 'crash-v1', 1),
    ('external_access', 'external-v1', 1),
    ('usage_count', 'usage-v1', 1)
  );
$$;
revoke all on function ai_gateway_private.consent_is_current(text, text, integer)
  from public, anon, authenticated, service_role;
