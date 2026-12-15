// LIFE-182: the user-JWT gate of the purchase-verification routes.
import { authenticateUser, isVerifyPath } from "./user_auth.ts";

function assert(ok: unknown, message = "assertion failed"): asserts ok {
  if (!ok) throw new Error(message);
}

const ID = "11111111-1111-4111-8111-111111111111";
const req = (auth?: string) =>
  new Request("https://x.test/f/verify", {
    method: "POST",
    headers: auth ? { authorization: auth } : {},
  });

Deno.test("verify path is told apart from the webhook path", () => {
  assert(isVerifyPath(new Request("https://x.test/apple-asn-v2/verify")));
  assert(isVerifyPath(new Request("https://x.test/google-rtdn/verify/")));
  assert(!isVerifyPath(new Request("https://x.test/apple-asn-v2")));
  assert(!isVerifyPath(new Request("https://x.test/apple-asn-v2/verify/x")));
});

Deno.test("missing, malformed, invalid and anonymous callers are 401", async () => {
  const ok = () => Promise.resolve({ id: ID, isAnonymous: false });
  assert(!(await authenticateUser(req(), ok)).ok);
  assert(!(await authenticateUser(req("Basic abc"), ok)).ok);
  const none = await authenticateUser(
    req("Bearer a.b.c"),
    () => Promise.resolve(null),
  );
  assert(!none.ok && none.response.status === 401);
  const anon = await authenticateUser(
    req("Bearer a.b.c"),
    () => Promise.resolve({ id: ID, isAnonymous: true }),
  );
  assert(!anon.ok && anon.response.status === 401);
});

Deno.test("an auth outage is 503, a real user passes", async () => {
  const out = await authenticateUser(
    req("Bearer a.b.c"),
    () => Promise.reject(new Error("x")),
  );
  assert(!out.ok && out.response.status === 503);
  const good = await authenticateUser(
    req("Bearer a.b.c"),
    () => Promise.resolve({ id: ID.toUpperCase(), isAnonymous: false }),
  );
  assert(good.ok && good.userId === ID);
});
