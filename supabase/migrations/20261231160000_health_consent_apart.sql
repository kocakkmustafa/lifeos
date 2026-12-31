-- L2-173: the consent for health data in the app and the one for health
-- information in texts to the AI are two decisions.
-- Additive; way back: supabase/rollbacks/20261231160000_health_consent_apart.sql
--
-- 'health' now covers what the person types as well (text health-v2, scope 2).
-- 'ai_health' is new: health information inside a text sent to the AI. An answer
-- to the older health text counts for neither of them.
-- The record a request is checked against (ai_gateway_private.consents) does not
-- change: the app writes the class 'health' there only while 'ai_health' stands.
-- The app sends decisions of 'ai_health' in a call of their own, so it works
-- before this file is applied as well: that one call is refused and tried again.

-- Behind a long transaction this gives up instead of holding up consents and sign-ins.
select pg_catalog.set_config('lock_timeout', '10s', true);

alter table ai_gateway_private.consent_decisions
  drop constraint consent_decisions_purpose_check;
alter table ai_gateway_private.consent_decisions
  add constraint consent_decisions_purpose_check
  check (purpose in ('ai_transfer', 'health', 'ai_health', 'crash_report', 'external_access', 'usage_count'));

-- Must equal ConsentPurpose in lib/domain/consent/consent.dart
-- (test/core/privacy/consent_server_record_test.dart).
create or replace function ai_gateway_private.consent_is_current(p_purpose text, p_text text, p_scope integer)
returns boolean language sql immutable set search_path = '' as $$
  select (p_purpose, p_text, p_scope) in (
    ('ai_transfer', 'ai-text-v2', 1),
    ('health', 'health-v2', 2),
    ('ai_health', 'ai-health-v1', 1),
    ('crash_report', 'crash-v1', 1),
    ('external_access', 'external-v1', 1),
    ('usage_count', 'usage-v1', 1)
  );
$$;
revoke all on function ai_gateway_private.consent_is_current(text, text, integer)
  from public, anon, authenticated, service_role;
