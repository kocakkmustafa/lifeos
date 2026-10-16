# AI text gateway — source preparation, 2026-10-16

Status: implemented and tested with synthetic ports. Online AI remains disabled.
No migration/deployment, provider key, real request or spending occurred.

## Selected profile and limits

The user selected Anthropic `claude-haiku-5-5` and **20 AI operations per account
per UTC day**. Journal, question and metrics requests share that allowance;
manual CRUD has no AI counter. Source policy defaults: 2 admissions/sliding
minute, 1 concurrent inference, 4096 UTF-8 input bytes, 8192 total input tokens
(instructions included), 512 output tokens, 8192 result bytes. The backend owns
all limits, model and prices. A client cannot override them.

The standard <=100k pricing snapshot is 100 nanoUSD/input token and 500
nanoUSD/output token, billing version `haiku55-standard-20261016`. The global
money budget is **NULL**, and `enabled=false`. No numeric spend authority was
inferred from a cost estimate. The policy requires a complete numeric budget
before enablement; policy edits automatically invalidate older consent versions.

## Admission and accounting

The Edge boundary verifies the bearer with Supabase Auth, rejects anonymous
accounts and binds its verified subject/session. The SQL RPC rechecks live
session ownership after its admission lock. Production store subscriptions
are checked in the same reservation: journal/ask require Plus or Pro; metrics
require Pro. Known current Premium and legacy restore product IDs map to the
existing `_shared/types.ts` catalogue. Missing/free, expired, refunded, revoked,
hold/paused, Sandbox or another owner's subscription cannot authorize a paid
request. Active/cancelled periods need future expiry; bounded grace and a known
active lifetime product are supported. No client subscription flags are trusted.

Only the service role can access the private RLS ledger or RPCs. It records
user/session/request IDs, task, input digest, timestamps, policy/price snapshot
and token-cost reservation totals; it stores no raw prompt, output or secret.
Admission and settlement use one short global lock, never HTTP in a DB
transaction. Reservations survive timeouts and worker failure. User/id collisions
cannot get another lease, retry or response containing a previous user's text.
A successful output is disclosed only after confirmed settlement.

An ambiguous provider outcome consumes the full reservation and holds the
concurrency slot. Pending/uncertain requests never expire automatically. This
intentionally favors a hard spending boundary over availability: manual,
audited provider reconciliation is required before a live release can recover
such slots. Deleting an account does not restore the global spending allowance.

## Mobile consent and retained data

Every inference requires a separate, exact-text approval naming provider/model
and daily limit. Journal includes its disclosed local reference day for relative
dates. Questions send only that question. No saved health/finance history, audio
or photo is automatically attached. Sync consent does not authorize AI sharing.
Grants bind exact task/text, client, account/session, reset epoch, request UUID
and policy version. Double taps reuse one terminal Future; there are no automatic
retries. Account/reset changes reject late results and writes.

Journal output always needs review before a transaction. Partial health actions
preserve omitted manual values and row identity. A reset cancels publication and
drains the short write lease. Quota/network failures retain input and write no
AI-derived records. EN/TR disclosure and privacy copy describe this flow.

Production startup no longer initializes/downloads Gemma; its files/adapters and
existing user data remain untouched. Local fixture injection still tests legacy
inference/reset lifetimes. Direct journal Gemini, routine Gemini and automatic
weekly seven-note cloud summary routes are retired. Manual capture, local data
storage and deterministic routines remain available. Platform voice transcription
has its existing OS behavior; this change makes no all-offline speech guarantee.

## Haiku candidate and live gates

`haiku.ts` is a server-only, mocked adapter candidate. It sends one token-count
preflight, then at most one bounded Messages request with thinking disabled,
low effort, no tools/cache/media/sampling overrides or automatic retries. It
rejects unexpected model/content, truncation, cache usage and over-cap accounting.
The count endpoint is documented as an **estimate**, so it is not treated as
proof of a hard tokenizer bound. A separately verified bound must be injected.

`index.ts` deliberately registers **no provider** and loads no provider secret.
A budget, verified tokenizer/input bound (including fixed instruction overhead),
actual model/usage/billing and safety acceptance, secret provisioning with explicit
authority, timeout reconciliation procedure, receipt pipeline verification and
separate deployment approval are required before registration/enablement.
Model changes belong to the server registry and versioned policy and require a
new disclosure; they cannot be supplied in a mobile request.

Native build, physical device, camera/audio, actual IAP and real provider flows
are UNRUN for this source slice. Earlier binaries/acceptances do not certify it.
Store privacy answers must be reconciled with the final deployed configuration;
no store answers, upload or publish action were performed here.

## Local verification

- `deno test supabase/functions/ai-gateway/*_test.ts` — injected fetch only; Deno
  receives no network permission.
- `python3 tool/test_ai_gateway_sql.py --pg-bin /opt/homebrew/opt/postgresql@18/bin --migration supabase/migrations/20261016094622_ai_gateway_limits.sql`
  creates/stops/removes its own disposable UNIX-only PostgreSQL cluster with fake
  Auth/subscription rows; it never connects to a saved project or migration history.
- Focused Flutter tests cover exact consent, text/task/owner isolation, deduplication,
  quota errors, manual capture, journal review/data preservation and reset rollback.
  Existing Brain/reset/Z-report/manual capture regression suites remain relevant.
- `tool/architecture_check.sh`, analysis of changed Dart files and `git diff --check`.

Provider references checked 2026-10-16:
[Haiku model/prices](https://platform.claude.com/docs/en/models/haiku-5-5/overview),
[thinking controls](https://platform.claude.com/docs/en/build-with-claude/thinking),
[token counting](https://platform.claude.com/docs/en/build-with-claude/token-counting).
These documents do not prove this account's billing or data-processing contract.
