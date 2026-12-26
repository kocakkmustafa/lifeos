// LIFE-192 slice 3b: differential probe against the LOCAL Supabase stack only.
// For each row shape a call site sends today and each starting state of the
// stored row, the pre-3b write (PostgREST upsert ignoreDuplicates + update,
// copied verbatim below from origin/main) and the new write
// (store_subscription_write RPC) run on twin rows; the resulting rows and the
// answers must be identical. Skipped unless the local-stack names are granted
// (functions/README.md, "Local stack probe"):
//   deno test --frozen --no-prompt --allow-net=127.0.0.1:3110 \
//     --allow-env=LIFEOS_LOCAL_API_URL,LIFEOS_LOCAL_SECRET_KEY,LIFEOS_LOCAL_PUBLISHABLE_KEY \
//     --config supabase/functions/google-rtdn/deno.json supabase/functions/google-rtdn/subscription_write_local_test.ts
// Needs migration 20261216800000 applied to the local stack, and NOT yet
// 20261223010000 (L2-110): the old write and the fixtures use the table
// directly. `supabase db reset --local --version 20261223000000` gives that
// state; a plain reset afterwards brings the stack back. The hosted
// platform is never contacted (readLocalStack refuses any non-local URL).
import { createClient } from "npm:@supabase/supabase-js@2.45.4";
import {
  createProbeUser,
  deleteProbeUser,
  readLocalStack,
} from "../_shared/local_stack.ts";
import {
  type SubscriptionsDb,
  writeSubscription,
} from "./subscription_write.ts";
import type { SubscriptionRow } from "../_shared/types.ts";

const stack = readLocalStack();

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

type Row = Record<string, unknown>;
type Outcome = {
  error: { message: string; code?: string } | null;
  ownerConflict?: true;
};

// The pre-3b write, verbatim from google-rtdn/subscription_write.ts on main
// (apple-asn-v2/index.ts had the same two requests).
// deno-lint-ignore no-explicit-any -- the untyped client of the old write, kept as it was
async function legacyWrite(db: any, row: SubscriptionRow): Promise<Outcome> {
  const inserted = await db.from("subscriptions")
    .upsert(row, {
      onConflict: "store,original_transaction_id",
      ignoreDuplicates: true,
    })
    .select("original_transaction_id");
  if (inserted.error) return { error: inserted.error };
  if (inserted.data && inserted.data.length > 0) return { error: null };
  const { user_id: owner, ...rest } = row;
  let q = db.from("subscriptions")
    .update(owner ? row : rest)
    .eq("store", row.store)
    .eq("original_transaction_id", row.original_transaction_id);
  if (owner) q = q.or(`user_id.is.null,user_id.eq.${owner}`);
  const updated = await q.select("original_transaction_id");
  if (updated.error) return { error: updated.error };
  if (updated.data && updated.data.length > 0) return { error: null };
  return owner
    ? { error: null, ownerConflict: true }
    : { error: { message: "row_vanished" } };
}

const outcome = (o: Outcome) =>
  o.ownerConflict
    ? "owner_conflict"
    : o.error
    ? `error:${o.error.code ?? o.error.message}`
    : "written";

