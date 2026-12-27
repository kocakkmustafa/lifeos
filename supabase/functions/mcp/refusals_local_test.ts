// L2-166: who is refused at the external access, tried on the real index.ts
// against the real functions of a local database. Started by
// supabase/local/mcp_refusals.py, which builds a throwaway cluster; ignored
// without it. No network: the function's requests to /rest/v1/rpc/ are answered
// by psql as service_role, any other request fails the test.
import { completeEnv } from "../_shared/entry_point_check.ts";

const given = (name: string) =>
  Deno.permissions.querySync({ name: "env", variable: name }).state ===
      "granted"
    ? Deno.env.get(name)
    : undefined;
const socket = given("LIFEOS_REPLAY_SOCKET");
const psqlPath = given("LIFEOS_REPLAY_PSQL");

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const enc = new TextEncoder();
const RESOURCE = "https://synthetic.invalid/functions/v1/mcp";
const BACK = "https://client.example/callback";
const ANA = "16600000-0000-4000-8000-000000000001";
const BORA = "16600000-0000-4000-8000-000000000002";
const PRIVATE = "OZEL-NOT"; // Also looked for in the database's own log.

// ── database ────────────────────────────────────────────────────────────────
async function psql(statements: string): Promise<string> {
  const out = await new Deno.Command(psqlPath!, {
    args: [
      ...["-X", "-q", "-At", "-h", socket!, "-U", "postgres"],
      ...["-d", "postgres", "-v", "ON_ERROR_STOP=1", "-c", statements],
    ],
  }).output();
  const text = (b: Uint8Array) => new TextDecoder().decode(b).trim();
  if (!out.success) throw new Error(text(out.stderr));
  return text(out.stdout);
}
const quote = (v: unknown) =>
  v === null || v === undefined
    ? "null"
    : `'${String(v).replaceAll("'", "''")}'`;
const list = (v: string[]) => `array[${v.map(quote).join()}]::text[]`;
/** The app of a signed-in account. */
const as = (user: string, call: string) =>
  psql(
    `begin; select set_config('request.jwt.claims', ${
      quote(JSON.stringify({ sub: user, role: "authenticated" }))
    }, true); set local role authenticated; select ${call}; commit`,
  );
const consent = (user: string, granted: boolean) =>
  as(
    user,
    `public.consent_record('${user}', jsonb_build_array(jsonb_build_object(
      'purpose', 'external_access', 'granted', ${granted}, 'textVersion',
      'external-v1', 'scopeVersion', 1, 'decidedAt', clock_timestamp())))`,
  );

// ── the function, as the platform starts it ─────────────────────────────────
const logged: string[] = [];
/** L2-169: run once, right after the next resolve has answered. */
let meanwhile: (() => Promise<unknown>) | null = null;
/** The report of refused calls (L2-148) goes on after the answer. */
let counting: Promise<unknown> | null = null;
/** L2-169: work the function hands to the platform to finish after the
 * answer; its lines about data are written before the answer (L2-175). */
const afterwards: Promise<unknown>[] = [];
let serve: (req: Request) => Response | Promise<Response>;

async function start() {
  const env = completeEnv("mcp");
  const real = { serve: Deno.serve, get: Deno.env.get };
  for (const level of ["log", "info", "warn", "error", "debug"] as const) {
    console[level] = (...parts: unknown[]) => logged.push(parts.join(" "));
  }
  (globalThis as { EdgeRuntime?: unknown }).EdgeRuntime = {
    waitUntil: (work: Promise<unknown>) => afterwards.push(work),
  };
  globalThis.fetch = async (url, init) => {
    const { pathname, origin } = new URL(String(url));
    const name = /^\/rest\/v1\/rpc\/(mcp_[a-z]+|ops_call_refused|service_open)$/
      .exec(pathname)?.[1];
    assert(name && origin === "https://synthetic.invalid", `call to ${url}`);
    const body = Object.entries(JSON.parse(String(init?.body)));
    const asked = psql(
      `set role service_role; select public.${name}(${
        body.map(([k, v]) => `${k} => ${quote(v)}`).join()
      })`,
    );
    if (name === "ops_call_refused") counting = asked;
    const answer = await asked;
    // L2-169: something the account does while the call is on its way.
    if (name === "mcp_resolve" && meanwhile) {
      const step = meanwhile;
      meanwhile = null;
      await step();
    }
    // The stop switch (L2-223) is asked in the real database too; psql says
    // t or f where PostgREST says true or false.
    if (name === "service_open") {
      return new Response(answer === "t" ? "true" : "false");
    }
    // As PostgREST: a function without a result is a 204, a null is a body.
    return name === "mcp_log" || name === "ops_call_refused"
      ? new Response(null, { status: 204 })
      : new Response(answer || "null");
  };
  try {
    Deno.serve = ((h: typeof serve) => {
      serve = h;
    }) as unknown as typeof Deno.serve;
    Deno.env.get = (name: string) => env[name];
    await import("./index.ts?refusals");
  } finally {
    Deno.serve = real.serve;
    Deno.env.get = real.get;
  }
}

