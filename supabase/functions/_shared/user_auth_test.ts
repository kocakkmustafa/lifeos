// LIFE-182: the user-JWT gate of the purchase-verification routes.
import {
  authenticateUser,
  type GetUserResult,
  isVerifyPath,
  sessionUserFrom,
} from "./user_auth.ts";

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

// The production adapters pass the RETURNED `auth.getUser` result through
// sessionUserFrom: supabase-js reports an outage as `{ error }`, not a throw.
const viaResult = (result: GetUserResult) => () =>
  Promise.resolve().then(() => sessionUserFrom(result));
const errorResult = (name: string, status?: number): GetUserResult => ({
  data: { user: null },
  error: { name, status },
});

Deno.test("a returned invalid-session error (4xx) is 401", async () => {
  for (const status of [400, 401, 403, 404]) {
    const out = await authenticateUser(
      req("Bearer a.b.c"),
      viaResult(errorResult("AuthApiError", status)),
    );
    assert(
      !out.ok && out.response.status === 401,
      `status ${status} should be 401`,
    );
  }
  const noUser = await authenticateUser(
    req("Bearer a.b.c"),
    viaResult({ data: { user: null }, error: null }),
  );
  assert(!noUser.ok && noUser.response.status === 401);
});

Deno.test("a returned outage error is 503, not 401", async () => {
  const outages: GetUserResult[] = [
    errorResult("AuthRetryableFetchError", 0),
    errorResult("AuthRetryableFetchError", 503),
    errorResult("AuthRetryableFetchError", 400),
    errorResult("AuthApiError", 500),
    errorResult("AuthApiError", 502),
    errorResult("AuthApiError", 429),
    errorResult("AuthUnknownError"),
  ];
  for (const result of outages) {
    const out = await authenticateUser(req("Bearer a.b.c"), viaResult(result));
    assert(
      !out.ok && out.response.status === 503,
      `${result.error?.name}/${result.error?.status} should be 503`,
    );
    const body = await out.response.json();
    assert(body.error === "auth_unavailable");
  }
});

Deno.test("a returned user maps through, anonymous flag kept", async () => {
  const good = await authenticateUser(
    req("Bearer a.b.c"),
    viaResult({ data: { user: { id: ID } }, error: null }),
  );
  assert(good.ok && good.userId === ID);
  const anon = await authenticateUser(
    req("Bearer a.b.c"),
    viaResult({ data: { user: { id: ID, is_anonymous: true } }, error: null }),
  );
  assert(!anon.ok && anon.response.status === 401);
});
