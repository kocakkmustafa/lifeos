-- K6-A — salt-okunur MCP, token taşıyan anahtar (tasarım §11.2).
-- KAYNAK HAZIRLIĞI: canlıya uygulanması ayrı kurucu onayı ister.
--
-- Sunucu düz metin görmez: istemci özetini kendi ürettiği anahtarla
-- AES-256-GCM ile şifreler; burada yalnız şifreli zarf, anahtarın SHA-256'sı,
-- kategori listesi ve süre durur. `mcp` edge function zarfı yalnız istek
-- anında bellekte açar. Erişim günlüğünde içerik yok.

create schema if not exists mcp_private;
revoke all on schema mcp_private from public, anon, authenticated;
grant usage on schema mcp_private to service_role;

create table mcp_private.tokens (
  token_id text primary key check (token_id ~ '^[0-9a-f]{32}$'),
  user_id uuid not null references auth.users(id) on delete cascade,
  key_sha256 text not null check (key_sha256 ~ '^[0-9a-f]{64}$'),
  categories text[] not null check (
    cardinality(categories) between 1 and 5
    and categories <@ array['health','finance','relationships','education','life']
  ),
  label text not null check (char_length(label) between 1 and 60),
  created_at timestamptz not null default now(),
  expires_at timestamptz not null,
  revoked_at timestamptz,
  check (expires_at > created_at and expires_at <= created_at + interval '91 days')
);
create index tokens_user on mcp_private.tokens(user_id);

create table mcp_private.snapshots (
  token_id text primary key references mcp_private.tokens(token_id) on delete cascade,
  nonce text not null check (char_length(nonce) between 16 and 32),
  ciphertext text not null,
  byte_size integer not null check (byte_size between 1 and 2000000),
  updated_at timestamptz not null default now()
);

create table mcp_private.access_log (
  id bigserial primary key,
  token_id text not null references mcp_private.tokens(token_id) on delete cascade,
  at timestamptz not null default now(),
  tool text not null check (char_length(tool) <= 40),
  category text check (category is null or char_length(category) <= 20),
  item_count integer not null default 0 check (item_count >= 0),
  outcome text not null check (outcome in ('ok','denied','rate_limited','error'))
);
create index access_log_token_at on mcp_private.access_log(token_id, at desc);

alter table mcp_private.tokens enable row level security;
alter table mcp_private.snapshots enable row level security;
alter table mcp_private.access_log enable row level security;
revoke all on all tables in schema mcp_private from public, anon, authenticated;
revoke all on all sequences in schema mcp_private from public, anon, authenticated;
grant select, insert, update, delete on all tables in schema mcp_private to service_role;
grant usage on all sequences in schema mcp_private to service_role;

-- ── Sahip (uygulama, oturum açık kullanıcı) ───────────────────────────────

create function public.mcp_register(
  p_token_id text, p_key_sha256 text, p_categories text[], p_label text,
  p_expires_at timestamptz, p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare uid uuid := auth.uid();
begin
  if uid is null then raise exception 'not_authenticated' using errcode = '28000'; end if;
  if (select count(*) from mcp_private.tokens
      where user_id = uid and revoked_at is null and expires_at > now()) >= 5 then
    raise exception 'too_many_tokens' using errcode = 'P0001';
  end if;
  insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at)
  values (p_token_id, uid, p_key_sha256, p_categories, p_label, p_expires_at);
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext));
end $$;

