-- Way back of 20270101060000_ai_text_version.sql.
-- Decisions already recorded stay as proof of what a person chose.
begin;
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
commit;
