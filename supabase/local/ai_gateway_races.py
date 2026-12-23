#!/usr/bin/env python3
"""L2-113, L2-114: AI requests that arrive at the same moment, each on its own connection.

Questions, asked of the real functions: does one account ever pass its limit of the day, do many accounts
together ever pass the budget, is one id ever admitted twice, and is a request without an answer ever charged
twice when it is closed many times at once, or while its late answer arrives? The first four are asked again
of the same functions without their locks, where the answer must be wrong; otherwise the requests did not
really meet and the test proves nothing.

Own throwaway cluster like supabase/local/replay.py: no container, no network, no saved project.

usage: python3 -I supabase/local/ai_gateway_races.py
exit:  0 passed, 1 failed, 77 PostgreSQL server tools not found
"""
import pathlib
import signal
import subprocess
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import replay  # noqa: E402

AT_ONCE = 15  # The cluster takes 20 connections.
RESERVE = "public.ai_gateway_reserve(uuid,uuid,uuid,text,uuid,text,boolean)"


def who(n):
    return f"11310000-0000-4000-8000-{n:012d}", f"11320000-0000-4000-8000-{n:012d}"


def ask(n, request="gen_random_uuid()"):
    user, session = who(n)
    return (f"select public.ai_gateway_reserve_consented('{user}','{session}',{request},repeat('a',64),"
            "(public.ai_gateway_policy()->>'version')::uuid,'ask','ai-text-v2',array['normal'])->>'outcome'")


def together(db, calls):
    """Every connection is open and waits for the same moment, then all call at once."""
    moment = db.sql("select clock_timestamp() + interval '4 seconds'")
    running = [subprocess.Popen(
        [str(db.tools / "psql"), "-X", "-q", "-At", "-h", str(db.dir), "-U", "postgres", "-d", "postgres",
         "-v", "ON_ERROR_STOP=1", "-c", "set role service_role",
         "-c", f"do $$ begin perform pg_sleep_until('{moment}'); end $$", "-c", call],
        env=db.env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True) for call in calls]
    return [p.communicate()[0].strip() for p in running]


def prepare(db):
    db.sql("delete from ai_gateway_private.requests; delete from ai_gateway_private.spend_days;"
           "update ai_gateway_private.totals set held_nano_usd = 0, spent_nano_usd = 0;"
           "update ai_gateway_private.policy set enabled = true, requests_per_minute = 60, concurrent_requests = 4,"
           " global_concurrent_requests = 64, daily_budget_nano_usd = 1000000000")


def day_limit(db):
    """18 of 20 are used and 15 more arrive: two get in."""
    prepare(db)
    user, session = who(1)
    db.sql("insert into ai_gateway_private.requests(user_id,request_id,session_id,digest,policy_version,task,billing_snapshot,"
           " state,reserved_nano_usd,cost_nano_usd,settled_at,plan,created_at)"
           f" select '{user}',gen_random_uuid(),'{session}',repeat('b',64),gen_random_uuid(),'ask','{{}}','succeeded',1,1,now(),"
           " 'paid',now() from generate_series(1,18)")
    answers = together(db, [ask(1)] * AT_ONCE)
    total = int(db.sql(f"select count(*) from ai_gateway_private.requests where user_id = '{user}'"))
    return answers.count("reserved") == 2 and total == 20, f"{total} of 20 {sorted(set(answers))}"


def budget(db):
    """Money for five full reserves and fifteen accounts: five get in."""
    prepare(db)
    db.sql("update ai_gateway_private.policy p set daily_budget_nano_usd ="
           " 5 * ai_gateway_private.estimated_reserve(to_jsonb(p), p.max_input_estimate_tokens)")
    answers = together(db, [ask(n) for n in range(1, AT_ONCE + 1)])
    inside = db.sql("select sum(d.used_nano_usd) <= max(p.daily_budget_nano_usd) and sum(d.used_nano_usd) = max(t.held_nano_usd)"
                    " from ai_gateway_private.spend_days d, ai_gateway_private.policy p, ai_gateway_private.totals t")
    return answers.count("reserved") == 5 and inside == "t", f"{answers.count('reserved')} of 5 {sorted(set(answers))}"


def one_id(db):
    """The same id fifteen times at once: one goes to the provider, the others learn that it is open."""
    prepare(db)
    answers = together(db, [ask(1, "'11330000-0000-4000-8000-000000000001'")] * AT_ONCE)
    rows = db.sql("select count(*) from ai_gateway_private.requests")
    return (answers.count("reserved"), answers.count("pending"), rows) == (1, AT_ONCE - 1, "1"), f"{sorted(set(answers))[:3]}"


