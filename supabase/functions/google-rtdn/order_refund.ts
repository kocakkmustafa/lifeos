// L2-181: has the store given the money of a one-time purchase back?
//
// purchases.products.get can keep saying "purchased" after a refund without a
// revocation, and the stored refund goes when its account is deleted. The order
// itself keeps the answer, so it is asked before such a purchase is bound to an
// account (orders.get, same scope and service account as every other call here).
//
//   https://developers.google.com/android-publisher/api-ref/rest/v3/orders/get
//
// purchases.voidedpurchases.list is not enough: it reaches back 30 days and
// leaves out refunds without a revocation.
import { storeTimeout } from "../_shared/store_http.ts";
import type { GooglePlayProductPurchase } from "../_shared/types.ts";

/** The part of an Order this check reads. */
export type GooglePlayOrder = {
  orderId?: string;
  purchaseToken?: string;
  state?: string;
};

export type RefundVerdict = "kept" | "refunded" | "unclear";

/** Only an order of this same purchase, in a final state, is a verdict. */
export function refundVerdict(
  order: GooglePlayOrder,
  purchaseToken: string,
): RefundVerdict {
  if (order.purchaseToken !== purchaseToken) return "unclear";
  switch (order.state) {
    case "PROCESSED":
    case "PARTIALLY_REFUNDED": // part of the price back; the purchase stands
      return "kept";
    case "REFUNDED":
    case "CANCELED":
      return "refunded";
    default:
      return "unclear"; // a refund under way, pending, or not said
  }
}

/** A promo-code purchase without an order: no money, so nothing to refund. */
export const withoutOrder = (product: GooglePlayProductPurchase) =>
  !product.orderId && product.purchaseType === 1;

/** GET .../applications/{pkg}/orders/{orderId}; throws on failure. */
export async function fetchOrder(
  accessToken: string,
  packageName: string,
  orderId: string,
  fetchFn: typeof fetch = fetch,
): Promise<GooglePlayOrder> {
  const url =
    `https://androidpublisher.googleapis.com/androidpublisher/v3/applications/${
      encodeURIComponent(packageName)
    }/orders/${encodeURIComponent(orderId)}`;
  const res = await fetchFn(url, {
    headers: { authorization: `Bearer ${accessToken}` },
    signal: storeTimeout(),
  });
  if (!res.ok) {
    await res.body?.cancel();
    // 401 or 403 here means the service account may not read orders.
    throw new Error(`google_order_read_failed: ${res.status}`);
  }
  return await res.json() as GooglePlayOrder;
}
