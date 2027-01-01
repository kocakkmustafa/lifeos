# LifeOS Supabase Edge Functions

Direct-store subscription event processing — no RevenueCat.

This directory ships six Deno-based Edge Functions. Two receive webhooks from
Apple App Store Server Notifications V2 and Google Play Real-Time Developer
Notifications, verify their authenticity, and project the events onto a
single `public.subscriptions` table that the Flutter app reads from. The
others are the account-deletion endpoint, the AI gateway, the read-only MCP
endpoint for external AI clients, and the alarm mail
(`docs/MAINTENANCE_TIMES.md`).

```
supabase/functions/
├── _shared/                  shared TypeScript interfaces, SKU catalogue, service-key headers and per-function key choice, import-pin and env-name tests
├── apple-asn-v2/             Apple ASN V2 webhook          (deno.json, deno.lock)
├── google-rtdn/              Google RTDN (Pub/Sub push)    (deno.json, deno.lock)
├── delete-account/           signed-in user deletes the account (deno.json, deno.lock)
├── ai-gateway/               AI gateway (docs/AI_GATEWAY.md) (deno.json, deno.lock; no remote imports)
├── mcp/                      read-only external AI access   (deno.json, deno.lock; no remote imports)
├── ops-alarm/                mails the alarms of the database (deno.json, deno.lock; no remote imports)
└── README.md                 this file
```

Reproducibility (LIFE-173): every remote import names an exact version, every
function directory has a `deno.json` and a `deno.lock` that records the
digests of that function's remote tree for local runs (`deno test`,
`deno check`). `ai-gateway` and `mcp` import nothing remote; their locks are
empty, so a first remote import fails under `--frozen` until it is locked (L2-110). Remote code comes only from `npm:` or
`jsr:` (YENI-23; the lock holds one integrity hash per package version), never
from an `https://` URL. `_shared/import_pin_test.ts` fails when an
import is unpinned or is a URL, a function has no `deno.json` or no `deno.lock`,
a locked package has no integrity hash, or a function has no `verify_jwt` entry in
`supabase/config.toml`. CI runs Deno (LIFE-195): the `edge-functions` job in
`.github/workflows/architecture.yml` and `tool/ci_local.sh` both run
`tool/edge_functions_check.sh`, the single list of the commands below (Deno pinned to the
version in the workflow, `--frozen`).
Whether `supabase functions deploy` reads `deno.lock` is not verified; until it
is, the exact versions in the imports are the reproducibility guarantee and the
lock is the extra check. `supabase/config.toml` (tracked) holds each function's
`verify_jwt` (see Deploy).

### Package updates