-- Kapsam yalnız daralabilir (K3'te kapanan kategori o an düşer).
create function public.mcp_refresh(
  p_token_id text, p_categories text[], p_nonce text, p_ciphertext text
) returns void language plpgsql security definer set search_path = '' as $$
declare t mcp_private.tokens%rowtype;
begin
  select * into t from mcp_private.tokens
    where token_id = p_token_id and user_id = auth.uid() for update;
  if not found or t.revoked_at is not null or t.expires_at <= now() then
    raise exception 'token_inactive' using errcode = 'P0001';
  end if;
  if not (p_categories <@ t.categories) then
    raise exception 'scope_can_only_shrink' using errcode = 'P0001';
  end if;
  if cardinality(p_categories) = 0 then
    update mcp_private.tokens set revoked_at = now() where token_id = p_token_id;
    delete from mcp_private.snapshots where token_id = p_token_id;
    return;
  end if;
  update mcp_private.tokens set categories = p_categories where token_id = p_token_id;
  insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size, updated_at)
  values (p_token_id, p_nonce, p_ciphertext, octet_length(p_ciphertext), now())
  on conflict (token_id) do update set nonce = excluded.nonce,
    ciphertext = excluded.ciphertext, byte_size = excluded.byte_size, updated_at = now();
end $$;

create function public.mcp_revoke(p_token_id text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  update mcp_private.tokens set revoked_at = coalesce(revoked_at, now())
    where token_id = p_token_id and user_id = auth.uid();
  delete from mcp_private.snapshots s using mcp_private.tokens t
    where s.token_id = t.token_id and t.token_id = p_token_id and t.user_id = auth.uid();
end $$;

create function public.mcp_access_log(p_token_id text)
returns table(at timestamptz, tool text, category text, item_count integer, outcome text)
language sql security definer set search_path = '' as $$
  select l.at, l.tool, l.category, l.item_count, l.outcome
  from mcp_private.access_log l join mcp_private.tokens t using (token_id)
  where l.token_id = p_token_id and t.user_id = auth.uid()
    and l.at > now() - interval '90 days'
  order by l.at desc limit 500;
$$;

-- ── Sunucu (yalnız `mcp` edge function, service_role) ─────────────────────

-- Etkin token + zarf + son dakikadaki çağrı sayısı (hız sınırı 30/dk).
create function public.mcp_resolve(p_token_id text)
returns jsonb language sql security definer set search_path = '' as $$
  select jsonb_build_object(
    'keySha256', t.key_sha256,
    'categories', to_jsonb(t.categories),
    'nonce', s.nonce,
    'ciphertext', s.ciphertext,
    'recentCalls', (select count(*) from mcp_private.access_log l
                     where l.token_id = t.token_id and l.at > now() - interval '1 minute'))
  from mcp_private.tokens t join mcp_private.snapshots s using (token_id)
  where t.token_id = p_token_id and t.revoked_at is null and t.expires_at > now();
$$;

create function public.mcp_log(
  p_token_id text, p_tool text, p_category text, p_item_count integer, p_outcome text
) returns void language sql security definer set search_path = '' as $$
  insert into mcp_private.access_log(token_id, tool, category, item_count, outcome)
  select p_token_id, p_tool, p_category, p_item_count, p_outcome
  where exists (select 1 from mcp_private.tokens where token_id = p_token_id);
  delete from mcp_private.access_log
  where token_id = p_token_id and at < now() - interval '90 days';
$$;

revoke all on function public.mcp_register(text,text,text[],text,timestamptz,text,text) from public, anon;
revoke all on function public.mcp_refresh(text,text[],text,text) from public, anon;
revoke all on function public.mcp_revoke(text) from public, anon;
revoke all on function public.mcp_access_log(text) from public, anon;
grant execute on function public.mcp_register(text,text,text[],text,timestamptz,text,text) to authenticated;
grant execute on function public.mcp_refresh(text,text[],text,text) to authenticated;
grant execute on function public.mcp_revoke(text) to authenticated;
grant execute on function public.mcp_access_log(text) to authenticated;

revoke all on function public.mcp_resolve(text) from public, anon, authenticated;
revoke all on function public.mcp_log(text,text,text,integer,text) from public, anon, authenticated;
grant execute on function public.mcp_resolve(text) to service_role;
grant execute on function public.mcp_log(text,text,text,integer,text) to service_role;
