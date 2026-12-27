#!/usr/bin/env python3
"""L2-106 — her etkin Edge Function yerelde en az bir kez çağrılır (yalnız stdlib).

Anahtarlar argümanla ya da ortamla değil stdin'den gelir ve hiçbir yere yazılmaz:
  supabase status -o json | python3 -I supabase/local/functions_probe.py [kayıt dosyası]

Üç çalışma ortamı:
  edge  yerel Edge Runtime, API kapısı üzerinden (`supabase functions serve`): platformun
        verify_jwt denetimi ve işlevin kendisi.
  deno  ai-gateway ve mcp. transport.ts dosyaları https olmayan SUPABASE_URL'i reddeder;
        yerel Edge Runtime ise http://kong:8000 verir. Bu yüzden ikisi edge'de kapalı (503)
        kalır ve aynı index.ts burada `deno run` ile, 127.0.0.1'deki bir https aracısının
        arkasında çalıştırılır. Deno'nun ağ izni yalnız iki yerel porttur: sağlayıcıya çıkamaz.
  rest  ops-alarm'ın çağırdığı veritabanı fonksiyonları, PostgREST üzerinden.

Sağlayıcı anahtarı verilmez; beklenen yanıt belgelenmiş reddir.
Çıkış: 0 hepsi beklendiği gibi · 1 sapma · 2 ortam hazır değil · 3 adres yerel değil
"""
import datetime
import hashlib
import http.client
import http.server
import json
import os
import pathlib
import re
import shutil
import socket
import ssl
import subprocess
import sys
import tempfile
import threading
import time
import tomllib
import urllib.parse
import uuid

ROOT = pathlib.Path(__file__).resolve().parents[2]
API_PORT, DB_PORT, TLS_PORT, DENO_PORT = 3110, 3111, 3120, 3121
API_URL = f"http://127.0.0.1:{API_PORT}"
DB_URL = f"postgresql://postgres:postgres@127.0.0.1:{DB_PORT}/postgres"
FUNCTIONS = ("ai-gateway", "apple-asn-v2", "delete-account", "google-rtdn", "mcp", "ops-alarm")


def declared_functions(root=ROOT):
    """Dizindeki ve config.toml'daki işlevler; ikisi farklıysa hata."""
    on_disk = {p.parent.name for p in (root / "supabase/functions").glob("*/index.ts")}
    config = tomllib.loads((root / "supabase/config.toml").read_text(encoding="utf-8"))
    in_config = set(config.get("functions", {}))
    if on_disk != in_config:
        raise SystemExit(f"❌ işlev dizinleri ile config.toml farklı: {sorted(on_disk ^ in_config)}")
    return on_disk


def request(port, method, path, headers=None, body=None, timeout=30, form=None):
    """Yalnız 127.0.0.1'e; vekil sunucu ve yönlendirme izlenmez (http.client ikisini de yapmaz)."""
    conn = http.client.HTTPConnection("127.0.0.1", port, timeout=timeout)
    try:
        data = None if body is None else json.dumps(body).encode()
        kind = "application/json"
        if form is not None:
            data, kind = urllib.parse.urlencode(form).encode(), "application/x-www-form-urlencoded"
        conn.request(method, path, data, {**({"Content-Type": kind} if data else {}), **(headers or {})})
        res = conn.getresponse()
        raw = res.read()
    finally:
        conn.close()
    try:
        return res.status, json.loads(raw)
    except ValueError:
        return res.status, None


def bearer(token):
    return {"Authorization": f"Bearer {token}"}


