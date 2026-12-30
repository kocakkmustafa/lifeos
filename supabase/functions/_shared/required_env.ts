// L2-110: a function whose environment is not complete stays closed.
//
// REQUIRED_ENV is the one list of what each function cannot work without, per
// route. A value that is missing or blank answers every request with 503 before
// the caller, the body or a store is looked at. There is no built-in default
// for any of these names: a default would make a test deployment act with the
// identity of the live app. Set the names BEFORE the deploy: a store repeats a
// notification after a 503 only for a limited time.
//
// Checked once, when the function starts, because the entry points read their
// values once as well. The log line carries names only, never a value.
//
// Optional names (the function is complete, and closed on that point, without
// them) are in functions/README.md, "Environment variables".
import {
  LEGACY_PUBLISHABLE_NAME,
  publishableKeyOr,
} from "./publishable_key.ts";
import {
  type FunctionName,
  lacksServiceKey,
  LEGACY_KEY_NAME,
} from "./service_key.ts";

type EnvLike = { get(name: string): string | undefined };

export const REQUIRED_ENV = {
  "apple-asn-v2": {
    webhook: ["SUPABASE_URL", "APPLE_BUNDLE_ID"],
    verify: [
      "SUPABASE_URL",
      "APPLE_BUNDLE_ID",
      "APPLE_IAP_KEY_ID",
      "APPLE_IAP_ISSUER_ID",
      "APPLE_IAP_PRIVATE_KEY",
    ],
  },
  "google-rtdn": {
    webhook: [
      "SUPABASE_URL",
      "GOOGLE_PLAY_PACKAGE_NAME",
      "GOOGLE_PLAY_SERVICE_ACCOUNT_KEY",
      "RTDN_PUSH_AUDIENCE",
      "RTDN_PUSH_SA_EMAIL",
    ],
    verify: [
      "SUPABASE_URL",
      "GOOGLE_PLAY_PACKAGE_NAME",
      "GOOGLE_PLAY_SERVICE_ACCOUNT_KEY",
    ],
  },
  "delete-account": { main: ["SUPABASE_URL", "SUPABASE_ANON_KEY"] },
  // Without ANTHROPIC_API_KEY the gateway answers no model request and shows no
  // policy, but an account can still give and withdraw its consent (handler.ts).
  "ai-gateway": { main: ["SUPABASE_URL"] },
  "mcp": { main: ["SUPABASE_URL"] },
  "ops-alarm": {
    main: [
      "SUPABASE_URL",
      "OPS_CALL_KEY",
      "OPS_MAIL_HOST",
      "OPS_MAIL_USER",
      "OPS_MAIL_PASSWORD",
      "OPS_MAIL_FROM",
      "OPS_MAIL_TO",
    ],
  },
} as const satisfies Record<
  FunctionName,
  Record<string, readonly string[]>
>;

type Handler = (req: Request) => Response | Promise<Response>;

/** Names without a value; a key of either kind counts under its legacy name. */
export function missingEnv<F extends FunctionName>(
  fn: F,
  route: keyof (typeof REQUIRED_ENV)[F] & string,
  env: EnvLike = Deno.env,
): string[] {
  const routes: Record<string, readonly string[]> = REQUIRED_ENV[fn];
  const missing = routes[route].filter((name) => {
    const value = env.get(name);
    return !(name === LEGACY_PUBLISHABLE_NAME
      ? publishableKeyOr(fn, value, env)
      : value)?.trim();
  });
  if (lacksServiceKey(fn, env)) missing.push(LEGACY_KEY_NAME);
  return missing;
}

/** `handler` when the environment is complete, otherwise a closed door (503). */
export function closedWhenIncomplete<F extends FunctionName>(
  fn: F,
  route: keyof (typeof REQUIRED_ENV)[F] & string,
  handler: Handler,
  env: EnvLike = Deno.env,
): Handler {
  const missing = missingEnv(fn, route, env);
  if (missing.length === 0) return handler;
  console.error(`${fn} (${route}) is closed, not set: ${missing.join(", ")}`);
  return () => Response.json({ error: "unavailable" }, { status: 503 });
}
