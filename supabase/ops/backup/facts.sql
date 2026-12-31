-- What a copy is compared by: one JSON line [kind, name, value] for each fact. It only reads.
-- backup.py runs it in the snapshot the copy is made from, restore.py before the restore is kept.
-- :app is the list of the app's schemas (shared.py).
set local row_security = off; -- an error instead of silently fewer rows
set local search_path = '';
set local statement_timeout = 0;
set local timezone = 'UTC';
set local datestyle = 'ISO';
set local intervalstyle = 'postgres';
set local extra_float_digits = 1;
set local bytea_output = 'hex';
with app as (select oid, nspname, nspowner, nspacl from pg_namespace where nspname = any (:'app'::text[])),
-- Objects that belong to an extension come with the extension.
ours as (
  select c.*, a.nspname from pg_class c join app a on a.oid = c.relnamespace
  where not exists (select 1 from pg_depend d where d.classid = 'pg_class'::regclass and d.objid = c.oid and d.deptype = 'e')
),
functions as (
  select p.*, a.nspname, format('%I.%I(%s)', a.nspname, p.proname, pg_get_function_identity_arguments(p.oid)) as called
  from pg_proc p join app a on a.oid = p.pronamespace
  where not exists (select 1 from pg_depend d where d.classid = 'pg_proc'::regclass and d.objid = p.oid and d.deptype = 'e')
),
-- Rows of the app's tables and of the accounts. auth.schema_migrations is the platform's own list.
tables as (
  select n.nspname, c.relname, n.nspname = 'auth' as platform,
         query_to_xml(format(case when n.nspname = 'auth' then 'select count(*) as c, 0 as s from only %I.%I t'
           else 'select count(*) as c, coalesce(sum(hashtextextended(t::text, 0)::numeric), 0) as s from only %I.%I t' end,
           n.nspname, c.relname), false, true, '') as x
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where c.relkind = 'r' and (n.nspname = 'auth' and c.relname <> 'schema_migrations' or n.oid in (select oid from app))
),
rights (object, owner, acl) as (
  select 'schema ' || quote_ident(nspname), nspowner, coalesce(nspacl, acldefault('n', nspowner)) from app
  union all
  select format('%s %I.%I', case relkind when 'S' then 'sequence' else 'table' end, nspname, relname), relowner,
         coalesce(relacl, acldefault(case relkind when 'S' then 's' else 'r' end::"char", relowner))
  from ours where relkind in ('r', 'v', 'm', 'p', 'f', 'S')
  union all
  select 'function ' || called, proowner, coalesce(proacl, acldefault('f', proowner)) from functions
  union all
  select format('column %I.%I.%I', n.nspname, c.relname, t.attname), c.relowner, t.attacl
  from pg_attribute t join pg_class c on c.oid = t.attrelid join pg_namespace n on n.oid = c.relnamespace
  where t.attacl is not null and not t.attisdropped and (n.nspname = 'auth' or n.oid in (select oid from app))
  union all
  select format('type %I.%I', a.nspname, t.typname), t.typowner, coalesce(t.typacl, acldefault('T', t.typowner))
  from pg_type t join app a on a.oid = t.typnamespace where t.typtype in ('d', 'e', 'r')
  union all
  select format('new %s %s', d.defaclobjtype, coalesce('in ' || quote_ident(a.nspname), 'everywhere')), d.defaclrole, d.defaclacl
  from pg_default_acl d left join app a on a.oid = d.defaclnamespace
  where d.defaclrole = current_user::regrole and (d.defaclnamespace = 0 or a.oid is not null)
),
facts (kind, name, value) as (
  select 'count', format('%I.%I', nspname, relname), (xpath('/row/c/text()', x))[1]::text from tables
  union all
  select 'content', format('%I.%I', nspname, relname), (xpath('/row/s/text()', x))[1]::text from tables where not platform
  union all
  select 'number', format('%I.%I', schemaname, sequencename), coalesce(last_value, 0)::text
  from pg_sequences where schemaname = 'auth' or schemaname in (select nspname from app)
  union all
  select 'owner', object, pg_get_userbyid(owner) from rights where object !~ '^(column|new) '
  union all
  select 'right', format('%s: %s %s%s', object, case g.grantee when 0 then 'PUBLIC' else pg_get_userbyid(g.grantee)::text end,
                         g.privilege_type, case when g.is_grantable then ' with grant option' else '' end), ''
  from rights cross join lateral aclexplode(acl) g
  union all
  -- Default rights that hold in every schema: [type, role or null for PUBLIC, right], "" when nobody has one.
  select 'everywhere', d.defaclobjtype::text, coalesce((
      select json_agg(json_build_array(case g.grantee when 0 then null else pg_get_userbyid(g.grantee)::text end,
                                       g.privilege_type, g.is_grantable) order by g.grantee, g.privilege_type)::text
      from aclexplode(d.defaclacl) g), '[]')
  from pg_default_acl d where d.defaclrole = current_user::regrole and d.defaclnamespace = 0
  union all
  select 'function', called, format('%s %s %s', case when prosecdef then 'owner-rights' else 'caller-rights' end,
                                    proconfig::text, md5(prosrc)) from functions
  union all
  select 'row rules', format('%I.%I', nspname, relname), format('%s %s', relrowsecurity, relforcerowsecurity)
  from ours where relkind in ('r', 'p')
  union all
  select 'rule', format('%I on %I.%I', p.polname, n.nspname, c.relname),
         format('%s %s to %s using %s check %s', p.polcmd, p.polpermissive,
                (select string_agg(case r when 0 then 'PUBLIC' else pg_get_userbyid(r)::text end, ',' order by r = 0,
                                   pg_get_userbyid(r)) from unnest(p.polroles) r),
                pg_get_expr(p.polqual, p.polrelid), pg_get_expr(p.polwithcheck, p.polrelid))
  from pg_policy p join pg_class c on c.oid = p.polrelid join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'auth' or n.oid in (select oid from app)
  union all
  select 'trigger', format('%I on %I.%I', t.tgname, n.nspname, c.relname), t.tgenabled::text || ' ' || pg_get_triggerdef(t.oid)
  from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_namespace n on n.oid = c.relnamespace
  where not t.tgisinternal and (n.nspname = 'auth' or n.oid in (select oid from app))
  union all
  -- Columns, constraints and indexes by name and type: PostgreSQL may write the same condition with
  -- other brackets after a restore, so the conditions themselves are not compared.
  select 'definition', format('%I.%I', nspname, relname), (
      select md5(string_agg(line, E'\n' order by line)) from (
        select format('%s %s %s', attname, format_type(atttypid, atttypmod), attnotnull) as line
        from pg_attribute where attrelid = ours.oid and attnum > 0 and not attisdropped
        union all select format('%s %s %s', conname, contype, convalidated) from pg_constraint where conrelid = ours.oid
        union all select format('%s %s %s', indexrelid::regclass, indisunique, indisvalid) from pg_index where indrelid = ours.oid
      ) lines)
  from ours where relkind in ('r', 'v', 'm', 'p')
  union all
  -- From here on: read before the work begins, not compared line by line.
  select 'extension', extname, '' from pg_extension
  union all
  select 'role', rolname, '' from pg_roles
  union all
  select 'schema', nspname, '' from pg_namespace n
  where nspname !~ '^pg_' and nspname <> 'information_schema'
    and not exists (select 1 from pg_depend d where d.classid = 'pg_namespace'::regclass and d.objid = n.oid and d.deptype = 'e')
  union all
  select 'large objects', '', count(*)::text from pg_largeobject_metadata
  union all
  select 'objects in public', '', ((select count(*) from ours where nspname = 'public')
                                   + (select count(*) from functions where nspname = 'public'))::text
  union all
  select 'server', '', current_setting('server_version_num')
  union all
  -- Not in the copy; named after a restore, so that a person makes them again.
  select 'by hand', name, '' from (
    select 'scheduled job ' || (xpath('/row/n/text()', j))[1]::text
    from unnest(case when to_regclass('cron.job') is null then null else xpath('/table/row',
      query_to_xml('select coalesce(jobname, jobid::text) as n from cron.job', false, false, '')) end) j
    union all
    select 'file bucket ' || (xpath('/row/n/text()', b))[1]::text
    from unnest(case when to_regclass('storage.buckets') is null then null else xpath('/table/row',
      query_to_xml('select id as n from storage.buckets', false, false, '')) end) b
    union all
    select format('table %I.%I in publication %I', schemaname, tablename, pubname)
    from pg_publication_tables where schemaname in (select nspname from app)
  ) h (name)
)
select json_build_array(kind, name, coalesce(value, ''))::text from facts order by kind, name, value;
