#!/usr/bin/env python3
"""L2-147: 1,000 and then 1,500 made-up devices on the encrypted sync of a stand-in server.

The stand-in is an own throwaway PostgreSQL with every migration (supabase/local/replay.py): no network,
no saved project. Two devices belong to one account, so they write the same records. The devices do
not have a connection each: a small pool serves them in turn, every request with the claims and the
rights of its own account. One round of a device: read what is new (55), a new record (20),
a changed record (15), a deletion (10); after a write it reads at once, as the app does.
A write ends up to 20 ms after it got its change number, so that a number given out too early is passed by a reader.

  steady  every one of 1,000 devices has its turn, several times, in mixed order
  spike   1,500 devices over twice the connections

It is judged by what is true afterwards, never by durations, because the machine may be busy:
  - nothing a device was told is stored is missing, no version was overwritten unseen
  - a device that follows the change number during the load has every record in the end
  - no answer held a row of another account
  - the stored amount the server counts for the limit is the real one
  - the only refusals are version conflicts of two devices
Requests per second and the 95th percentile (inside the database, without the wait for a connection) are
printed as a SYNTHETIC result of this machine; a write holds the
waits of this script (10 ms before, up to 20 ms after it). They are no measurement of the hosted service. Not here: its
network, API layer and size, Realtime, the encryption on the phone, sign-in and pairing, many records in one
request, a long duration. The mix of requests and the pool are assumed.

usage: python3 -I supabase/local/sync_capacity.py [--rounds N] [--report FILE]
exit:  0 passed, 1 failed, 77 PostgreSQL server tools not found
"""
import json
import pathlib
import signal
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import replay  # noqa: E402 (the path above must be set first)

SEEDED = 20
PROBE = """
create schema capacity;
create table capacity.device(n integer primary key, account uuid not null, seen bigint not null default 0);
create table capacity.log(shape text not null, device integer not null, kind text not null, record uuid,
  outcome text not null, took_ms numeric not null,
  pid integer not null default pg_backend_pid(), at timestamptz not null default clock_timestamp());
create index on capacity.log(record);
create table capacity.have(device integer, id uuid, change bigint not null, content text, primary key (device, id));
grant usage on schema capacity to authenticated;
grant select, update on capacity.device to authenticated;
grant select, insert on capacity.log to authenticated;
grant select, insert, update on capacity.have to authenticated;

create function capacity.account(n integer) returns uuid language sql immutable as
  $$ select ('a1470000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid $$;

-- By its name it runs right after the trigger that gives the change number and before the one that counts the
-- amount: the number is taken, nothing else holds the account, the write is not yet to be seen.
create function capacity.slow_end() returns trigger language plpgsql as $$
begin
  if current_user = 'authenticated' then perform pg_sleep(coalesce(nullif(current_setting('capacity.wait', true), '')::float8, random() * 0.02)); end if;
  return new;
end $$;
create trigger trg_encrypted_sync_records_number_change_slow before insert or update on public.encrypted_sync_records
  for each row execute function capacity.slow_end();

-- One request of one device. The log row is written in its transaction.
create function capacity.request(p_shape text, p_device integer, p_kind text) returns void language plpgsql as $$
declare
  me capacity.device; t0 timestamptz := clock_timestamp(); target uuid; seen bigint; told text := 'ok'; took numeric;
begin
  select * into me from capacity.device where n = p_device;
  perform set_config('request.jwt.claims',
    json_build_object('sub', me.account, 'role', 'authenticated', 'session_id', me.account)::text, true);
  if p_kind = 'read' then
    -- A page as the app reads it, but shorter, so that a device needs several.
    with page as materialized (
      select id, change_seq, content_hash from public.encrypted_sync_records
       where user_id = me.account and change_seq > me.seen order by change_seq limit 15
    ), kept as (
      insert into capacity.have as h (device, id, change, content) select p_device, id, change_seq, content_hash from page
      on conflict (device, id) do update set change = excluded.change, content = excluded.content where h.change < excluded.change
    ), moved as (
      update capacity.device set seen = (select max(change_seq) from page) where n = p_device and exists (select 1 from page)
    ) select extract(epoch from clock_timestamp() - t0) * 1000 into took from page limit 1;
    took := coalesce(took, extract(epoch from clock_timestamp() - t0) * 1000);
    -- Asked without naming an account: the policy alone must hide the others.
    if current_user <> 'authenticated' or exists (select 1 from public.encrypted_sync_records where user_id <> me.account) then
      told := 'FOREIGN';
    end if;
  elsif p_kind = 'new' then
    target := gen_random_uuid();
    insert into public.encrypted_sync_records (id, user_id, record_type, schema_version, key_version, nonce_b64,
        ciphertext_b64, content_hash, device_id, updated_at)
      values (target, me.account, 'entry', 1, 1, 'n', repeat('c', 200 + (random() * 800)::int), target::text,
              'device-' || p_device, now());
  else
    select id, revision into target, seen from public.encrypted_sync_records
     where record_type = 'entry' and user_id = me.account order by id offset floor(random() * 3) limit 1;
    perform pg_sleep(0.01); -- the way from the phone's reading to its writing
    if target is null then
      told := 'nothing';
    else
      begin
        update public.encrypted_sync_records
           set revision = seen + 1, content_hash = gen_random_uuid()::text, device_id = 'device-' || p_device, updated_at = now(),
               record_type = case when p_kind = 'delete' then 'tombstone' else record_type end,
               deleted_at = case when p_kind = 'delete' then now() end,
               ciphertext_b64 = case when p_kind = 'delete' then 't' else repeat('u', 200 + (random() * 800)::int) end
         where id = target;
      exception when sqlstate 'PT409' then
        told := 'conflict';
      end;
    end if;
  end if;
  insert into capacity.log(shape, device, kind, record, outcome, took_ms)
    values (p_shape, p_device, p_kind, target, told, coalesce(took, extract(epoch from clock_timestamp() - t0) * 1000));
end $$;

-- One connection of the pool: it serves its share of the devices, in another order in every round. The two devices
-- of an account come at about the same time over two connections, so they meet on the same records.
create procedure capacity.serve(p_shape text, p_worker integer, p_workers integer, p_devices integer, p_rounds integer)
language plpgsql as $$
declare d integer; dice float8; what text;
begin
  for r in 1..p_rounds loop
    for d in select n from generate_series(1, p_devices) n 
              where ((n + 1) / 2 + (n % 2) * (p_workers / 2) + r) % p_workers = p_worker order by md5(((n + 1) / 2) || '/' || r) loop
      dice := random() * 100;
      what := case when dice < 55 then 'read' when dice < 75 then 'new' when dice < 90 then 'change' else 'delete' end;
      perform capacity.request(p_shape, d, what);
      commit;
      if what <> 'read' then
        perform capacity.request(p_shape, d, 'read');
        commit;
      end if;
    end loop;
  end loop;
end $$;
grant execute on all routines in schema capacity to authenticated;
"""


