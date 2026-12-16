// YENI-68: one owner read for the RTDN webhook and /verify.
import { googlePurchaseOwner } from "./account_owner.ts";
import type { GooglePlaySubscriptionPurchaseV2 } from "../_shared/types.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const ID = "3f2b8c1e-4d5a-4b6c-8e7f-0a1b2c3d4e5f";
const OTHER = "9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d";

const p = (
  ids: GooglePlaySubscriptionPurchaseV2["externalAccountIdentifiers"],
) => ({ externalAccountIdentifiers: ids }) as GooglePlaySubscriptionPurchaseV2;

Deno.test("googlePurchaseOwner: obfuscated UUID, lower-cased", () => {
  assert(
    googlePurchaseOwner(p({ obfuscatedExternalAccountId: ID })) === ID,
    "lower",
  );
  assert(
    googlePurchaseOwner(
      p({ obfuscatedExternalAccountId: ID.toUpperCase() }),
    ) ===
      ID,
    "upper is lower-cased",
  );
});

Deno.test("googlePurchaseOwner: externalAccountId is never read", () => {
  assert(googlePurchaseOwner(p({ externalAccountId: ID })) === null, "alone");
  assert(
    googlePurchaseOwner(
      p({ obfuscatedExternalAccountId: ID, externalAccountId: OTHER }),
    ) === ID,
    "obfuscated wins",
  );
});

Deno.test("googlePurchaseOwner: missing or non-UUID is null", () => {
  for (
    const ids of [
      undefined,
      {},
      { obfuscatedExternalAccountId: "" },
      { obfuscatedExternalAccountId: "buyer-a" },
      { obfuscatedExternalAccountId: ` ${ID}` },
      { obfuscatedExternalAccountId: 42 as unknown as string },
    ]
  ) {
    assert(googlePurchaseOwner(p(ids)) === null, JSON.stringify(ids));
  }
  assert(
    googlePurchaseOwner(
      undefined as unknown as GooglePlaySubscriptionPurchaseV2,
    ) === null,
    "no purchase",
  );
});
