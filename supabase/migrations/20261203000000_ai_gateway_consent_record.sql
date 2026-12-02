-- LIFE-169 (SEC-03): server-side AI consent record.
-- Before this migration the gateway only compared the consent version string the
-- client put in the request body; the server held no record, so a forged or
-- replayed body "consented" for any account. Now every inference is checked
-- against one row per user, written only through the gateway (service_role).
--
-- Content-free by design: version, scope class names and timestamps only. No
-- request text, no health/finance values. The row is deleted with the account
-- (FK cascade), so account deletion needs no extra step.
--
-- ai_gateway_reserve is intentionally NOT redefined here (trap: a migration that
-- re-creates it silently overrides later rule changes). The gateway calls
-- ai_gateway_consent_status() before reserving, so a refused request never
-- consumes quota or budget.
create table ai_gateway_private.consents (
  user_id uuid primary key references auth.users(id) on delete cascade,
  consent_version text not null check (length(consent_version) between 1 and 64),
  -- Privacy classes the user agreed to send. `normal` is the base grant; the
  -- others are extra, explicit grants (same names as the record `sensitivity`).
  scope text[] not null,
  first_granted_at timestamptz not null default now(),
  granted_at timestamptz not null default now(),
  withdrawn_at timestamptz,
  constraint consents_scope_valid check (
    cardinality(scope) between 1 and 4
    and scope <@ array['normal', 'health', 'finance', 'relationships']::text[]
    and 'normal' = any(scope)
  )
);

alter table ai_gateway_private.consents enable row level security;
revoke all on ai_gateway_private.consents from public, anon, authenticated;
-- Least privilege: withdrawal is an UPDATE and account deletion is the FK
-- cascade (runs as the table owner), so no code path needs DELETE/TRUNCATE.
grant select, insert, update on ai_gateway_private.consents to service_role;
create policy backend_only on ai_gateway_private.consents
  to service_role using (true) with check (true);

-- Current consent state for the gateway: granted only when the record is not
-- withdrawn AND was given for exactly the consent text version p_version.
create function public.ai_gateway_consent_status(p_user uuid, p_version text)
returns jsonb language sql stable security invoker set search_path = '' as $$
  select coalesce((
    select case
      when c.withdrawn_at is null and c.consent_version = p_version
        then jsonb_build_object('granted', true, 'scope', to_jsonb(c.scope))
      else jsonb_build_object('granted', false, 'scope', '[]'::jsonb)
    end
    from ai_gateway_private.consents c
    where c.user_id = p_user
  ), jsonb_build_object('granted', false, 'scope', '[]'::jsonb));
$$;

-- Explicit, repeatable grant (also the re-grant after a text-version change or
-- a withdrawal). Scope is normalised; the table check rejects unknown classes.
-- Like ai_gateway_reserve, a grant needs a LIVE non-anonymous session of that
-- account (defence in depth next to the Auth server's own token check); without
-- one nothing is written and the answer is granted=false/unauthorized.
-- Withdrawal needs no session check on purpose: taking consent back must never
-- be refused.
create function public.ai_gateway_consent_grant(
  p_user uuid, p_session uuid, p_version text, p_scope text[]
) returns jsonb language plpgsql security invoker set search_path = '' as $$
declare
  v_scope text[];
begin
  if p_user is null or p_session is null or p_version is null or p_scope is null then
    raise exception 'invalid_consent' using errcode = '22023';
  end if;
  if not exists (
    select 1 from auth.sessions s join auth.users u on u.id = s.user_id
    where s.id = p_session and s.user_id = p_user and u.is_anonymous = false
  ) then
    return jsonb_build_object('granted', false, 'scope', '[]'::jsonb, 'reason', 'unauthorized');
  end if;
  select coalesce(array_agg(distinct s order by s), '{}')
    into v_scope from unnest(p_scope) as s;
  insert into ai_gateway_private.consents (user_id, consent_version, scope)
  values (p_user, p_version, v_scope)
  on conflict (user_id) do update
    set consent_version = excluded.consent_version,
        scope = excluded.scope,
        granted_at = now(),
        withdrawn_at = null;
  return jsonb_build_object('granted', true, 'scope', to_jsonb(v_scope));
end;
$$;

-- Withdrawal is idempotent. Returns true when an active consent was withdrawn.
create function public.ai_gateway_consent_withdraw(p_user uuid)
returns boolean language plpgsql security invoker set search_path = '' as $$
begin
  update ai_gateway_private.consents
     set withdrawn_at = now()
   where user_id = p_user and withdrawn_at is null;
  return found;
end;
$$;

revoke all on function public.ai_gateway_consent_status(uuid, text)
  from public, anon, authenticated;
revoke all on function public.ai_gateway_consent_grant(uuid, uuid, text, text[])
  from public, anon, authenticated;
revoke all on function public.ai_gateway_consent_withdraw(uuid)
  from public, anon, authenticated;
grant execute on function public.ai_gateway_consent_status(uuid, text) to service_role;
grant execute on function public.ai_gateway_consent_grant(uuid, uuid, text, text[]) to service_role;
grant execute on function public.ai_gateway_consent_withdraw(uuid) to service_role;