class Results:
    def __init__(self):
        self.lines, self.failed, self.seen = [], 0, set()

    def check(self, runtime, function, label, answer, status, error=None, accept=None):
        """error: beklenen {"error": ...} kodu · accept: başarı gövdesinin sınaması."""
        got_status, body = answer
        got_error = body.get("error") if isinstance(body, dict) else None
        ok = got_status == status and (error is None or got_error == error) \
            and (accept is None or bool(accept(body)))
        shown = f" {got_error}" if isinstance(got_error, str) else ""
        line = f"{runtime} · {function} · {label} · {got_status}{shown}"
        self.seen.add(function)
        self.lines.append(line)
        if ok:
            print(f"  ✅ {line}")
        else:
            self.failed += 1
            print(f"  ❌ {line} (beklenen {status}{' ' + error if error else ''})")


class Identity:
    """Atılabilir yerel hesap; parola çalışma anında üretilir ve yazılmaz."""

    def __init__(self, keys):
        self.keys = keys
        self.admin = {"apikey": keys["SERVICE_ROLE_KEY"], **bearer(keys["SERVICE_ROLE_KEY"])}

    def __enter__(self):
        login = {"email": f"probe-{uuid.uuid4()}@example.invalid", "password": f"{uuid.uuid4()}Aa1"}
        status, user = request(API_PORT, "POST", "/auth/v1/admin/users", self.admin,
                               {**login, "email_confirm": True})
        if status != 200:
            raise SystemExit(f"❌ yerel deneme hesabı açılamadı ({status})")
        self.id = user["id"]
        status, session = request(API_PORT, "POST", "/auth/v1/token?grant_type=password",
                                  {"apikey": self.keys["ANON_KEY"]}, login)
        if status != 200:
            self.__exit__()
            raise SystemExit(f"❌ yerel deneme hesabı oturum açamadı ({status})")
        self.auth = bearer(session["access_token"])
        return self

    def exists(self):
        return request(API_PORT, "GET", f"/auth/v1/admin/users/{self.id}", self.admin)[0] == 200

    def __exit__(self, *_):
        status, _body = request(API_PORT, "DELETE", f"/auth/v1/admin/users/{self.id}", self.admin)
        if status not in (200, 404):
            print(f"⚠ yerel deneme hesabı silinemedi ({status})", file=sys.stderr)


def wait_until(ready, what, seconds):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        try:
            if ready():
                return
        except (OSError, http.client.HTTPException):
            pass
        time.sleep(1)
    print(f"❌ {what} {seconds} sn içinde hazır olmadı", file=sys.stderr)
    raise SystemExit(2)


