// LIFE-192: each Edge Function picks its OWN named secret key.
//
// The platform injects `SUPABASE_SECRET_KEYS`, a JSON object mapping a key name
// to a `sb_secret_...` value. A function reads only the entry named for it
// (SECRET_KEY_NAMES below, the single mapping table; authority.json repeats the
// name as `secretKeyName` and a test keeps the two equal). Anything else falls
// back to the legacy `SUPABASE_SERVICE_ROLE_KEY`, i.e. today's behaviour:
//   - the variable is missing, is not JSON, or is not a plain object;
//   - the function's own entry is missing or is not a `sb_secret_` string.
// The `default` entry and the entries of other functions are never used, so a
// shared or foreign key is never picked silently. Nothing here writes or logs a
// key value; there is no error message that could carry one.
export const SECRET_KEY_NAMES = {
  "apple-asn-v2": "apple_asn_v2",
  "google-rtdn": "google_rtdn",
  "delete-account": "delete_account",
  "ai-gateway": "ai_gateway",
  "mcp": "mcp",
  "ops-alarm": "ops_alarm",
} as const;

export type FunctionName = keyof typeof SECRET_KEY_NAMES;

type EnvLike = { get(name: string): string | undefined };

export function serviceKeyFor(fn: FunctionName, env: EnvLike = Deno.env) {
  const legacy = env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";
  const raw = env.get("SUPABASE_SECRET_KEYS");
  if (!raw) return legacy;
  let dict: unknown;
  try {
    dict = JSON.parse(raw);
  } catch {
    return legacy;
  }
  if (dict === null || typeof dict !== "object" || Array.isArray(dict)) {
    return legacy;
  }
  const name = SECRET_KEY_NAMES[fn];
  if (!Object.prototype.hasOwnProperty.call(dict, name)) return legacy;
  const own = (dict as Record<string, unknown>)[name];
  return typeof own === "string" && own.startsWith("sb_secret_") ? own : legacy;
}

/** The name a missing service key is reported under. */
export const LEGACY_KEY_NAME = "SUPABASE_SERVICE_ROLE_KEY";

/** True when neither the function's own key nor the legacy key has a value. */
export function lacksServiceKey(
  fn: FunctionName,
  env: EnvLike = Deno.env,
): boolean {
  return serviceKeyFor(fn, env).trim() === "";
}
