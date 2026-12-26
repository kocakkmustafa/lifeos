// L2-181: restoring the purchase of a deleted account, against the LOCAL
// Supabase stack only. The real index.ts of google-rtdn runs in this process
// with real sessions, real RPCs and real account deletions; only Google is
// synthetic (fetch to *.googleapis.com is answered here, any other host that is
// not the local stack is refused, and the service account key is made at run
// time). Apple's signature chain cannot be made up, so its route runs with the
// same real RPCs and a fake signature check. Skipped unless the names are
// granted (functions/README.md, "Local stack probe"):
//   deno test --frozen --no-prompt --allow-net=127.0.0.1:3110 --allow-env \
//     --config supabase/functions/google-rtdn/deno.json \
//     supabase/functions/google-rtdn/restore_local_test.ts
// Needs migration 20261223180000 on the stack.
import { createClient } from "npm:@supabase/supabase-js@2.45.4";
import {
  createProbeUser,
  deleteProbeUser,
  type ProbeUser,
  readLocalStack,
} from "../_shared/local_stack.ts";
import { readAccountGone } from "../_shared/store_account_gone.ts";
import { sessionUserFrom } from "../_shared/user_auth.ts";
import { createAppleVerifyHandler } from "../apple-asn-v2/purchase_verify.ts";
import type { SubscriptionRow } from "../_shared/types.ts";

const stack = readLocalStack();
const LIFETIME = "com.mustafakaankocak.lifeos.pro.lifetime";
const MONTHLY = "com.mustafakaankocak.lifeos.pro.monthly";
const PACKAGE = "com.example.lifeos.local";
const GOOGLE = /(^|\.)googleapis\.com$/;

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

type Answer = { status: number; body: Record<string, unknown> };
/** What the synthetic Play says about one purchase token. */
type Play = {
  account?: string;
  productId: string;
  orderState?: string;
};