type Answer = {
  status: number;
  text: string;
  challenge: string | null;
  // deno-lint-ignore no-explicit-any -- the JSON body of any answer
  body: any;
};
async function answer(req: Request): Promise<Answer> {
  const res = await serve(req);
  const text = await res.text();
  // As the platform does: what was handed over is finished, too.
  await Promise.all(afterwards.splice(0));
  if (counting) {
    await counting;
    counting = null;
    await new Promise((resolve) => setTimeout(resolve, 0));
  }
  let body = null;
  try {
    body = JSON.parse(text);
  } catch { /* no body */ }
  const challenge = res.headers.get("www-authenticate");
  return { status: res.status, text, challenge, body };
}
const use = (
  token: string | null,
  name = "list_categories",
  args: unknown = {},
  more: Record<string, string> = {},
  query = "",
) =>
  answer(
    new Request(`https://local.invalid/mcp${query}`, {
      method: "POST",
      headers: {
        ...(token === null ? {} : { authorization: `Bearer ${token}` }),
        ...more,
      },
      body: JSON.stringify({
        jsonrpc: "2.0",
        id: 1,
        method: "tools/call",
        params: { name, arguments: args },
      }),
    }),
  );
const exchange = (form: Record<string, string> | [string, string][]) =>
  answer(
    new Request("https://local.invalid/mcp/token", {
      method: "POST",
      body: new URLSearchParams(form),
    }),
  );

// ── the owner's app ─────────────────────────────────────────────────────────
const random = (n: number) => crypto.getRandomValues(new Uint8Array(n));
const hex = (b: Uint8Array) =>
  Array.from(b, (x) => x.toString(16).padStart(2, "0")).join("");
const b64 = (b: Uint8Array) => btoa(String.fromCharCode(...b));
const b64url = (b: Uint8Array) =>
  b64(b).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "");
const sha = async (v: string | Uint8Array<ArrayBuffer>) =>
  new Uint8Array(
    await crypto.subtle.digest(
      "SHA-256",
      typeof v === "string" ? enc.encode(v) : v,
    ),
  );
async function seal(
  key: Uint8Array<ArrayBuffer>,
  clear: Uint8Array<ArrayBuffer>,
  bound: string,
) {
  const iv = random(12);
  const k = await crypto.subtle.importKey("raw", key, "AES-GCM", false, [
    "encrypt",
  ]);
  const sealed = await crypto.subtle.encrypt(
    { name: "AES-GCM", iv, additionalData: enc.encode(bound), tagLength: 128 },
    k,
    clear,
  );
  return { iv, sealed: new Uint8Array(sealed) };
}

