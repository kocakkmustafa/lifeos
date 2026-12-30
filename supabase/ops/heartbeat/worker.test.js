import { test } from "node:test";
import assert from "node:assert/strict";
import { createServer } from "node:http";
import { readFileSync } from "node:fs";
import { run, isPublicKey } from "./worker.js";

const KEY = "sb_publishable_fixture-key-value";

async function fake(status) {
  const seen = [];
  const server = createServer((req, res) => {
    seen.push({ method: req.method, url: req.url, key: req.headers.apikey });
    res.writeHead(status(seen.length), { location: "http://elsewhere.invalid/" });
    res.end("[]");
  });
  await new Promise((done) => server.listen(0, "127.0.0.1", done));
  return { seen, url: `http://127.0.0.1:${server.address().port}`, close: () => server.close() };
}

function setup(url, more = {}) {
  const lines = [], mails = [];
  const env = {
    PRODUCT_NAME: "Example", SUPABASE_URL: url, SUPABASE_PUBLIC_KEY: KEY,
    READ_PATH: "/rest/v1/rpc/example", ALARM_TO: "alarm@example.invalid", ...more,
  };
  const deps = {
    wait: async () => {},
    log: (line) => lines.push(line),
    send: async (_env, mail) => mails.push(mail),
  };
  return { env, deps, lines, mails };
}

const noSecrets = (env, lines, mails) => {
  const out = JSON.stringify([lines, mails]);
  for (const v of [KEY, env.SUPABASE_URL, env.ALARM_TO]) assert.ok(!v || !out.includes(v));
};

test("an answer: one GET, no mail", async () => {
  const s = await fake(() => 200);
  const { env, deps, lines, mails } = setup(s.url);
  assert.equal(await run(env, deps), "answered");
  assert.deepEqual(s.seen, [{ method: "GET", url: "/rest/v1/rpc/example", key: KEY }]);
  assert.equal(mails.length, 0);
  noSecrets(env, lines, mails);
  s.close();
});

test("a later try answers: no mail", async () => {
  const s = await fake((n) => (n < 3 ? 503 : 200));
  const { env, deps, mails } = setup(s.url);
  assert.equal(await run(env, deps), "answered");
  assert.equal(s.seen.length, 3);
  assert.equal(mails.length, 0);
  s.close();
});

for (const status of [204, 302, 401, 500]) {
  test(`status ${status} is no answer: three GETs, one fixed message`, async () => {
    const s = await fake(() => status);
    const { env, deps, lines, mails } = setup(s.url);
    assert.equal(await run(env, deps), "failed");
    assert.deepEqual(s.seen.map((r) => r.method), ["GET", "GET", "GET"]);
    assert.equal(mails.length, 1);
    assert.equal(mails[0].subject, "Example: database did not answer");
    noSecrets(env, lines, mails);
    s.close();
  });
}

test("no server, and a sender that fails: nothing secret is logged", async () => {
  const s = await fake(() => 200);
  s.close();
  const { env, deps, lines, mails } = setup(s.url);
  deps.send = async () => { throw new Error(`${KEY} ${env.ALARM_TO}`); };
  assert.equal(await run(env, deps), "failed");
  noSecrets(env, lines, mails);
});

test("no alarm target: failed, no mail", async () => {
  const s = await fake(() => 500);
  const { env, deps, mails } = setup(s.url, { ALARM_TO: "" });
  assert.equal(await run(env, deps), "failed");
  assert.equal(mails.length, 0);
  s.close();
});

for (const name of ["SUPABASE_URL", "SUPABASE_PUBLIC_KEY", "READ_PATH"]) {
  test(`without ${name}: no request, the setting is named`, async () => {
    const { env, deps, lines, mails } = setup("http://127.0.0.1:1", { [name]: "" });
    deps.fetch = () => assert.fail("no request expected");
    assert.equal(await run(env, deps), "not-configured");
    assert.match(lines.join(), new RegExp(`missing setting: ${name}`));
    assert.equal(mails.length, 0);
  });
}

test("a service key or a path leaving the server: no request", async () => {
  const jwt = (role) => `a.${Buffer.from(JSON.stringify({ role })).toString("base64url")}.c`;
  assert.ok(isPublicKey(jwt("anon")));
  for (const more of [
    { SUPABASE_PUBLIC_KEY: jwt("service_role") },
    { SUPABASE_PUBLIC_KEY: "sb_secret_fixture" },
    { READ_PATH: "https://elsewhere.invalid/rest/v1/x" },
    { READ_PATH: "//elsewhere.invalid/rest/v1/x" },
    { READ_PATH: "/auth/v1/token" },
  ]) {
    const { env, deps } = setup("http://127.0.0.1:1", more);
    deps.fetch = () => assert.fail("no request expected");
    assert.equal(await run(env, deps), "not-configured");
  }
});

test("the committed configuration has no active timer", () => {
  const toml = readFileSync(new URL("./wrangler.lifeos.toml", import.meta.url), "utf8");
  assert.match(toml, /^crons = \[\]$/m);
});

test("the configured reading request exists, and only the guest role may ask it", () => {
  const read = (path) => readFileSync(new URL(path, import.meta.url), "utf8");
  const name = read("./wrangler.lifeos.toml").match(/^READ_PATH = "\/rest\/v1\/rpc\/([a-z_]+)"$/m)[1];
  const sql = read("../../migrations/20261224920000_ping.sql");
  const grants = sql.match(/^grant .*$/gm);
  assert.deepEqual(grants, [`grant execute on function public.${name}() to anon;`]);
});