Deno.test({
  name:
    "L2-181 local: a deleted account's purchase is bound once, a living one's is refused",
  ignore: stack === null,
  // index.ts keeps clients open for the life of the function.
  sanitizeOps: false,
  sanitizeResources: false,
  fn: async (t) => {
    const s = stack!;
    const db = createClient(s.url, s.secretKey, {
      auth: { persistSession: false },
    });
    const rpc = async (name: string, args: Record<string, unknown>) => {
      const { data, error } = await db.rpc(name, args);
      assert(!error, `${name}: ${error?.code} ${error?.message}`);
      return data;
    };
    // The step of delete-account that removes the store rows; the account itself
    // goes last (deleteProbeUser).
    const cleanUp = (user: ProbeUser) =>
      rpc("delete_account_cleanup_step", {
        p_user: user.id,
        p_step: "subscriptions",
      });
    const row = async (store: string, otid: string) =>
      ((await rpc("store_subscription_lookup", {
        p_store: store,
        p_otid: otid,
      })) as Array<Record<string, unknown>>)[0];

    const plays = new Map<string, Play>();
    const googleReads: string[] = [];
    const google = (url: URL): Response => {
      if (url.hostname === "oauth2.googleapis.com") {
        return Response.json({ access_token: "synthetic", expires_in: 3600 });
      }
      const parts = url.pathname.split("/").map(decodeURIComponent);
      googleReads.push(parts.slice(5).join("/"));
      const last = parts.at(-1)!;
      if (parts.includes("orders")) {
        const token = last.slice("order-".length);
        return Response.json({
          orderId: last,
          purchaseToken: token,
          state: plays.get(token)!.orderState,
        });
      }
      const play = plays.get(last);
      if (!play) return new Response("{}", { status: 404 });
      return parts.includes("products")
        ? Response.json({
          productId: play.productId,
          orderId: `order-${last}`,
          purchaseState: 0,
          acknowledgementState: 1,
          obfuscatedExternalAccountId: play.account,
        })
        : Response.json({
          subscriptionState: "SUBSCRIPTION_STATE_ACTIVE",
          acknowledgementState: "ACKNOWLEDGEMENT_STATE_ACKNOWLEDGED",
          externalAccountIdentifiers: {
            obfuscatedExternalAccountId: play.account,
          },
          lineItems: [{
            productId: play.productId,
            expiryTime: "2099-01-01T00:00:00Z",
          }],
        });
    };

    // The real entry point, with its handler caught instead of a port opened.
    const pair = await crypto.subtle.generateKey(
      {
        name: "RSASSA-PKCS1-v1_5",
        modulusLength: 2048,
        publicExponent: new Uint8Array([1, 0, 1]),
        hash: "SHA-256",
      },
      true,
      ["sign", "verify"],
    );
    const der = new Uint8Array(
      await crypto.subtle.exportKey("pkcs8", pair.privateKey),
    );
    const label = ["PRIVATE", "KEY"].join(" ");
    const env: Record<string, string> = {
      SUPABASE_URL: s.url,
      SUPABASE_SERVICE_ROLE_KEY: s.secretKey,
      GOOGLE_PLAY_PACKAGE_NAME: PACKAGE,
      GOOGLE_PLAY_SERVICE_ACCOUNT_KEY: JSON.stringify({
        client_email: "local@example.invalid",
        token_uri: "https://oauth2.googleapis.com/token",
        private_key_id: "local",
        private_key: `-----BEGIN ${label}-----\n${
          btoa(String.fromCharCode(...der))
        }\n-----END ${label}-----\n`,
      }),
    };
    const realFetch = globalThis.fetch;
    const realServe = Deno.serve;
    const realEnv = new Map(
      Object.keys(env).map((k) => [k, Deno.env.get(k)] as const),
    );
    for (const [k, v] of Object.entries(env)) Deno.env.set(k, v);
    globalThis.fetch = ((input: RequestInfo | URL, init?: RequestInit) => {
      const url = new URL(input instanceof Request ? input.url : input);
      if (GOOGLE.test(url.hostname)) return Promise.resolve(google(url));
      if (url.origin !== s.url) throw new Error(`refused: ${url.hostname}`);
      return realFetch(input, init);
    }) as typeof fetch;
    let entry: ((r: Request) => Promise<Response>) | undefined;
    // deno-lint-ignore no-explicit-any -- a stand-in with only the fields the code reads
    (Deno as any).serve = (h: typeof entry) => {
      entry = h;
    };

    const users: ProbeUser[] = [];
    const account = async () => {
      const user = await createProbeUser(s);
      users.push(user);
      return user;
    };
    const post = async (
      handler: (r: Request) => Promise<Response>,
      name: string,
      user: ProbeUser,
      body: unknown,
    ): Promise<Answer> => {
      const res = await handler(
        new Request(`${s.url}/functions/v1/${name}/verify`, {
          method: "POST",
          headers: { authorization: `Bearer ${user.accessToken}` },
          body: JSON.stringify(body),
        }),
      );
      return { status: res.status, body: await res.json() };
    };
    const run = crypto.randomUUID().slice(0, 8);
    const restore = (user: ProbeUser, token: string, bindUnlinked = true) =>
      post(entry!, "google-rtdn", user, {
        purchaseToken: token,
        productId: plays.get(token)!.productId,
        bindUnlinked,
      });

    try {
      await import("./index.ts");
      assert(entry, "index.ts registered no handler");
      const [first, second] = [await account(), await account()];

      await t.step("living: refused, nothing written", async () => {
        const owner = await account();
        const token = `${run}-living`;
        plays.set(token, { account: owner.id, productId: MONTHLY });
        const out = await restore(first, token);
        assert(out.status === 403, `${out.status}`);
        assert(out.body.error === "account_id_mismatch", `${out.body.error}`);
        assert(!(await row("google", token)), "row written");
      });

      await t.step(
        "being deleted: rows gone, account there, still refused",
        async () => {
          const owner = await account();
          const token = `${run}-running`;
          plays.set(token, {
            account: owner.id,
            productId: LIFETIME,
            orderState: "PROCESSED",
          });
          assert((await restore(owner, token)).status === 200, "bought");
          await cleanUp(owner);
          assert(!(await row("google", token)), "cleanup removed the row");
          const out = await restore(first, token);
          assert(out.status === 403, `${out.status}`);
          // The account goes: from now on the buyer's restore binds it.
          await deleteProbeUser(s, owner.id);
          const later = await restore(first, token);
          assert(later.status === 200, `${JSON.stringify(later)}`);
          assert((await row("google", token)).user_id === first.id, "bound");
        },
      );

      await t.step(
        "deleted: bound once, a second account is refused, renewals stay",
        async () => {
          const owner = await account();
          const token = `${run}-deleted`;
          plays.set(token, { account: owner.id, productId: MONTHLY });
          await deleteProbeUser(s, owner.id);
          const quiet = await restore(first, token, false);
          assert(quiet.status === 403, "without a restore nothing moves");
          assert((await restore(first, token)).status === 200, "bound");
          const out = await restore(second, token);
          assert(out.status === 403 && out.body.error === "owner_conflict");
          assert((await restore(first, token)).status === 200, "again");
          assert((await row("google", token)).user_id === first.id);
        },
      );

      await t.step(
        "two new accounts at the same moment: one gets it",
        async () => {
          const owner = await account();
          await deleteProbeUser(s, owner.id);
          for (let i = 0; i < 10; i++) {
            const token = `${run}-race-${i}`;
            plays.set(token, {
              account: owner.id,
              productId: LIFETIME,
              orderState: "PROCESSED",
            });
            const out = await Promise.all([
              restore(first, token),
              restore(second, token),
            ]);
            const won = out.map((o) => o.status);
            assert([...won].sort().join() === "200,403", `${won}`);
            const winner = won[0] === 200 ? first : second;
            assert((await row("google", token)).user_id === winner.id);
          }
        },
      );

      await t.step(
        "refunded, then deleted: the order says so, no right comes back",
        async () => {
          const owner = await account();
          const token = `${run}-refund`;
          plays.set(token, {
            account: undefined, // bought signed out
            productId: LIFETIME,
            orderState: "PROCESSED",
          });
          assert((await restore(owner, token)).status === 200, "bound");
          await cleanUp(owner);
          await deleteProbeUser(s, owner.id);
          assert(!(await row("google", token)), "the refund is not kept here");
          plays.get(token)!.orderState = "REFUNDED"; // products.get: purchased
          const out = await restore(first, token);
          assert(out.body.status === "refunded", `${JSON.stringify(out)}`);
          assert((await row("google", token)).status === "refunded");
          assert(googleReads.some((r) => r.includes(`orders/order-${token}`)));
        },
      );

      await t.step(
        "Apple: deleted bound, living and family copy refused",
        async () => {
          const living = await account();
          const gone = await account();
          await deleteProbeUser(s, gone.id);
          const tx = (over: Record<string, unknown>) =>
            JSON.stringify({
              transactionId: over.id,
              originalTransactionId: over.id,
              bundleId: PACKAGE,
              productId: MONTHLY,
              environment: "Production",
              type: "Auto-Renewable Subscription",
              inAppOwnershipType: "PURCHASED",
              signedDate: Date.now(),
              expiresDate: Date.now() + 86_400_000,
              ...over,
            });
          const base = Date.now().toString();
          const cases = [
            [{ id: `${base}1`, appAccountToken: gone.id }, 200, undefined],
            [
              { id: `${base}2`, appAccountToken: living.id },
              403,
              "account_token_mismatch",
            ],
            [
              {
                id: `${base}3`,
                appAccountToken: gone.id,
                inAppOwnershipType: "FAMILY_SHARED",
              },
              403,
              "not_the_purchaser",
            ],
          ] as const;
          for (const [over, want, error] of cases) {
            const signed = tx(over);
            const verifyJws = <T>(v: string) =>
              Promise.resolve(JSON.parse(v) as T);
            const handler = createAppleVerifyHandler({
              bundleId: PACKAGE,
              allowedEnvironments: ["Production"],
              getUser: async (jwt) =>
                sessionUserFrom(await db.auth.getUser(jwt)),
              fetchStatus: () =>
                Promise.resolve({
                  environment: "Production" as const,
                  lastTransactions: [{
                    status: 1,
                    signedTransactionInfo: signed,
                  }],
                  // deno-lint-ignore no-explicit-any -- a stand-in with only the fields the code reads
                } as any),
              fetchTransactionInfo: () =>
                Promise.reject(new Error("not asked")),
              verifyJws,
              verifyDeviceJws: verifyJws,
              findExisting: async (id) =>
                // deno-lint-ignore no-explicit-any -- a stand-in with only the fields the code reads
                ((await row("apple", id)) ?? null) as any,
              accountGone: async (id, witness) =>
                readAccountGone(
                  "local",
                  await db.rpc("store_account_gone", {
                    p_user: id,
                    p_witness: witness,
                  }),
                ),
              writeSubscription: async (r: SubscriptionRow) => {
                const kind = await rpc("store_subscription_write", {
                  p_row: r,
                });
                return kind === "written"
                  ? { kind: "written" }
                  : { kind: "owner_conflict" };
              },
              bindOwner: async (id, userId) =>
                (await rpc("store_subscription_bind_owner", {
                    p_store: "apple",
                    p_otid: id,
                    p_user: userId,
                  }))
                  ? "bound"
                  : "owner_conflict",
            });
            const out = await post(handler, "apple-asn-v2", first, {
              transactionId: over.id,
              signedTransaction: signed,
              bindUnlinked: true,
            });
            assert(out.status === want, `${JSON.stringify(out)}`);
            assert(out.body.error === error, `${out.body.error}`);
            assert(
              (await row("apple", over.id))?.user_id ===
                (want === 200 ? first.id : undefined),
            );
          }
        },
      );
    } finally {
      globalThis.fetch = realFetch;
      Deno.serve = realServe;
      for (const [k, v] of realEnv) {
        if (v === undefined) Deno.env.delete(k);
        else Deno.env.set(k, v);
      }
      for (const user of users) await deleteProbeUser(s, user.id);
    }
  },
});
