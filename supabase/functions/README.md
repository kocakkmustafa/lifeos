# LifeOS Supabase Edge Functions

Direct-store subscription event processing — no RevenueCat.

This directory ships five Deno-based Edge Functions. Two receive webhooks from
Apple App Store Server Notifications V2 and Google Play Real-Time Developer
Notifications, verify their authenticity, and project the events onto a
single `public.subscriptions` table that the Flutter app reads from. The
other three are the account-deletion endpoint, the AI gateway and the
read-only MCP endpoint for external AI clients.

```
supabase/functions/
├── _shared/                  shared TypeScript interfaces, SKU catalogue, service-key headers, import-pin and env-name tests
├── apple-asn-v2/             Apple ASN V2 webhook          (deno.json, deno.lock)
├── google-rtdn/              Google RTDN (Pub/Sub push)    (deno.json, deno.lock)
├── delete-account/           signed-in user deletes the account (deno.json, deno.lock)
├── ai-gateway/               AI gateway (docs/AI_GATEWAY.md) (deno.json; no remote imports)
├── mcp/                      read-only external AI access   (deno.json; no remote imports)
└── README.md                 this file
```

Reproducibility (LIFE-173): every remote import names an exact version, every
function directory has a `deno.json`, and a function that imports remote code
has a `deno.lock` that records the digests of that function's remote tree for
local runs (`deno test`, `deno check`). `ai-gateway` and `mcp` import nothing
remote, so they need no lock file. `_shared/import_pin_test.ts` fails when an
import is unpinned, a function has no `deno.json`, a function that imports
remote code has no `deno.lock`, or a function has no `verify_jwt` entry in
`supabase/config.toml`. **No CI job runs Deno yet**: the test is run by hand
until the CI owner adds a step (contract request in the LIFE-173 pull request).
Whether `supabase functions deploy` reads `deno.lock` is not verified; until it
is, the exact versions in the imports are the reproducibility guarantee and the
lock is the extra check. `supabase/config.toml` (tracked) holds each function's
`verify_jwt` (see Deploy).

## Subscription catalogue

New sales use **Premium** with two store products. Both map to the existing
internal `pro` entitlement tier; `free` and legacy `plus` remain unchanged.

| New-sale product ID | Internal tier | Period |
|---------------------|---------------|--------|
| `lifeos.premium.monthly` | pro | monthly |
| `lifeos.premium.yearly` | pro | yearly |

Prices are managed by the stores and displayed from their product metadata.
The approved USD prices are 9.99 monthly and 79.99 yearly, with no new trial
or offer. A source catalogue change does not create or activate store products,
deploy these functions, or prove purchase/restore readiness.

The server also preserves these five **historical recognition mappings** for
subscription continuity. They are not offered for new sale by this catalogue:

| Product ID                                          | Tier | Period   |
|-----------------------------------------------------|------|----------|
| `com.mustafakaankocak.lifeos.plus.monthly`          | plus | monthly  |
| `com.mustafakaankocak.lifeos.plus.yearly`           | plus | yearly   |
| `com.mustafakaankocak.lifeos.pro.monthly`           | pro  | monthly  |
| `com.mustafakaankocak.lifeos.pro.yearly`            | pro  | yearly   |
| `com.mustafakaankocak.lifeos.pro.lifetime`          | pro  | lifetime |

Historical recognition is not evidence that these products exist or are live
in either store. In particular, no lifetime sale is enabled. Existing legacy
subscriber prices and entitlements are not migrated by this catalogue change.

## Environment variables

Set these via `supabase secrets set <NAME>=<VALUE>` before deploying.

