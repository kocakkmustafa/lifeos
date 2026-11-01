import {
  periodFromProductId,
  PRODUCT_IDS,
  tierFromProductId,
} from "./types.ts";

function equal(actual: unknown, expected: unknown) {
  if (actual !== expected) throw new Error(`${actual} !== ${expected}`);
}

for (
  const [id, tier, period] of [
    ["lifeos.premium.monthly", "pro", "monthly"],
    ["lifeos.premium.yearly", "pro", "yearly"],
    ["com.mustafakaankocak.lifeos.plus.monthly", "plus", "monthly"],
    ["com.mustafakaankocak.lifeos.plus.yearly", "plus", "yearly"],
    ["com.mustafakaankocak.lifeos.pro.monthly", "pro", "monthly"],
    ["com.mustafakaankocak.lifeos.pro.yearly", "pro", "yearly"],
    ["com.mustafakaankocak.lifeos.pro.lifetime", "pro", "lifetime"],
  ]
) {
  Deno.test(`catalogue ${id}`, () => {
    equal(Object.values(PRODUCT_IDS).some((value) => value === id), true);
    equal(tierFromProductId(id), tier);
    equal(periodFromProductId(id), period);
  });
}

Deno.test("unknown Premium-like product grants no paid tier", () => {
  equal(tierFromProductId("unknown.premium.yearly"), "free");
  equal(
    tierFromProductId("com.mustafakaankocak.lifeos.premium.monthly"),
    "free",
  );
});
