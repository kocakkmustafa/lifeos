#!/usr/bin/env python3
"""L2-146: local load and interruption tests in three load shapes, against a stand-in of the server.

The stand-in is an own throwaway PostgreSQL with every migration, like supabase/local/replay.py: no
container, no network, no saved project, no provider. Each made-up client is its own connection and
walks the path of the AI gateway (reserve, estimate, a pause in place of the provider, settle) or of an
encrypted sync write (read the version, write the next one), with the real server functions.

Three load shapes:
  steady  a few clients at an even pace, far below every limit: nothing is refused
  spike   many clients at the same moment, above the global limit of open requests: the rest is
          refused with a documented answer, never more open requests than allowed
  ramp    clients join one after another until the budget of the day is reached: the rest is
          refused, the budget is never passed
Two interruptions:
  cut     clients lose their connection while the provider "works": the open requests are closed
          later by the closing job, each charged once with its estimate
  crash   the server process is killed under load and started again: what a client was told and
          what the server kept agree, nothing is half written, the books close at zero

It is judged by counts and end states, never by durations: the machine may be busy. The open
requests are sampled while a shape runs (the queue); the durations are printed apart as a
SYNTHETIC result of this machine and are not a measurement of the hosted service.

usage: python3 -I supabase/local/load_shapes.py [--report FILE]
exit:  0 passed, 1 failed, 77 PostgreSQL server tools not found
"""
import json
import pathlib
import signal
import statistics
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import replay  # noqa: E402 (the path above must be set first)

CONNECTIONS = 40

PROBE = """
create schema load_probe;
create table load_probe.log(id bigserial primary key, shape text not null, worker integer not null,
  kind text not null, request uuid, outcome text not null, retry_after integer, settled boolean not null default false,
  took_ms numeric not null, at timestamptz not null default clock_timestamp());
create table load_probe.queue(shape text not null, open_requests integer not null, held bigint not null, used bigint,
  at timestamptz not null default clock_timestamp());
grant usage on schema load_probe to service_role, authenticated;
grant select, insert, update on load_probe.log, load_probe.queue to service_role, authenticated;
grant usage on sequence load_probe.log_id_seq to service_role, authenticated;

-- One AI client: what the gateway does per request, each step in its own transaction. The log row
-- is written in the transaction of the step it reports, so it can never disagree with the server.
create procedure load_probe.ai(p_shape text, p_worker integer, p_user uuid, p_session uuid,
  p_count integer, p_pause float8, p_provider float8) language plpgsql as $$
declare answer jsonb; req uuid; lease uuid; t0 timestamptz; row_id bigint;
begin
  for i in 1..p_count loop
    req := gen_random_uuid();
    t0 := clock_timestamp();
    answer := public.ai_gateway_reserve_consented(p_user, p_session, req, md5(req::text) || md5(p_worker::text),
      (public.ai_gateway_policy() ->> 'version')::uuid, 'ask', 'ai-text-v3', array['normal']);
    insert into load_probe.log(shape, worker, kind, request, outcome, retry_after, took_ms)
      values (p_shape, p_worker, 'ai', req, answer ->> 'outcome', (answer ->> 'retry_after')::integer,
              extract(epoch from clock_timestamp() - t0) * 1000)
      returning id into row_id;
    commit;
    raise notice 'heard % %', answer ->> 'outcome', req;
    if answer ->> 'outcome' = 'reserved' then
      lease := (answer ->> 'lease')::uuid;
      perform public.ai_gateway_estimate_reservation(p_user, req, lease, 10);
      commit;
      perform pg_sleep(p_provider);
      if public.ai_gateway_settle_usage(p_user, req, lease, '{"inputTokens":10,"outputTokens":1}') then
        update load_probe.log set settled = true where id = row_id;
      end if;
      commit;
    end if;
    perform pg_sleep(p_pause);
  end loop;
end $$;

-- One device of an account: read the version of a record and write the next one, as the app does.
create procedure load_probe.sync(p_shape text, p_worker integer, p_user uuid, p_record uuid,
  p_count integer, p_pause float8) language plpgsql as $$
declare seen bigint; t0 timestamptz;
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_user, 'role', 'authenticated', 'session_id', p_user)::text, false);
  for i in 1..p_count loop
    t0 := clock_timestamp();
    select revision into seen from public.encrypted_sync_records where id = p_record;
    begin
      update public.encrypted_sync_records
         set revision = seen + 1, ciphertext_b64 = p_worker || ':' || i, content_hash = md5(p_worker || ':' || i),
             device_id = 'device-' || p_worker, updated_at = now()
       where id = p_record;
      insert into load_probe.log(shape, worker, kind, request, outcome, took_ms)
        values (p_shape, p_worker, 'sync', p_record, 'stored', extract(epoch from clock_timestamp() - t0) * 1000);
    exception when sqlstate 'PT409' then
      insert into load_probe.log(shape, worker, kind, request, outcome, took_ms)
        values (p_shape, p_worker, 'sync', p_record, 'conflict', extract(epoch from clock_timestamp() - t0) * 1000);
    end;
    commit;
    perform pg_sleep(p_pause);
  end loop;
end $$;

-- The queue: open requests and money held, sampled while a shape runs.
create procedure load_probe.watch(p_shape text, p_seconds float8) language plpgsql as $$
declare stop_at timestamptz := clock_timestamp() + make_interval(secs => p_seconds);
begin
  while clock_timestamp() < stop_at loop
    insert into load_probe.queue(shape, open_requests, held, used)
      select p_shape, (select count(*) from ai_gateway_private.requests where state = 'pending'),
             (select held_nano_usd from ai_gateway_private.totals),
             (select coalesce(sum(used_nano_usd), 0) from ai_gateway_private.spend_days);
    commit;
    perform pg_sleep(0.03);
  end loop;
end $$;
grant execute on procedure load_probe.ai(text, integer, uuid, uuid, integer, float8, float8) to service_role;
grant execute on procedure load_probe.sync(text, integer, uuid, uuid, integer, float8) to authenticated;
"""