| Name                              | Source           | Used by      | Notes |
|-----------------------------------|------------------|--------------|-------|
| `APPLE_BUNDLE_ID`                 | manual           | apple-asn-v2 | `com.mustafakaankocak.lifeos` |
| `GOOGLE_PLAY_PACKAGE_NAME`        | manual           | google-rtdn  | `com.mustafakaankocak.lifeos` |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY` | GCP / Play Cons. | google-rtdn  | JSON key or base64-encoded JSON for a service account with the `androidpublisher` scope |
| `RTDN_PUSH_AUDIENCE`              | authorized deploy | google-rtdn | Required exact OIDC audience configured on the Pub/Sub push subscription |
| `RTDN_PUSH_SA_EMAIL`              | authorized deploy | google-rtdn | Required exact verified push service-account email; distinct from Play API credentials |
| `SUPABASE_URL`                    | auto-injected    | all five     | provided by Supabase Edge runtime |
| `SUPABASE_SERVICE_ROLE_KEY`       | auto-injected    | all five     | provided by Supabase Edge runtime; legacy key, see LIFE-192 for the move to `sb_secret_` |
| `SUPABASE_ANON_KEY`               | auto-injected    | delete-account | `getUser` with the caller's JWT |
| `ANTHROPIC_API_KEY`               | manual (secret)  | ai-gateway   | provider key; without it no provider is registered and the gateway stays closed |
| `RTDN_REQUIRE_OIDC`               | manual           | google-rtdn  | legacy flag: `index.ts` reads it and passes it on as `requireOidc`, but nothing branches on that field (`oidc.ts` only declares it); it cannot turn verification off (see Deploy) |

### Generating the Google service-account key

1. In Google Cloud Console, pick the project linked to your Play Console app.
2. IAM → Service Accounts → "Create service account".
3. Grant the service account the `Pub/Sub Subscriber` role (for the
   notifications topic) and link it in Play Console under
   *Setup → API access → Linked accounts*.
4. Create a JSON key for the service account, then either:
   - paste the raw JSON: `supabase secrets set GOOGLE_PLAY_SERVICE_ACCOUNT_KEY="$(cat key.json)"`
   - or base64-encode for safer copy/paste: `supabase secrets set GOOGLE_PLAY_SERVICE_ACCOUNT_KEY="$(base64 -i key.json)"`
   The function accepts both shapes.

## Database schema

These functions assume a `public.subscriptions` table exists. Add a migration
like the following (mirror the conventions in
`supabase/migrations/20260512_households.sql`):

```sql
CREATE TABLE IF NOT EXISTS public.subscriptions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
  store TEXT NOT NULL CHECK (store IN ('apple','google')),
  product_id TEXT NOT NULL,
  tier TEXT NOT NULL CHECK (tier IN ('free','plus','pro')),
  period TEXT NOT NULL CHECK (period IN ('monthly','yearly','lifetime')),
  status TEXT NOT NULL CHECK (status IN (
    'active','in_grace_period','on_hold','paused',
    'cancelled','expired','refunded','revoked'
  )),
  original_transaction_id TEXT NOT NULL,
  latest_transaction_id TEXT,
  environment TEXT CHECK (environment IN ('Sandbox','Production')),
  expires_at TIMESTAMPTZ,
  grace_period_expires_at TIMESTAMPTZ,
  auto_renew BOOLEAN NOT NULL DEFAULT true,
  last_notification_type TEXT,
  last_notification_subtype TEXT,
  last_notification_at TIMESTAMPTZ,
  raw_payload JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (store, original_transaction_id)
);

CREATE INDEX IF NOT EXISTS subscriptions_user_idx
  ON public.subscriptions(user_id);

ALTER TABLE public.subscriptions ENABLE ROW LEVEL SECURITY;

-- Users can read their own subscriptions; the Edge Functions write with the
-- service role and bypass RLS.
CREATE POLICY subscriptions_self_select ON public.subscriptions
  FOR SELECT USING (user_id = auth.uid());
