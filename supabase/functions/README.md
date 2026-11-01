# LifeOS Supabase Edge Functions

Direct-store subscription event processing — no RevenueCat.

This directory ships two Deno-based Edge Functions that receive webhooks from
Apple App Store Server Notifications V2 and Google Play Real-Time Developer
Notifications, verify their authenticity, and project the events onto a
single `public.subscriptions` table that the Flutter app reads from.

```
supabase/functions/
├── _shared/types.ts          shared TypeScript interfaces & SKU catalogue
├── apple-asn-v2/index.ts     Apple ASN V2 webhook
├── google-rtdn/index.ts      Google RTDN (Pub/Sub push) webhook
└── README.md                 this file
```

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
| `SUPABASE_URL`                    | auto-injected    | both         | provided by Supabase Edge runtime |
| `SUPABASE_SERVICE_ROLE_KEY`       | auto-injected    | both         | provided by Supabase Edge runtime |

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
# from repo root
supabase functions deploy apple-asn-v2 --no-verify-jwt
supabase functions deploy google-rtdn --no-verify-jwt
```

Apple and Google do not send Supabase user JWTs. An authorized deployment
must explicitly set `verify_jwt = false` for these provider endpoints (for
example, the CLI's `--no-verify-jwt` setting shown above). This does not disable
their application-level authenticity checks. This repository has no root
`supabase/config.toml` proving the deployed setting. Check the actual authorized
deployment before activation; these instructions are not evidence of a live
configuration or an access/secret-creation request.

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
cd supabase/functions
deno check apple-asn-v2/index.ts google-rtdn/index.ts
```

Or, with the Supabase CLI installed, run the function locally:

```bash
supabase functions serve apple-asn-v2 --env-file .env.local
supabase functions serve google-rtdn  --env-file .env.local
```