Deno.test({
  name:
    "LIFE-192 3b local: the RPC writes exactly what the PostgREST upsert+update wrote, per call-site shape and stored state",
  ignore: stack === null,
  fn: async () => {
    const s = stack!;
    const db = createClient(s.url, s.secretKey, {
      auth: { persistSession: false },
    });
    const a = await createProbeUser(s);
    const b = await createProbeUser(s);
    const gone = await createProbeUser(s);
    await deleteProbeUser(s, gone.id); // a user that no longer exists (23503)
    const run = `p3b-${crypto.randomUUID().slice(0, 8)}`;
    try {
      const stored = (
        store: string,
        owner: string | null,
        mark: string,
      ): Row => ({
        user_id: owner,
        store,
        product_id: "lifeos.premium.monthly",
        tier: "plus",
        period: "monthly",
        status: "active",
        latest_transaction_id: "lt-stored",
        environment: "Production",
        expires_at: "2027-01-01T00:00:00Z",
        grace_period_expires_at: "2027-01-05T00:00:00Z",
        auto_renew: false,
        last_notification_type: "STORED",
        last_notification_subtype: "stored-sub",
        last_notification_at: "2026-12-01T00:00:00Z",
        store_event_at: mark,
        raw_payload: { k: "stored" },
      });
      const states: Array<[string, (store: string) => Row | null]> = [
        ["absent", () => null],
        ["unowned", (st) => stored(st, null, "2026-12-01T00:00:00Z")],
        ["owned-a", (st) => stored(st, a.id, "2026-12-01T00:00:00Z")],
        ["owned-b", (st) => stored(st, b.id, "2026-12-01T00:00:00Z")],
        ["newer-mark", (st) => stored(st, a.id, "2026-12-31T00:00:00Z")],
      ];
      // Row shapes, as the call sites build them (see the PR table).
      const full = (store: "apple" | "google", owner: string | null): Row => ({
        user_id: owner,
        store,
        product_id: "lifeos.premium.yearly",
        tier: "pro",
        period: "yearly",
        status: "expired",
        latest_transaction_id: "lt-new",
        environment: "Sandbox",
        expires_at: "2028-01-01T00:00:00.000Z",
        grace_period_expires_at: null,
        auto_renew: true,
        last_notification_type: store === "apple"
          ? "EXPIRED"
          : "SUBSCRIPTION_EXPIRED",
        last_notification_subtype: null,
        last_notification_at: "2026-12-16T00:00:00.000Z",
        store_event_at: "2026-12-10T00:00:00.000Z",
        raw_payload: { notification: { n: 1 }, purchase: null },
      });
      const shapes: Array<[string, (owner: string | null) => Row]> = [
        ["A1/A4 apple full", (o) => full("apple", o)],
        [
          "A4 apple verify",
          (o) => ({
            ...full("apple", o),
            last_notification_type: "CLIENT_VERIFY",
            raw_payload: { source: "client_verify" },
          }),
        ],
        ["G1/G5 google full", (o) => full("google", o)],
        [
          "A1 no store mark",
          (o) => ({ ...full("apple", o), store_event_at: null }),
        ],
        ["G4 google one-time", (o) => {
          const r: Row = {
            ...full("google", o),
            environment: null,
            expires_at: null,
            auto_renew: false,
            last_notification_type: "ONE_TIME_2",
            status: "refunded",
            period: "lifetime",
          };
          delete r.grace_period_expires_at;
          return r;
        }],
        ["future caller: no auto_renew", (o) => {
          const { auto_renew: _a, ...r } = full("google", o);
          return r;
        }],
        ["future caller: required only", (o) => ({
          user_id: o,
          store: "google",
          product_id: "x",
          tier: "pro",
          period: "monthly",
          status: "active",
        })],
        [
          "raw_payload null",
          (o) => ({ ...full("apple", o), raw_payload: null }),
        ],
        ["required null", (o) => ({ ...full("apple", o), status: null })],
      ];
      const owners: Array<[string, string | null]> = [
        ["owner a", a.id],
        ["owner A upper", a.id.toUpperCase()],
        ["no owner", null],
        ["deleted owner", gone.id],
      ];
      const strip = (r: Row | null) => {
        if (!r) return null;
        const {
          id: _i,
          created_at: _c,
          updated_at: _u,
          original_transaction_id: _o,
          ...rest
        } = r;
        return JSON.stringify(
          Object.keys(rest).sort().map((k) => [k, rest[k]]),
        );
      };
      let n = 0;
      let compared = 0;
      for (const [stateName, state] of states) {
        for (const [shapeName, shape] of shapes) {
          for (const [ownerName, owner] of owners) {
            n++;
            const base = shape(owner);
            const otidL = `${run}-${n}-L`;
            const otidN = `${run}-${n}-N`;
            const st = state(base.store as string);
            if (st) {
              const ins = await db.from("subscriptions").insert([
                { ...st, original_transaction_id: otidL },
                { ...st, original_transaction_id: otidN },
              ]);
              assert(!ins.error, `fixture: ${ins.error?.message}`);
            }
            const legacy = await legacyWrite(
              db,
              {
                ...base,
                original_transaction_id: otidL,
              } as unknown as SubscriptionRow,
            );
            const now = await writeSubscription(
              db as unknown as SubscriptionsDb,
              {
                ...base,
                original_transaction_id: otidN,
              } as unknown as SubscriptionRow,
            );
            const label = `${stateName} / ${shapeName} / ${ownerName}`;
            assert(
              outcome(legacy) === outcome(now),
              `${label}: legacy ${outcome(legacy)} vs rpc ${outcome(now)}`,
            );
            const read = async (otid: string) => {
              const { data, error } = await db.from("subscriptions").select("*")
                .eq("store", base.store as string).eq(
                  "original_transaction_id",
                  otid,
                )
                .maybeSingle();
              assert(!error, `read: ${error?.message}`);
              return data as Row | null;
            };
            const rl = strip(await read(otidL));
            const rn = strip(await read(otidN));
            assert(
              rl === rn,
              `${label}: rows differ\nlegacy ${rl}\nrpc    ${rn}`,
            );
            compared++;
          }
        }
      }
      assert(
        compared === states.length * shapes.length * owners.length,
        "all compared",
      );
      console.log(`compared ${compared} legacy/rpc pairs`);
    } finally {
      await db.from("subscriptions").delete().like(
        "original_transaction_id",
        `${run}-%`,
      );
      await deleteProbeUser(s, a.id);
      await deleteProbeUser(s, b.id);
    }
  },
});