type Grant = {
  id: string;
  key: Uint8Array<ArrayBuffer>;
  copy: string;
  form: Record<string, string>;
};
/** The account approves; what comes back is what the client sends to /token. */
async function approve(
  user: string,
  categories: string[],
  over: Record<string, string | null> = {},
): Promise<Grant> {
  const [id, key, code, verifier] = [
    hex(random(16)),
    random(32),
    b64url(random(32)),
    b64url(random(32)),
  ];
  const days = { "2026-12-20": 7 };
  const snapshot = {
    version: 1,
    from: "2026-12-01",
    to: "2026-12-22",
    metrics: {
      reading: {
        category: "education",
        label: `${PRIVATE} okuma ${user}`,
        origin: "person",
        days,
      },
      spending: {
        category: "finance",
        label: `${PRIVATE} para ${user}`,
        origin: "person",
        days,
      },
      screen_time: {
        category: "life",
        label: `${PRIVATE} hal ${user}`,
        origin: "person",
        days,
      },
    },
    insights: [{ a: "reading", b: "spending", r: 0.5, n: 9, lagDays: 0 }],
  };
  const copy = await seal(
    key,
    enc.encode(JSON.stringify(snapshot)),
    `lifeos-mcp|v1|${id}`,
  );
  const wrapped = await seal(
    await sha(`lifeos-mcp-code|v1|${code}`),
    key,
    `lifeos-mcp-code|v1|${id}`,
  );
  const values: Record<string, string | null> = {
    p_client_id: "good-client",
    p_redirect_uri: BACK,
    p_resource: RESOURCE,
    p_code_challenge: b64url(await sha(verifier)),
    p_challenge_method: "S256",
    p_code_sha256: hex(await sha(code)),
    p_token_id: id,
    p_key_sha256: hex(await sha(key)),
    p_wrapped_key: b64(new Uint8Array([...wrapped.iv, ...wrapped.sealed])),
    p_nonce: b64(copy.iv),
    p_ciphertext: b64(copy.sealed),
    ...over,
  };
  await as(
    user,
    `public.mcp_authorize(p_categories => ${list(categories)}, ${
      Object.entries(values).map(([k, v]) => `${k} => ${quote(v)}`).join()
    })`,
  );
  return {
    id,
    key,
    copy: `${quote(b64(copy.iv))}, ${quote(b64(copy.sealed))}`,
    form: {
      grant_type: "authorization_code",
      code,
      code_verifier: verifier,
      client_id: "good-client",
      redirect_uri: BACK,
      resource: RESOURCE,
    },
  };
}
async function connect(user: string, categories: string[]) {
  const grant = await approve(user, categories);
  const got = await exchange(grant.form);
  assert(got.status === 200, got.text);
  return { ...grant, token: String(got.body.access_token), got };
}
const refusesApproval = async (
  user: string,
  categories: string[],
  over: Record<string, string | null>,
  why: string,
) => {
  let said = "";
  try {
    await approve(user, categories, over);
  } catch (e) {
    said = String(e);
  }
  assert(said.includes(why), `${JSON.stringify(over)}: ${said || "accepted"}`);
};
const clean = () =>
  psql(
    "delete from mcp_private.tokens; update mcp_private.clients set disabled_at = null",
  );

/** Refused, and with the same words as a token that never existed. */
let unknownToken: Answer;
const refusesToken = (got: Answer, what: string) => {
  assert(got.status === 401, `${what}: ${got.status} ${got.text}`);
  assert(
    got.text === unknownToken.text && got.challenge === unknownToken.challenge,
    `${what}: tells more than an unknown token: ${got.text}`,
  );
};
const refusesCode = (got: Answer, what: string) =>
  assert(
    got.status === 400 && got.text === '{"error":"invalid_grant"}',
    `${what}: ${got.status} ${got.text}`,
  );