# ── edge ────────────────────────────────────────────────────────────────────
def probe_edge(results, keys):
    def call(path, headers=None, body=None, method="POST"):
        return request(API_PORT, method, f"/functions/v1/{path}", headers, body, timeout=60)

    anon = bearer(keys["ANON_KEY"])
    wait_until(lambda: request(API_PORT, "GET", "/auth/v1/health", {"apikey": keys["ANON_KEY"]})[0] == 200,
               "Auth", 60)
    # İlk çağrı npm paketlerini indirebilir. 405'i işlevin kendisi döner (GET kabul etmez).
    for name in ("apple-asn-v2", "google-rtdn"):
        wait_until(lambda: call(name, method="GET")[0] == 405, f"{name} (Edge Runtime)", 240)

    with Identity(keys) as user:
        c = lambda *a, **k: results.check("edge", *a, **k)
        name = "apple-asn-v2"
        c(name, "webhook, imzasız gövde", call(name, body={}), 400, "missing_signed_payload")
        c(name, "webhook, sahte imza", call(name, body={"signedPayload": "a.b.c"}), 400, "invalid_signature")
        c(name, "/verify, kimliksiz", call(f"{name}/verify", body={"transactionId": "1"}), 401, "unauthorized")
        c(name, "/verify, anon anahtar", call(f"{name}/verify", anon, {"transactionId": "1"}), 401, "unauthorized")
        c(name, "/verify, kullanıcı, bozuk istek", call(f"{name}/verify", user.auth, {"transactionId": "x"}),
          400, "invalid_transaction_id")
        c(name, "/verify, kullanıcı, mağaza anahtarı yok",
          call(f"{name}/verify", user.auth, {"transactionId": "1"}), 502, "store_api_failed")

        name = "google-rtdn"
        purchase = {"purchaseToken": "local-probe", "productId": "lifeos.premium.monthly"}
        c(name, "webhook, kimliksiz", call(name, body={}), 401, "unauthorized")
        c(name, "webhook, kullanıcı JWT'si, Google ayarı yok", call(name, user.auth, {}), 401, "unauthorized")
        c(name, "/verify, kimliksiz", call(f"{name}/verify", body=purchase), 401, "unauthorized")
        c(name, "/verify, anon anahtar", call(f"{name}/verify", anon, purchase), 401, "unauthorized")
        c(name, "/verify, kullanıcı, bozuk istek", call(f"{name}/verify", user.auth, {"purchaseToken": ""}),
          400, "invalid_purchase_token")
        c(name, "/verify, kullanıcı, mağaza anahtarı yok",
          call(f"{name}/verify", user.auth, purchase), 502, "store_api_failed")

        # verify_jwt=true: kimliksiz çağrıyı platform, anon anahtarı işlev reddetmeli.
        name = "delete-account"
        c(name, "kimliksiz (platform)", call(name, body={}), 401,
          accept=lambda b: (b or {}).get("error") != "Missing authorization header")  # işlevin kendi reddi değil
        c(name, "anon anahtar (işlev)", call(name, anon, {}), 401, "Invalid token")
        c(name, "kullanıcı", call(name, user.auth, {"idempotencyKey": str(uuid.uuid4())}), 200,
          accept=lambda b: b["success"] is True and b["userId"] == user.id and not user.exists())

    with Identity(keys) as user:
        # Bilinen boşluk: https şartı yüzünden ikisi de yerel Edge Runtime'da kapalı. Kapandığında
        # bu satırlar düşer; o zaman aşağıdaki deno vakaları buraya taşınır.
        c("ai-gateway", "kimliksiz (platform)", call("ai-gateway", body={}), 401)
        c("ai-gateway", "kullanıcı; http yüzünden kapalı",
          call("ai-gateway", user.auth, method="DELETE"), 503, "gateway_disabled")
        c("mcp", "kimliksiz; http yüzünden kapalı", call("mcp", body={}), 503, "unavailable")
        # Posta değerleri yerel ayarda hiç yok: işlev kapalı kalmalı, posta çıkmamalı.
        c("ops-alarm", "değerleri yok", call("ops-alarm", body={}), 503, "unavailable")


# ── rest ────────────────────────────────────────────────────────────────────
def probe_rest(results, keys):
    """Alarm işlevinin çağırdığı fonksiyonlar, onun geldiği yoldan: PostgREST, safeupdate yüklü.

    psql ve pg_cron o modülü yüklemez; koşulsuz bir UPDATE orada geçer, burada düşer.
    """
    def call(method, path, body=None):
        key = keys["SERVICE_ROLE_KEY"]
        return request(API_PORT, method, f"/rest/v1/{path}", {"apikey": key, **bearer(key)}, body)

    c = lambda *a, **k: results.check("rest", "ops-alarm", *a, **k)
    # Önce modülün gerçekten yüklü olduğu. Görev rolünün bu tabloda hakkı yok: yüklü değilse de satır silinmez.
    c("koşulsuz silme reddedilir (safeupdate yüklü)", call("DELETE", "trackers"), 400,
      accept=lambda b: b["code"] == "21000")
    # Her tur aynı yerden başlar: bekleyen bildirim var, kimse almamış.
    local_sql("select pg_advisory_xact_lock(1480, 1);"  # Yerel görev tam bu anda bakıyorsa önce o biter.
              " delete from ops_private.alarms where id is not null; delete from ops_private.accepted_rights where line is not null;"
              " update ops_private.watcher set lease = null, lease_until = null where singleton;"
              " select ops_private.check_alarms()")
    for name, more in (("ops_alarm_failed", {"p_code": 0}), ("ops_alarm_sent", {})):
        taken = call("POST", "rpc/ops_alarm_take", {})
        c(f"ops_alarm_take, sonra {name}", taken, 200, accept=lambda b: b["lease"] and b["notices"])
        lease = (taken[1] or {}).get("lease") or str(uuid.uuid4())
        c(name, call("POST", f"rpc/{name}", {"p_lease": lease, **more}), 200, accept=lambda b: b is True)
    c("ops_call_refused", call("POST", "rpc/ops_call_refused", {"p_source": "mcp", "p_count": 1}), 200,
      accept=lambda b: b is True)
    c("ops_alarm_status", call("POST", "rpc/ops_alarm_status", {}), 200, accept=lambda b: b["mailOn"] is False)


