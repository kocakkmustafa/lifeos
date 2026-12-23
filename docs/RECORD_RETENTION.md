# How long the server keeps each kind of record

What the code does, kind by kind. A period stands in a user-facing text only when a running job removes the record on its day. The periods have one place in the database, `public.server_record_periods()` (migration `20261223170000_server_record_retention.sql`); `supabase/tests/server_record_retention_contract.sql` checks each kind on both sides of its limit.

Data on the device is not covered here: it stays until the person deletes it or the app.

## The job

`purge-expired-server-records` (pg_cron, minute 41 of every hour) calls `public.purge_expired_server_records()`.

- At most 5,000 rows of each kind per run, oldest first. What one run cannot take, the next one does.
- A run that stops or fails rolls back as a whole; the next run takes the same rows. A repeat removes nothing more.
- Nothing is removed before its day. After its day a row waits at most for the next run (one hour), longer only when more than 5,000 rows of one kind are due at once.
- What a removed AI request cost stays in the day and month budget (`ai_gateway_private.spend_days`) and in the money totals: the budget counts inserts and updates, never a delete.
- Seen when it is late or failing: `public.server_records_overdue(grace)` counts, per kind, the rows still there `grace` after their day. Where the alarm tables exist, the migration also registers the job for the "late" and "stuck" alarms.

## Records with a time limit

| Record | Where | Kept for | Counted from | Removed by | At account deletion |
|---|---|---|---|---|---|
| AI request, succeeded | `ai_gateway_private.requests` | 12 months | admission (`created_at`) | the job | removed with the account |
| AI request, released (ended before the paid call) | same | 12 months | admission | the job | removed with the account |
| AI request, open (`pending`, or `uncertain` without closing, receipt or review) | same | until it is closed; it closes by itself 10 minutes after admission | - | `ai-gateway-close-open-requests` closes it, then the row counts as closed | removed with the account |
| AI request, unclear outcome, closed (`uncertain` with `closed_at`) | same | 12 months | admission | the job | removed with the account |
| AI request, unclear outcome, settled by a provider receipt or a review, with its receipt and review rows | same, `terminal_receipts`, `manual_reviews` | 12 months | admission | the job (the receipt and review rows go with the request) | removed with the account |
| Deletion receipt | `public.account_deletion_receipts` | 3 years | end of the deletion (`completed_at`), or the request when it never ended | the job | it is the receipt of the deletion: it stays for its period: account id, times, counts and warnings of the deletion, no content |
| Store event (purchase notification from Apple or Google) | `public.webhook_events` | until the end of the tenth calendar year after the event | the event (`received_at`) | the job | the account id is removed from the row and its stored payload; the row stays for its period |
| External access log (MCP) | `mcp_private.access_log` | 90 days | the call | the job | removed with the account |
| External access snapshot (sealed copy for one access) | `mcp_private.snapshots` | until the access ends (expired or revoked) | end of the access | revocation, else the job | removed with the account |
| External access token | `mcp_private.tokens` | 90 days after the access ended | end of the access | the job (its log goes with it) | removed with the account |
| Device pairing request | `public.sync_pairing_sessions` | 7 days after it expired; an approved one that was not taken, at the first run after it expired | expiry (10 minutes after the request) | `purge-sync-pairing-sessions`, hourly | removed with the account |

## Records without a time limit of their own

| Record | Where | Kept for | Why no shorter period | At account deletion |
|---|---|---|---|---|
| Recovery wrappers of the sync key, every generation | `public.sync_recovery_wrappers` | as long as the account | they open the person's own synced data; rows never change, a rotation adds a generation | removed with the account |
| AI consent, current state | `ai_gateway_private.consents` | as long as the account | the gateway reads it before every request | removed with the account |
| Consent decisions (history: given, withdrawn, text version) | `ai_gateway_private.consent_decisions` | as long as the account | they prove what the person agreed to while the account processes data on that basis | removed with the account |
| Synced records, profile, subscription state | `public.encrypted_sync_records`, `public.user_profiles`, `public.subscriptions` and the other tables of the person | as long as the account, or until the person deletes them | they are the service | removed with the account |
| AI budget per day, money totals, alarm notes | `ai_gateway_private.spend_days`, `totals`, `budget_alerts`, `ops_private` | no limit | no person in them: sums and times only | not concerned |

## Kept by a third party

Our job cannot remove these. Each needs a setting at the provider; the step is part of the roll-out.

| Record | Where | Kept for | The setting |
|---|---|---|---|
| Support mail | the mailbox of the support address | 2 years after the conversation ended | a retention rule of the mailbox that removes conversations 2 years after the last message, or a monthly manual clean-up while the mailbox has none |
| Crash reports (only when the person turned them on) | the crash report service | 90 days | the event retention of the project set to 90 days |
| Database backups of the hosting provider | the provider's backup storage | as long as the provider keeps a backup | a removed row is gone from backups once the oldest backup that still held it has expired |