def account(n):
    return f"a1460000-0000-4000-8000-{n:012d}"


def record(n):
    return f"a1461000-0000-4000-8000-{n:012d}"


class Run:
    def __init__(self, db):
        self.db = db
        self.failures = []
        self.report = {}

    def check(self, held, what):
        print("✅" if held else "❌", what, flush=True)
        if not held:
            self.failures.append(what)

    # Clients --------------------------------------------------------------------------------
    def client(self, name, delay, *calls):
        env = dict(self.db.env, PGAPPNAME=name)
        steps = self.db.at_gate(self.gate, delay)
        for call in calls:
            steps += ["-c", call]
        return subprocess.Popen(
            [str(self.db.tools / "psql"), "-X", "-q", "-At", "-h", str(self.db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1", *steps],
            env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)

    def ai(self, shape, worker, n, count, pause, provider, delay=0.0, first=()):
        return self.client(f"load-{shape}-ai-{worker}", delay, *first, "set role service_role",
                           f"call load_probe.ai('{shape}',{worker},'{account(n)}','{account(n)}',{count},{pause},{provider})")

    def sync(self, shape, worker, n, count, pause, delay=0.0):
        return self.client(f"load-{shape}-sync-{worker}", delay, "set role authenticated",
                           f"call load_probe.sync('{shape}',{worker},'{account(n)}','{record(n)}',{count},{pause})")

    def go(self, shape, seconds):
        """Every client waits at the same gate; the sampler runs beside them."""
        self.shape = shape
        self.gate, self.moment = self.db.gate(), None
        self.watcher = self.client(f"load-{shape}-watch", 0, f"call load_probe.watch('{shape}',{seconds})")

    def start(self, clients):
        """The start: only when all of them are connected."""
        self.moment = self.db.open_gate(self.gate, clients + [self.watcher])

    def finish(self, clients, may_fail=False):
        if self.moment is None:
            self.start(clients)
        answers = [(p.communicate()[0].strip(), p.returncode) for p in clients + [self.watcher]]
        self.ended_early = sum(code == 0 for _, code in answers[:-1])
        if not may_fail:
            broken = [text for text, code in answers if code]
            self.check(not broken, f"every client ended normally {broken[:1]}")
        # What the clients heard, printed only after the server kept it, against what the server kept.
        self.heard = [line.split()[-2:] for text, _ in answers for line in text.splitlines() if "NOTICE:  heard " in line]
        if not may_fail:
            self.heard_is_kept()

    def heard_is_kept(self, at_most=False):
        heard = self.heard
        served = [req for outcome, req in heard if outcome == "reserved"]
        unkept = self.db.sql("select count(*) from unnest(array[" + ",".join(f"'{r}'" for r in served) + "]::uuid[]) r"
                             " where not exists (select 1 from ai_gateway_private.requests q where q.request_id = r)")
        logged = int(self.db.sql(f"select count(*) from load_probe.log where shape = '{self.shape}' and kind = 'ai'"))
        self.check(heard and unkept == "0" and (len(heard) <= logged if at_most else len(heard) == logged),
                   f"{self.shape}: every answer a client heard is kept by the server"
                   f" ({len(heard)} heard, {logged} logged, {unkept} served but not kept)")

    # Reading the end state ------------------------------------------------------------------
    def counts(self, shape):
        rows = self.db.sql(f"select kind || ' ' || outcome || ' ' || count(*) || ' ' || count(*) filter (where settled)"
                           f" from load_probe.log where shape = '{shape}' group by kind, outcome")
        seen = {}
        for line in filter(None, rows.splitlines()):
            kind, outcome, n, settled = line.split()
            seen[(kind, outcome)] = (int(n), int(settled))
        return seen

    def queue_peak(self, shape):
        return int(self.db.sql(f"select coalesce(max(open_requests), -1) from load_probe.queue where shape = '{shape}'"))

    def books(self):
        """What has to hold whenever nobody is working: an empty list, or what is wrong."""
        wrong = self.db.sql("""
          select 'held ' || t.held_nano_usd || ' <> open ' || coalesce((select sum(reserved_nano_usd) from ai_gateway_private.requests where state = 'pending'), 0)
            from ai_gateway_private.totals t
           where t.held_nano_usd <> coalesce((select sum(reserved_nano_usd) from ai_gateway_private.requests where state = 'pending'), 0)
          union all
          select 'spent ' || t.spent_nano_usd || ' <> charged ' || coalesce((select sum(cost_nano_usd) from ai_gateway_private.requests where state <> 'pending'), 0)
            from ai_gateway_private.totals t
           where t.spent_nano_usd <> coalesce((select sum(cost_nano_usd) from ai_gateway_private.requests where state <> 'pending'), 0)
          union all
          select 'days ' || coalesce(sum(d.used_nano_usd), 0) || ' <> held and spent ' || max(t.held_nano_usd + t.spent_nano_usd)
            from ai_gateway_private.spend_days d, ai_gateway_private.totals t
          having coalesce(sum(d.used_nano_usd), 0) <> coalesce(max(t.held_nano_usd + t.spent_nano_usd), 0)
          union all
          select 'logged ' || l.request || ' but not kept' from load_probe.log l
           where l.kind = 'ai' and l.outcome = 'reserved'
             and not exists (select 1 from ai_gateway_private.requests r where r.request_id = l.request)
          union all
          select 'kept ' || r.request_id || ' but never answered' from ai_gateway_private.requests r
           where not exists (select 1 from load_probe.log l where l.request = r.request_id and l.outcome = 'reserved')
          union all
          select 'settled ' || l.request || ' is ' || r.state from load_probe.log l join ai_gateway_private.requests r on r.request_id = l.request
           where l.settled <> (r.state = 'succeeded')
          union all
          select 'record ' || s.id || ' at version ' || s.revision || ' after ' || count(l.*) || ' stored writes'
            from public.encrypted_sync_records s left join load_probe.log l on l.request = s.id and l.outcome = 'stored'
           group by s.id, s.revision having s.revision <> 1 + count(l.*)
          union all
          select 'record order of ' || user_id || ' used twice' from public.encrypted_sync_records
           group by user_id having count(*) <> count(distinct change_seq)
        """)
        return [line for line in wrong.splitlines() if line]

    def close_left_open(self):
        """The closing job, as if eleven minutes had passed."""
        self.db.sql("update ai_gateway_private.requests set created_at = created_at - interval '11 minutes' where state = 'pending'")
        return int(self.db.sql("select ai_gateway_private.close_open_requests()"))

    def policy(self, **values):
        base = dict(enabled="true", requests_per_minute=60, concurrent_requests=4, global_concurrent_requests=64,
                    daily_requests=1000, daily_budget_nano_usd=10**12, monthly_budget_nano_usd=10**13)
        base.update(values)
        self.db.sql("update ai_gateway_private.policy set " + ", ".join(f"{k} = {v}" for k, v in base.items()))

    def keep(self, shape, extra=None):
        seen = self.counts(shape)
        took = [float(x) for x in self.db.sql(
            f"select took_ms from load_probe.log where shape = '{shape}' and kind = 'ai'").split()]
        self.report[shape] = {
            "counts": {f"{k} {o}": n for (k, o), (n, _) in sorted(seen.items())},
            "settled": sum(s for (_, _), (_, s) in seen.items()),
            "queue_peak_open_requests": self.queue_peak(shape),
            "longest_retry_after_s": int(self.db.sql(
                f"select coalesce(max(retry_after), 0) from load_probe.log where shape = '{shape}'")),
            "synthetic_reserve_ms": {"p50": round(statistics.median(took), 1),
                                     "p95": round(sorted(took)[int(0.95 * (len(took) - 1))], 1)} if took else None,
            **(extra or {}),
        }
        return seen

    # The shapes -----------------------------------------------------------------------------
    def steady(self):
        """Eight AI clients and two accounts with two devices each, at an even pace, far below the limits."""
        self.policy()
        self.go("steady", 12)
        clients = [self.ai("steady", w, w, 6, 0.25, 0.1) for w in range(1, 9)]
        clients += [self.sync("steady", 10 + w, 100 + w // 2, 10, 0.1) for w in range(4)]
        self.finish(clients)
        seen = self.keep("steady")
        self.check(seen.get(("ai", "reserved")) == (48, 48) and sum(n for (k, _), (n, _) in seen.items() if k == "ai") == 48,
                   f"steady: 48 of 48 asked are served and settled, nothing refused {seen}")
        stored, conflicts = seen.get(("sync", "stored"), (0, 0))[0], seen.get(("sync", "conflict"), (0, 0))[0]
        self.check(stored + conflicts == 40 and stored >= 20, f"steady: 40 writes, {stored} stored, {conflicts} told to read again")

    def spike(self):
        """Fourteen AI clients at one moment, four places in all; two of them share an account."""
        self.policy(concurrent_requests=1, global_concurrent_requests=4)
        self.go("spike", 10)
        clients = [self.ai("spike", w, 20 + w, 3, 0, 0.5) for w in range(1, 13)]
        clients += [self.ai("spike", w, 33, 3, 0, 0.5) for w in (13, 14)]
        clients += [self.sync("spike", 20 + w, 110, 25, 0.01) for w in range(4)]
        self.finish(clients)
        seen = self.keep("spike")
        asked = sum(n for (k, _), (n, _) in seen.items() if k == "ai")
        reserved, settled = seen.get(("ai", "reserved"), (0, 0))
        refused = seen.get(("ai", "concurrent_limit"), (0, 0))[0]
        self.check(asked == 42 and reserved + refused == 42 and reserved == settled,
                   f"spike: each of 42 is served and settled or refused as busy {seen}")
        self.check(refused > 0, f"spike: the moment really passed the limit ({refused} refused)")
        peak = self.queue_peak("spike")
        self.check(peak == 4, f"spike: at most four open requests, and four were reached (peak {peak})")
        stored, conflicts = seen.get(("sync", "stored"), (0, 0))[0], seen.get(("sync", "conflict"), (0, 0))[0]
        self.check(stored + conflicts == 100 and stored >= 8 and conflicts > 0,
                   f"spike: four devices on one record, {stored} stored, {conflicts} told to read again")
        # A refusal at the shared ceiling names no wait (the gateway answers it with its fixed short
        # one); only a refusal at the account's own place carries one. In the crowd above that case
        # may not come up, so it is made once here on purpose: one account, a call that runs, and a
        # second request of the same account while it runs.
        self.policy(concurrent_requests=1)
        self.go("spike-wait", 4)
        running = ("do $$ begin for i in 1..250 loop exit when exists (select 1 from ai_gateway_private.requests"
                   f" where user_id = '{account(60)}' and state = 'pending'); perform pg_sleep(0.02); end loop; end $$",)
        self.finish([self.ai("spike-wait", 1, 60, 1, 0, 2.0), self.ai("spike-wait", 2, 60, 1, 0, 0, first=running)])
        waits = self.db.sql("select coalesce(string_agg(outcome || ':' || coalesce(retry_after::text, 'none'), ' '"
                            " order by worker), '') from load_probe.log where shape = 'spike-wait'")
        self.keep("spike-wait")
        self.check(waits == "reserved:none concurrent_limit:3",
                   f"spike: a second request of a busy account is told to wait 3 seconds ({waits})")
        bad = self.db.sql("select count(*) from load_probe.log where outcome = 'concurrent_limit'"
                          " and retry_after is not null and retry_after not between 3 and 600")
        self.check(bad == "0", "spike: every wait told to an account is between 3 and 600 seconds")

    def ramp(self):
        """Ten clients join one by one until the money of the day is used: one reserve and twelve answers
        beyond what the shapes before have spent."""
        self.policy()
        self.db.sql("update ai_gateway_private.policy p set daily_budget_nano_usd ="
                    " (select coalesce(sum(used_nano_usd), 0) from ai_gateway_private.spend_days)"
                    " + ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)"
                    " + 12 * ai_gateway_private.actual_usage_cost(to_jsonb(p) - 'singleton', 10, 1)")
        budget = int(self.db.sql("select daily_budget_nano_usd from ai_gateway_private.policy"))
        self.go("ramp", 12)
        clients = [self.ai("ramp", w, 40 + w, 4, 0.2, 0.6, delay=0.4 * w) for w in range(1, 11)]
        self.finish(clients)
        seen = self.keep("ramp", {"budget_nano_usd": budget})
        reserved, settled = seen.get(("ai", "reserved"), (0, 0))
        refused = seen.get(("ai", "budget_limit"), (0, 0))[0]
        self.check(reserved + refused == 40 and reserved == settled and refused > 0 and reserved >= 1,
                   f"ramp: each of 40 is served and settled or refused for the budget {seen}")
        peak_used = int(self.db.sql("select coalesce(max(used), 0) from load_probe.queue where shape = 'ramp'"))
        used = int(self.db.sql("select coalesce(sum(used_nano_usd), 0) from ai_gateway_private.spend_days"))
        self.check(0 < peak_used <= budget and used <= budget,
                   f"ramp: held and spent stay within {budget} while it runs (most {peak_used}) and after it ({used})")

    # The interruptions ----------------------------------------------------------------------
    HELD = ("select count(*) from ai_gateway_private.requests r join load_probe.log l on l.request = r.request_id"
            " where l.shape = 'crash' and l.worker between 9 and 11 and r.state = 'pending'"
            " and r.count_estimate_tokens is not null")

    def cut(self):
        """Six clients lose their connection while the provider works."""
        self.policy()
        self.go("cut", 6)
        clients = [self.ai("cut", w, 60 + w, 1, 0, 30) for w in range(1, 7)]
        self.start(clients)
        # Cut when all six are open and counted, however long the machine needs for it (the provider works for
        # 30 seconds). One cut between its reservation and its count never reached the provider: it is released
        # for nothing, rightly, and would not be charged here.
        self.db.sql("do $$ begin for i in 1..1000 loop exit when (select count(*) from ai_gateway_private.requests"
                    " where state = 'pending' and count_estimate_tokens is not null) = 6;"
                    " perform pg_sleep(0.02); end loop; end $$")
        cut = int(self.db.sql("select count(pg_terminate_backend(pid)) from pg_stat_activity"
                              " where application_name like 'load-cut-ai-%'"))
        self.finish(clients, may_fail=True)
        open_now = int(self.db.sql("select count(*) from ai_gateway_private.requests r join load_probe.log l"
                                   " on l.request = r.request_id where l.shape = 'cut' and r.state = 'pending'"))
        self.check(cut == 6 and open_now == 6, f"cut: six connections cut, six requests left open ({cut}, {open_now})")
        closed = self.close_left_open()
        charged = self.db.sql("select count(*) from ai_gateway_private.requests r join load_probe.log l on l.request = r.request_id"
                              " where l.shape = 'cut' and r.state = 'uncertain' and r.cost_nano_usd = r.reserved_nano_usd")
        self.check(closed == 6 and charged == "6", f"cut: closed once each and charged the estimate ({closed}, {charged})")
        self.report["cut"] = {"cut_connections": cut, "left_open": open_now, "closed_later": closed}

    def crash(self):
        """The server process dies under load and starts again."""
        self.policy()
        self.go("crash", 20)
        endless = 1_000_000  # Nobody finishes: only the death of the server ends a client.
        clients = [self.ai("crash", w, 70 + w, endless, 0.05, 0.3) for w in range(1, 9)]
        # Three calls whose provider never answers: they are open at the death however late it comes. The short
        # calls above are all between two requests again and again, so one seen open may be settled a moment later.
        clients += [self.ai("crash", w, 70 + w, 1, 0, 3600) for w in range(9, 12)]
        clients += [self.sync("crash", 80 + w, 120 + w // 2, endless, 0.02) for w in range(4)]
        self.start(clients)
        # The server itself says when: the three are open, and calls were settled and writes stored beside them.
        ready = (f"({self.HELD}) = 3"
                 " and (select count(*) from load_probe.log where shape = 'crash' and settled) >= 8"
                 " and (select count(*) from load_probe.log where shape = 'crash' and outcome = 'stored') >= 8")
        self.db.sql("do $$ declare stop_at timestamptz := clock_timestamp() + interval '120 seconds'; begin"
                    f" while clock_timestamp() < stop_at loop exit when {ready};"
                    " perform pg_sleep(0.02); end loop; end $$")
        # None of the three can go back, so this second look says why the wait ended.
        self.check(self.db.sql(f"select {ready}") == "t", "crash: the moment to kill came within 120 seconds")
        subprocess.run([self.db.tools / "pg_ctl", "-D", self.db.dir / "pg", "-m", "immediate", "stop"],
                       env=self.db.env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
        self.finish(clients, may_fail=True)
        self.db.start()
        self.check(self.ended_early == 0, f"crash: every client was at work when the server died ({self.ended_early} had ended)")
        self.heard_is_kept(at_most=True)
        seen = self.counts("crash")
        open_now = int(self.db.sql("select count(*) from ai_gateway_private.requests where state = 'pending'"))
        held = int(self.db.sql(self.HELD))
        settled, writes = seen.get(("ai", "reserved"), (0, 0))[1], seen.get(("sync", "stored"), (0, 0))[0]
        self.check(held == 3 and open_now >= 3 and settled >= 8 and writes >= 8,
                   f"crash: the server died with {open_now} requests open (the {held} of 3 held ones among them),"
                   f" after {settled} settled and {writes} writes")
        wrong = self.books()
        self.check(not wrong, f"crash: client and server agree after the restart {wrong[:3]}")
        left = self.db.sql("select string_agg(quote_literal(request_id), ',') from ai_gateway_private.requests where state = 'pending'")
        closed, again = self.close_left_open(), self.close_left_open()
        # A call the provider may have been paid for is charged its estimate; one that died before that costs nothing.
        charged, freed = (int(n) for n in self.db.sql(
            "select count(*) filter (where state = 'uncertain' and count_estimate_tokens is not null and cost_nano_usd = reserved_nano_usd)"
            " || ' ' || count(*) filter (where state = 'released' and count_estimate_tokens is null and cost_nano_usd = 0)"
            f" from ai_gateway_private.requests where request_id in ({left or 'null'})").split())
        held_paid = int(self.db.sql(
            "select count(*) from ai_gateway_private.requests r join load_probe.log l on l.request = r.request_id"
            " where l.shape = 'crash' and l.worker between 9 and 11 and r.state = 'uncertain'"
            " and r.cost_nano_usd = r.reserved_nano_usd"))
        self.check(held_paid == 3, f"crash: each of the 3 held ones is charged its estimate ({held_paid})")
        self.check(closed == open_now == charged + freed and charged >= 3 and again == 0 and not self.books(),
                   f"crash: {closed} left open are closed ({charged} charged the estimate, {freed} never sent and free),"
                   f" {again} closed a second time, the books close")
        self.report["crash"] = {"counts_before_crash": {f"{k} {o}": n for (k, o), (n, _) in sorted(seen.items())},
                                "left_open": open_now, "closed_later": closed}


def prepare(db):
    db.sql(PROBE)
    accounts = list(range(1, 9)) + list(range(21, 34)) + list(range(41, 51)) + list(range(60, 67)) + list(range(71, 82))
    records = list(range(100, 102)) + [110] + list(range(120, 122))
    db.sql("".join(
        f"insert into auth.users(id,email,created_at) values ('{u}','load{n}@example.test',now() - interval '1 day');"
        f"insert into auth.sessions(id,user_id) values ('{u}','{u}');"
        + ("insert into public.subscriptions(user_id,store,product_id,tier,period,status,original_transaction_id,environment,expires_at)"
           f" values ('{u}','apple','lifeos.premium.monthly','pro','monthly','active','load{n}','Production',now()+interval '1 day');"
           f"select public.ai_gateway_consent_grant('{u}','{u}','ai-text-v3',array['normal']);" if n < 100 else "")
        + (f"insert into public.encrypted_sync_records(id,user_id,record_type,schema_version,key_version,nonce_b64,ciphertext_b64,"
           f"content_hash,device_id,updated_at) values ('{record(n)}','{u}','entry',1,1,'n','first','first','device-0',now());"
           if n in records else "")
        for n in accounts + records for u in [account(n)]))


def main(argv):
    report_file = pathlib.Path(argv[argv.index("--report") + 1]) if "--report" in argv else None
    tools = replay.server_tools()
    if tools is None:
        print("UNRUN(initdb/pg_ctl yok)")
        return 77
    signal.signal(signal.SIGTERM, replay.stop)
    left = 86400 - time.time() % 86400
    if left < 900:  # A day (UTC) must not end while a shape runs.
        time.sleep(left + 1)
    try:
        with replay.Replay(tools, connections=CONNECTIONS) as db:
            db.migrate()
            prepare(db)
            run = Run(db)
            for shape in (run.steady, run.spike, run.ramp, run.cut):
                shape()
                run.check(not run.books(), f"{shape.__name__}: the books close {run.books()[:3]}")
            run.crash()
            # The reader of the books must see a wrong book, or its green says nothing.
            for wrong, undo, line in (
                    ("update ai_gateway_private.totals set held_nano_usd = held_nano_usd + 1",
                     "update ai_gateway_private.totals set held_nano_usd = held_nano_usd - 1", "held"),
                    ("update ai_gateway_private.totals set spent_nano_usd = spent_nano_usd + 1",
                     "update ai_gateway_private.totals set spent_nano_usd = spent_nano_usd - 1", "spent"),
                    ("update ai_gateway_private.spend_days set used_nano_usd = used_nano_usd + 1"
                     " where day = (select max(day) from ai_gateway_private.spend_days)",
                     "update ai_gateway_private.spend_days set used_nano_usd = used_nano_usd - 1"
                     " where day = (select max(day) from ai_gateway_private.spend_days)", "days"),
                    ("update load_probe.log set settled = not settled where id = (select min(id) from load_probe.log"
                     " where kind = 'ai' and outcome = 'reserved')",
                     "update load_probe.log set settled = not settled where id = (select min(id) from load_probe.log"
                     " where kind = 'ai' and outcome = 'reserved')", "settled"),
                    ("alter table public.encrypted_sync_records disable trigger user;"
                     f"update public.encrypted_sync_records set revision = revision + 1 where id = '{record(110)}'",
                     f"update public.encrypted_sync_records set revision = revision - 1 where id = '{record(110)}';"
                     "alter table public.encrypted_sync_records enable trigger user", "record")):
                db.sql(wrong)
                run.check(any(found.startswith(line) for found in run.books()), f"a wrong book is seen as wrong ({line})")
                db.sql(undo)
            run.check(not run.books(), "the books close again after each wrong one is undone")
    except replay.Failed as error:
        print(f"❌ {error}", file=sys.stderr)
        return 1
    print("SYNTHETIC (local stand-in on this machine, made-up accounts, no provider; durations are not a measurement"
          " of the hosted service):")
    print(json.dumps(run.report, indent=1, sort_keys=True))
    if report_file:
        report_file.write_text(json.dumps({"synthetic": True, "shapes": run.report}, indent=1, sort_keys=True) + "\n")
    return 1 if run.failures else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
