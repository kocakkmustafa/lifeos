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
        result = subprocess.run([str(pg / binary), *map(str, params)], text=True,
                                capture_output=True, **kwargs)
        if result.returncode:
            raise subprocess.CalledProcessError(result.returncode, [binary], output=result.stdout, stderr=result.stderr)
        return result.stdout.strip()

    def sql(text, role=None):
        prefix = f'set role {role};' if role else ''
        return run('psql', '-XqAt', '-h', temp, '-p', '55489', '-U', 'gateway_fixture',
                   '-d', 'postgres', '-v', 'ON_ERROR_STOP=1', '-c', prefix + text)

    def check(name, condition):
        if not condition:
            raise AssertionError(name)
        checks.append(name)
        print('PASS', name, flush=True)

    sandbox_paid = any('count_sandbox' in m.name for m in args.migration)
    narrative = any('narrative_extract' in m.name for m in args.migration)
    users = [str(uuid.uuid4()), str(uuid.uuid4())]
    sessions = [str(uuid.uuid4()), str(uuid.uuid4())]

    def config(**overrides):
        sql('truncate ai_gateway_private.requests cascade; update ai_gateway_private.totals set held_nano_usd=0,spent_nano_usd=0,admission_stopped=false;')
        values = dict(enabled='true', provider="'synthetic'", model="'fixture'",
                      billing_version="'synthetic-prices-v1'", daily_requests=20,
                      requests_per_minute=60, concurrent_requests=4,global_concurrent_requests=4,
                      estimate_margin_percent=0,estimate_padding_tokens=0,long_input_nano_usd_per_token=10,long_output_nano_usd_per_token=20,
                      max_input_bytes=100, max_input_estimate_tokens=200,input_context_ceiling_tokens=200, max_output_tokens=50,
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
            'create schema auth; create table auth.users(id uuid primary key,is_anonymous boolean not null default false,'
            'created_at timestamptz not null default clock_timestamp());'
            'create table auth.sessions(id uuid primary key,user_id uuid references auth.users on delete cascade);')
        for u, s in zip(users, sessions):
            # Accounts older than any trial window: entitlement checks below
            # exercise the paid path only.
            sql(f"insert into auth.users(id,is_anonymous,created_at) values('{u}',false,"
                f"clock_timestamp()-interval '30 days');insert into auth.sessions values('{s}','{u}');")
        sql("create table public.subscriptions(user_id uuid references auth.users on delete cascade,tier text,"
            "status text,expires_at timestamptz,grace_period_expires_at timestamptz,product_id text,environment text);"
            "alter table public.subscriptions enable row level security;"
            "create policy backend_fixture on public.subscriptions to service_role using(true);")
        for u in users:
            sql(f"insert into public.subscriptions values('{u}','pro','active',clock_timestamp()+interval '1 day',null,"
                "'com.mustafakaankocak.lifeos.pro.monthly','Production');")
        for migration in args.migration:
            try: sql(migration.read_text())
            except subprocess.CalledProcessError as error:
                print(error.stderr,flush=True);raise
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
        if narrative:
            # F1.2: narrative_extract has journal_extract's entitlement (Plus and Pro).
            check('Plus can use narrative_extract',reserve(task='narrative_extract')[1]['outcome']=='reserved')
        for state in ['refunded','expired','revoked','on_hold','paused']:
            sql(f"update public.subscriptions set status='{state}' where user_id='{users[0]}';")
            check(state+' entitlement denied',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set status='active',expires_at=clock_timestamp()-interval '1 second' where user_id='{users[0]}';")
        check('active row with expired paid period denied',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set status='cancelled',expires_at=clock_timestamp()+interval '1 day' where user_id='{users[0]}';")
        check('cancelled renewal retains unexpired paid period',reserve()[1]['outcome']=='reserved')
        sql(f"update public.subscriptions set environment='Sandbox' where user_id='{users[0]}';")
        if sandbox_paid:
            # Owner decision 2026-10-30: App Review/TestFlight buy in Sandbox.
            check('unexpired sandbox subscription grants paid AI',reserve()[1]['outcome']=='reserved')
            if narrative:
                # 20261101 must keep 20261030's Sandbox rule (it redefines the same function).
                config()
                check('sandbox subscription also grants narrative_extract',
                      reserve(task='narrative_extract')[1]['outcome']=='reserved')
        else:
            check('sandbox receipt never grants production paid AI',reserve()[1]['outcome']=='entitlement_required')
        sql(f"update public.subscriptions set environment='Unknown' where user_id='{users[0]}';")
        check('unknown store environment never grants paid AI',reserve()[1]['outcome']=='entitlement_required')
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
        check('unknown outcome requires review instead of pretending retry is safe',
              reserve()[1]['outcome'] == 'review_required')
        # Terminal recovery uses service-only metadata for the exact leased call.
        def receipt(tag='A',**patch):
            value=dict(providerRequestId='req_Synthetic'+tag,messageId='msg_Synthetic'+tag,
                       model='fixture',inputTokens=30,outputTokens=5,
                       responseSha256='c'*64,stopReason='end_turn')
            value.update(patch)
            return value
        def reconcile(request,lease,proof,who=0,role='service_role'):
            payload=json.dumps(proof).replace("'","''")
            return sql(f"select public.ai_gateway_reconcile('{users[who]}','{request}','{lease}','{payload}'::jsonb);",role)=='t'
        for state in ['pending','uncertain']:
            config(provider="'anthropic'",model="'fixture'",concurrent_requests=1)
            request,out=reserve()
            if state=='uncertain':settle(request,out['lease'],cost=3000,outcome='uncertain')
            invalid=[None,{},receipt(model='other'),receipt(inputTokens=201),receipt(outputTokens=51),
                     receipt(inputTokens='30'),receipt(inputTokens=None),receipt(inputTokens=1.5),
                     receipt(stopReason=None),receipt(stopReason='running'),receipt(responseSha256='bad'),
                     receipt(providerRequestId='bad'),receipt(extra='private'),receipt(messageId='bad')]
            check(state+' unknown/malformed/over-cap proof never releases hold',
                  all(not reconcile(request,out['lease'],proof) for proof in invalid) and
                  reserve()[1]['outcome']==('review_required' if state=='uncertain' else 'concurrent_limit'))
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
        config(provider="'anthropic'",model="'fixture'")
        request,out=reserve();settle(request,out['lease'],cost=400)
        check('successful usage cannot be rewritten as uncertain',not reconcile(request,out['lease'],receipt()))
        for role in ['anon','authenticated']:
            try:reconcile(request,out['lease'],receipt(),role=role);denied=False
            except subprocess.CalledProcessError:denied=True
            check(role+' cannot call recovery RPC',denied)
        config(provider="'anthropic'",model="'fixture'")
        request,out=reserve()
        with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
            recovered=list(pool.map(lambda _:reconcile(request,out['lease'],receipt()),range(12)))
        check('12 concurrent proof deliveries charge once and append one receipt',all(recovered) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='3000' and
              sql('select count(*) from ai_gateway_private.terminal_receipts;')=='1')
        check('service receipt audit is append-only',
              sql("select not has_table_privilege('service_role','ai_gateway_private.terminal_receipts','UPDATE') and not has_table_privilege('service_role','ai_gateway_private.terminal_receipts','DELETE');")=='t')
        config(provider="'anthropic'",model="'fixture'")
        request,out=reserve()
        sql("update ai_gateway_private.policy set enabled=false,model='future-model',input_nano_usd_per_token=999;")
        check('recovery uses reserved snapshot even after disable/model/price change',reconcile(request,out['lease'],receipt()) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='3000')
        config(provider="'anthropic'",model="'fixture'")
        request,out=reserve()
        with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
            a=pool.submit(reconcile,request,out['lease'],receipt())
            b=pool.submit(settle,request,out['lease'],400,'succeeded')
            outcomes=[a.result(),b.result()]
        check('late exact settlement versus conservative recovery race never double charges or refunds',
              outcomes.count(True)==1 and sql('select held_nano_usd from ai_gateway_private.totals;')=='0' and
              sql('select spent_nano_usd from ai_gateway_private.totals;') in ['400','3000'])
        def quarantine(request,lease,ref,who=0,role='service_role'):
            return sql(f"select public.ai_gateway_quarantine('{users[who]}','{request}','{lease}','{ref}');",role)=='t'
        def needs_review(who=0):
            return sql(f"select public.ai_gateway_review_status('{users[who]}');",'service_role')=='t'
        for state in ['pending','uncertain']:
            config(provider="'anthropic'",model="'fixture'",concurrent_requests=1)
            request,out=reserve();ref=str(uuid.uuid4())
            if state=='uncertain':settle(request,out['lease'],cost=3000,outcome='uncertain')
            check(state+' wrong owner/lease cannot quarantine',not quarantine(request,out['lease'],ref,who=1) and not quarantine(request,str(uuid.uuid4()),ref))
            check(state+' explicit quarantine keeps full debt and distinct audit marker',
                  quarantine(request,out['lease'],ref) and not needs_review() and
                  sql("select held_nano_usd||'|'||spent_nano_usd from ai_gateway_private.totals;")=='0|3000' and
                  sql("select quarantined_at is not null and terminal_verified_at is null from ai_gateway_private.requests;")=='t')
            check(state+' same text under new id stays blocked; different text can proceed',
                  reserve()[1]['outcome']=='request_not_retryable' and reserve(digest='b'*64)[1]['outcome']=='reserved')
            check(state+' quarantine replay is exact and never refunds',quarantine(request,out['lease'],ref) and
                  not quarantine(request,out['lease'],str(uuid.uuid4())) and not settle(request,out['lease'],cost=400) and
                  sql('select count(*) from ai_gateway_private.manual_reviews;')=='1')
            sql("update ai_gateway_private.policy set billing_version='changed',model='other';")
            check(state+' digest block survives policy version/model change',reserve()[1]['outcome']=='request_not_retryable')
            check(state+' late terminal proof preserves quarantine full spend; new request may use old text',
                  reconcile(request,out['lease'],receipt()) and sql('select spent_nano_usd from ai_gateway_private.totals;')=='3000' and
                  reserve()[1]['outcome']=='concurrent_limit' and reserve(request)[1]['outcome']=='uncertain')
        config(provider="'anthropic'",model="'fixture'",concurrent_requests=1)
        request,out=reserve();settle(request,out['lease'],3000,'uncertain')
        check('unknown review status is explicit and has no automatic time expiry',needs_review() and
              sql("update ai_gateway_private.requests set created_at=clock_timestamp()-interval '30 days';select true;")=='t' and needs_review())
        for role in ['anon','authenticated']:
            for action in ['quarantine','status']:
                try:
                    if action=='quarantine':quarantine(request,out['lease'],str(uuid.uuid4()),role=role)
                    else:sql(f"select public.ai_gateway_review_status('{users[0]}');",role)
                    denied=False
                except subprocess.CalledProcessError:denied=True
                check(role+' cannot execute manual '+action,denied)
        check('manual review audit is append-only and contains no raw text',
              sql("select not has_table_privilege('service_role','ai_gateway_private.manual_reviews','UPDATE') and not has_table_privilege('service_role','ai_gateway_private.manual_reviews','DELETE');")=='t')
        ref=str(uuid.uuid4())
        with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
            reviews=list(pool.map(lambda _:quarantine(request,out['lease'],ref),range(12)))
        check('12 concurrent manual reviews charge once and append one audit',all(reviews) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='3000' and
              sql('select count(*) from ai_gateway_private.manual_reviews;')=='1')
        config(provider="'anthropic'",model="'fixture'")
        request,out=reserve();ref=str(uuid.uuid4())
        with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
            q=pool.submit(quarantine,request,out['lease'],ref)
            proof=pool.submit(reconcile,request,out['lease'],receipt())
            exact=pool.submit(settle,request,out['lease'],400,'succeeded')
            outcomes=[q.result(),proof.result(),exact.result()]
        check('quarantine/reconcile/late exact settlement race never refunds or double charges',
              any(outcomes) and sql('select held_nano_usd from ai_gateway_private.totals;')=='0' and
              sql('select spent_nano_usd from ai_gateway_private.totals;') in ['400','3000'])
        real=dict(provider="'anthropic'",model="'claude-haiku-5-5'",billing_version="'haiku55-estimate-margin-20261016'",
                  input_context_ceiling_tokens=1048576,max_input_bytes=4096,max_input_estimate_tokens=8192,
                  estimate_margin_percent=25,estimate_padding_tokens=256,global_concurrent_requests=1,
                  max_output_tokens=512,input_nano_usd_per_token=100,output_nano_usd_per_token=500,
                  long_input_nano_usd_per_token=500,long_output_nano_usd_per_token=2500,concurrent_requests=1)
        def estimate(request,lease,n,who=0,role='service_role'):
            return sql(f"select public.ai_gateway_estimate_reservation('{users[who]}','{request}','{lease}',{n});",role)=='t'
        def unknown(request,lease,who=0,role='service_role'):
            return sql(f"select public.ai_gateway_mark_uncertain('{users[who]}','{request}','{lease}');",role)=='t'
        def usage(request,lease,i,o,who=0,role='service_role'):
            payload=json.dumps(dict(inputTokens=i,outputTokens=o)).replace("'","''")
            return sql(f"select public.ai_gateway_settle_usage('{users[who]}','{request}','{lease}','{payload}'::jsonb);",role)=='t'
        config(**real,total_budget_nano_usd=500000000)
        for i in range(8):
            req,out=reserve(digest=f'{i:064x}');assert out['outcome']=='reserved'
            assert unknown(req,out['lease']) and quarantine(req,out['lease'],str(uuid.uuid4()))
        check('proposed 0.50 budget admits eight full estimated charges; no 1M reservation',
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='52224000')
        config(**real,total_budget_nano_usd=6528000)
        request,out=reserve()
        check('initial reserve is configured count ceiling plus25percent+256 at upper prices',
              out['outcome']=='reserved' and sql('select held_nano_usd from ai_gateway_private.totals;')=='6528000')
        check('global known concurrency protects other accounts before count',reserve(who=1)[1]['outcome']=='concurrent_limit')
        check('wrong owner/lease/invalid count cannot reprice',not estimate(request,out['lease'],100,who=1) and
              not estimate(request,str(uuid.uuid4()),100) and not estimate(request,out['lease'],0) and not estimate(request,out['lease'],8193))
        check('count reprices exact lease with margin; same estimate idempotent, changed estimate rejected',
              estimate(request,out['lease'],100) and estimate(request,out['lease'],100) and not estimate(request,out['lease'],101) and
              sql('select held_nano_usd from ai_gateway_private.totals;')=='1470500')
        sql("update ai_gateway_private.policy set estimate_margin_percent=50,estimate_padding_tokens=999;")
        check('reprice snapshot survives policy edits',estimate(request,out['lease'],100) and
              sql('select held_nano_usd from ai_gateway_private.totals;')=='1470500')
        check('actual usage rejects wrong lease/owner and malformed or outside-contract counts',
              not usage(request,str(uuid.uuid4()),100,5) and not usage(request,out['lease'],100,5,who=1) and
              all(not usage(request,out['lease'],i,o) for i,o in [(None,5),('100',5),(1.5,5),(0,5),(-1,5),(1048577,5),(100,-1),(100,513)]) and
              sql('select held_nano_usd from ai_gateway_private.totals;')=='1470500')
        check('short-tier actual usage is recorded and unused held reserve released',usage(request,out['lease'],1000,200) and
              sql("select held_nano_usd||'|'||spent_nano_usd||'|'||admission_stopped from ai_gateway_private.totals;")=='0|200000|false' and
              sql("select actual_input_tokens||'|'||actual_output_tokens||'|'||actual_cost_nano_usd from ai_gateway_private.requests;")=='1000|200|200000')
        check('known usage settlement idempotent; conflicting/other owner usage rejected',usage(request,out['lease'],1000,200) and
              not usage(request,out['lease'],1001,200) and not usage(request,out['lease'],1000,200,who=1) and
              not unknown(request,out['lease']) and not estimate(request,out['lease'],100))
        config(**real,total_budget_nano_usd=1000000000);request,out=reserve();estimate(request,out['lease'],100)
        with concurrent.futures.ThreadPoolExecutor(max_workers=12) as pool:
            settled=list(pool.map(lambda _:usage(request,out['lease'],1000,200),range(12)))
        check('12 concurrent actual usage deliveries record and charge exactly once',all(settled) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='200000')
        for actual_input in [100000,100001]:
            config(**real,total_budget_nano_usd=1000000000);request,out=reserve();estimate(request,out['lease'],100)
            cost=actual_input*(100 if actual_input<=100000 else 500)+512*(500 if actual_input<=100000 else 2500)
            check(str(actual_input)+' usage debt above reserve is never clipped; global stop is latched',
                  usage(request,out['lease'],actual_input,512) and sql('select spent_nano_usd from ai_gateway_private.totals;')==str(cost) and
                  sql('select admission_stopped from ai_gateway_private.totals;')=='t' and reserve(who=1)[1]['outcome']=='budget_overrun')
            check('settlement replay and policy edits cannot clear overrun stop',usage(request,out['lease'],actual_input,512) and
                  sql("update ai_gateway_private.policy set requests_per_minute=59;select admission_stopped from ai_gateway_private.totals;")=='t')
        config(**real,total_budget_nano_usd=1000000000);request,out=reserve();estimate(request,out['lease'],100)
        check('unknown outcome charges current repriced amount, not stale handler amount',unknown(request,out['lease']) and unknown(request,out['lease']) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='1470500' and needs_review() and not estimate(request,out['lease'],100))
        quarantine(request,out['lease'],str(uuid.uuid4()))
        proof=receipt(model='claude-haiku-5-5',inputTokens=20000,outputTokens=512)
        check('late quarantined terminal overrun appends full actual debt without refund and stops all accounts',reconcile(request,out['lease'],proof) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='2256000' and reserve(who=1)[1]['outcome']=='budget_overrun' and
              reconcile(request,out['lease'],proof) and sql('select spent_nano_usd from ai_gateway_private.totals;')=='2256000')
        config(**real,total_budget_nano_usd=1000000000);request,out=reserve();estimate(request,out['lease'],100);unknown(request,out['lease'])
        check('low actual usage proof is recorded separately; unknown estimated charge is not auto-refunded',
              reconcile(request,out['lease'],receipt(model='claude-haiku-5-5',inputTokens=30,outputTokens=5)) and
              sql('select spent_nano_usd from ai_gateway_private.totals;')=='1470500' and
              sql('select actual_cost_nano_usd from ai_gateway_private.requests;')=='5500')
        config(provider="'anthropic'",model="'fixture'");request,out=reserve()
        with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
            a=pool.submit(estimate,request,out['lease'],100);b=pool.submit(unknown,request,out['lease'])
            c=pool.submit(reconcile,request,out['lease'],receipt(inputTokens=200,outputTokens=50));results=[a.result(),b.result(),c.result()]
        check('count/unknown/terminal race retains full known debt and charges once',any(results) and
              sql("select held_nano_usd||'|'||spent_nano_usd from ai_gateway_private.totals;")=='0|3000' and
              sql('select actual_cost_nano_usd from ai_gateway_private.requests;')=='3000')
        for role in ['anon','authenticated']:
            for action in ['estimate','usage','unknown']:
                try:
                    {'estimate':lambda:estimate(request,out['lease'],100,role=role),
                     'usage':lambda:usage(request,out['lease'],100,5,role=role),
                     'unknown':lambda:unknown(request,out['lease'],role=role)}[action]();denied=False
                except subprocess.CalledProcessError:denied=True
                check(role+' cannot call '+action+' RPC',denied)
        config(**real,total_budget_nano_usd=1000000000)
        for field,value in [('input_context_ceiling_tokens',8192),('input_nano_usd_per_token',99),('output_nano_usd_per_token',499),('long_input_nano_usd_per_token',499),('long_output_nano_usd_per_token',2499),('max_output_tokens',513),('max_input_bytes',4097),('estimate_margin_percent',101),('estimate_padding_tokens',4097),('global_concurrent_requests',0)]:
            try:sql(f'update ai_gateway_private.policy set {field}={value};');denied=False
            except subprocess.CalledProcessError:denied=True
            check('SQL rejects unsafe Haiku '+field,denied)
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
        if any('trial_subscriber' in m.name for m in args.migration):
            # Owner decision 2026-10-21: 1-day / 20-entry trial, then paid only;
            # no global ceiling (NULL budget). Fresh synthetic accounts.
            def account(age_hours):
                u, s = str(uuid.uuid4()), str(uuid.uuid4())
                sql(f"insert into auth.users(id,is_anonymous,created_at) values('{u}',false,"
                    f"clock_timestamp()-interval '{age_hours} hours');"
                    f"insert into auth.sessions values('{s}','{u}');")
                users.append(u)
                sessions.append(s)
                return len(users) - 1
            version = config(daily_requests=20, requests_per_minute=60, concurrent_requests=4,
                             global_concurrent_requests=4, total_budget_nano_usd='null')
            sql('update ai_gateway_private.policy set trial_hours=24,trial_requests=20;')
            version = sql('select version from ai_gateway_private.policy;')
            fresh = account(1)
            outs = []
            for _ in range(21):
                req, out = reserve(who=fresh, version=version)
                outs.append(out)
                if out.get('lease'):
                    settle(req, out['lease'], who=fresh)
            check('trial admits exactly 20 entries for a new unpaid account, then paywall',
                  [o['outcome'] for o in outs] == ['reserved'] * 20 + ['entitlement_required'] and
                  all(o.get('plan') == 'trial' for o in outs[:20]))
            old = account(25)
            check('trial ends one day after account creation',
                  reserve(who=old, version=version)[1]['outcome'] == 'entitlement_required')
            failed = account(1)
            req, out = reserve(who=failed, version=version)
            sql(f"select public.ai_gateway_mark_uncertain('{users[failed]}','{req}','{out['lease']}');", 'service_role')
            used = sql(f"select count(*) from ai_gateway_private.requests where user_id='{users[failed]}';")
            check('an admitted request that failed/unknown still counts toward the trial', used == '1')
            req2, out2 = reserve(who=failed, request=req, version=version)
            check('retrying the same request id is not counted twice',
                  out2['outcome'] in ('uncertain', 'review_required') and
                  sql(f"select count(*) from ai_gateway_private.requests where user_id='{users[failed]}';") == '1')
            paid = account(500)
            sql(f"insert into public.subscriptions values('{users[paid]}','pro','active',clock_timestamp()+interval '30 day',null,"
                "'lifeos.premium.monthly','Production');")
            req, out = reserve(who=paid, version=version)
            check('paid subscriber is admitted after the trial window', out.get('plan') == 'paid')
            check('no global ceiling: a NULL budget never yields budget_limit',
                  sql('select total_budget_nano_usd is null from ai_gateway_private.policy;') == 't' and
                  out['outcome'] == 'reserved')
            if sandbox_paid:
                # Owner decision 2026-10-30: Sandbox (App Review/TestFlight)
                # subscriptions are paid; the 20/UTC-day limit still applies.
                sandbox = account(500)
                sql(f"insert into public.subscriptions values('{users[sandbox]}','pro','active',clock_timestamp()+interval '30 day',null,"
                    "'lifeos.premium.monthly','Sandbox');")
                outs = []
                for _ in range(21):
                    req, out = reserve(who=sandbox, version=version)
                    outs.append(out)
                    if out.get('lease'):
                        settle(req, out['lease'], who=sandbox)
                check('sandbox subscriber after the trial is paid, 20 per day, then daily_limit',
                      [o['outcome'] for o in outs] == ['reserved'] * 20 + ['daily_limit'] and
                      all(o.get('plan') == 'paid' for o in outs[:20]))
                lapsed = account(500)
                sql(f"insert into public.subscriptions values('{users[lapsed]}','pro','active',clock_timestamp()-interval '1 second',null,"
                    "'lifeos.premium.yearly','Sandbox');")
                check('expired sandbox subscription after the trial needs a paywall',
                      reserve(who=lapsed, version=version)[1]['outcome'] == 'entitlement_required')
                unknown = account(500)
                sql(f"insert into public.subscriptions values('{users[unknown]}','pro','active',clock_timestamp()+interval '30 day',null,"
                    "'unknown.product','Sandbox');")
                check('sandbox row with an unknown product grants nothing',
                      reserve(who=unknown, version=version)[1]['outcome'] == 'entitlement_required')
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
    try: main()
    except subprocess.CalledProcessError as error:
        print(error.stderr,flush=True);raise
