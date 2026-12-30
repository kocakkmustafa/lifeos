// The publishable key a function sends next to a caller's own JWT.
//
// The platform injects `SUPABASE_PUBLISHABLE_KEYS`, a JSON object mapping a key
// name to a `sb_publishable_...` value. The function's own entry comes first
// (same name as in SECRET_KEY_NAMES), then `default`, then the old key the
// caller of this helper hands in, i.e. today's behaviour. Unlike service_key.ts,
// `default` is used: a publishable key is made to be public, and which one is
// sent does not change what the caller may do. Nothing here writes or logs a
// key value.
import { type FunctionName, SECRET_KEY_NAMES } from "./service_key.ts";

type EnvLike = { get(name: string): string | undefined };

/** The name the old key is read from, and a missing key is reported under. */
export const LEGACY_PUBLISHABLE_NAME = "SUPABASE_ANON_KEY";

export function publishableKeyOr(
  fn: FunctionName,
  legacy: string | undefined,
  env: EnvLike = Deno.env,
): string {
  let dict: unknown;
  try {
    dict = JSON.parse(env.get("SUPABASE_PUBLISHABLE_KEYS") || "null");
  } catch {
    dict = null;
  }
  if (dict !== null && typeof dict === "object" && !Array.isArray(dict)) {
    for (const name of [SECRET_KEY_NAMES[fn], "default"]) {
      if (!Object.prototype.hasOwnProperty.call(dict, name)) continue;
      const key = (dict as Record<string, unknown>)[name];
      if (typeof key === "string" && key.startsWith("sb_publishable_")) {
        return key;
      }
    }
  }
  return legacy ?? "";
}
