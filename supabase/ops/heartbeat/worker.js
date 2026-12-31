// Heartbeat: a timer that checks that the database answers, and sends one fixed
// message when it does not. It only reads, with the public app key.
// Everything about a product comes from the Worker's settings (see README.md).
import { sendAlarm } from "./send.js";

const TRIES = 3;
const WAIT_MS = 5000;
const TIMEOUT_MS = 10000;
const REQUIRED = ["SUPABASE_URL", "SUPABASE_PUBLIC_KEY", "READ_PATH"];

// A service key must never reach this Worker: it passes every row rule.
export function isPublicKey(key) {
  if (key.startsWith("sb_publishable_")) return true;
  try {
    const body = key.split(".")[1].replace(/-/g, "+").replace(/_/g, "/");
    return JSON.parse(atob(body)).role === "anon";
  } catch {
    return false;
  }
}

// The reading request stays on the configured server: the key goes nowhere else.
function target(env) {
  try {
    const base = new URL(env.SUPABASE_URL);
    const url = new URL(env.READ_PATH, base);
    return url.origin === base.origin && url.pathname.startsWith("/rest/v1/") ? url : null;
  } catch {
    return null;
  }
}

export async function run(env, deps = {}) {
  const {
    fetch: get = fetch,
    send = sendAlarm,
    wait = (ms) => new Promise((done) => setTimeout(done, ms)),
    log = console.log,
  } = deps;
  const name = env.PRODUCT_NAME || "unnamed";
  // No line logs a setting's value, a response or an error text.
  const say = (text) => log(`heartbeat [${name}]: ${text}`);

  const missing = REQUIRED.filter((k) => !env[k]);
  if (missing.length) {
    say(`nothing done, missing setting: ${missing.join(", ")}`);
    return "not-configured";
  }
  if (!isPublicKey(env.SUPABASE_PUBLIC_KEY)) {
    say("nothing done, SUPABASE_PUBLIC_KEY is not a public key");
    return "not-configured";
  }
  const url = target(env);
  if (!url) {
    say("nothing done, READ_PATH must be a /rest/v1/ path on SUPABASE_URL");
    return "not-configured";
  }

  for (let attempt = 1; attempt <= TRIES; attempt++) {
    try {
      const res = await get(url, {
        method: "GET",
        headers: { apikey: env.SUPABASE_PUBLIC_KEY },
        redirect: "manual",
        signal: AbortSignal.timeout(TIMEOUT_MS),
      });
      await res.body?.cancel();
      if (res.status === 200) {
        say(`answered (try ${attempt})`);
        return "answered";
      }
      say(`try ${attempt}: status ${res.status}`);
    } catch {
      say(`try ${attempt}: no answer`);
    }
    if (attempt < TRIES) await wait(WAIT_MS);
  }

  if (!env.ALARM_TO) {
    say("failed; no alarm target set");
    return "failed";
  }
  try {
    await send(env, {
      subject: `${name}: database did not answer`,
      text: `The heartbeat of ${name} got no answer after ${TRIES} tries. Check the database project.`,
    });
    say("failed; alarm sent");
  } catch {
    say("failed; alarm could not be sent");
  }
  return "failed";
}

export default {
  async scheduled(_event, env) {
    // Throwing marks the run as failed in the Worker's run history.
    if ((await run(env)) !== "answered") throw new Error("heartbeat run failed");
  },
};
