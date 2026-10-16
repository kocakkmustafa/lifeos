#!/usr/bin/env python3
"""Disposable PostgreSQL integration tests. Never connects to a saved project.

Needs local initdb/pg_ctl/psql (--pg-bin). No Docker pull, network, credentials,
user data or Supabase migration history. Own cluster has UNIX socket only.
"""
import argparse
import concurrent.futures
import json
import pathlib
import shutil
import subprocess
import tempfile
import uuid


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--pg-bin', required=True)
    parser.add_argument('--migration', type=pathlib.Path, required=True, nargs='+')
    args = parser.parse_args()
    pg = pathlib.Path(args.pg_bin)
    temp = pathlib.Path(tempfile.mkdtemp(prefix='lifeos-ai-sql-'))
    data = temp / 'pg'
    started = False
    checks = []

    def run(binary, *params, **kwargs):
        return subprocess.run([str(pg / binary), *map(str, params)], text=True,
                              capture_output=True, check=True, **kwargs).stdout.strip()

    def sql(text, role=None):
        prefix = f'set role {role};' if role else ''
        return run('psql', '-XqAt', '-h', temp, '-p', '55489', '-U', 'gateway_fixture',
                   '-d', 'postgres', '-v', 'ON_ERROR_STOP=1', '-c', prefix + text)

    def check(name, condition):
        if not condition:
            raise AssertionError(name)
        checks.append(name)
        print('PASS', name, flush=True)

    users = [str(uuid.uuid4()), str(uuid.uuid4())]
    sessions = [str(uuid.uuid4()), str(uuid.uuid4())]

    def config(**overrides):
        sql('truncate ai_gateway_private.requests cascade; update ai_gateway_private.totals set held_nano_usd=0,spent_nano_usd=0;')
        values = dict(enabled='true', provider="'synthetic'", model="'fixture'",
                      billing_version="'synthetic-prices-v1'", daily_requests=20,
                      requests_per_minute=60, concurrent_requests=4,
                      max_input_bytes=100, max_input_tokens=200, max_output_tokens=50,
                      max_output_bytes=500, input_nano_usd_per_token=10,
                      output_nano_usd_per_token=20, total_budget_nano_usd=1000000)
        values.update(overrides)
        sql('update ai_gateway_private.policy set ' + ','.join(f'{k}={v}' for k, v in values.items()))
        return sql('select version from ai_gateway_private.policy;')

    def reserve(request=None, who=0, digest='a' * 64, version=None, task='ask'):
        request = request or str(uuid.uuid4())
        version = version or sql('select version from ai_gateway_private.policy;')
        out = json.loads(sql(f"select public.ai_gateway_reserve('{users[who]}','{sessions[who]}','{request}','{digest}','{version}','{task}');", 'service_role'))
        return request, out

    def settle(request, lease, cost=400, outcome='succeeded', who=0):
        return sql(f"select public.ai_gateway_settle('{users[who]}','{request}','{lease}',{cost},'{outcome}');", 'service_role') == 't'

    try:
        run('initdb', '-D', data, '-A', 'trust', '-U', 'gateway_fixture', '--no-locale')
        run('pg_ctl', '-D', data, '-l', temp / 'server.log', '-o',
            f"-h '' -k '{temp}' -p 55489 -c max_connections=40 -c fsync=off", '-w', 'start')
        started = True
        sql('create role anon; create role authenticated; create role service_role nobypassrls;'
            'create schema auth; create table auth.users(id uuid primary key,is_anonymous boolean not null default false);'
            'create table auth.sessions(id uuid primary key,user_id uuid references auth.users on delete cascade);')
        for u, s in zip(users, sessions):
            sql(f"insert into auth.users values('{u}',false);insert into auth.sessions values('{s}','{u}');")
        sql("create table public.subscriptions(user_id uuid references auth.users on delete cascade,tier text,"
            "status text,expires_at timestamptz,grace_period_expires_at timestamptz,product_id text,environment text);"
            "alter table public.subscriptions enable row level security;"
            "create policy backend_fixture on public.subscriptions to service_role using(true);")
        for u in users:
            sql(f"insert into public.subscriptions values('{u}','pro','active',clock_timestamp()+interval '1 day',null,"
                "'com.mustafakaankocak.lifeos.pro.monthly','Production');")
        for migration in args.migration:
            sql(migration.read_text())
        version = sql('select version from ai_gateway_private.policy;')
        check('selected Haiku/20 profile stays disabled without money budget',
              reserve(version=version)[1]['outcome'] == 'disabled' and
              sql("select not enabled and provider='anthropic' and model='claude-haiku-5-5' and daily_requests=20 and total_budget_nano_usd is null from ai_gateway_private.policy;") == 't')
        for role in ['anon', 'authenticated']:
            try:
                sql('select public.ai_gateway_policy();', role)
                denied = False
            except subprocess.CalledProcessError:
                denied = True
            check(role + ' cannot execute privileged RPC or access private ledger', denied and
                  sql(f"select not has_schema_privilege('{role}','ai_gateway_private','USAGE');") == 't')
        config()
        sql(f"delete from public.subscriptions where user_id='{users[0]}';")
        check('free account cannot consume paid AI even with another owner Pro row',
              reserve()[1]['outcome']=='entitlement_required')
        sql(f"insert into public.subscriptions values('{users[0]}','plus','active',clock_timestamp()+interval '1 day',null,"
            "'com.mustafakaankocak.lifeos.plus.monthly','Production');")
        check('Plus can use journal but not Pro metrics',reserve(task='journal_extract')[1]['outcome']=='reserved' and
              reserve(task='metrics_extract')[1]['outcome']=='entitlement_required')
        for state in ['refunded','expired','revoked','on_hold','paused']:
            sql(f"update public.subscriptions set status='{state}' where user_id='{users[0]}';")
            check(state+' entitlement denied',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set status='active',expires_at=clock_timestamp()-interval '1 second' where user_id='{users[0]}';")
        check('active row with expired paid period denied',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set status='cancelled',expires_at=clock_timestamp()+interval '1 day' where user_id='{users[0]}';")
        check('cancelled renewal retains unexpired paid period',reserve()[1]['outcome']=='reserved')
        sql(f"update public.subscriptions set environment='Sandbox' where user_id='{users[0]}';")
        check('sandbox receipt never grants production paid AI',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set tier='pro',status='active',environment='Production',"
            f"product_id='com.mustafakaankocak.lifeos.pro.monthly' where user_id='{users[0]}';")
        config()
        check('Pro can use metrics',reserve(task='metrics_extract')[1]['outcome']=='reserved')
        for sku in ['lifeos.premium.monthly','lifeos.premium.yearly',
                    'com.mustafakaankocak.lifeos.pro.lifetime']:
            config()
            expiry = 'null' if sku.endswith('.lifetime') else "clock_timestamp()+interval '1 day'"
            sql(f"update public.subscriptions set product_id='{sku}',expires_at={expiry} where user_id='{users[0]}';")
            check(sku+' active Production Pro is entitled',reserve(task='metrics_extract')[1]['outcome']=='reserved')
        sql(f"update public.subscriptions set product_id='lifeos.premium.monthly',expires_at=clock_timestamp()+interval '1 day' where user_id='{users[0]}';")

        config()
        sql(f"update public.subscriptions set tier='plus',product_id='com.mustafakaankocak.lifeos.plus.yearly' where user_id='{users[0]}';")
        check('legacy Plus yearly retains journal permission',reserve(task='journal_extract')[1]['outcome']=='reserved')
        sql(f"update public.subscriptions set tier='pro',product_id='unknown.product' where user_id='{users[0]}';")
        check('unrecognized product cannot consume paid AI',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set tier='plus',product_id='lifeos.premium.monthly' where user_id='{users[0]}';")
        check('product and stored tier must match',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set tier='pro',status='in_grace_period',product_id='lifeos.premium.monthly',"
            f"expires_at=clock_timestamp()-interval '1 day',grace_period_expires_at=clock_timestamp()+interval '1 day' where user_id='{users[0]}';")
        check('bounded store grace retains entitlement',reserve(task='metrics_extract')[1]['outcome']=='reserved')
        sql(f"update public.subscriptions set grace_period_expires_at=clock_timestamp()-interval '1 second' where user_id='{users[0]}';")
        check('elapsed grace denies admission',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set status='active',expires_at=clock_timestamp()+interval '1 day' where user_id='{users[0]}';")
        config()
        req = str(uuid.uuid4())
        with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
            replay = list(pool.map(lambda _: reserve(req)[1], range(12)))
        check('12 concurrent same-key reservations dispatch once',
              sum(x['outcome'] == 'reserved' for x in replay) == 1 and
              sql('select count(*) from ai_gateway_private.requests;') == '1')
        check('same key different input is rejected', reserve(req, digest='b' * 64)[1]['outcome'] == 'idempotency_conflict')
        lease = next(x['lease'] for x in replay if x['outcome'] == 'reserved')
        check('other user cannot settle or change owned request', not settle(req, lease, who=1))
        check('settlement is exact and idempotent', settle(req, lease) and settle(req, lease) and
              not settle(req, lease, cost=401) and sql('select spent_nano_usd from ai_gateway_private.totals;') == '400')
        check('completed replay never gets a new lease', reserve(req)[1]['outcome'] == 'succeeded')
        for name, opts, denied in [
            ('daily boundary', dict(daily_requests=2), 'daily_limit'),
            ('sliding minute rate', dict(requests_per_minute=2), 'rate_limit'),
            ('in-flight concurrency', dict(concurrent_requests=2), 'concurrent_limit'),
            ('global cost ceiling', dict(total_budget_nano_usd=6000), 'budget_limit'),
        ]:
            version = config(**opts)
            with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
                results = list(pool.map(lambda _: reserve(version=version)[1]['outcome'], range(8)))
            check(name + ' admits exactly two under 8-way race', results.count('reserved') == 2 and results.count(denied) == 6)
        config(total_budget_nano_usd=3000)
        reserve(who=0)
        check('global budget also blocks a different user', reserve(who=1)[1]['outcome'] == 'budget_limit')
        config()
        request, out = reserve()
        check('overcharge/negative/wrong lease fail without mutation',
              not settle(request, out['lease'], cost=3001) and not settle(request, out['lease'], cost=-1) and
              not settle(request, str(uuid.uuid4())) and sql('select held_nano_usd from ai_gateway_private.totals;') == '3000')
        check('uncertain outcome consumes entire reserve and cannot be refunded/replayed',
              not settle(request, out['lease'], cost=0, outcome='uncertain') and
              settle(request, out['lease'], cost=3000, outcome='uncertain') and
              not settle(request, out['lease'], cost=0) and reserve(request)[1]['outcome'] == 'uncertain')
        config(concurrent_requests=1)
        request, out = reserve()
        settle(request, out['lease'], cost=3000, outcome='uncertain')
        check('uncertain provider still holds concurrency until manual reconciliation',
              reserve()[1]['outcome'] == 'concurrent_limit')
        # Terminal recovery uses service-only metadata for the exact leased call.
        def receipt(tag='A',**patch):
            value=dict(providerRequestId='req_Synthetic'+tag,messageId='msg_Synthetic'+tag,
                       model='claude-haiku-5-5',inputTokens=30,outputTokens=5,
                       responseSha256='c'*64,stopReason='end_turn')
            value.update(patch)
            return value
        def reconcile(request,lease,proof,who=0,role='service_role'):
            payload=json.dumps(proof).replace("'","''")
            return sql(f"select public.ai_gateway_reconcile('{users[who]}','{request}','{lease}','{payload}'::jsonb);",role)=='t'
        for state in ['pending','uncertain']:
            config(provider="'anthropic'",model="'claude-haiku-5-5'",concurrent_requests=1)
            request,out=reserve()
            if state=='uncertain':settle(request,out['lease'],cost=3000,outcome='uncertain')
            invalid=[None,{},receipt(model='other'),receipt(inputTokens=201),receipt(outputTokens=51),
                     receipt(inputTokens='30'),receipt(inputTokens=None),receipt(inputTokens=1.5),
                     receipt(stopReason=None),receipt(stopReason='running'),receipt(responseSha256='bad'),
                     receipt(providerRequestId='bad'),receipt(extra='private'),receipt(messageId='bad')]
            check(state+' unknown/malformed/over-cap proof never releases hold',
                  all(not reconcile(request,out['lease'],proof) for proof in invalid) and
                  reserve()[1]['outcome']=='concurrent_limit')
            check(state+' wrong owner and lease cannot reconcile',
                  not reconcile(request,out['lease'],receipt(),who=1) and not reconcile(request,str(uuid.uuid4()),receipt()))
            check(state+' verified terminal metadata releases concurrency without refund',
                  reconcile(request,out['lease'],receipt()) and
                  sql("select held_nano_usd||'|'||spent_nano_usd from ai_gateway_private.totals;")=='0|3000' and
                  reserve()[1]['outcome']=='reserved')
            check(state+' exact reconciliation replay is idempotent; conflicting proof rejected',
                  reconcile(request,out['lease'],receipt()) and not reconcile(request,out['lease'],receipt('B')) and
                  sql('select count(*) from ai_gateway_private.terminal_receipts;')=='1' and
                  not settle(request,out['lease'],cost=400) and reserve(request)[1]['outcome']=='uncertain')
            second,second_out=reserve(who=1)
            check(state+' provider receipt cannot authorize a second request',
                  not reconcile(second,second_out['lease'],receipt(),who=1))
        config(provider="'anthropic'",model="'claude-haiku-5-5'")
        request,out=reserve();settle(request,out['lease'],cost=400)
        check('successful usage cannot be rewritten as uncertain',not reconcile(request,out['lease'],receipt()))
        for role in ['anon','authenticated']:
            try:reconcile(request,out['lease'],receipt(),role=role);denied=False
            except subprocess.CalledProcessError:denied=True
            check(role+' cannot call recovery RPC',denied)
        config(provider="'anthropic'",model="'claude-haiku-5-5'")
        request,out=reserve()
        with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
            recovered=list(pool.map(lambda _:reconcile(request,out['lease'],receipt()),range(12)))
        check('12 concurrent proof deliveries charge once and append one receipt',all(recovered) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='3000' and
              sql('select count(*) from ai_gateway_private.terminal_receipts;')=='1')
        check('service receipt audit is append-only',
              sql("select not has_table_privilege('service_role','ai_gateway_private.terminal_receipts','UPDATE') and not has_table_privilege('service_role','ai_gateway_private.terminal_receipts','DELETE');")=='t')
        config(provider="'anthropic'",model="'claude-haiku-5-5'")
        request,out=reserve()
        sql("update ai_gateway_private.policy set enabled=false,model='future-model',input_nano_usd_per_token=999;")
        check('recovery uses reserved snapshot even after disable/model/price change',reconcile(request,out['lease'],receipt()) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='3000')
        config(provider="'anthropic'",model="'claude-haiku-5-5'")
        request,out=reserve()
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            a=pool.submit(reconcile,request,out['lease'],receipt())
            b=pool.submit(settle,request,out['lease'],400,'succeeded')
            outcomes=[a.result(),b.result()]
        check('late exact settlement versus conservative recovery race never double charges or refunds',
              outcomes.count(True)==1 and sql('select held_nano_usd from ai_gateway_private.totals;')=='0' and
              sql('select spent_nano_usd from ai_gateway_private.totals;') in ['400','3000'])
        old = config()
        sql("update ai_gateway_private.policy set billing_version='synthetic-prices-v2';")
        check('policy edits auto-version; stale admission fails', reserve(version=old)[1]['outcome'] == 'disabled')
        config(daily_requests=1)
        old_req, old_out = reserve()
        settle(old_req, old_out['lease'])
        sql("update ai_gateway_private.requests set created_at=clock_timestamp()-interval '1 day';")
        check('daily reset is based on server UTC time', reserve()[1]['outcome'] == 'reserved')
        config()
        request, out = reserve()
        sql(f"delete from auth.sessions where id='{sessions[0]}';")
        check('revoked session cannot reserve but its outstanding bill still settles',
              reserve()[1]['outcome'] == 'unauthorized' and settle(request, out['lease']))
        sql(f"insert into auth.sessions values('{sessions[0]}','{users[0]}');")
        config(total_budget_nano_usd=3000)
        reserve()
        sql(f"delete from auth.users where id='{users[0]}';")
        check('account deletion removes owned metadata without restoring spend allowance',
              sql('select count(*) from ai_gateway_private.requests;') == '0' and
              reserve(who=1)[1]['outcome'] == 'budget_limit')
        check('ledger contains no raw prompt/response/credential columns',
              not set(sql("select column_name from information_schema.columns where table_schema='ai_gateway_private' and table_name='requests';").splitlines()) &
              {'prompt', 'text', 'response', 'access_token', 'api_key'})
        print(json.dumps({'status': 'PASS', 'checks': len(checks), 'database': 'disposable UNIX-only PostgreSQL',
                          'live_migration': False}))
    finally:
        if started:
            run('pg_ctl', '-D', data, '-m', 'immediate', '-w', 'stop')
        shutil.rmtree(temp)


if __name__ == '__main__':
    main()