# ── deno ────────────────────────────────────────────────────────────────────
class TlsShim(http.server.BaseHTTPRequestHandler):
    """https://127.0.0.1:3120 → http://127.0.0.1:3110; başka hedefi yoktur."""

    def forward(self):
        length = int(self.headers.get("content-length") or 0)
        conn = http.client.HTTPConnection("127.0.0.1", API_PORT, timeout=30)
        try:
            keep = {k: v for k, v in self.headers.items() if k.lower() in ("apikey", "authorization", "content-type")}
            conn.request(self.command, self.path, self.rfile.read(length) or None, keep)
            res = conn.getresponse()
            data = res.read()
        finally:
            conn.close()
        self.send_response(res.status)
        self.send_header("Content-Type", res.getheader("Content-Type") or "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    do_GET = do_POST = forward

    def log_message(self, *_):
        pass


def deno_command(name):
    return ["deno", "run", "--no-prompt", "--no-remote", "--no-npm",
            f"--allow-net=127.0.0.1:{TLS_PORT},127.0.0.1:{DENO_PORT}",
            "--allow-env=SUPABASE_URL,SUPABASE_SERVICE_ROLE_KEY,SUPABASE_SECRET_KEYS,ANTHROPIC_API_KEY",
            "--unsafely-ignore-certificate-errors=127.0.0.1",
            "--config", f"supabase/functions/{name}/deno.json", f"supabase/functions/{name}/index.ts"]


class DenoFunction:
    def __init__(self, name, keys):
        self.name = name
        # Ortam sıfırdan kurulur: kabuktaki bir sağlayıcı anahtarı işleve ulaşamaz.
        self.env = {k: os.environ[k] for k in ("PATH", "HOME", "DENO_DIR", "TMPDIR") if k in os.environ}
        self.env.update(SUPABASE_URL=f"https://127.0.0.1:{TLS_PORT}", NO_COLOR="1",
                        SUPABASE_SERVICE_ROLE_KEY=keys["SERVICE_ROLE_KEY"],
                        DENO_SERVE_ADDRESS=f"tcp:127.0.0.1:{DENO_PORT}")

    def __enter__(self):
        with socket.socket() as busy:
            if busy.connect_ex(("127.0.0.1", DENO_PORT)) == 0:
                print(f"❌ port {DENO_PORT} dolu; başka bir süreç denenmesin diye durduruldu", file=sys.stderr)
                raise SystemExit(2)
        self.process = subprocess.Popen(deno_command(self.name), cwd=ROOT, env=self.env,
                                        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        def up():
            if self.process.poll() is not None:
                print(f"❌ deno {self.name} başlamadan kapandı ({self.process.returncode})", file=sys.stderr)
                raise SystemExit(2)
            return request(DENO_PORT, "PATCH", "/")[0] == 405
        try:
            wait_until(up, f"{self.name} (deno)", 60)
        except SystemExit:
            self.__exit__()
            raise
        return self

    def __exit__(self, *_):
        self.process.terminate()
        self.process.wait(timeout=10)


def local_sql(sql):
    env = {k: v for k, v in os.environ.items() if not k.startswith("PG")}
    subprocess.run(["psql", "-X", DB_URL, "-v", "ON_ERROR_STOP=1", "-q", "-c", sql],
                   env=env, check=True, stdout=subprocess.DEVNULL)


def timed_sql(sql):
    """Anahtarı çevirir; kaç milisaniye sürdüğünü döner."""
    started = time.monotonic()
    local_sql(sql)
    return round((time.monotonic() - started) * 1000)


def probe_stop_sync(results, keys):
    """L2-223: senkron durunca hesabın kendi satırına giden her istek PostgREST'ten 423 PT423 alır."""
    c = lambda *a, **k: results.check("rest", "sync", *a, **k)
    with Identity(keys) as user:
        headers = {"apikey": keys["ANON_KEY"], **user.auth}
        row = {"id": str(uuid.uuid4()), "user_id": user.id, "title": "probe"}
        c("açık, satır yaz", request(API_PORT, "POST", "/rest/v1/trackers", headers, row), 201)
        try:
            stopped = timed_sql("select ops_private.service_stop(array['sync'], 'local probe')")
            paused = lambda b: isinstance(b, dict) and b.get("code") == "PT423" and b.get("message") == "service_paused"
            c(f"durdu ({stopped} ms), oku", request(API_PORT, "GET", f"/rest/v1/trackers?user_id=eq.{user.id}",
                                                   headers), 423, accept=paused)
            c("durdu, yaz", request(API_PORT, "POST", "/rest/v1/trackers", headers,
                                    {**row, "id": str(uuid.uuid4())}), 423, accept=paused)
            c("durdu, plan okunur", request(API_PORT, "GET", "/rest/v1/subscriptions?select=tier", headers), 200)
        finally:
            local_sql("select ops_private.service_resume(array['sync'])")
        c("yeniden açık, oku", request(API_PORT, "GET", f"/rest/v1/trackers?user_id=eq.{user.id}", headers),
          200, accept=lambda b: [r["id"] for r in b] == [row["id"]])
        local_sql(f"delete from public.trackers where user_id = '{user.id}'")


def probe_deno(results, keys):
    def call(headers=None, body=None, method="POST"):
        return request(DENO_PORT, method, "/", headers, body)

    c = lambda *a, **k: results.check("deno", *a, **k)
    anon = bearer(keys["ANON_KEY"])
    handler = (ROOT / "supabase/functions/ai-gateway/handler.ts").read_text(encoding="utf-8")
    version = re.search(r'CONSENT_VERSION = "([^"]+)"', handler).group(1)

    name = "ai-gateway"
    sample = json.loads((ROOT / "supabase/functions/mcp/testdata/dart_envelope.json").read_text(encoding="utf-8"))
    token_id = sample["token"].removeprefix("lmcp_").split(".")[0]
    # Yarıda öldürülmüş bir önceki denemenin izleri (token_id yalnız [0-9a-f], tablo CHECK'i).
    local_sql("update ai_gateway_private.policy set enabled = false where singleton; "
              f"delete from mcp_private.tokens where token_id = '{token_id}'")
    with Identity(keys) as user, DenoFunction(name, keys):
        c(name, "kimliksiz", call(body={}), 401, "unauthorized")
        c(name, "anon anahtar", call(anon, {}), 401, "unauthorized")
        c(name, "kullanıcı, izin ver", call(user.auth, {"consentVersion": version, "scope": ["normal"]}, "PUT"),
          200, accept=lambda b: b["consentGranted"] is True and b["consentScope"] == ["normal"])
        c(name, "kullanıcı, izni geri al", call(user.auth, method="DELETE"),
          200, accept=lambda b: b["consentGranted"] is False)
        c(name, "kullanıcı, politika kapalı (varsayılan)", call(user.auth, method="GET"), 503, "gateway_disabled")
        try:
            local_sql("update ai_gateway_private.policy set enabled = true where singleton")
            c(name, "kullanıcı, sağlayıcı anahtarı yok", call(user.auth, method="GET"), 503, "provider_unconfigured")
        finally:
            local_sql("update ai_gateway_private.policy set enabled = false where singleton")
        # L2-223: durdurma anahtarı; yeni dağıtım yok, bir sonraki istek.
        try:
            stopped = timed_sql("select ops_private.service_stop(array['ai'], 'local probe')")
            c(name, f"AI durdu ({stopped} ms), istek", call(user.auth, method="GET"), 503, "service_paused")
            c(name, "AI durdu, izni geri almak geçer", call(user.auth, method="DELETE"),
              200, accept=lambda b: b["consentGranted"] is False)
        finally:
            local_sql("select ops_private.service_resume(array['ai'])")
        c(name, "AI yeniden açık", call(user.auth, method="GET"), 503, "gateway_disabled")

    name = "mcp"
    token = bearer(sample["token"])
    grant = json.loads((ROOT / "supabase/functions/mcp/testdata/code_grant.json").read_text(encoding="utf-8"))
    tools = {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}
    read = {"jsonrpc": "2.0", "id": 2, "method": "tools/call",
            "params": {"name": "list_categories", "arguments": {}}}
    with Identity(keys) as user, DenoFunction(name, keys):
        def rpc(function, body):
            status, _ = request(API_PORT, "POST", f"/rest/v1/rpc/{function}",
                                {"apikey": keys["ANON_KEY"], **user.auth}, body)
            if status not in (200, 204):
                raise SystemExit(f"❌ {function} yerel kullanıcıyla çağrılamadı ({status})")
        c(name, "kimliksiz", call(body=tools), 401, "unauthorized")
        c(name, "kayıtsız belirteç", call(token, tools), 401, "unauthorized")
        resource = f"https://127.0.0.1:{TLS_PORT}/functions/v1/mcp"
        back = "https://client.example/callback"
        local_sql("insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training) values "
                  f"('local-probe', 'local probe', array['{back}'], 'US', 'https://client.example/terms', 'no') on conflict do nothing")
        request_body = {
            "p_client_id": "local-probe", "p_redirect_uri": back, "p_resource": resource,
            "p_categories": ["education"], "p_code_challenge": grant["codeChallenge"], "p_challenge_method": "S256",
            "p_code_sha256": hashlib.sha256(grant["code"].encode()).hexdigest(),
            "p_token_id": token_id, "p_key_sha256": sample["keySha256"], "p_wrapped_key": "".join(grant["wrappedKey"]),
            "p_nonce": sample["nonce"], "p_ciphertext": sample["ciphertext"]}
        form = {"grant_type": "authorization_code", "code": grant["code"], "code_verifier": "x" * 43,
                "client_id": "local-probe", "redirect_uri": back, "resource": resource}

        def refused_without_consent(label):
            c(name, label, request(API_PORT, "POST", "/rest/v1/rpc/mcp_authorize",
                                   {"apikey": keys["ANON_KEY"], **user.auth}, request_body),
              400, accept=lambda b: b["message"] == "consent_required")

        def decide(granted):
            rpc("consent_record", {"p_account": user.id, "p_decisions": [
                {"purpose": "external_access", "granted": granted, "textVersion": "external-v1", "scopeVersion": 1,
                 "scope": [], "decidedAt": datetime.datetime.now(datetime.timezone.utc).isoformat()}]})

        def redeem(label):
            c(name, label, request(DENO_PORT, "POST", "/token", form=form), 200,
              accept=lambda b: b["access_token"] == sample["token"] and b["scope"] == "read:education")

        refused_without_consent("onay, izin kayıtlı değil")
        decide(True)
        rpc("mcp_authorize", request_body)
        c(name, "onaylı, kod değişilmeden", call(token, tools), 401, "unauthorized")
        c(name, "kod, yanlış PKCE", request(DENO_PORT, "POST", "/token", form=form), 400, "invalid_grant")
        form["code_verifier"] = grant["codeVerifier"]
        redeem("kod, doğru")
        c(name, "kayıtlı belirteç, araç listesi", call(token, tools), 200,
          accept=lambda b: len(b["result"]["tools"]) == 3)
        c(name, "kayıtlı belirteç, veri okuma", call(token, read), 200,
          accept=lambda b: [x["category"] for x in b["result"]["structuredContent"]["categories"]] == ["education"])
        rpc("mcp_revoke", {"p_token_id": token_id})
        c(name, "geri alınmış belirteç", call(token, tools), 401, "unauthorized")
        # İznin geri alınması açık bir belirteci de kapatır; sabit örnek için eski satır silinir.
        local_sql(f"delete from mcp_private.tokens where token_id = '{token_id}'")
        rpc("mcp_authorize", request_body)
        redeem("kod, ikinci onay")
        c(name, "izin geri alınmadan önce", call(token, tools), 200)
        decide(False)
        c(name, "izin geri alındı, belirteç", call(token, tools), 401, "unauthorized")
        refused_without_consent("izin geri alındı, yeni onay")
        # L2-223: dış erişim durunca hiçbir yol, belirteç değişimi de, işlevin içine girmez.
        try:
            stopped = timed_sql("select ops_private.service_stop(array['external'], 'local probe')")
            c(name, f"dış erişim durdu ({stopped} ms), araç listesi", call(token, tools), 503, "service_paused")
            c(name, "dış erişim durdu, kod değişimi", request(DENO_PORT, "POST", "/token", form=form),
              503, "service_paused")
        finally:
            local_sql("select ops_private.service_resume(array['external'])")
        c(name, "dış erişim yeniden açık, kimliksiz", call(body=tools), 401, "unauthorized")
    local_sql("delete from mcp_private.clients where client_id = 'local-probe'")


def main(argv):
    try:
        keys = json.load(sys.stdin)
        url, _ = keys["API_URL"], (keys["ANON_KEY"], keys["SERVICE_ROLE_KEY"])
    except (ValueError, KeyError, TypeError):
        print("❌ `supabase status -o json` çıktısı okunamadı", file=sys.stderr)
        return 2
    if url != API_URL:
        print("❌ API adresi yerel LifeOS stack'i değil; hiçbir çağrı yapılmadı.", file=sys.stderr)
        return 3
    if declared_functions() != set(FUNCTIONS):
        print(f"❌ denenmeyen ya da kalkmış işlev var: {sorted(declared_functions() ^ set(FUNCTIONS))}", file=sys.stderr)
        return 1
    for tool in ("deno", "openssl", "psql"):
        if not shutil.which(tool):
            print(f"❌ {tool} yok", file=sys.stderr)
            return 2

    results = Results()
    probe_edge(results, keys)
    probe_rest(results, keys)
    probe_stop_sync(results, keys)
    with tempfile.TemporaryDirectory() as tmp:
        cert, key = f"{tmp}/cert.pem", f"{tmp}/key.pem"
        subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes", "-days", "1",
                        "-subj", "/CN=127.0.0.1", "-keyout", key, "-out", cert], check=True, capture_output=True)
        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        context.load_cert_chain(cert, key)
    shim = http.server.ThreadingHTTPServer(("127.0.0.1", TLS_PORT), TlsShim)
    shim.socket = context.wrap_socket(shim.socket, server_side=True)
    threading.Thread(target=shim.serve_forever, daemon=True).start()
    try:
        probe_deno(results, keys)
    finally:
        shim.shutdown()
        shim.server_close()

    if len(argv) > 1:
        pathlib.Path(argv[1]).write_text("\n".join(results.lines) + "\n", encoding="utf-8")
    functions = results.seen - {"sync"}  # L2-223: senkron anahtarı bir işlev değil, PostgREST yolu
    print(f"işlev: {len(functions)}/{len(FUNCTIONS)} · çağrı: {len(results.lines)} · sapma: {results.failed}")
    return 1 if results.failed or functions != set(FUNCTIONS) or "sync" not in results.seen else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
