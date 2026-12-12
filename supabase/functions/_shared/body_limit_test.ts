import { BodyTooLargeError, readLimitedText } from "./body_limit.ts";

function assert(condition: unknown, message: string): asserts condition {
  if (!condition) throw new Error(message);
}

const req = (body: BodyInit | null) =>
  new Request("https://x.test/", { method: "POST", body });

Deno.test("a body at the limit is read whole", async () => {
  assert(
    await readLimitedText(req("a".repeat(100)), 100) === "a".repeat(100),
    "at limit",
  );
});

Deno.test("one byte over the limit throws BodyTooLargeError", async () => {
  try {
    await readLimitedText(req("a".repeat(101)), 100);
  } catch (e) {
    assert(e instanceof BodyTooLargeError, "wrong error");
    return;
  }
  throw new Error("expected BodyTooLargeError");
});

Deno.test("a missing body is an empty string", async () => {
  assert(await readLimitedText(req(null), 100) === "", "empty");
});

Deno.test("multi-byte characters are counted in bytes, not characters", async () => {
  // 60 × "ç" = 120 bytes.
  try {
    await readLimitedText(req("ç".repeat(60)), 100);
  } catch (e) {
    assert(e instanceof BodyTooLargeError, "wrong error");
    return;
  }
  throw new Error("expected BodyTooLargeError");
});
