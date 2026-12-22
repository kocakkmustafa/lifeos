-- K6-A mcp_private sözleşmesi. Yerel/tek kullanımlık veritabanında koşar:
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/mcp_readonly_contract.sql
-- Canlıya karşı koşulmaz; sonunda her şey ROLLBACK edilir.
\set ON_ERROR_STOP on
begin;

insert into auth.users(id, email) values
  ('11111111-1111-1111-1111-111111111111', 'mcp-a@example.test'),
  ('22222222-2222-2222-2222-222222222222', 'mcp-b@example.test');

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;

-- İstemci rolleri şemaya ve sunucu fonksiyonlarına erişemez.
do $$ begin
  assert not has_schema_privilege('authenticated', 'mcp_private', 'USAGE');
  assert not has_schema_privilege('anon', 'mcp_private', 'USAGE');
  assert not has_function_privilege('authenticated', 'public.mcp_resolve(text)', 'EXECUTE');
  assert not has_function_privilege('authenticated', 'public.mcp_log(text,text,text,integer,text)', 'EXECUTE');
  assert not has_function_privilege('anon', 'public.mcp_register(text,text,text[],text,timestamptz,text,text)', 'EXECUTE');
  assert has_function_privilege('service_role', 'public.mcp_resolve(text)', 'EXECUTE');
end $$;

select pg_temp.as_user('11111111-1111-1111-1111-111111111111');
set local role authenticated;

-- Dış erişim rızası olmadan kayıt da çözme de yok (L2-112).
select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object('purpose', 'external_access',
  'granted', true, 'textVersion', 'external-v1', 'scopeVersion', 1, 'decidedAt', now())));

-- Kayıt: sahibi auth.uid().
select public.mcp_register(repeat('a', 32), repeat('0', 64), array['health','life'], 'Claude',
  now() + interval '30 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');

-- Geçersiz kapsam ve süre reddedilir.
do $$ begin
  begin
    perform public.mcp_register(repeat('b', 32), repeat('0', 64), array['secrets'], 'x',
      now() + interval '7 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
    raise exception 'unknown category accepted';
  exception when check_violation then null;
  end;
  begin
    perform public.mcp_register(repeat('c', 32), repeat('0', 64), array['life'], 'x',
      now() + interval '200 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
    raise exception 'too long expiry accepted';
  exception when check_violation then null;
  end;
end $$;

-- En çok 5 etkin token.
do $$ declare i int; begin
  for i in 1..4 loop
    perform public.mcp_register(lpad(i::text, 32, 'd'), repeat('0', 64), array['life'], 'x',
      now() + interval '7 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
  end loop;
  begin
    perform public.mcp_register(repeat('e', 32), repeat('0', 64), array['life'], 'x',
      now() + interval '7 days', 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
    raise exception 'sixth token accepted';
  exception when raise_exception then
    if sqlerrm <> 'too_many_tokens' then raise; end if;
  end;
end $$;

-- Kapsam yalnız daralır.
do $$ begin
  begin
    perform public.mcp_refresh(repeat('a', 32), array['health','life','finance'], 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
    raise exception 'scope grew';
  exception when raise_exception then
    if sqlerrm <> 'scope_can_only_shrink' then raise; end if;
  end;
end $$;
select public.mcp_refresh(repeat('a', 32), array['life'], 'bm9uY2Vub25jZW5vbmNl', 'eWVuaQ==');

-- Doğrudan tablo erişimi yok.
do $$ begin
  begin
    perform 1 from mcp_private.tokens;
    raise exception 'client read mcp_private';
  exception when insufficient_privilege then null;
  end;
end $$;

-- Başka kullanıcı: göremez, iptal edemez, yenileyemez.
select pg_temp.as_user('22222222-2222-2222-2222-222222222222');
do $$ begin
  assert (select count(*) from public.mcp_access_log(repeat('a', 32))) = 0;
  perform public.mcp_revoke(repeat('a', 32));
  begin
    perform public.mcp_refresh(repeat('a', 32), array['life'], 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
    raise exception 'other user refreshed';
  exception when raise_exception then
    if sqlerrm <> 'token_inactive' then raise; end if;
  end;
end $$;

-- Sunucu: çözer, günlüğe yazar (içerik yok), sayar.
reset role;
set local role service_role;
do $$ declare r jsonb; begin
  r := public.mcp_resolve(repeat('a', 32));
  assert r is not null, 'other user revoke must not affect owner token';
  assert r->>'ciphertext' = 'eWVuaQ==';
  assert r->'categories' = '["life"]'::jsonb;
  assert (r->>'recentCalls')::int = 0;
  perform public.mcp_log(repeat('a', 32), 'get_daily_metrics', 'life', 3, 'ok');
  assert (public.mcp_resolve(repeat('a', 32))->>'recentCalls')::int = 1;
  assert public.mcp_resolve(repeat('f', 32)) is null;
end $$;

-- Sahip günlüğü görür; iptal eder; sunucu artık çözemez, zarf silinir.
reset role;
select pg_temp.as_user('11111111-1111-1111-1111-111111111111');
set local role authenticated;
do $$ begin
  assert (select count(*) from public.mcp_access_log(repeat('a', 32))) = 1;
  assert (select item_count from public.mcp_access_log(repeat('a', 32))) = 3;
  perform public.mcp_revoke(repeat('a', 32));
end $$;
reset role;
do $$ begin
  assert public.mcp_resolve(repeat('a', 32)) is null;
  assert not exists (select 1 from mcp_private.snapshots where token_id = repeat('a', 32));
  assert exists (select 1 from mcp_private.tokens where token_id = repeat('a', 32) and revoked_at is not null);
end $$;

-- Hesap silme: tokenlar, zarflar, günlük cascade.
delete from auth.users where id = '11111111-1111-1111-1111-111111111111';
do $$ begin
  assert not exists (select 1 from mcp_private.tokens);
  assert not exists (select 1 from mcp_private.snapshots);
  assert not exists (select 1 from mcp_private.access_log);
end $$;

select 'mcp_readonly_contract PASS' as result;
rollback;