def left_open(db):
    """A request whose function died after the count, eleven minutes ago. Returns its call arguments and its estimate."""
    prepare(db)
    user, _ = who(1)
    request = "11330000-0000-4000-8000-000000000002"
    if db.sql("set role service_role;" + ask(1, f"'{request}'")) != "reserved":
        raise replay.Failed("no request to leave open")
    lease = db.sql(f"select lease from ai_gateway_private.requests where request_id = '{request}'")
    call = f"'{user}','{request}','{lease}'"
    db.sql(f"select public.ai_gateway_estimate_reservation({call},10);"
           "update ai_gateway_private.requests set created_at = now() - interval '11 minutes'")
    return call, request, db.sql("select reserved_nano_usd from ai_gateway_private.requests")


def books(db):
    return db.sql("select t.held_nano_usd || ' ' || t.spent_nano_usd || ' ' || (select sum(used_nano_usd) from ai_gateway_private.spend_days)"
                  " || ' ' || (select string_agg(state, ',') from ai_gateway_private.requests) from ai_gateway_private.totals t")


def closing(db):
    """Fifteen runs close the same request: charged once."""
    _, _, estimate = left_open(db)
    answers = together(db, ["select ai_gateway_private.close_open_requests()"] * AT_ONCE)
    seen = books(db)
    return seen == f"0 {estimate} {estimate} uncertain" and answers.count("1") == 1, f"estimate {estimate}, books {seen}"


def late_answer(db):
    """Closing, the late settlement and a repeat with the same id at once: one charge, the estimate or the real cost."""
    call, request, estimate = left_open(db)
    late = f"select public.ai_gateway_settle_usage({call},'{{\"inputTokens\":10,\"outputTokens\":1}}')"
    answers = together(db, ["select ai_gateway_private.close_open_requests()", late, ask(1, f"'{request}'")] * (AT_ONCE // 3))
    seen = books(db)
    cost = db.sql("select ai_gateway_private.actual_usage_cost(billing_snapshot,10,1) from ai_gateway_private.requests")
    return seen in (f"0 {estimate} {estimate} uncertain", f"0 {cost} {cost} succeeded") and "reserved" not in answers, f"books {seen}"


def without_lock(db):
    """The same body, only without the row locks and with a short pause before the row is written."""
    body = db.sql(f"select pg_get_functiondef('{RESERVE}'::regprocedure)")
    insert = "  insert into ai_gateway_private.requests("
    if body.count("where singleton for update") != 2 or body.count(insert) != 1:
        raise replay.Failed("the function looks different: the counter-check has to be adapted")
    db.sql(body.replace("where singleton for update", "where singleton").replace(
        insert, "  perform pg_sleep(0.5);\n" + insert))
    body = db.sql("select pg_get_functiondef('ai_gateway_private.close_open_requests()'::regprocedure)")
    lines = ("where singleton for update", "     for update skip locked\n", "    closed := closed + 1;")
    if any(body.count(line) != 1 for line in lines):
        raise replay.Failed("the closing function looks different: the counter-check has to be adapted")
    db.sql(body.replace(lines[0], "where singleton").replace(lines[1], "").replace(lines[2], "    perform pg_sleep(0.5);\n" + lines[2]))


def main():
    tools = replay.server_tools()
    if tools is None:
        print("UNRUN(initdb/pg_ctl yok)")
        return 77
    signal.signal(signal.SIGTERM, replay.stop)
    left = 86400 - time.time() % 86400
    if left < 120:  # A day (UTC) must not end between two requests.
        time.sleep(left + 1)
    wrong = 0
    try:
        with replay.Replay(tools) as db:
            db.migrate()
            db.sql("".join(
                f"insert into auth.users(id,email) values ('{u}','race{n}@example.test');"
                f"insert into auth.sessions(id,user_id) values ('{s}','{u}');"
                "insert into public.subscriptions(user_id,store,product_id,tier,period,status,original_transaction_id,environment,expires_at)"
                f" values ('{u}','apple','lifeos.premium.monthly','pro','monthly','active','race{n}','Production',now()+interval '1 day');"
                f"select public.ai_gateway_consent_grant('{u}','{s}','ai-text-v2',array['normal']);"
                for n in range(1, AT_ONCE + 1) for u, s in [who(n)]))
            for locked in (True, False):
                if not locked:
                    without_lock(db)
                for question in (day_limit, budget, one_id, closing) + ((late_answer,) if locked else ()):
                    held, seen = question(db)
                    wrong += held != locked
                    print("✅" if held == locked else "❌", question.__name__,
                          "holds" if held else "is passed", "with the lock" if locked else "without the lock", seen, flush=True)
    except replay.Failed as error:
        print(f"❌ {error}", file=sys.stderr)
        return 1
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