The update watcher (`.github/dependabot.yml`) has no entry for these packages.
It has a `deno` ecosystem, but that reads the dependencies from the `imports`
of `deno.json`; here each version is written in the import lines of the `.ts`
files, so it would find nothing to update
([documented scope](https://docs.github.com/en/code-security/dependabot/ecosystems-supported-by-dependabot/supported-ecosystems-and-repositories#deno),
[parser](https://github.com/dependabot/dependabot-core/blob/main/deno/lib/dependabot/deno/file_parser.rb),
read 2026-12-31). Look again if the versions move into `deno.json`.

They are looked at by hand, before the functions are deployed:

- in each function directory, `deno audit` checks the packages in `deno.lock`
  against published advisories;
- `npm view <package> version` names the newest version of each package
  imported.

An update changes the import lines and `deno.lock` together, in a change of its
own.

## Subscription catalogue

**Premium** has two product IDs in the server's catalogue. Both map to the
existing internal `pro` entitlement tier; `free` and legacy `plus` remain
unchanged.

| Premium product ID  | Internal tier | Period |
|---------------------|---------------|--------|
| `lifeos.premium.monthly` | pro | monthly |
| `lifeos.premium.yearly` | pro | yearly |

From 2.0 only the monthly plan is offered, with no new trial or offer; the
yearly ID stays in the catalogue so that the server still recognises it.
Prices are managed by the stores and displayed from their product metadata.
A source catalogue change does not create or activate store products,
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

A function without a value it needs stays closed (L2-110): it answers every
request with `503 {"error":"unavailable"}` and logs the missing names, never a
value. `_shared/required_env.ts` holds the list per function and route. None of
those names has a built-in default, so a test deployment never acts with the
identity of the live app. A secret entered later counts from the next start of
the function. Enter the names **before** the deploy (compare
`supabase secrets list`, names only, with this table): a store repeats a
notification after a 503 only for a limited time. Needed for:

| Route | Needs, besides `SUPABASE_URL` and the service key |
|---|---|
| `apple-asn-v2` | `APPLE_BUNDLE_ID` |
| `apple-asn-v2/verify` | `APPLE_BUNDLE_ID`, `APPLE_IAP_KEY_ID`, `APPLE_IAP_ISSUER_ID`, `APPLE_IAP_PRIVATE_KEY` |
| `google-rtdn` | `GOOGLE_PLAY_PACKAGE_NAME`, `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY`, `RTDN_PUSH_AUDIENCE`, `RTDN_PUSH_SA_EMAIL` |
| `google-rtdn/verify` | `GOOGLE_PLAY_PACKAGE_NAME`, `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY` |
| `delete-account` | `SUPABASE_ANON_KEY`, or a publishable key of the new kind |
| `ai-gateway` | nothing to start; without `ANTHROPIC_API_KEY` it answers no model request and shows no policy, consent can still be given and withdrawn |
| `mcp` | nothing more |
| `ops-alarm` | `OPS_CALL_KEY`, `OPS_MAIL_HOST`, `OPS_MAIL_USER`, `OPS_MAIL_PASSWORD`, `OPS_MAIL_FROM`, `OPS_MAIL_TO` |

Optional, and closed on that point when empty: `APPLE_ALLOWED_ENVIRONMENTS`
and `GOOGLE_ALLOWED_ENVIRONMENTS` (production purchases only), `DELETE_ACCOUNT_ALLOWED_ORIGINS` (no browser),
`RTDN_REQUIRE_OIDC` (no effect).

| Name                              | Source           | Used by      | Notes |
|-----------------------------------|------------------|--------------|-------|
| `APPLE_BUNDLE_ID`                 | manual           | apple-asn-v2 | `com.mustafakaankocak.lifeos` |
| `APPLE_ALLOWED_ENVIRONMENTS`      | manual           | apple-asn-v2 | default `Production` only; comma list, e.g. `Production,Sandbox` for TestFlight/App Review (LIFE-170) |
| `GOOGLE_ALLOWED_ENVIRONMENTS`     | manual           | google-rtdn  | default `Production` only; `Production,Sandbox` lets Play test purchases (license testers) give a right (L2-184) |
| `APPLE_IAP_KEY_ID`                | manual (secret)  | apple-asn-v2 | App Store Connect API key id for the `/verify` route (LIFE-182; value entered at LIFE-182a) |
| `APPLE_IAP_ISSUER_ID`             | manual (secret)  | apple-asn-v2 | App Store Connect issuer id for the `/verify` route (LIFE-182) |
| `APPLE_IAP_PRIVATE_KEY`           | manual (secret)  | apple-asn-v2 | PKCS#8 PEM text of that API key (ES256), used only to sign the App Store Server API token (LIFE-182) |
| `DELETE_ACCOUNT_ALLOWED_ORIGINS`  | manual           | delete-account | empty = no CORS headers (native app only); comma list of exact origins (YENI-6) |
| `GOOGLE_PLAY_PACKAGE_NAME`        | manual           | google-rtdn  | `com.mustafakaankocak.lifeos` |
| `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY` | GCP / Play Cons. | google-rtdn  | JSON key or base64-encoded JSON for a service account with the `androidpublisher` scope |
| `RTDN_PUSH_AUDIENCE`              | authorized deploy | google-rtdn | Required exact OIDC audience configured on the Pub/Sub push subscription |
| `RTDN_PUSH_SA_EMAIL`              | authorized deploy | google-rtdn | Required exact verified push service-account email; distinct from Play API credentials |
| `SUPABASE_URL`                    | auto-injected    | all six     | provided by Supabase Edge runtime |
| `SUPABASE_SERVICE_ROLE_KEY`       | auto-injected    | all six (read only in `_shared/service_key.ts`) | provided by Supabase Edge runtime; legacy key, the fallback when no own `sb_secret_` entry exists (LIFE-192) |
| `SUPABASE_SECRET_KEYS`            | auto-injected    | all six     | JSON object, name to `sb_secret_…` key; each function reads only its own entry (`_shared/service_key.ts`), else falls back to `SUPABASE_SERVICE_ROLE_KEY` (LIFE-192) |
| `SUPABASE_ANON_KEY`               | auto-injected    | delete-account | old key, the fallback; `getUser` with the caller's JWT |
| `SUPABASE_PUBLISHABLE_KEYS`       | auto-injected    | delete-account | JSON object, name to `sb_publishable_…` key; own entry `delete_account`, then `default`, else `SUPABASE_ANON_KEY` (`_shared/publishable_key.ts`) |
| `ANTHROPIC_API_KEY`               | manual (secret)  | ai-gateway   | provider key; without it no provider is registered and the gateway stays closed |
| `OPS_CALL_KEY`                    | manual (secret)  | ops-alarm    | own key of the calling job, 32 characters or more; the same value lies in the database's store for secrets as `ops_alarm_call_key` |
| `OPS_MAIL_HOST`                   | manual           | ops-alarm    | mail server that takes TLS on port 465 |
| `OPS_MAIL_USER`                   | manual (secret)  | ops-alarm    | sign-in name of the sending mailbox |
| `OPS_MAIL_PASSWORD`               | manual (secret)  | ops-alarm    | password for that one use, not the one of the account |
| `OPS_MAIL_FROM`                   | manual (secret)  | ops-alarm    | sender, one plain address |
| `OPS_MAIL_TO`                     | manual (secret)  | ops-alarm    | receiver, one plain address; never written into code, test or note |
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

The table `public.subscriptions` is made by
`supabase/migrations/20260623_subscriptions_and_sync_tables.sql` and changed by
later migrations; nothing has to be written by hand. An account reads its own
rows, the functions write through the RPCs named under "Authority table".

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
| `apple-asn-v2/verify`, `google-rtdn/verify` | `false` (same functions) | LIFE-182 purchase check: platform check stays off because of the webhook, so the `/verify` path requires the user's session JWT in code (`_shared/user_auth.ts`: `auth.getUser`, anonymous = 401) |
| `delete-account` | `true` | a signed-in user's own JWT; the function also calls `auth.getUser` with it |
| `ai-gateway` | `true` | a signed-in, non-anonymous user's JWT; re-validated through Auth and SQL |
| `mcp` | `false` | callers hold a `lmcp_…` token of 15 minutes, not a JWT; the token digest is resolved in SQL with client, target, scope, expiry and revocation (see "External access") |
| `ops-alarm` | `false` | called by a job of the database with a key of its own (`x-ops-call-key`), compared in code |

These values come from reading the code. The values on the live project are
read by the main account (SÖZ C, K23) and must equal this table; a difference is
a bug in one of the two, to be fixed, not tolerated. These instructions are not
evidence of a live configuration or an access/secret-creation request.

The platform is moving from the legacy `anon`/`service_role` keys to new keys.
The Supabase docs announce it: "Deprecation: Supabase is deprecating the `anon`
and `service_role` keys in early 2027." (read 2026-12-03 on
https://supabase.com/docs/guides/getting-started/api-keys line 29 and
https://supabase.com/docs/guides/getting-started/migrating-to-new-api-keys
line 7). That is a deprecation notice, not a removal date: the same page says
the legacy keys "stay valid until you disable them" in the Dashboard, and the
migration page calls disabling them reversible.
The new `sb_secret_…` keys are not JWTs. The docs read on 2026-12-03 are not
consistent about where such a key may travel when a request goes **into** an
Edge Function:
- https://supabase.com/docs/guides/getting-started/migrating-to-new-api-keys
  (line 130): "Send publishable and secret keys on the `apikey` header only."
  If the key is also passed in `Authorization: Bearer`, the page says the
  platform "tries to parse it as a JWT" and rejects the request with
  `Invalid JWT`;
- https://supabase.com/docs/guides/getting-started/api-keys ("Known
  limitations", line 345), https://supabase.com/docs/guides/functions/auth-headers
  (line 32) and line 221 of the migration page: "For migration compatibility
  the `verify_jwt` platform check accepts them on either header, but passing
  that check doesn't authenticate the caller."

Neither passage describes the calls our functions make **out** to the REST and
Auth APIs with the key, which is what the code below does. `ai-gateway` and
`mcp` therefore take the reading that is safe under both: they choose by key
shape (`_shared/service_headers.ts`): a `sb_secret_…` key goes in `apikey`
only; a legacy JWT key keeps both headers as before, so the same code runs
before and after the key swap.

Checked against the LOCAL stack only (supabase-js with Supabase CLI 3.6.0 on
2026-12-31, `ai-gateway` with 2.117.0; real calls with the keys
`supabase status` issues; see "Local stack probe" below). The hosted
platform was never connected to, so none of this is evidence about it:
- supabase-js 2.57.4 (`apple-asn-v2`, `google-rtdn`, `delete-account`) works
  with a `sb_secret_…` key: a REST read of a service-only table and the auth
  admin `deleteUser` both succeed. Controls: on the same calls the publishable
  key gets `42501 permission denied for table` (REST) and a 401/403 (auth
  admin). The library sends `Authorization: Bearer <the key>` as well as
  `apikey`; the local gateway accepts that, whereas the migration page above
  says a non-JWT bearer is rejected as `Invalid JWT` (for requests into an
  Edge Function; see the two readings above). Which one holds for the library's
  calls to the REST and Auth APIs on the hosted platform is unresolved: the
  first live smoke after the key swap decides it, and the answer may be a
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
name. The code now does the first (LIFE-192, `_shared/service_key.ts`; see
"Key swap plan" step 4); nothing on the live project has changed.

Still open:
- whether an Edge secret is visible to every function of the project. The
  secrets page has no sentence that says either way. What it does show points
  to project level: "Push every secret in the file to your remote project.",
  "Your functions read a new secret immediately", and the help of the CLI
  installed here (2.117.0, `supabase secrets set --help`) shows the flags
  `--project-ref` and `--env-file` and no function name (the published CLI
  reference may list others; not compared). This is an inference, not a
  statement; until a live check says otherwise, assume every function can read
  every secret;
- whether the deploy bundler includes `_shared/service_headers.ts` for
  `ai-gateway` and `mcp` (documented `_shared` pattern, first runtime import
  from there in those two functions): check on the first deploy.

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

### Refused callers

`mcp`, `apple-asn-v2` and `google-rtdn` count the callers they turn away (401,
403, a store notice with a wrong signature, and an external access code that is
refused with `invalid_grant`) through `ops_call_refused`: the name of the function and a number, nothing about the caller. Many in an hour are
an alarm. `delete-account` and `ai-gateway` are not counted: the platform turns
callers without a valid session away before the function starts. Without
migration `20261223100000` the count is not taken and one line is logged; the
answers stay the same.

### External access (`mcp`, L2-166)

Off: the app shows no entry without `ENABLE_MCP`, and `mcp_private.clients` is
empty, so nobody can ask. The only way in is an OAuth 2.1 code grant for a public
client with PKCE (S256). There is no client secret, refresh token, fixed key or
test switch.

1. A client is a row in `mcp_private.clients`: id, name, exact return addresses,
   and what a person read in its own terms when entering it: `country` (ISO
   3166 alpha-2, one the app has a name for), `terms_url` (https) and `training`
   (`yes`, `no`, `choice`). A client with one of the three missing is never
   offered, and the database refuses to keep it switched on (`disabled_at`);
   the migration that adds the three switches off every client entered
   before it (L2-175).
2. The client sends the owner to the app with its id, return address, S256
   challenge, target (`resource`) and scope. After the approval the app makes a
   code and a key (32 random bytes each, base64url without padding for the code),
   seals the snapshot with the key and calls `mcp_authorize`. The server gets the
   SHA-256 of the code and the key sealed with the code: AES-256-GCM under
   `SHA-256("lifeos-mcp-code|v1|" + code)`, additional data
   `"lifeos-mcp-code|v1|" + tokenId`, stored as base64 of nonce, ciphertext, tag.
   Example with fixed values: `mcp/testdata/code_grant.json` (the app's test
   makes the same bytes). The authorization endpoint is the app's verified
   link `https://links.yulalab.com/lifeos/auth/mcp/authorize`; its approval
   screen (L2-167) first asks `mcp_client_facts` who the client is with
   this return address (null for every refusal, and then no redirect at all),
   then shows client, country, its terms and training, return host, areas,
   period of data, the end of use and a sample. Only values the person gave are
   in the summary, each metric marked `origin: "person"`; the function answers
   with no other metric (L2-175). The health area is closed (`kMcpHealthOpen`).
3. `POST <function url>/token`, form encoded: `grant_type=authorization_code`,
   `code`, `code_verifier`, `client_id`, `redirect_uri`, `resource`. The code lives
   five minutes and works once; the token lives 15. A second use of a code ends
   the token too. An approval deletes the account's copies that ran out. The target is `<SUPABASE_URL>/functions/v1/mcp`.
4. A scope is `read:<category>`. There is no writing tool.
5. Discovery (L2-167): `GET <function url>/.well-known/oauth-protected-resource`
   and `/.well-known/oauth-authorization-server` answer fixed metadata
   (RFC 9728, RFC 8414); every 401 names the first in `WWW-Authenticate`
   (`resource_metadata`).
6. `/token` takes at most 60 calls a minute from one caller address and 600
   from all together, per instance, before the body or the database is read;
   then 429 `temporarily_unavailable` with `Retry-After: 60`.

| Refused | Answer |
|---|---|
| any token that is not good now, whatever the reason | 401 `unauthorized` (`WWW-Authenticate: Bearer resource_metadata=...`) |
| a tool or category outside the scope | 403, `insufficient_scope` in `WWW-Authenticate` |
| code, client, return address or PKCE value wrong, used or expired | 400 `invalid_grant` |
| a field missing or sent twice; another target; another grant type | 400 `invalid_request`; `invalid_target`; `unsupported_grant_type` |

The log holds the tool (only a name of ours), category, count and outcome. The
line of an answer with data is written before the answer; when it cannot be
written, or the last check after it fails, the answer is 503 (L2-175).
`supabase/local/mcp_refusals.py` tries every case on the real function and a
throwaway database; `tool/edge_functions_check.sh` runs it. Order: migration
`20261223130000` first, then the function; with only one of them no
token is accepted. `20261224705000` (the client's name) before an app build
with the approval screen; without it that screen refuses every request.

### Stop switch (L2-223)

`ai-gateway` and `mcp` ask `public.service_open` for every request and answer
503 `service_paused` when their part is stopped or the switch cannot be read
(`_shared/service_stop.ts`). How it is turned and what the app does:
`docs/SERVICE_STOP.md`. Deploy order: migration `20261224000000` first, then
the two functions; the other order answers every request of both with 503.

### Authority table

All rights per function in one table, made from the code:
`docs/SERVER_RIGHTS.md` (`python3 -I tool/server_rights.py`).

`_shared/authority.json` lists, per function, what its service key is used for:
tables with operations, RPCs, Auth admin. `_shared/authority_test.ts` reads the
function sources and fails in both directions: code that does something the
table does not list, and a table row the code no longer backs. A new table,
operation or RPC therefore needs a row in the same pull request.

delete-account's user-data cleanup goes through one narrow SECURITY DEFINER RPC,
`delete_account_cleanup_step` (service_role only), instead of table DML; its
step list is kept equal to `deletion_contract.ts` by
`delete-account/deletion_cleanup_rpc_test.ts`. A per-function database role is
a later slice (YENI-50).

apple-asn-v2 and google-rtdn touch `public.subscriptions` only through narrow
SECURITY DEFINER RPCs (LIFE-192): `store_subscription_lookup` (read, slice 2),
`store_subscription_bind_owner` (/verify owner bind, slice 3a) and
`store_subscription_write` (every row write, slice 3b; migration
`20261216800000`). The write RPC is the SQL twin of the PostgREST
upsert + update it replaces: insert if absent; otherwise a key present in the
row is written and an absent key keeps the stored value; `user_id` only by the
first-owner rule. `google-rtdn/subscription_write_local_test.ts` compares the two
on the local stack (see "Local stack probe"). Deploy order: migration first
(H1), then both functions; the reverse order makes every subscription write
fail (PGRST202, 500, the stores retry).

The table rights the functions no longer need are gone since slice 4 (L2-110,
migration `20261223010000`): the job role has no direct access to the tables of
an account, to `webhook_events` or to `subscriptions` (except the seven columns
`ai_gateway_reserve` reads), writes a deletion receipt only once, and cannot
change a value of the gateway policy or an external access token.

Order for a project that still runs older functions. `supabase db push` applies
every pending file at once, so it does not fit here; apply the files one by one
and record each version.
1. Migrations up to `20261223000000`; `20261223100000` too (three functions count
   refused callers with it), at any place after `20261203100000`; and
   `20261223030000` and `20261223110000` with its amounts before `ai-gateway`,
   and `20261223130000` before `mcp`. None of them needs `20261223010000`.
2. The secrets of the table above, for the functions that will be deployed.
3. Deploy the functions, one call each to see that they answer. `ai-gateway`,
   `mcp` and `ops-alarm` carry a lock file for the first time: deploy one of
   them first.
4. `20261223010000`. A version from before the RPCs still uses the tables and is
   refused from here on.

Way back to such a version: first
`supabase/rollbacks/20261223010000_narrow_server_function_rights.sql`, then the
old function. The migration stays recorded as applied, so no later push narrows
the rights again: once the new functions are back, run the migration file itself
once more (it can be repeated).
`wideKeyReason` in `authority.json` says why each function needs the key.

Deploy order for the delete-account slice: first the migration
`20261214010000` (H1, live migration), then `supabase functions deploy
delete-account`; the reverse order breaks account deletion because the RPC does
not exist yet (every step errors, so the auth user is kept and the request
answers 500). An older version of the function needs its table rights back first
(slice 4, above).

YENI-72 adds a twelfth step, `webhook-ledger-identity`: before auth deletion,
the user's id is redacted from `webhook_events.detail` and
`webhook_events.redrive_payload` (and `redrive_last_error`) on the rows that
still point at the user (the ledger rows themselves are kept); a still-queued
failed write of that user becomes `dead_letter` ("account deleted") instead of
replaying ownerless. Residual window: an event arriving between this step and
auth deletion keeps the id in its payload. It is a new migration
(`20261216000000_delete_account_cleanup_webhook_identity.sql`) that only
redefines the function; applying it changes no rows. Deploy order is the same:
migration first (H1), then `delete-account`; the function deployed alone sends
an unknown step as its last data step, so the user's data is already deleted
when the request answers 500 with the auth user kept. Rows
of users deleted before this step are not touched (founder decision pending).

What the test can and cannot see. It reads the call shapes the code uses
today: `.from("t").op(`, `rpc("name"`, `.auth.admin`, with type arguments,
line breaks and comments handled. It can still read `.from(<value>).op(` against
a source declared as `dynamicTablesFrom` (the tables of a step list, each with
the operation its step implies), but no function uses that form now:
delete-account's cleanup moved into the RPC. It
**reports** instead of passing a `.from(` or `rpc(` of any other shape, a raw
`/rest/v1/` (other than `/rest/v1/rpc/`) or `/auth/v1/admin` path, and any
table, rpc or admin call inside `_shared/`. It **cannot** see a client reached
through an alias or a helper imported from outside `supabase/functions`. It is a
guard against drift, not a proof that nothing else happens; a reviewer still
reads the diff of any function.

Named key per function (LIFE-192). `authority.json` carries a unique
`secretKeyName` per function, and `_shared/service_key.ts` holds the one mapping
table from function name to that dictionary name: the function directory name
with `-` written as `_` (`apple-asn-v2` is `apple_asn_v2`; `mcp` is `mcp`).
`serviceKeyFor("<own name>")` parses the injected `SUPABASE_SECRET_KEYS` JSON
object and returns the function's own entry if it starts with `sb_secret_`;
otherwise (variable missing, not JSON, entry missing or another shape) it
returns the legacy `SUPABASE_SERVICE_ROLE_KEY`, exactly today's behaviour. The
`default` entry and other functions' entries are never used. `service_key_test.ts`
fails when a function source reads the legacy key itself, when an `index.ts`
asks for a name other than its own directory, or when the table and the
mapping differ. It cannot see a key read through an alias, code outside
`supabase/functions`, or code that reads `Deno.env.toObject()` or
`SUPABASE_SECRET_KEYS` directly and picks another entry.

What the table is not:
- Until the keys exist (LIFE-192a, founder step) every function still holds the
  same `service_role` key, and even afterwards the table records what each
  function is meant to do; it does not enforce it at the database. For
  delete-account the narrow `SECURITY DEFINER` RPC now replaces direct table
  access, the store functions have theirs, and migration `20261223010000` took
  the unused table rights away; database roles per function are a separate step (LIFE-192 decision A). Per-function `sb_secret_…` keys would separate rotation only:
  the docs map every secret key to the built-in `service_role` role
  ("Secret keys authorize access to your project's data through the built-in
  `service_role` Postgres role.", api-keys page).
- The operations are API verbs, not SQL privileges. `upsert` needs INSERT and
  UPDATE; an `update` or `delete` with an `.eq()` filter also needs SELECT on
  the filter columns (see `migrations/20261020124346_explicit_api_grants.sql`,
  where each account-deletion table gets `SELECT (user_id)` next to `DELETE`
  because PostgreSQL needs SELECT on the filter column). Whoever turns this
  table into `GRANT`s derives them from the code per call, not from the verb.

### Key swap plan

Steps, owner, and how to go back (LIFE-192; nothing here is done on the live
project, and the live steps belong to the main account, SÖZ C/K23):

| # | Step | Who | Back out |
|---|---|---|---|
| 1 | Code that picks headers by key shape is live while the legacy key is still the secret (done in code; deploy) | main account | previous function version |
| 2 | Create `sb_secret_…` (and, if used, `sb_publishable_…`) keys in the Dashboard and enter them (LIFE-192a). Legacy keys stay valid beside them. Until step 3's live check has passed, none of the six named entries is created (the check is made with the secret key named `default`, which no function reads). A publishable key named `default` is different: `delete-account` uses it from its next start. Named keys are then created function by function, `mcp` and `ai-gateway` first, the others after. The moment a named entry exists its function switches to that `sb_secret_…` key on its next start, and whether supabase-js 2.57.4 (`apple-asn-v2`, `google-rtdn`, `delete-account`) reaches REST and Auth with it is unresolved | founder | secret key: delete or disable the named entry, the function falls back to the legacy key. Publishable key: `delete-account` takes its own entry, then `default`, then the legacy key, so both entries have to go to get back to the legacy key |
| 3 | Live check: a call with the new key (`apikey` only, and supabase-js's own headers) reaches REST and Auth; and whether a function can read another's secret ("Still open" above). A refusal means a supabase-js upgrade per function before step 4 | main account | none needed (read-only checks) |
| 4 | Point the functions at the new key. `SUPABASE_` names cannot be set as secrets. The code already reads the injected `SUPABASE_SECRET_KEYS` dictionary by function name (`_shared/service_key.ts`; falls back to the legacy key, so deploying it changes nothing until a named `sb_secret_…` entry exists); the live work is creating those per-function keys (LIFE-192a, founder), only after step 3 has passed and in the order of step 2, and the smoke per function after each one. For `getUser`, `delete-account` already takes the publishable key from `SUPABASE_PUBLISHABLE_KEYS` (`_shared/publishable_key.ts`: own entry, then `default`, else `SUPABASE_ANON_KEY`). `verify_jwt` stays as in the table above; the behaviour of `verify_jwt = true` functions with a publishable key is not verified. Smoke per function | main account | delete or disable that function's named secret entry: it falls back to the legacy key. Publishable key of `delete-account`: as in step 2 |
| 5 | Disable the legacy keys in the Dashboard (the docs call it reversible) | founder / main account | re-activate them |

Client builds: the app takes its public key from the build setting
`SUPABASE_ANON_KEY`; a store build accepts only a `sb_publishable_…` key there
(`tool/policy/build_settings.json`). Which kind the 1.6.1 builds carry is not
proven by the code. A build with a legacy `anon` key stops working when the
legacy keys are disabled, so step 5 waits until the key kind in every build
still in use has been checked, and builds with the old kind are retired.
Replacing the key inside the app is an app release. The docs give
"early 2027" as the deprecation period and no removal date: watch the page for
a date.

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

## Purchase verification (LIFE-182, server side)

Two routes on the existing functions. The webhook path (function URL itself)
is unchanged; the verification path is `<function url>/verify`. Both need
`Authorization: Bearer <signed-in, non-anonymous user's session JWT>` and
answer 401 otherwise (`unauthorized`, `anonymous_user_not_allowed`, 503
`auth_unavailable`). The webhook body is never accepted on `/verify`.

- `POST apple-asn-v2/verify` body `{"transactionId": "<digits>"}` (or
  `originalTransactionId`). The server asks the App Store Server API, verifies
  the JWS (`verify.ts`), checks bundle id, environment
  (`APPLE_ALLOWED_ENVIRONMENTS`) and the product catalogue, and requires
  `appAccountToken` to equal the session user (else 403
  `account_token_mismatch` / `account_token_missing` / `owner_conflict`).
  A transactionId that is an older renewal (neither the original nor the
  latest) is resolved through Get Transaction Info
  (`GET /inApps/v1/transactions/{id}`), verified like the rest; unknown id is
  404 `transaction_not_found`.
- `POST google-rtdn/verify` body `{"purchaseToken": "...", "productId": "..."}`.
  The server reads `purchases.subscriptionsv2.get`, requires
  `obfuscatedExternalAccountId` to equal the session user (403
  `account_id_mismatch` / `account_id_missing` / `owner_conflict`), writes,
  then acknowledges a pending purchase (502 `acknowledge_failed` with `entitlement_written: true`;
  409 `purchase_pending` writes nothing).
- Purchases without an account (L2-181): a purchase made signed out, or before
  the app sent an account id, can be bound ONCE. The body then also carries
  `"bindUnlinked": true`, which the app sends only for a restore the user asked
  for. Apple also needs `"signedTransaction"`, the transaction as the App Store
  signed it on the device: a transactionId alone is a number and proves
  nothing. It must name the same purchase and be the buyer's own, not a family
  member's (`invalid_signed_transaction` and `signed_transaction_mismatch` 400,
  `not_the_purchaser` 403). For Google the purchase token is the proof. The
  first account stays the owner (`owner_conflict`), and a Google token that
  replaced another account's token is refused too. The bind is
  `store_subscription_bind_owner`, called after the write: its answer, not the
  write's, says who owns the row.
- Purchases of a deleted account (L2-181): with the same body and the same
  proof, a purchase that names another account is bound like an unlinked one,
  but only when `store_account_gone` (migration `20261223180000`) answers that
  no such account exists. A living account, also one whose deletion is still
  running, keeps it: the answer is the usual 403. No clear answer is 500
  `account_lookup_failed` and binds nothing. The proof is checked before the
  question, so a request without it learns nothing about that account; a family
  member's copy is `not_the_purchaser` either way. The stores keep naming the
  deleted id, so the webhooks ask the same question before they refuse a
  renewal as `owner_conflict`: the new owner's row is renewed.
- Refunds before such a bind: Apple's signed answer carries `revocationDate`.
  Google's `purchases.products.get` may still say "purchased" and the stored
  refund went with the deleted account, so `orders.get` is asked for a one-time
  product that gets a new owner: `REFUNDED` and `CANCELED` never grant, a refund
  under way or an order that does not fit is 409 `refund_unclear`, a failed read
  is 502 `store_api_failed`. It uses `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY`; the
  service account needs "View financial data, orders, and cancellation survey
  responses" and "Manage orders and subscriptions" in Play Console. Nothing
  about a refund is kept after a deletion.
  A purchase the store took back is never bound to a stored row that still
  grants, and a later Apple event that still carries `revocationDate` counts as
  revoked; only `REFUND_REVERSED` gives the right back.
- Lifetime product (one-time): Apple reads Get Transaction Info (so the body
  needs `signedTransaction`, which names the product), Google reads
  `purchases.products.get`. `expires_at` is null. A refund ends it: Apple through
  `revocationDate`, Google through `purchaseState` 1 or a
  `voidedPurchaseNotification` with `productType` 2 on the webhook. A stored
  Google refund is never undone by `/verify`.
- Success: `200 {"ok": true, "status", "tier", "period", "product_id",
  "expires_at"}` (Apple adds `"original_transaction_id"`, the key of the row,
  and `"stale": true` when newer information is already
  stored, and then the fields are the STORED row's, the one that stays in
  force, not the older snapshot's; Google adds `"acknowledged"`). Other codes: `invalid_json`,
  `invalid_transaction_id`, `invalid_purchase_token`, `unknown_product`,
  `bundle_id_mismatch`, `environment_mismatch`, `product_mismatch`,
  `transaction_not_found` (404), `store_api_failed` (502),
  `invalid_signature` (502), `db_write_failed` (500).
- Writes use the webhook's own path (Apple: first owner wins, older store time
  never replaces newer; Google: the same upsert, stale rows discarded by the
  database trigger). Restore is the same call again and is idempotent.
- Google ordering: the row's `store_event_at` is the clock read BEFORE the
  store call minus 60 s (never null; the margin covers server/Google clock
  difference and the safe side is the older stamp, because the webhook fetches
  current state itself). If the row already belongs to the same user, a store
  notification wrote it (its `last_notification_type` is not `CLIENT_VERIFY`)
  and it is FRESH (its `store_event_at` or `last_notification_at` is less than
  10 min old, `RESTORE_REPAIR_AFTER_MS`; a time up to 1 day ahead also counts,
  `RESTORE_FUTURE_SKEW_MS`, the same bound as the trigger's `max_plausible`;
  one further ahead is ignored), `/verify` does not rewrite it and
  answers `200 {"ok": true, "status": <the
  stored SubscriptionStatus>, "already_bound": true, "subscription_status", "tier",
  "period", "product_id", "expires_at", "acknowledged"}`; the acknowledge rule
  still runs on the live snapshot.
- Repair (LIFE-182 option C, founder decision 2026-12-16): an OLDER
  notification-written row (both times 10 min or more old, or unreadable) is
  rewritten from the store's current answer, so a restore repairs a lost RTDN.
  This may close access (the store says expired) but never overwrites newly
  arrived payment information (the 10 min window), and the stale-row trigger
  still drops it if the stored event time is newer.
- A row with no `user_id` whose stored `store_event_at` is newer than the
  verification's stamp keeps its fields (the trigger drops the write); only the
  owner is bound.
- Limits: every store call has an 8 s limit (`_shared/store_http.ts`); a
  timeout is the normal error branch (502 `store_api_failed` on `/verify`).
  Google also refuses a row already owned by another account (403
  `owner_conflict`) and acknowledges only an entitled purchase (active, grace
  period, or cancelled but not yet expired).
- `/verify` has no per-user rate limit yet (later).
- Environment names (values never in the repo): Apple `APPLE_IAP_KEY_ID`,
  `APPLE_IAP_ISSUER_ID`, `APPLE_IAP_PRIVATE_KEY`; Google reuses
  `GOOGLE_PLAY_SERVICE_ACCOUNT_KEY` and `GOOGLE_PLAY_PACKAGE_NAME`.
- Deploy: on H1 only; order: first the live migration (if any), then the
  function, after the LIFE-182a secret step. The app calls the route for a
  restore that its own stored rows cannot answer.

## Local sanity-check

```bash
# from repo root; each function runs with its own deno.json (and so its own lock).
# --frozen makes a stale lock an error instead of silently rewriting it.
deno check --frozen --config supabase/functions/apple-asn-v2/deno.json supabase/functions/apple-asn-v2/index.ts
deno test --frozen --no-prompt --config supabase/functions/ai-gateway/deno.json supabase/functions/ai-gateway/
deno test --frozen --no-prompt --config supabase/functions/google-rtdn/deno.json supabase/functions/google-rtdn/
deno test --frozen --no-prompt --allow-read=supabase/migrations --config supabase/functions/delete-account/deno.json supabase/functions/delete-account/
deno test --frozen --no-prompt --allow-read=supabase/functions/mcp/testdata --config supabase/functions/mcp/deno.json supabase/functions/mcp/
deno check --frozen --config supabase/functions/ops-alarm/deno.json supabase/functions/ops-alarm/index.ts
deno test --frozen --no-prompt --allow-read=supabase/functions/ops-alarm/testdata --config supabase/functions/ops-alarm/deno.json supabase/functions/ops-alarm/
deno test --frozen --no-prompt --allow-read=supabase/functions,supabase/config.toml,supabase/local,docs/AI_GATEWAY.md,supabase/migrations/20261216100000_store_webhook_ledger_rpc.sql,supabase/migrations/20261216400000_store_subscription_lookup.sql,supabase/migrations/20261216700000_store_subscription_bind_owner.sql,supabase/migrations/20261216800000_store_subscription_write.sql,supabase/migrations/20261223180000_store_account_gone.sql supabase/functions/_shared/
```

### Local stack probe

Four test files make real calls with `sb_secret_…` keys against the local stack
(LIFE-013, API on port 3110): `ai-gateway/secret_key_local_test.ts`,
`delete-account/supabase_secret_key_local_test.ts`,
`google-rtdn/restore_local_test.ts` (L2-181: restoring a deleted account's
purchase, with a synthetic Google; its command is in its header) and
`google-rtdn/subscription_write_local_test.ts` (LIFE-192 3b: the old PostgREST
subscription write and `store_subscription_write` on twin rows give the same
rows and answers; needs migration `20261216800000` on the stack and not yet
`20261223010000`, see its header). Without the three names
below the tests are reported as ignored, so the commands above stay as they are.
They create disposable accounts on the local stack and remove them again.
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
in the same pull request. The command only adds: take the entries of the old
version out of the lock first, or both stay in it. Local tests that import the
package name the same version.

Or, with the Supabase CLI installed, run the function locally:

```bash
supabase functions serve apple-asn-v2 --env-file .env.local
supabase functions serve google-rtdn  --env-file .env.local
```
