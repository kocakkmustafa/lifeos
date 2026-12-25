# How long the server keeps each kind of record

What the code does, kind by kind; the last table lists periods that are settings at a provider, not code. A period stands in a user-facing text only when a running job (or that setting) removes the record on its day. The periods of the job have one place in the database, `public.server_record_periods()` (migration `20261223170000_server_record_retention.sql`); `supabase/tests/server_record_retention_contract.sql` checks each of its seven record kinds on both sides of its limit, and `supabase/tests/server_record_retention_cron_contract.sql` the run log of the jobs. The column "At account deletion" is read from the code and not tested by that file.

Data on the device is not covered here: it stays until the person deletes it or the app.

## The job

`purge-expired-server-records` (pg_cron, minute 41 of every hour) calls `public.purge_expired_server_records()`.

- At most 5,000 rows of each kind per run, oldest first (by the day they count from). What one run cannot take, the next one does.
- A run that stops or fails rolls back as a whole, all kinds; the next run takes the same rows. A repeat removes nothing more.
- Its calendar is UTC, whatever the time zone of the session.
- Nothing is removed before its day. After its day a row normally waits for the next run, at most an hour. Longer when: more than 5,000 rows of one kind fall due in an hour; a row is locked by another transaction at that moment (it is skipped and taken next time); a run fails; or the database has no pg_cron (then the job is not scheduled at all and the migration says so in a notice).
- What a removed AI request cost stays in the day and month budget (`ai_gateway_private.spend_days`) and in the money totals: the budget counts inserts and updates, never a delete.
- `public.server_records_overdue(grace)` counts, per kind, the rows still there `grace` after their day; the alarm `retention_overdue/server-records` (`ops_private.measure`) opens when a row of a kind without a dot is still there 3 hours after its day. The kinds with a dot (`ai_requests.receipts`, `ai_requests.reviews`, `mcp_tokens.access_log`, `mcp_tokens.snapshots`) count the rows that go with those rows; only the `mcp_tokens` ones can count a row twice: every `mcp_tokens.snapshots` row is also in `mcp_snapshots`, and a log row older than 90 days is in both `mcp_tokens.access_log` and `mcp_access_log`. The answer of the job counts the kinds without a dot only; `cron_run_details` is 0 where pg_cron is missing. The job itself is watched by the "late" (3 hours) and "stuck" (30 minutes) job alarms.

## Records with a time limit

| Record | Where | Kept for | Counted from | Removed by | At account deletion |
|---|---|---|---|---|---|
| AI request, succeeded | `ai_gateway_private.requests` | 12 months | admission (`created_at`) | the job | removed with the account |
| AI request, released (ended before the paid call) | same | 12 months | admission | the job | removed with the account |
| AI request, open (`pending`, or `uncertain` without closing, receipt or review) | same | until it is closed: due 10 minutes after admission, closed by the next five-minute run of `ai-gateway-close-open-requests` or the next admission of anybody (200 rows each time) | - | never by the retention job; once closed it counts as closed | removed with the account |
| AI request, unclear outcome, closed (`uncertain` with `closed_at`) | same | 12 months | admission | the job | removed with the account |
| AI request, unclear outcome, settled by a provider receipt or a review, with its receipt and review rows | same, `terminal_receipts`, `manual_reviews` | 12 months | admission | the job (the receipt and review rows go with the request) | removed with the account |
| Deletion receipt | `public.account_deletion_receipts` | 3 years | end of the deletion (`completed_at`), or the request when it never ended | the job | it is the receipt of the deletion and stays for its period: the key the app sent, account id, times, counts and warnings of the deletion, no content |
| Store event (purchase notification from Apple or Google) | `public.webhook_events` | until the end of the tenth calendar year after the event | the event (`received_at`) | the job | the account id is removed from the row, and from `detail` and the stored payload of the rows that name the account at that moment; the store's transaction id stays. Not cleaned: rows of accounts deleted before that step existed, and an event that arrives between that step and the removal of the sign-in account. The row stays for its period |
| Store state of a purchase without an owner, once it ended (expired, or cancelled once its paid time is over, and not a lifetime purchase; refunded; revoked; a Google lifetime purchase stays, see below) | `public.subscriptions` with no account | until the end of the tenth calendar year after it ended, like a store event | the end: the latest of `expires_at`, `grace_period_expires_at`, `last_notification_at` and `updated_at` | the job | not concerned: the row names no account |
| Store state of a purchase without an owner, running (active, in grace, on hold, paused; a lifetime purchase, period `lifetime` or a product id ending in `.lifetime`, until it is refunded or revoked) | same | as long as it runs | - | never; once it ended it counts as ended | not concerned |
| External access log (MCP) | `mcp_private.access_log` | 90 days | the call | the job; also `public.mcp_log`, which removes a token's rows older than 90 days when it logs a call of that token (a token goes only once its log holds no call of the last 90 days, so its log rows are due then too) | removed with the account |
| External access snapshot (sealed copy for one access) | `mcp_private.snapshots` | one minute after the access ended (expired or revoked; a code exchange that began in time has finished then) | end of the access | revocation, else the job | removed with the account |
| External access token | `mcp_private.tokens` | 90 days after the access ended, and while its log shows a call of the last 90 days (a refused call after the end keeps it) | end of the access (its expiry when it was never revoked) | the job, the only one that removes ended external access (its log goes with it) | removed with the account |
| Run log of the scheduled jobs | `cron.job_run_details` (pg_cron) | 30 days; the newest run and the newest successful run of every job stay at any age, because the job alarms read them | end of the run, its start when it has none; a row with neither stays | the job; where its owner may not delete there, the answer says null for this kind and the overdue count keeps showing the rows | not concerned: job ids, commands and times, no person |
| Device pairing request | `public.sync_pairing_sessions` | 7 days after it expired; an approved one that was not taken, at the first run after it expired | expiry (10 minutes after the request) | `purge-sync-pairing-sessions`, hourly | removed with the account |
| Used free AI trial | `ai_gateway_private.used_trials` | 12 months | the last admitted trial request while the account lives, then its removal (`gone_at`) | the job | written when a trial request is admitted, the new address added by an address change with the time of the last trial request, dropped when every trial request of the account is put back (unless its keys meet a row of another account inside its period), its owner dropped at the removal (a removed account that only had requests put back leaves nothing); a living account takes no row of another account inside its period: one keyed SHA-256 per sign-in (address, Apple or Google subject), the time, and a keyed SHA-256 of the living account as owner; no address and no account id; the key lives only in the database (`ai_gateway_private.trial_key_secret`). While it is there, any other account with the same address or sign-in gets no free trial; everything else stays open to it |
| Mark of the first month (counting with consent) | `ai_gateway_private.usage_marks` | 90 days | arrival (`recorded_at`) | the job; at once when the account takes its consent to counting back (a trigger on `consent_decisions`), and with the account (foreign key) | one row per account and mark (`first_entry`, `day_1`, `day_7`, `day_30`) with the Monday of the week of the first entry; no content, no kind of record, no device. Written only while the account's consent to counting is on (`public.usage_mark`); read only by the owner of the database through `ai_gateway_private.usage_first_month`, which leaves out every number under 10 |

