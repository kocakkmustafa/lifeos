# Heartbeat

This Cloudflare Worker checks on a timer that the database answers, and mails one
fixed message when it does not. It only sends GET, with the public app key; a
service key is refused.

It is **off** as committed (`crons = []`).

## The reading request

`READ_PATH` names a request that runs a query and answers 200 to the public
key. Here it is `public.ping()`: no argument, no table, always 1
(`supabase/migrations/20261224920000_ping.sql`). A request that only reaches the
gateway does not count. The root `/rest/v1/` does not work: hosted projects
refuse it to the public key.

## Switch on (the founder, in this order)

1. Apply the migrations up to and including `20261224920000_ping.sql`, in their
   order. Without it every run fails and sends the alarm. The alarm
   `access_rights_changed` then shows the lines of `ping()`: look at them, and
   accept them as `docs/HANDOVER.md` says.
2. Cloudflare: switch on Email Routing for the sending domain and verify the
   address that shall get the alarm. Check that the account has a cron trigger left
   (https://developers.cloudflare.com/workers/platform/limits/).
3. In this folder: `npx wrangler deploy -c wrangler.lifeos.toml`
4. Enter each value when asked, never into a file:
   `npx wrangler secret put NAME -c wrangler.lifeos.toml` for `SUPABASE_URL`,
   `SUPABASE_PUBLIC_KEY`, `ALARM_TO`, `ALARM_FROM` (an address of the domain of
   step 2).
5. Set `crons = ["17 */6 * * *"]` (four times a day) and deploy again.
6. After the next run, look at the Worker's run history: it must show success.

## Switch off

Set `crons = []` and deploy again, or delete the Worker:
`npx wrangler delete -c wrangler.lifeos.toml`. Only then may the migration be
taken back (`supabase/rollbacks/20261224920000_ping.sql`).

## A second product

Copy `wrangler.lifeos.toml` to `wrangler.<product>.toml`, change `name`,
`PRODUCT_NAME` and `READ_PATH`, then follow the steps above with that file.
No code changes. The product needs its own reading request in its own database:
an existing one the public key may ask, or a function like `ping()`.

## Test

`node --test supabase/ops/heartbeat/*.test.js`, and against the local stack
`supabase/tests/ping_contract.sql` (part of `bash tool/ci_local_extra.sh sql`).
