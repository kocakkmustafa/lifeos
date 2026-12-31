-- Way back of 20261231160000_health_consent_apart.sql (L2-173).
-- Decisions already recorded stay as proof of what a person chose.
begin;
create or replace function ai_gateway_private.consent_is_current(p_purpose text, p_text text, p_scope integer)
returns boolean language sql immutable set search_path = '' as $$
  select (p_purpose, p_text, p_scope) in (
    ('ai_transfer', 'ai-text-v2', 1),
    ('health', 'health-v1', 1),
    ('crash_report', 'crash-v1', 1),
    ('external_access', 'external-v1', 1),
    ('usage_count', 'usage-v1', 1)
  );
$$;
-- The check on the purpose stays as it is: a phone may still send a decision of
-- 'ai_health', and rows of it may be there. consent_is_current above no longer
-- knows the purpose, so it opens nothing.
commit;