### A late restore of a removed purchase

When a person restores a purchase whose ownerless row was removed, `/verify` writes the row again from the store's own answer: the write function inserts a missing row (`supabase/migrations/20261216800000_store_subscription_write.sql:77-89`), Apple through `supabase/functions/apple-asn-v2/purchase_verify.ts:405`, Google through `supabase/functions/google-rtdn/purchase_verify.ts:360`. Status and end come from that answer, so an ended subscription comes back as ended and a running one as running. Apple's signed answer carries a refund itself (`revocationDate`, `supabase/functions/apple-asn-v2/purchase_verify.ts:332`). Google is different for a lifetime purchase: Play's `purchases.products.get` may still say "purchased" after a refund, so the route reads the refund from the stored row (`supabase/functions/google-rtdn/purchase_verify.ts:323`). That is why the job removes no Google lifetime purchase without an owner, refunded or not, until the route asks Play's order before such a purchase is bound (L2-181); then this exception can go.

## Records without a time limit of their own

| Record | Where | Kept for | Why no shorter period | At account deletion |
|---|---|---|---|---|
| Recovery wrappers of the sync key | `public.sync_recovery_wrappers` | the newest generation as long as the account; an older one until the person retires it (allowed once a newer one is 7 days old) | they open the person's own synced data; rows never change, a rotation adds a generation | removed with the account |
| AI consent, current state | `ai_gateway_private.consents` | as long as the account | the gateway reads it before every request | removed with the account |
| Consent decisions (history: given, withdrawn, text version) | `ai_gateway_private.consent_decisions` | as long as the account | they prove what the person agreed to while the account processes data on that basis | removed with the account |
| Synced records, profile, subscription state | `public.encrypted_sync_records`, `public.user_profiles`, `public.subscriptions` and the other tables of the person | as long as the account. A synced record the person deletes leaves a deletion marker (encrypted like every synced record, readable only by the person's devices; id, type, key version, hash, device and times in the clear) until the account is deleted; erasure markers (`tracker_erasure_markers`, ids only) likewise; a household is only marked deleted | they are the service; the marker tells the other devices that the record is gone | removed with the account |
| AI budget per day, money totals, budget notes | `ai_gateway_private.spend_days`, `totals`, `budget_alerts` | no limit | no person in them: sums and times only | not concerned |

## Kept by a third party

Our job cannot remove these. Each needs a setting at the provider, or a reading of what the provider keeps; the step is part of the roll-out.

| Record | Where | Kept for | The setting |
|---|---|---|---|
| Support mail | the mailbox of the support address | 2 years after the conversation ended | a retention rule of the mailbox that removes conversations 2 years after the last message, or a monthly manual clean-up while the mailbox has none |
| Crash reports (only when the person turned them on) | the crash report service | 90 days | the event retention of the project set to 90 days |
| Database backups of the hosting provider | the provider's backup storage | as long as the provider keeps a backup | a removed row is gone from backups once the oldest backup that still held it has expired |
| Sign-in records and request logs of the hosting provider (sign-in events, addresses, function and API logs) | the provider's platform | the provider's own period | read the period of the plan; not removed by our job or with the account |
| Text sent to the AI provider | the AI provider | the provider's own period under its terms | read and name the period; nothing of ours removes it |