```

### User linkage

The mobile client links a purchase to the authenticated Supabase user by
passing the user's UUID through the platform-specific attribution field:

- **iOS**: `PurchaseParam.applicationUserName` → surfaces as
  `appAccountToken` on the verified JWS transaction payload.
- **Android**: `PurchaseParam.applicationUserName` → surfaces as
  `externalAccountIdentifiers.obfuscatedExternalAccountId` on the V2 API
  response.

If the field is absent (e.g., legacy purchases before this wiring shipped),
the row is inserted with `user_id = NULL` and the founder can backfill via
the dashboard.

## Deploy

```bash
# from repo root; verify_jwt comes from supabase/config.toml, not from a flag
supabase functions deploy <function-name>
```

`verify_jwt` is what the platform checks before the code runs. It is declared
per function in the tracked `supabase/config.toml` (`[functions.<name>]`); do not
pass `--no-verify-jwt` by hand. Every function still authenticates its own
caller in code. Deploy functions only with `supabase functions deploy`. Do not
run `supabase config push` with this file: it also holds the local-development
Auth and mail settings (`site_url`, `enable_confirmations`, `email_sent`) and
must not be pushed to the live project (whether the CLI would push them is not
verified here; do not find out on the live project).

| Function | `verify_jwt` | Why |
|---|---|---|
| `apple-asn-v2` | `false` | Apple sends a signed JWS, not a Supabase JWT; the x5c chain, root pin and signature are verified in code, and the bundle id is compared when the payload carries one. The environment is recorded, not compared (LIFE-170) |
| `google-rtdn` | `false` | Google Pub/Sub push carries a Google OIDC token, verified in code (`oidc.ts`) |
| `delete-account` | `true` | a signed-in user's own JWT; the function also calls `auth.getUser` with it |
| `ai-gateway` | `true` | a signed-in, non-anonymous user's JWT; re-validated through Auth and SQL |
| `mcp` | `false` | callers hold a user-issued `lmcp_…` token, not a JWT; the token digest is resolved in SQL with scope, expiry and revocation |

These values come from reading the code. The values on the live project are
read by the main account (SÖZ C, K23) and must equal this table; a difference is
a bug in one of the two, to be fixed, not tolerated. These instructions are not
evidence of a live configuration or an access/secret-creation request.

The platform is moving from the legacy `anon`/`service_role` keys to new keys.
No removal date for the legacy keys is recorded here: an earlier note gave a
date, but it was not found in the source and is withdrawn.
The new `sb_secret_…` keys are not JWTs: the platform's own `verify_jwt` check does not understand them, and they
must travel in the `apikey` header only, never as `Authorization: Bearer`.
`ai-gateway` and `mcp` now choose by key shape (`_shared/service_headers.ts`): a
`sb_secret_…` key goes in `apikey` only; a legacy JWT key keeps both headers as
before, so the same code runs before and after the key swap.

Checked against the LOCAL stack only (Supabase CLI 2.117.0, real calls with the
keys `supabase status` issues; see "Local stack probe" below). The hosted
platform was never connected to, so none of this is evidence about it:
- supabase-js 2.45.4 (`apple-asn-v2`, `google-rtdn`, `delete-account`) works
  with a `sb_secret_…` key: a REST read of a service-only table and the auth
  admin `deleteUser` both succeed, and the publishable key is refused on both
  (controls). The library sends `Authorization: Bearer <the key>` as well as
  `apikey`; the local gateway accepts that, whereas the platform docs say a
  non-JWT bearer is refused as "Invalid JWT". That difference is unresolved:
  the first live smoke after the key swap decides it, and the answer may be a
  supabase-js upgrade;
- the `ai-gateway` transport works with a `sb_secret_…` key: the service-only
  policy RPC succeeds with `apikey` only, and `GET /auth/v1/user` (`apikey` =
  service key, bearer = the caller's token) returns the user. The same call
  with the publishable key in `apikey` also succeeds, so the publishable key
  is still the safer shape for that one call (planned for the role PR).

Settled from the docs (https://supabase.com/docs/guides/functions/secrets, read
2026-12-03): "A secret name can't start with `SUPABASE_`." So the service key
cannot be replaced under the name the code reads today
(`SUPABASE_SERVICE_ROLE_KEY`); after the swap the code has to read the key from
the injected `SUPABASE_SECRET_KEYS` dictionary or from a secret with another
name. That code change is not made yet.

Still open:
- whether an Edge secret is visible to every function of the project. The
  secrets page has no sentence that says either way. What it does show points
  to project level: "Push every secret in the file to your remote project.",
  "Your functions read a new secret immediately", and `supabase secrets set`
  takes only `--project-ref` and `--env-file`, no function name. This is an
  inference, not a statement; until a live check says otherwise, assume every
  function can read every secret;
- whether the deploy bundler includes `_shared/service_headers.ts` for
  `ai-gateway` and `mcp` (documented `_shared` pattern, first runtime import
  from there in those two functions): check on the first deploy.

### Authority table

`_shared/authority.json` lists, per function, what its service key is used for:
tables with operations, RPCs, Auth admin. `_shared/authority_test.ts` reads the
function sources and fails in both directions: code that does something the
table does not list, and a table row the code no longer backs. A new table,
operation or RPC therefore needs a row in the same pull request. Today every
function still holds the same `service_role` key: the table records what each
function is meant to do, it does not enforce it at the database. The per-function
roles and `GRANT` migration are deferred (LIFE-192 decision A).

Google Pub/Sub push **requires OIDC** in the current handler. Configure both
`RTDN_PUSH_AUDIENCE` and `RTDN_PUSH_SA_EMAIL`, and configure the push
subscription to send that exact audience and service-account identity. The
handler verifies the signature, Google issuer, audience, expiry and verified
email. Either missing setting fails closed before token verification or Play
API work. The legacy `RTDN_REQUIRE_OIDC=false` flag cannot turn verification
off. The push identity is distinct from the Play Developer API credential.
The local fixtures in `google-rtdn/oidc_test.ts` and `handler_test.ts` cover
negative identities and retries; actual remote configuration and provider
delivery remain separate release acceptance.

## Register the webhook URLs

After deploy, both endpoints are at:

```
https://<project-ref>.supabase.co/functions/v1/apple-asn-v2
https://<project-ref>.supabase.co/functions/v1/google-rtdn
```

### Apple (App Store Connect)

1. **App Store Connect → Apps → LifeOS → App Information → App Store Server
   Notifications**.
2. Set the *Production Server URL* and *Sandbox Server URL* both to the
   `apple-asn-v2` endpoint above.
3. Set *Version* to **V2**.
4. Click *Save*, then *Send Test Notification* to confirm the function
   acknowledges with 200 OK.

### Google (Play Console + Pub/Sub)

1. **Google Cloud Console → Pub/Sub → Create topic** (e.g.,
   `play-rtdn-lifeos`).
2. Grant the Google Play Service Account `pubsub.publisher` on that topic.
3. **Pub/Sub → Subscriptions → Create subscription** (push delivery):
   - Delivery type: **Push**.
   - Endpoint URL: the `google-rtdn` endpoint above.
   - Enable authentication with an OIDC token. Use the push service-account
     email configured as `RTDN_PUSH_SA_EMAIL` and the exact audience configured
     as `RTDN_PUSH_AUDIENCE`. Verification already exists in the handler and
     is mandatory; do not activate delivery with either value missing.
4. **Play Console → All apps → LifeOS → Monetize → Monetization setup**:
   set *Topic name* to the full Pub/Sub topic resource name
   (`projects/<gcp-project>/topics/play-rtdn-lifeos`).
5. Click *Send a test notification* in Play Console to confirm.

## Local sanity-check

```bash
# from repo root; each function runs with its own deno.json (and so its own lock).
# --frozen makes a stale lock an error instead of silently rewriting it.
deno check --frozen --config supabase/functions/apple-asn-v2/deno.json supabase/functions/apple-asn-v2/index.ts
deno test --frozen --no-prompt --config supabase/functions/ai-gateway/deno.json supabase/functions/ai-gateway/
deno test --frozen --no-prompt --config supabase/functions/google-rtdn/deno.json supabase/functions/google-rtdn/
deno test --frozen --no-prompt --config supabase/functions/delete-account/deno.json supabase/functions/delete-account/
deno test --frozen --no-prompt --allow-read=supabase/functions/mcp/testdata --config supabase/functions/mcp/deno.json supabase/functions/mcp/
deno test --frozen --no-prompt --allow-read=supabase/functions,supabase/config.toml,docs/AI_GATEWAY.md supabase/functions/_shared/
```

### Local stack probe

Two test files make real calls with `sb_secret_…` keys against the local stack
(LIFE-013, API on port 3110): `ai-gateway/secret_key_local_test.ts` and
`delete-account/supabase_secret_key_local_test.ts`. Without the three names
below the tests are reported as ignored, so the commands above stay as they are.
They create one disposable account on the local stack and remove it again.
`_shared/local_stack.ts` refuses any URL that is not plain http on `127.0.0.1` or
`localhost`, and any key that is not in the new shape. The names, from
`supabase status -o env` of the running local stack (`API_URL`, `SECRET_KEY`,
`PUBLISHABLE_KEY`; the values are not printed anywhere):

- `LIFEOS_LOCAL_API_URL`
- `LIFEOS_LOCAL_SECRET_KEY`
- `LIFEOS_LOCAL_PUBLISHABLE_KEY`

```bash
deno test --frozen --no-prompt --allow-net=127.0.0.1:3110 \
  --allow-env=LIFEOS_LOCAL_API_URL,LIFEOS_LOCAL_SECRET_KEY,LIFEOS_LOCAL_PUBLISHABLE_KEY \
  --config supabase/functions/delete-account/deno.json \
  supabase/functions/delete-account/supabase_secret_key_local_test.ts
```

(the `ai-gateway` file runs the same way with its own `--config`). These are not
part of any CI job; the stack comes from `supabase/local/lifeos-local-stack.sh`.

To change a dependency: edit the exact version in the import, run
`deno cache --config supabase/functions/<fn>/deno.json supabase/functions/<fn>/index.ts`
(without `--frozen`, once, to update the lock), and review the `deno.lock` diff
in the same pull request.

Or, with the Supabase CLI installed, run the function locally:

```bash
supabase functions serve apple-asn-v2 --env-file .env.local
supabase functions serve google-rtdn  --env-file .env.local
```