class Run:
    def __init__(self, db):
        self.db, self.failures, self.report = db, [], {}

    def check(self, held, what):
        print("✅" if held else "❌", what, flush=True)
        if not held:
            self.failures.append(what)

    def number(self, text):
        return int(self.db.sql(text) or 0)

    def shape(self, name, devices, workers, rounds):
        gate = self.db.gate()
        clients = [subprocess.Popen(
            [str(self.db.tools / "psql"), "-X", "-q", "-At", "-h", str(self.db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1", *self.db.at_gate(gate), "-c", "set role authenticated",
             "-c", f"call capacity.serve('{name}', {w}, {workers}, {devices}, {rounds})"],
            env=dict(self.db.env, PGAPPNAME=f"capacity-{w}"), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
            for w in range(workers)]
        self.db.open_gate(gate, clients)
        answers = [(p.communicate()[0].strip(), p.returncode) for p in clients]
        self.check(not [a for a, code in answers if code], f"{name}: every connection ended normally"
                   f" {[a[:300] for a, code in answers if code][:1]}")
        served = self.number(f"select count(distinct device) from capacity.log where shape = '{name}'")
        asked = self.number(f"select count(*) from capacity.log where shape = '{name}'")
        writes = self.number(f"select count(*) from capacity.log where shape = '{name}' and kind <> 'read'")
        busy = self.number(f"select count(distinct pid) from capacity.log where shape = '{name}'")
        self.check(busy == workers, f"{name}: {busy} connections were at work")
        self.check(served == devices and asked == devices * rounds + writes, f"{name}: {served} devices, {asked} requests")
        told = self.db.sql(f"select kind || ' ' || outcome || ' ' || count(*) from capacity.log where shape = '{name}'"
                           " group by kind, outcome order by 1").splitlines()
        self.check(all(t.split()[1] in ("ok", "conflict") for t in told), f"{name}: answers {told}")
        self.report[name] = {
            "devices": devices, "connections": workers, "answers": told,
            "requests_per_second": float(self.db.sql(
                "select round(count(*) / greatest(extract(epoch from max(at) - min(at)), 0.001), 1) from capacity.log"
                f" where shape = '{name}'")),
            "p95_ms": {line.split()[0]: float(line.split()[1]) for line in self.db.sql(
                "select kind || ' ' || round((percentile_cont(0.95) within group (order by took_ms))::numeric, 1)"
                f" from capacity.log where shape = '{name}' group by kind").splitlines()}}

    def problems(self):
        """What is not as the devices were told, as one line per kind of fault."""
        found = []
        for name, text in {
                "a stored record is missing": "select count(*) from capacity.log l where l.kind = 'new' and l.outcome = 'ok'"
                " and not exists (select 1 from public.encrypted_sync_records e where e.id = l.record)",
                "a version was overwritten unseen": "select count(*) from public.encrypted_sync_records e where e.revision <> 1 +"
                " (select count(*) from capacity.log l where l.record = e.id and l.kind in ('change', 'delete') and l.outcome = 'ok')",
                "a record nobody was told about": "select abs(count(*) - (select count(*) from capacity.log where kind = 'new'"
                f" and outcome = 'ok') - (select count(distinct account) * {SEEDED} from capacity.device))"
                " from public.encrypted_sync_records",
                "a device lacks a version": "select count(*) from capacity.device d join public.encrypted_sync_records e"
                " on e.user_id = d.account left join capacity.have h on h.device = d.n and h.id = e.id"
                " where h.content is distinct from e.content_hash",
                "two changes with one number": "select count(*) from (select 1 from public.encrypted_sync_records"
                " group by user_id, change_seq having count(*) > 1) x",
                "the counted amount is wrong": "select ops_private.encrypted_sync_recount()"}.items():
            count = self.number(text)
            if count:
                found.append(f"{name} ({count})")
        return found

    def one_conflict(self):
        """Two devices change the same version one after the other: the second one is told."""
        self.db.sql("""set role authenticated; do $$
declare mine capacity.device; r record;
begin
  select * into mine from capacity.device where n = 1;
  perform set_config('request.jwt.claims',
    json_build_object('sub', mine.account, 'role', 'authenticated', 'session_id', mine.account)::text, true);
  select id, revision into r from public.encrypted_sync_records
   where user_id = mine.account and record_type = 'entry' order by id limit 1;
  for d in 1..2 loop
    begin
      update public.encrypted_sync_records set revision = r.revision + 1, content_hash = gen_random_uuid()::text,
        device_id = 'device-' || d, updated_at = now() where id = r.id;
      insert into capacity.log(shape, device, kind, record, outcome, took_ms) values ('two', d, 'change', r.id, 'ok', 0);
    exception when sqlstate 'PT409' then
      insert into capacity.log(shape, device, kind, record, outcome, took_ms) values ('two', d, 'change', r.id, 'conflict', 0);
    end;
  end loop;
end $$""")
        told = self.db.sql("select string_agg(device || ' ' || outcome, ', ' order by device) from capacity.log where shape = 'two'")
        self.check(told.strip() == "1 ok, 2 conflict", f"two devices, one version: {told.strip()}")

    def slow_write(self):
        """Two locks keep the writes of an account apart (the erasure guard and the change number); without both this
        fails. One device takes a number and ends late; the other one writes and reads meanwhile. What the
        first one wrote must not lie behind the place the second one has read to (seen by catch_up and problems)."""
        slow = subprocess.Popen(
            [str(self.db.tools / "psql"), "-X", "-q", "-At", "-h", str(self.db.dir), "-U", "postgres", "-d", "postgres",
             "-v", "ON_ERROR_STOP=1", "-c", "set capacity.wait = '1.5'", "-c", "set role authenticated",
             "-c", "select capacity.request('slow', 1, 'new')"],
            env=dict(self.db.env, PGAPPNAME="capacity-slow"), stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        for _ in range(100):
            if self.number("select count(*) from pg_stat_activity where application_name = 'capacity-slow'"
                           " and wait_event = 'PgSleep'"):
                break
            time.sleep(0.01)
        else:
            self.check(False, "the slow write was not met at work")
        for kind in ("new", "read"):
            self.db.sql(f"set role authenticated; select capacity.request('slow', 2, '{kind}')")
        out = slow.communicate()[0]
        self.check(slow.returncode == 0, f"a slow write ended {out.strip()[:200]}")
        self.check(self.number("select count(*) from capacity.device d join capacity.log l on l.shape = 'slow' and l.kind = 'new'"
                               " and l.device = 1 join public.encrypted_sync_records e on e.id = l.record left join capacity.have h"
                               " on h.device = 2 and h.id = e.id where d.n = 2 and d.seen >= e.change_seq and h.id is null") == 0,
                   "a number given out before the end of a slow write is not passed by a reader")

    def catch_up(self):
        """Every device reads on from where the load left it, until nothing is new."""
        for _ in range(100):
            behind = self.number("select count(*) from capacity.device d where exists (select 1 from"
                                 " public.encrypted_sync_records e where e.user_id = d.account and e.change_seq > d.seen)")
            if not behind:
                self.check(not self.number("select count(*) from capacity.log where shape = 'after' and outcome <> 'ok'"),
                           "no device was given a row of another account while it read on")
                return
            self.db.sql("set role authenticated; do $$ declare d integer; begin for d in select n from capacity.device loop"
                        " perform capacity.request('after', d, 'read'); end loop; end $$")
        self.check(False, "a device never came to the end of its pages")


def prepare(db, devices):
    db.sql(PROBE)
    accounts = f"generate_series(1, {(devices + 1) // 2}) a"
    db.sql(f"insert into auth.users(id, email, created_at) select capacity.account(a), 'sync' || a || '@example.test',"
           f" now() - interval '1 day' from {accounts};"
           f"insert into auth.sessions(id, user_id) select capacity.account(a), capacity.account(a) from {accounts};"
           f"insert into capacity.device(n, account) select n, capacity.account((n + 1) / 2) from generate_series(1, {devices}) n;"
           "insert into public.encrypted_sync_records(id, user_id, record_type, schema_version, key_version, nonce_b64,"
           " ciphertext_b64, content_hash, device_id, updated_at)"
           " select gen_random_uuid(), capacity.account(a), 'entry', 1, 1, 'n', repeat('s', 400), a || '/' || i, 'device-0', now()"
           f" from {accounts}, generate_series(1, {SEEDED}) i; analyze")


def main(argv):
    def given(name, default):
        return argv[argv.index(name) + 1] if name in argv else default
    rounds, report = int(given("--rounds", 6)), given("--report", None)
    tools = replay.server_tools()
    if tools is None:
        print("UNRUN(initdb/pg_ctl yok)")
        return 77
    signal.signal(signal.SIGTERM, replay.stop)
    started = time.monotonic()
    try:
        with replay.Replay(tools, connections=40) as db:
            db.migrate()
            prepare(db, 1500)
            print(f"ready after {time.monotonic() - started:.0f} s", flush=True)
            run = Run(db)
            run.shape("steady", 1000, 12, rounds)
            run.shape("spike", 1500, 24, max(1, rounds // 2))
            run.one_conflict()
            run.slow_write()
            run.catch_up()
            met = run.number("select count(*) from capacity.log where outcome = 'conflict'")
            run.check(met > 0, f"two devices met on one record {met} times, and one of them was told")
            wrong = run.problems()  # asked once: the recount repairs the amount it finds wrong
            run.check(not wrong, f"what the devices were told is what the server holds {wrong}")
            # The reader must see a wrong state, or its green says nothing.
            off, on = (f"alter table public.encrypted_sync_records {w} trigger user;" for w in ("disable", "enable"))
            one = "(select record from capacity.log where kind = 'new' and outcome = 'ok' order by at desc limit 1)"
            for wrong, line in ((f"{off} update public.encrypted_sync_records set revision = revision + 1 where id = {one}; {on}",
                                 "a version was overwritten"),
                                (f"update capacity.have set content = 'x' where id = {one}", "a device lacks"),
                                ("update ops_private.encrypted_sync_usage set stored_bytes = stored_bytes + 1"
                                 " where user_id = capacity.account(1)", "the counted amount"),
                                (f"{off} delete from public.encrypted_sync_records where id = {one}; {on}", "a stored record is")):
                db.sql(wrong)
                run.check(any(p.startswith(line) for p in run.problems()), f"a wrong state is seen as wrong ({line})")
            db.sql("alter table public.encrypted_sync_records disable row level security; set role authenticated;"
                   " select capacity.request('open', 1, 'read')")
            run.check(run.number("select count(*) from capacity.log where shape = 'open' and outcome = 'FOREIGN'") == 1,
                      "a row of another account is seen as wrong")
    except replay.Failed as error:
        print(f"❌ {error}", file=sys.stderr)
        return 1
    run.report["seconds_in_all"] = round(time.monotonic() - started)
    print("SYNTHETIC (local stand-in on this machine, made-up accounts; not a measurement of the hosted service):")
    print(json.dumps(run.report, indent=1, sort_keys=True))
    if report:
        pathlib.Path(report).write_text(json.dumps({"synthetic": True, **run.report}, indent=1, sort_keys=True) + "\n")
    return 1 if run.failures else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