Deno.test({
  name: "external access: every wrong caller is refused, the right one reads",
  ignore: !socket || !psqlPath,
  async fn(t) {
    await psql(`
      insert into auth.users(id, email) values
        ('${ANA}', 'ana@example.test'), ('${BORA}', 'bora@example.test');
      insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training) values
        ('good-client', 'Good', ${
      list([BACK, "http://127.0.0.1:8123/cb"])
    }, 'US', 'https://client.example/terms', 'no'),
        ('other-client', 'Other', ${
      list([BACK])
    }, 'US', 'https://client.example/terms', 'no')`);
    await consent(ANA, true);
    await consent(BORA, true);
    await start();
    unknownToken = await use(`lmcp_${"0".repeat(32)}.${"A".repeat(43)}`);
    assert(
      unknownToken.status === 401 &&
        unknownToken.text === '{"error":"unauthorized"}' &&
        unknownToken.challenge ===
          `Bearer resource_metadata="${RESOURCE}/.well-known/oauth-protected-resource"`,
      unknownToken.text,
    );

    await t.step(
      "the discovery data comes from the real entry point (L2-167)",
      async () => {
        const meta = await answer(
          new Request(`${RESOURCE}/.well-known/oauth-authorization-server`),
        );
        assert(meta.status === 200, meta.text);
        assert(meta.body.token_endpoint === `${RESOURCE}/token`, meta.text);
        assert(meta.body.issuer === RESOURCE, meta.text);
        const res = await answer(
          new Request(`${RESOURCE}/.well-known/oauth-protected-resource`),
        );
        assert(res.status === 200 && res.body.resource === RESOURCE, res.text);
      },
    );

    await t.step(
      "the smallest scope reads what it names, no more",
      async () => {
        await clean();
        const c = await connect(ANA, ["life"]);
        assert(c.got.body.scope === "read:life", c.got.text);
        assert(
          c.got.body.expires_in === 900 && c.got.body.token_type === "Bearer",
        );
        assert(!("refresh_token" in c.got.body), "no long-lived token");
        const read = await use(c.token, "get_daily_metrics", {
          category: "life",
        });
        assert(read.status === 200 && read.text.includes("hal"), read.text);
        for (
          const [name, args] of [
            ["list_categories", {}],
            ["get_insights", {}],
            ["get_daily_metrics", { category: "life" }],
          ] as const
        ) {
          const got = await use(c.token, name, args);
          assert(
            got.status === 200 && !/okuma|para|reading|spending|health|finance/
              .test(got.text),
            `${name}: ${got.text}`,
          );
        }
      },
    );

    await t.step("a smaller scope, and writing, are 403", async () => {
      await clean();
      const c = await connect(ANA, ["life"]);
      const tries: [string, unknown][] = [
        ["get_daily_metrics", { category: "education" }],
        ["get_daily_metrics", { category: ["life", "education"] }],
        ["get_daily_metrics", {}],
        ["get_insights", { category: "finance" }],
        ["add_entry", { category: "life", text: PRIVATE }],
        ["delete_entry", { category: "life" }],
      ];
      const said = new Set<string>();
      for (const [name, args] of tries) {
        const got = await use(c.token, name, args);
        assert(got.status === 403, `${name}: ${got.status} ${got.text}`);
        assert(got.challenge === 'Bearer error="insufficient_scope"');
        said.add(got.text);
      }
      assert(said.size === 1, "a missing tool and a closed area look the same");
    });

    await t.step("no scope: no approval", async () => {
      await clean();
      await refusesApproval(ANA, [], {}, "invalid_request");
      await refusesApproval(ANA, ["secrets"], {}, "invalid_request");
      await refusesApproval(ANA, ["write:life"], {}, "invalid_request");
    });

    await t.step("a scope taken back closes at the next request", async () => {
      await clean();
      const c = await connect(ANA, ["life", "education"]);
      const learning = { category: "education" };
      assert(
        (await use(c.token, "get_daily_metrics", learning)).status === 200,
      );
      await as(
        ANA,
        `public.mcp_refresh('${c.id}', '{life}', ${c.copy})`,
      );
      assert(
        (await use(c.token, "get_daily_metrics", learning)).status === 403,
      );
      await as(ANA, `public.mcp_revoke('${c.id}')`);
      refusesToken(await use(c.token), "revoked");
      // The mark alone is enough, also while the stored copy is still there.
      const m = await connect(ANA, ["life"]);
      await psql(
        `update mcp_private.tokens set revoked_at = now() where token_id = '${m.id}'`,
      );
      refusesToken(await use(m.token), "marked as revoked");
      const n = await approve(ANA, ["life"]);
      await as(ANA, `public.mcp_revoke('${n.id}')`);
      refusesCode(await exchange(n.form), "revoked before the exchange");
      // The text changed after the approval; nobody withdrew anything.
      const o = await connect(ANA, ["life"]);
      const q = await approve(ANA, ["life"]);
      await psql(
        `update ai_gateway_private.consent_decisions set text_version = 'external-v0' where user_id = '${ANA}'`,
      );
      refusesToken(await use(o.token), "consent to an older text");
      refusesCode(await exchange(q.form), "code of an older consent");
      await consent(ANA, true);

      const d = await connect(ANA, ["life"]);
      await consent(ANA, false);
      refusesToken(await use(d.token), "consent withdrawn");
      await refusesApproval(ANA, ["life"], {}, "consent_required");
      await consent(ANA, true);
      refusesToken(await use(d.token), "consent given again");
      const e = await approve(ANA, ["life"]);
      await consent(ANA, false);
      refusesCode(await exchange(e.form), "code of a withdrawn consent");
      await consent(ANA, true);
    });

    await t.step(
      "taken back while a call is on its way: the answer is refused (L2-169)",
      async () => {
        await clean();
        const learning = { category: "education" };
        // Revoked between the start of the call and its answer.
        const a = await connect(ANA, ["life", "education"]);
        meanwhile = () => as(ANA, `public.mcp_revoke('${a.id}')`);
        const revoked = await use(a.token, "get_daily_metrics", learning);
        assert(meanwhile === null, "the revocation ran in between");
        refusesToken(revoked, "revoked while on its way");
        // Narrowed in between: the closed area is refused, the other one read.
        const b = await connect(ANA, ["life", "education"]);
        meanwhile = () =>
          as(ANA, `public.mcp_refresh('${b.id}', '{life}', ${b.copy})`);
        const narrowed = await use(b.token, "get_daily_metrics", learning);
        assert(narrowed.status === 403, narrowed.text);
        meanwhile = () =>
          as(ANA, `public.mcp_refresh('${b.id}', '{life}', ${b.copy})`);
        const listed = await use(b.token, "list_categories");
        assert(
          listed.status === 200 && !/health|okuma|reading/.test(listed.text),
          listed.text,
        );
        // Consent withdrawn in between.
        const c = await connect(ANA, ["life"]);
        meanwhile = () => consent(ANA, false);
        refusesToken(await use(c.token), "consent withdrawn on its way");
        await consent(ANA, true);
        // Another account's revocation in between changes nothing.
        const d = await connect(ANA, ["life"]);
        meanwhile = () => as(BORA, `public.mcp_revoke('${d.id}')`);
        const kept = await use(d.token, "get_daily_metrics", {
          category: "life",
        });
        assert(kept.status === 200 && kept.text.includes("hal"), kept.text);
        // What the access log says: the refused calls as refused.
        const outcomes = await psql(
          `select string_agg(outcome, ',' order by at) from mcp_private.access_log
            where token_id in ('${a.id}', '${c.id}')`,
        );
        assert(outcomes === "denied,denied", outcomes);
      },
    );

    await t.step("wrong client", async () => {
      await clean();
      await refusesApproval(
        ANA,
        ["life"],
        { p_client_id: "nobody" },
        "invalid_request",
      );
      const g = await approve(ANA, ["life"]);
      for (const id of ["other-client", "nobody"]) {
        refusesCode(await exchange({ ...g.form, client_id: id }), id);
      }
      const c = await connect(ANA, ["life"]);
      await psql("update mcp_private.clients set disabled_at = now()");
      refusesToken(await use(c.token), "client closed");
      refusesCode(await exchange(g.form), "client closed before the exchange");
      await refusesApproval(ANA, ["life"], {}, "invalid_request");
    });

    await t.step("wrong target", async () => {
      await clean();
      const g = await approve(ANA, ["life"]);
      const other = "https://other.invalid/functions/v1/mcp";
      for (const resource of [other, `${RESOURCE}/`, RESOURCE.toUpperCase()]) {
        const got = await exchange({ ...g.form, resource });
        assert(got.status === 400 && got.body.error === "invalid_target");
      }
      // Approved for another target, presented here.
      const h = await approve(ANA, ["life"], { p_resource: other });
      refusesCode(await exchange(h.form), "code for another target");
      const c = await connect(ANA, ["life"]);
      await psql(
        `update mcp_private.tokens set resource = '${other}' where token_id = '${c.id}'`,
      );
      refusesToken(await use(c.token), "token for another target");
    });

    await t.step("expired and not yet valid", async () => {
      await clean();
      const c = await connect(ANA, ["life"]);
      await psql(
        `update mcp_private.tokens set redeemed_at = now() + interval '1 minute' where token_id = '${c.id}'`,
      );
      refusesToken(await use(c.token), "not yet valid");
      await psql(
        `update mcp_private.tokens set redeemed_at = now() - interval '15 minutes', created_at = now() - interval '16 minutes', expires_at = now() where token_id = '${c.id}'`,
      );
      refusesToken(await use(c.token), "expired");
      const g = await approve(ANA, ["life"]);
      await psql(
        `update mcp_private.tokens set created_at = now() - interval '5 minutes', expires_at = now() where token_id = '${g.id}'`,
      );
      refusesCode(await exchange(g.form), "expired code");
    });

    await t.step("wrong issuer, wrong signature, static keys", async () => {
      await clean();
      const c = await connect(ANA, ["life"]);
      const part = (v: unknown) => b64url(enc.encode(JSON.stringify(v)));
      const claims = {
        iss: "https://synthetic.invalid/auth/v1",
        aud: RESOURCE,
        sub: ANA,
        scope: "read:life",
        exp: 4102444800,
      };
      const jwt = (alg: string, body: unknown, sig: string) =>
        `${part({ alg, typ: "JWT" })}.${part(body)}.${sig}`;
      const wrong: Record<string, string> = {
        "foreign issuer": jwt(
          "ES256",
          { ...claims, iss: "https://evil.invalid" },
          b64url(random(64)),
        ),
        "session of the account": jwt("HS256", claims, b64url(random(32))),
        "unsigned": jwt("none", claims, ""),
        "changed secret": `lmcp_${c.id}.${b64url(random(32))}`,
        "id alone": `lmcp_${c.id}`,
        "service key": "synthetic",
        "secret key": "sb_secret_synthetic",
        "the code itself": c.form.code,
      };
      for (const [what, token] of Object.entries(wrong)) {
        refusesToken(await use(token), what);
      }
      refusesToken(await use(null), "no token");
      refusesToken(
        await use(null, "list_categories", {}, { apikey: "synthetic" }),
        "service key in apikey",
      );
      refusesToken(
        await use(null, "list_categories", {}, {}, `?access_token=${c.token}`),
        "token in the address",
      );
      assert((await use(c.token)).status === 200, "the right one still works");
    });

    await t.step("no fixed or long-lived row can be open", async () => {
      await clean();
      const gone = await psql(
        "select to_regproc('public.mcp_register') is null and to_regprocedure('public.mcp_resolve(text)') is null",
      );
      assert(gone === "t", "the old entry is gone");
      const c = await connect(ANA, ["life"]);
      for (
        const change of [
          "expires_at = created_at + interval '90 days'",
          "client_id = null",
          "code_challenge = null",
          "resource = null",
          "redeemed_at = null",
        ]
      ) {
        let said = "";
        try {
          await psql(
            // Written past the functions, so the row may not count as logged.
            `set log_min_messages = panic; update mcp_private.tokens set ${change} where token_id = '${c.id}'`,
          );
        } catch (e) {
          said = String(e);
        }
        assert(said.includes("tokens_open_"), `${change}: accepted`);
      }
    });

    await t.step("a token of another account", async () => {
      await clean();
      const ana = await connect(ANA, ["life"]);
      const bora = await connect(BORA, ["life"]);
      const mixed = `lmcp_${ana.id}.${b64url(bora.key)}`;
      refusesToken(await use(mixed), "key of B with the id of A");
      const got = await use(bora.token, "get_daily_metrics", {
        category: "life",
      });
      assert(got.text.includes(BORA) && !got.text.includes(ANA), got.text);
      await as(BORA, `public.mcp_revoke('${ana.id}')`);
      assert((await use(ana.token)).status === 200, "B cannot end A's access");
    });

    await t.step("a used code ends the access it gave", async () => {
      await clean();
      const c = await connect(ANA, ["life"]);
      assert((await use(c.token)).status === 200);
      refusesCode(await exchange(c.form), "used code");
      refusesToken(await use(c.token), "token of a code used twice");
      assert(await psql("select count(*) from mcp_private.snapshots") === "0");
      // Not yet exchanged: the key of the snapshot alone opens nothing.
      const g = await approve(ANA, ["life"]);
      refusesToken(await use(`lmcp_${g.id}.${b64url(g.key)}`), "not exchanged");
      const both = await Promise.all([exchange(g.form), exchange(g.form)]);
      assert(
        both.filter((r) => r.status === 200).length === 1,
        "two at once: one token at most",
      );
    });

    await t.step("changed return address", async () => {
      await clean();
      for (
        const uri of [
          "http://client.example/cb",
          "https://*.example/cb",
          "https://client.example/*",
          "https://client.example/cb#x",
          "https://client.example/ö",
          "https://client.example@evil.example/cb",
          "javascript:alert(1)",
        ]
      ) {
        let said = "";
        try {
          await psql(
            `set log_min_messages = panic; insert into mcp_private.clients(client_id, name, redirect_uris, country, terms_url, training) values ('open-client', 'x', ${
              list([uri])
            }, 'US', 'https://client.example/terms', 'no')`,
          );
        } catch (e) {
          said = String(e);
        }
        assert(said.includes("clients_redirect_uris_check"), `${uri}: ${said}`);
      }
      for (
        const uri of [
          "https://evil.example/callback",
          `${BACK}/`,
          `${BACK}?x=1`,
          "https://client.example.evil.example/callback",
          "http://127.0.0.1:9999/cb",
        ]
      ) {
        await refusesApproval(
          ANA,
          ["life"],
          { p_redirect_uri: uri },
          "invalid_request",
        );
      }
      const g = await approve(ANA, ["life"]);
      refusesCode(
        // Allowed for this client, but not the one that was approved.
        await exchange({
          ...g.form,
          redirect_uri: "http://127.0.0.1:8123/cb",
        }),
        "another allowed address",
      );
      assert((await exchange(g.form)).status === 200, "the code is not lost");
    });

    await t.step("missing or wrong PKCE value", async () => {
      await clean();
      for (
        const over of [
          { p_challenge_method: "plain" },
          { p_challenge_method: null },
          { p_code_challenge: null },
          { p_code_challenge: "short" },
        ] as Record<string, string | null>[]
      ) await refusesApproval(ANA, ["life"], over, "invalid_request");
      const g = await approve(ANA, ["life"]);
      refusesCode(
        await exchange({ ...g.form, code_verifier: b64url(random(32)) }),
        "wrong verifier",
      );
      refusesCode(
        await exchange({
          ...g.form,
          code_verifier: b64url(await sha(g.form.code_verifier)),
        }),
        "the challenge in place of the verifier",
      );
      const { code_verifier, ...without } = g.form;
      const twice: [string, string][] = [
        ...Object.entries(g.form),
        ["code_verifier", code_verifier],
      ];
      for (const form of [without, { ...without, code_verifier: "" }, twice]) {
        const got = await exchange(form);
        assert(got.status === 400 && got.body.error === "invalid_request");
      }
      for (
        const grant_type of [
          "refresh_token",
          "client_credentials",
          "password",
          "implicit",
        ]
      ) {
        const got = await exchange({ ...g.form, grant_type });
        assert(got.body.error === "unsupported_grant_type", got.text);
      }
      assert((await exchange(g.form)).status === 200, "the right one works");
    });

    await t.step(
      "a value that cannot be stored is refused before",
      async () => {
        await clean();
        // The runner fails when the database logs the row of a broken rule.
        for (
          const name of [
            "p_client_id",
            "p_redirect_uri",
            "p_resource",
            "p_code_challenge",
            "p_challenge_method",
            "p_code_sha256",
            "p_token_id",
            "p_key_sha256",
            "p_wrapped_key",
            "p_nonce",
            "p_ciphertext",
          ]
        ) {
          for (const value of [null, "", "§".repeat(2_100)]) {
            if (name === "p_ciphertext" && value) continue;
            await refusesApproval(
              ANA,
              ["life"],
              { [name]: value },
              "invalid_request",
            );
          }
        }
        const c = await connect(ANA, ["life"]);
        for (
          const rest of [
            `null, ${c.copy}`,
            `'{life}', null, 'x'`,
            `'{life}', 'short', 'x'`,
            `'{life}', ${quote("n".repeat(16))}, ''`,
            `'{life}', ${quote("n".repeat(16))}, null`,
            `'{life}', ${quote("n".repeat(16))}, repeat('x', 2000001)`,
          ]
        ) {
          let said = "";
          try {
            await as(ANA, `public.mcp_refresh('${c.id}', ${rest})`);
          } catch (e) {
            said = String(e);
          }
          assert(
            said.includes("invalid_request"),
            `${rest.slice(0, 40)}: ${said}`,
          );
        }
        assert((await use(c.token)).status === 200, "the access is unchanged");
      },
    );

    await t.step("what ran out is deleted at the next approval", async () => {
      await clean();
      const never = await approve(ANA, ["life"]);
      const used = await connect(ANA, ["life"]);
      const bora = await approve(BORA, ["life"]);
      const live = await approve(ANA, ["life"]);
      await psql(
        `update mcp_private.tokens set created_at = now() - interval '6 minutes', expires_at = now() where token_id <> '${live.id}'`,
      );
      await approve(ANA, ["life"]);
      const left = await psql(
        `select string_agg(token_id, ',' order by token_id) from mcp_private.tokens left join mcp_private.snapshots s using (token_id)
          where token_id = any (${
          list([never.id, used.id, bora.id, live.id])
        }) and (wrapped_key is not null or s.token_id is not null)`,
      );
      assert(left === [bora.id, live.id].sort().join(), left);
      const whole = await psql(
        `select count(*) from mcp_private.tokens join mcp_private.snapshots using (token_id)
          where wrapped_key is not null and revoked_at is null and token_id in ('${bora.id}', '${live.id}')`,
      );
      assert(whole === "2", "another account's and an open one are untouched");
      assert((await exchange(live.form)).status === 200, "the open one stays");
    });

    await t.step("nothing personal in a log", async () => {
      await clean();
      const c = await connect(ANA, ["life"]);
      await use(c.token, `${PRIVATE} tool`, { category: PRIVATE });
      await use(c.token, "get_daily_metrics", { category: PRIVATE });
      const odd = { toString: 1, valueOf: 1 };
      const got = await use(c.token, "get_daily_metrics", { category: odd });
      assert(got.status === 403, got.text);
      assert((await use(c.token, odd as unknown as string)).status === 403);
      await use(c.token, "get_daily_metrics", {
        category: "life",
        metric: PRIVATE,
      });
      await psql("update mcp_private.snapshots set ciphertext = 'AAAA'");
      assert((await use(c.token, `${PRIVATE} tool`)).status === 200);
      const rows = await psql(
        "select tool, category, outcome from mcp_private.access_log order by id",
      );
      assert(
        rows === "(unknown)||denied\nget_daily_metrics||denied\n" +
            "get_daily_metrics||denied\n(unknown)||denied\n" +
            "get_daily_metrics|life|ok\n(unknown)||error",
        rows,
      );
      // The callers refused above were counted, by number only.
      const counted = await psql(
        "select sum(calls) from ops_private.refused_calls where subject = 'mcp'",
      );
      assert(Number(counted) >= 10, `counted: ${counted}`);
      assert(logged.length === 0, `console: ${logged.join("\n")}`);
      assert(
        (await as(ANA, `count(*) from public.mcp_access_log('${c.id}')`))
          .endsWith("6"),
      );
    });

    await t.step(
      "stopped: every caller is refused, the right one reads again after",
      async () => {
        await clean();
        const c = await connect(ANA, ["life"]);
        const paused = (got: Answer, what: string) =>
          assert(
            got.status === 503 && got.text === '{"error":"service_paused"}',
            `${what}: ${got.status} ${got.text}`,
          );
        const stopped = async () => {
          paused(
            await use(c.token, "get_daily_metrics", { category: "life" }),
            "right caller",
          );
          paused(
            await use(`lmcp_${"0".repeat(32)}.${"A".repeat(43)}`),
            "unknown token",
          );
          paused(await use(null), "no token");
          paused(
            await exchange({ grant_type: "authorization_code", code: "x" }),
            "token exchange",
          );
        };
        const refused = () =>
          psql(
            "select coalesce(sum(calls), 0) from ops_private.refused_calls where subject = 'mcp'",
          );
        const refusedBefore = await refused();
        await psql(
          "select ops_private.service_stop(array['external'], 'test')",
        );
        await stopped();
        // Counted as stopped, once each, and not as refused callers.
        const stoppedCount = await psql(
          "select stopped_requests from ops_private.service_stops where scope = 'external'",
        );
        assert(stoppedCount === "4", `stopped requests: ${stoppedCount}`);
        assert((await refused()) === refusedBefore, "not counted as refused");
        // A missing row counts as stopped, too.
        await psql(
          "delete from ops_private.service_stops where scope = 'external'",
        );
        await stopped();
        await psql(
          "insert into ops_private.service_stops(scope, stopped) values ('external', false)",
        );
        const read = await use(c.token, "get_daily_metrics", {
          category: "life",
        });
        assert(read.status === 200 && read.text.includes("hal"), read.text);
        const unknown = await use(`lmcp_${"0".repeat(32)}.${"A".repeat(43)}`);
        assert(unknown.status === 401, unknown.text);
        const counted = await psql(
          "select stopped_requests from ops_private.service_stops where scope = 'external'",
        );
        assert(counted === "0", `a new row starts at 0: ${counted}`);
        assert(logged.length === 0, `console: ${logged.join("\n")}`);
      },
    );
  },
});
