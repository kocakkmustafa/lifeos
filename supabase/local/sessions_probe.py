#!/usr/bin/env python3
"""L2-121: real tokens against the local stack. What counts as a fresh sign-in, and what ending
sessions really cuts. Run by `lifeos-local-stack.sh sessions`; keys come from stdin like in
functions_probe.py and are never written anywhere.

Time is not waited for: the sign-in time stored by Auth is moved back and the token is renewed, so
every token here is issued and signed by the local Auth itself. The one exception is `expired_copy`:
the same claims with another end time, signed with the local stack's own throwaway secret.
"""
import base64
import datetime
import hashlib
import hmac
import importlib.util
import json
import pathlib
import re
import subprocess
import sys
import time
import uuid

sys.dont_write_bytecode = True
ROOT = pathlib.Path(__file__).resolve().parents[2]


def load(path):
    spec = importlib.util.spec_from_file_location(pathlib.Path(path).stem, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


base = load("supabase/local/functions_probe.py")
ops = load("supabase/ops/end_sessions.py")
request, bearer = base.request, base.bearer
CLIENT = "l2-121-probe"


def claims_of(token):
    part = token.split(".")[1]
    return json.loads(base64.urlsafe_b64decode(part + "=" * (-len(part) % 4)))


def methods(token):
    return sorted(entry["method"] for entry in claims_of(token)["amr"])


def b64(raw):
    return base64.urlsafe_b64encode(raw).decode().rstrip("=")


def expired_copy(token, secret, seconds_ago):
    head = b64(json.dumps({"alg": "HS256", "typ": "JWT"}).encode())
    body = b64(json.dumps({**claims_of(token), "exp": int(time.time()) - seconds_ago}).encode())
    return f"{head}.{body}." + b64(hmac.new(secret.encode(), f"{head}.{body}".encode(), hashlib.sha256).digest())


def ops_run(*argv):
    """The script exactly as a person runs it; the last output line is its result."""
    done = subprocess.run([sys.executable, "-I", str(ROOT / "supabase/ops/end_sessions.py"), *argv,
                           "--target", "local"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
    if done.returncode:
        raise SystemExit(f"❌ end_sessions.py {argv[0]}: {done.stderr.strip()}")
    last = done.stdout.strip().splitlines()[-1]
    return json.loads(last) if last.startswith("{") else last


class Checks:
    def __init__(self):
        self.total = self.failed = 0

    def __call__(self, label, ok, got=""):
        self.total += 1
        self.failed += not ok
        print(f"  {'✅' if ok else '❌'} {label}{f' · {got}' if got != '' else ''}")


class Person(base.Identity):
    """A throwaway local account whose sessions can be opened in different ways."""

    def __enter__(self):
        self.login = {"email": f"probe-{uuid.uuid4()}@example.invalid", "password": f"{uuid.uuid4()}Aa1"}
        self.key = {"apikey": self.keys["ANON_KEY"]}
        status, user = request(base.API_PORT, "POST", "/auth/v1/admin/users", self.admin,
                               {**self.login, "email_confirm": True})
        if status != 200:
            raise SystemExit(f"❌ local account not created ({status})")
        self.id = user["id"]
        return self

    def session(self, answer):
        status, body = answer
        if status != 200 or "access_token" not in (body or {}):
            raise SystemExit(f"❌ no session: {status} {(body or {}).get('error_code')}")
        return body

    def password(self):
        return self.session(request(base.API_PORT, "POST", "/auth/v1/token?grant_type=password", self.key, self.login))

    def try_renew(self, session):
        return request(base.API_PORT, "POST", "/auth/v1/token?grant_type=refresh_token", self.key,
                       {"refresh_token": session["refresh_token"]})

    def renew(self, session):
        return self.session(self.try_renew(session))

    def link(self, kind, **more):
        status, body = request(base.API_PORT, "POST", "/auth/v1/admin/generate_link", self.admin,
                               {"type": kind, "email": self.login["email"], **more})
        if status != 200:
            raise SystemExit(f"❌ link {kind}: {status} {(body or {}).get('error_code')}")
        self.code = {"type": body["verification_type"], "email": self.login["email"], "token": body["email_otp"]}
        return {"type": body["verification_type"], "token_hash": body["hashed_token"]}

    def open(self, link):
        return request(base.API_PORT, "POST", "/auth/v1/verify", self.key, link)

    def aged(self, session, seconds):
        """The same session with its sign-in `seconds` ago, then renewed by Auth."""
        base.local_sql(f"update auth.mfa_amr_claims set created_at = now() - interval '{int(seconds)} seconds', "
                       f"updated_at = now() - interval '{int(seconds)} seconds' "
                       f"where session_id = '{uuid.UUID(claims_of(session['access_token'])['session_id'])}'")
        return self.renew(session)

    def rest(self, token):
        return request(base.API_PORT, "GET", "/rest/v1/subscriptions?select=user_id", {**self.key, **bearer(token)})[0]

    def account(self, token):
        return request(base.API_PORT, "GET", "/auth/v1/user", {**self.key, **bearer(token)})[0]

    def recovery_row(self, token, generation=1):
        word = lambda n: b64(uuid.uuid4().bytes + uuid.uuid4().bytes)[:n]
        status, body = request(base.API_PORT, "POST", "/rest/v1/sync_recovery_wrappers",
                               {**self.key, **bearer(token), "Prefer": "return=minimal"},
                               {"user_id": self.id, "generation": generation, "key_version": 1, "wrapper_version": 1,
                                "locator_b64": word(22), "wrapper_b64": word(40), "rotation_verifier_b64": word(43)})
        return status, (body or {}).get("code")

    def delete(self, token):
        return request(base.API_PORT, "POST", "/functions/v1/delete-account", bearer(token),
                       {"idempotencyKey": str(uuid.uuid4())}, timeout=60)


def fresh_sign_in(check, keys):
    print("— what counts as a fresh sign-in —")
    source = (ROOT / "supabase/functions/delete-account/auth_age.ts").read_text(encoding="utf-8")
    listed = set(re.findall(r'"([^"]+)"', source.split("SIGN_IN_METHODS", 1)[1].split("];", 1)[0]))
    refused = (403, "reauthentication_required")

    def answer(result):
        status, body = result
        return status, (body or {}).get("error")

    with Person(keys) as p:
        session = p.password()
        before = claims_of(session["access_token"])
        time.sleep(2)
        renewed = p.renew(session)
        after = claims_of(renewed["access_token"])
        check("a renewed token has a new issue time and the old sign-in time",
              after["iat"] > before["iat"] and after["amr"] == before["amr"], methods(renewed["access_token"]))

        for kind in ("magiclink", "recovery"):
            opened = p.session(p.open(p.link(kind)))
            check(f"{kind} link: its method is on the list", set(methods(opened["access_token"])) <= listed,
                  methods(opened["access_token"]))
        stale = p.aged(renewed, 640)
        check("sign-in 640 s ago, token renewed now: deletion asks to sign in again",
              answer(p.delete(stale["access_token"])) == refused, answer(p.delete(stale["access_token"])))
        got = p.recovery_row(stale["access_token"])
        check("… and the recovery guard refuses it", got[1] == "LS401", got)

        # Auth calls a confirmed address change `otp`; what protects is that it takes both mailboxes.
        moved = f"probe-{uuid.uuid4()}@example.invalid"
        p.link("email_change_new", new_email=moved)
        status, one = p.open({"type": "email_change", "email": moved, "token": p.code["token"]})
        check("an address change confirmed only from the new mailbox gives no session and changes nothing",
              status == 200 and "access_token" not in (one or {})
              and p.session(request(base.API_PORT, "POST", "/auth/v1/token?grant_type=password", p.key,
                                    p.login))["user"]["email"] == p.login["email"], status)

        near = p.aged(p.password(), 560)
        got = p.recovery_row(near["access_token"])
        check("sign-in 560 s ago: the recovery guard accepts it", got[0] == 201, got)
        base.local_sql(f"update auth.users set is_anonymous = true where id = '{p.id}'")
        anonymous = p.renew(p.password())
        got = p.recovery_row(anonymous["access_token"], generation=2)
        check("anonymous account, signed in now: the recovery guard refuses it",
              claims_of(anonymous["access_token"])["is_anonymous"] is True and got[1] == "LS401", got)
        base.local_sql(f"update auth.users set is_anonymous = false where id = '{p.id}'")
        near = p.aged(p.password(), 560)
        got = p.delete(near["access_token"])
        check("sign-in 560 s ago: deletion goes through", got[0] == 200 and not p.exists(), got[0])

    address = {"email": f"probe-{uuid.uuid4()}@example.invalid"}
    with Person(keys) as p:
        first, p.login["email"] = p.id, address["email"]
        opened = p.session(p.open(p.link("signup", password=p.login["password"])))
        p.id = claims_of(opened["access_token"])["sub"]
        try:
            check("sign-up link: its method is on the list", set(methods(opened["access_token"])) <= listed,
                  methods(opened["access_token"]))
        finally:
            request(base.API_PORT, "DELETE", f"/auth/v1/admin/users/{p.id}", p.admin)
            p.id = first


def reload_wait(ready, what):
    """Seconds until the API answers by its new setting."""
    start = time.monotonic()
    base.wait_until(ready, what, 60)
    return f"{time.monotonic() - start:.1f} s"


def assistant(person, token):
    """Two accesses of an assistant, made like mcp_authorize makes them: one code gets used, one stays open."""
    back, resource, challenge = "https://probe.invalid/back", "https://probe.invalid/mcp", "a" * 43
    ids = {name: uuid.uuid4().hex for name in ("used", "open")}
    code = lambda name: hashlib.sha256(ids[name].encode()).hexdigest()

    def rpc(name, headers, body):
        status, answer = request(base.API_PORT, "POST", f"/rest/v1/rpc/{name}", {**person.key, **headers}, body)
        if status not in (200, 204):
            raise SystemExit(f"❌ {name}: {status} {(answer or {}).get('message')}")
        return answer

    rpc("consent_record", bearer(token), {"p_account": person.id, "p_decisions": [
        {"purpose": "external_access", "granted": True, "textVersion": "external-v1", "scopeVersion": 1, "scope": [],
         "decidedAt": datetime.datetime.now(datetime.timezone.utc).isoformat()}]})
    base.local_sql(f"insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training) values ('{CLIENT}', 'probe', "
                   f"array['{back}'], 'US', 'https://client.example/terms', 'no') on conflict do nothing")
    for name, token_id in ids.items():
        base.local_sql(
            "insert into mcp_private.tokens(token_id, user_id, key_sha256, categories, label, expires_at, client_id, "
            "redirect_uri, resource, code_challenge, code_sha256, wrapped_key) "
            f"values ('{token_id}', '{person.id}', '{'0' * 64}', '{{health}}', 'probe', now() + interval '5 minutes', "
            f"'{CLIENT}', '{back}', '{resource}', '{challenge}', '{code(name)}', '{'A' * 80}'); "
            "insert into mcp_private.snapshots(token_id, nonce, ciphertext, byte_size) "
            f"values ('{token_id}', '{'A' * 16}', 'AAAA', 4)")
    return (lambda name: rpc("mcp_redeem", person.admin, {
                "p_code_sha256": code(name), "p_client_id": CLIENT, "p_redirect_uri": back, "p_resource": resource,
                "p_code_challenge": challenge}),
            lambda name: rpc("mcp_resolve", person.admin, {"p_token_id": ids[name], "p_resource": resource}))


def ending(check, keys):
    print("— ending sessions —")
    with Person(keys) as a, Person(keys) as b:
        phone, tablet, other = a.password(), a.password(), b.password()
        token = phone["access_token"]
        check("before: both devices and the other account work",
              [a.rest(token), a.rest(tablet["access_token"]), b.rest(other["access_token"])] == [200, 200, 200])
        recovery = a.link("recovery")
        code = a.code
        redeem, resolve = assistant(a, token)
        check("an assistant: a code opens the access, and the access reads",
              redeem("used") is not None and resolve("used") is not None)
        counted = ops_run("count", "--account", a.id)
        ended = ops_run("end", "--account", a.id)
        left = ops_run("count", "--account", a.id)
        names = ("sessions", "email_links", "email_codes", "assistant_tokens")
        check("one account: ended is what was counted, nothing is left",
              [counted[n] for n in names] == [ended[n] for n in names] == [2, 1, 1, 2]
              and [left[n] for n in names] == [0, 0, 0, 0], [ended[n] for n in names])
        for name, session in (("phone", phone), ("tablet", tablet)):
            status, body = a.try_renew(session)
            check(f"{name}: the session cannot be renewed", status == 400, (status, (body or {}).get("error_code")))
        check("the open recovery link is dead", a.open(recovery)[0] == 403, a.open(recovery)[0])
        check("the code of the same mail is dead", a.open(code)[0] == 403, a.open(code)[0])
        check("an assistant: the access is dead and an open code opens nothing",
              resolve("used") is None and redeem("open") is None and resolve("open") is None)
        check("the other account noticed nothing", b.rest(other["access_token"]) == 200
              and b.account(other["access_token"]) == 200)
        other = b.renew(other)

        life = claims_of(token)["exp"] - claims_of(token)["iat"]
        check("WITHOUT the guard the old access token still reads data", a.rest(token) == 200, f"life {life} s")
        check("Auth refuses the old access token at once", a.account(token) == 403, a.account(token))
        got = a.delete(token)
        check("account deletion refuses it at once", got[0] == 401, got[0])
        for ago, wanted in ((10, 200), (25, 200), (45, 401)):
            got = a.rest(expired_copy(token, keys["JWT_SECRET"], ago))
            check(f"an access token {ago} s past its end: {'still accepted' if wanted == 200 else 'refused'}",
                  got == wanted, got)

        def guest():
            return request(base.API_PORT, "GET", "/rest/v1/subscriptions?select=user_id",
                           {**a.key, **bearer(keys["ANON_KEY"])})

        guest_before = guest()
        try:
            ops_run("guard-on")
            took = reload_wait(lambda: a.rest(token) == 401, "guard")
            check("guard on: the old access token is refused", a.rest(token) == 401, f"after {took}")
            check("guard on: the other account, a guest and the server still work",
                  b.rest(other["access_token"]) == 200 and guest() == guest_before
                  and request(base.API_PORT, "GET", "/rest/v1/subscriptions?select=user_id", a.admin)[0] == 200, f"guest {guest_before[0]}")
            again = a.password()
            check("guard on: signing in again works", a.rest(again["access_token"]) == 200)

            ended = ops_run("end", "--all")
            check("all accounts: both are ended, the guard refuses both at once",
                  ended["sessions"] >= 2
                  and [a.rest(again["access_token"]), b.rest(other["access_token"])] == [401, 401], ended["sessions"])
            check("nobody can renew", [a.try_renew(again)[0], b.try_renew(other)[0]] == [400, 400])
            check("no session is left", ops_run("count", "--all")["sessions"] == 0)
            back = b.password()
            check("everybody can sign in again", b.rest(back["access_token"]) == 200)
        finally:
            ops_run("guard-off")
        took = reload_wait(lambda: a.rest(token) == 200, "guard off")
        check("way back: without the guard the API answers as before",
              a.rest(token) == 200 and b.rest(back["access_token"]) == 200, f"after {took}")
        ops_run("guard-clean")
        check("guard removed: the API still answers", b.rest(back["access_token"]) == 200)

        out = ops_run("count", "--all")["anonymous_accounts_left_out"]
        base.local_sql(f"update auth.users set is_anonymous = true where id = '{b.id}'")
        kept = ops_run("end", "--all")
        check("an anonymous account is left out unless asked for",
              kept["anonymous_accounts_left_out"] == out + 1 and b.try_renew(back)[0] == 200)
    base.local_sql(f"delete from mcp_private.tokens where client_id = '{CLIENT}'; "
                   f"delete from mcp_private.clients where client_id = '{CLIENT}'")


def main(argv):
    try:
        keys = json.load(sys.stdin)
        url, _ = keys["API_URL"], (keys["ANON_KEY"], keys["SERVICE_ROLE_KEY"], keys["JWT_SECRET"])
    except (ValueError, KeyError, TypeError):
        print("❌ `supabase status -o json` could not be read", file=sys.stderr)
        return 2
    if url != base.API_URL:
        print("❌ the API address is not the local LifeOS stack; nothing was called.", file=sys.stderr)
        return 3
    base.wait_until(lambda: request(base.API_PORT, "GET", "/auth/v1/health", {"apikey": keys["ANON_KEY"]})[0] == 200,
                    "Auth", 60)
    # 401 comes from the function's gate; anything 5xx means the runtime is not ready.
    base.wait_until(lambda: request(base.API_PORT, "GET", "/functions/v1/apple-asn-v2")[0] == 405,
                    "Edge Runtime", 240)
    check = Checks()
    fresh_sign_in(check, keys)
    ending(check, keys)
    print(f"checks: {check.total} · failed: {check.failed}")
    return 1 if check.failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
