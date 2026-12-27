-- K6-A mcp_private sözleşmesi. Yerel/tek kullanımlık veritabanında koşar:
--   psql "$LOCAL_DB" -v ON_ERROR_STOP=1 -f supabase/tests/mcp_readonly_contract.sql
-- Canlıya karşı koşulmaz; sonunda her şey ROLLBACK edilir.
\set ON_ERROR_STOP on
begin;
-- The helpers below live in pg_temp and are called under client roles. New
-- functions are closed by default (20261223210000): open them for this
-- transaction only.
alter default privileges for role postgres grant execute on functions to public;

insert into auth.users(id, email) values
  ('11111111-1111-1111-1111-111111111111', 'mcp-a@example.test'),
  ('22222222-2222-2222-2222-222222222222', 'mcp-b@example.test');

create function pg_temp.as_user(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;

insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training)
  values ('contract-client', 'Contract', array['https://client.example/cb'], 'US', 'https://client.example/terms', 'no');

create function pg_temp.approve(token text, categories text[], code text default null)
returns void language sql as $$
  select public.mcp_authorize('contract-client', 'https://client.example/cb', 'https://project.example/mcp',
    categories, repeat('c', 43), 'S256', repeat(coalesce(code, token), 64), repeat(token, 32), repeat('0', 64),
    repeat('w', 80), 'bm9uY2Vub25jZW5vbmNl', 'Y2lwaGVy');
$$;

-- İstemci rolleri şemaya ve sunucu fonksiyonlarına erişemez.
do $$ begin
  assert not has_schema_privilege('authenticated', 'mcp_private', 'USAGE');
  assert not has_schema_privilege('anon', 'mcp_private', 'USAGE');
  assert not has_function_privilege('authenticated', 'public.mcp_resolve(text,text)', 'EXECUTE');
  assert not has_function_privilege('authenticated', 'public.mcp_log(text,text,text,integer,text)', 'EXECUTE');
  assert not has_function_privilege('authenticated', 'public.mcp_redeem(text,text,text,text,text)', 'EXECUTE');
  assert not has_function_privilege('anon',
    'public.mcp_authorize(text,text,text,text[],text,text,text,text,text,text,text,text)', 'EXECUTE');
  -- Onaysız, uzun süreli kayıt yolu kalktı (L2-166).
  assert to_regproc('public.mcp_register') is null;
  assert has_function_privilege('service_role', 'public.mcp_resolve(text,text)', 'EXECUTE');
end $$;

select pg_temp.as_user('11111111-1111-1111-1111-111111111111');
set local role authenticated;

-- Dış erişim rızası olmadan kayıt da çözme de yok (L2-112).
select public.consent_record(auth.uid(), jsonb_build_array(jsonb_build_object('purpose', 'external_access',
  'granted', true, 'textVersion', 'external-v1', 'scopeVersion', 1, 'decidedAt', now())));

-- Onay: sahibi auth.uid().
select pg_temp.approve('a', array['health','life']);

-- Geçersiz kapsam reddedilir.
do $$ begin
  begin
    perform pg_temp.approve('b', array['secrets']);
    raise exception 'unknown category accepted';
  exception when raise_exception then
    if sqlerrm <> 'invalid_request' then raise; end if;
  end;
end $$;

-- En çok 5 açık onay.
do $$ declare i int; begin
  for i in 1..4 loop
    perform pg_temp.approve(i::text, array['life']);
  end loop;
  begin
    perform pg_temp.approve('e', array['life']);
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
-- Açık bir kaydın süresi 20 dakikayı geçemez; onayı olmayan kayıt açık olamaz.
do $$ declare rule text; begin
  begin
    update mcp_private.tokens set expires_at = created_at + interval '21 minutes' where token_id = repeat('a', 32);
    raise exception 'too long expiry accepted';
  exception when check_violation then
    get stacked diagnostics rule = constraint_name;
    assert rule = 'tokens_open_is_short', rule;
  end;
  begin
    insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at)
    values (repeat('b', 32), '11111111-1111-1111-1111-111111111111', repeat('0', 64), array['life'], 'x',
      now() + interval '5 minutes');
    raise exception 'static token accepted';
  exception when check_violation then null;
  end;
end $$;
set local role service_role;
do $$ declare r jsonb; here text := 'https://project.example/mcp'; begin
  assert public.mcp_resolve(repeat('a', 32), here) is null, 'read before the code was exchanged';
  assert public.mcp_redeem(repeat('a', 64), 'contract-client', 'https://client.example/cb', here, repeat('x', 43)) is null;
  r := public.mcp_redeem(repeat('a', 64), 'contract-client', 'https://client.example/cb', here, repeat('c', 43));
  assert r->>'tokenId' = repeat('a', 32) and r->>'wrappedKey' = repeat('w', 80);
  assert public.mcp_resolve(repeat('a', 32), 'https://other.example/mcp') is null, 'another target reads';
  r := public.mcp_resolve(repeat('a', 32), here);
  assert r is not null, 'other user revoke must not affect owner token';
  assert r->>'ciphertext' = 'eWVuaQ==';
  assert r->'categories' = '["life"]'::jsonb;
  assert (r->>'recentCalls')::int = 0;
  perform public.mcp_log(repeat('a', 32), 'get_daily_metrics', 'life', 3, 'ok');
  assert (public.mcp_resolve(repeat('a', 32), here)->>'recentCalls')::int = 1;
  assert public.mcp_resolve(repeat('f', 32), here) is null;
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
  assert public.mcp_resolve(repeat('a', 32), 'https://project.example/mcp') is null;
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
