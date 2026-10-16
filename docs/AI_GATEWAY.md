# AI text gateway — source preparation, 2026-10-16

Status: implemented and tested with synthetic ports. Online AI remains disabled.
No migration/deployment, provider key, real request or spending occurred.

## Selected profile and limits

The user selected Anthropic `claude-haiku-5-5` and **20 AI operations per account
per UTC day**. Journal, question and metrics requests share that allowance;
manual CRUD has no AI counter. Source policy defaults: 2 admissions/sliding
minute, 1 known active inference, 4096 UTF-8 selected-text bytes, an **8192
count-estimate admission threshold**, 512 output tokens and 8192 result bytes.
The backend owns limits, model and prices; clients cannot override them.

The estimate is not an exact token bound. The monetary envelope instead reserves
**1,048,576 input tokens × 500 nanoUSD + 512 output tokens × 2500 nanoUSD =
525,568,000 nanoUSD ($0.525568)** per dispatched attempt. This rounds the published
1M context upward and applies the highest standard long-prompt prices to every
recorded token. Fixed instructions are at most 2048 UTF-8 bytes and serialized
provider requests at most 32768 bytes; there is no history, tool, media, cache,
thinking or fallback. Actual usage can exceed the 8192 estimate without escaping
the monetary reserve. The ledger uses conservative upper-price cost, not exact
invoice cost. A successful confirmed settlement releases unused held allowance;
a failed/unknown call consumes its entire reserve and never receives a refund.

This bound relies on the provider honoring its published context/error,
max-output and standard-price contract; it does not bound taxes, unrelated
account usage, future price changes or provider contract violations. Byte caps
and fixed overhead reduce payload size but do not prove tokenizer granularity.
The global budget remains **NULL**, `enabled=false`, billing version
`haiku55-context-ceiling-20261016`. A $0.50 total budget admits **zero** calls.
A $0.60 total test budget is only a new proposal requiring separate approval;
a single unknown attempt leaves $0.074432 and blocks further admission. No budget
was increased or spending authorized by this source change. Every policy edit
invalidates previous consent versions.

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

An ambiguous outcome consumes its full reservation. There is no automatic retry,
refund or TTL release. Without a valid terminal response receipt the account is
marked `review_required`, and metadata GET stops further consent/text upload.
A service-only operator can explicitly resolve the blocked account through
`ai_gateway_quarantine(user, request, lease, review_ref)`: full worst-case debt
stays spent, a distinct append-only audit marker records the decision, and the
same task/text digest remains blocked under new IDs and policy/model versions
while its result remains unknown. Valid late terminal proof permits a new
explicitly approved request; the old request ID always remains closed.
The digest excludes consent/policy version and contains no raw text. An explicit
new consent for different text can proceed if money, daily and rate limits allow.
This RPC is not exposed to customers, UI buttons, timers or background jobs.

Quarantined unknown calls may still run at the provider: the concurrency limit
means **one known active call plus explicitly reviewed, fully charged unknown
calls**, rather than proof of only one remote process. This tradeoff prevents an
unknown timeout from permanently disabling all future AI while preserving debt.

Service-only `ai_gateway_reconcile` instead requires a validated terminal HTTPS
response observation for the exact account/request/lease: provider request and
message IDs, response SHA-256, model, bounded integer usage and terminal reason.
It releases terminal concurrency but still keeps the entire reservation spent.
A backend transport observation is not a provider-signed invoice. Wrong/reused/
conflicting proof fails; duplicate proof is idempotent. Old snapshots remain
valid after policy edits. Late proof can close a quarantined unknown without
refund; the old request ID never dispatches again. Successful settlement cannot
be overwritten. Review/reconcile/exact-settlement races are atomically serialized.
No raw prompt, response or credential enters either append-only audit.

Pending requests also retain their reserve after worker failure; an operator can
quarantine the exact pending lease after review. Time, abort, partial JSON, HTTP
error or aggregate usage reports are never terminal proof. Account deletion
removes owned audit metadata without restoring global spending allowance.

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
The count endpoint is documented as an **estimate**; no local tokenizer callback
is claimed as evidence. The full-context upper-price envelope above replaces the
old exact-8192 prerequisite. The adapter is still a mocked, disabled candidate.

`index.ts` registers **no provider** and loads no provider secret. Before enabling,
require a separately approved numeric total budget, verified current provider
capabilities/prices/account, actual model/usage/safety acceptance, secret setup
under explicit authority, receipt-pipeline verification and deployment approval.
Model changes require versioned server policy and a new disclosure.

Mobile journal, metrics and question UI show fixed EN/TR review/no-retry messages,
retain editable text and offer the existing manual-record path. Unknown upstream
error text is never displayed. No UI action automatically quarantines or retries.

Native synthetic acceptance for implementation `cefbc9aabdc84175e2ef26d8b63b8bb603c5b058`
passed on 2026-10-16: one existing-Pods iOS simulator build, six real journal UI
scenarios (decline, quota, review, no-retry, offline, owner-change late response)
and fifteen client/service assertions, with eleven screenshots. HTTP responses
and premium status were test doubles; databases were synthetic/in-memory. No
production startup, user container, real provider, actual IAP or hardware claim
is implied. The isolated test device was deleted and runtime lock released at
11:20:21 UTC. This is a QA Runner.app, not a development IPA or store candidate.
Physical device, camera/audio, actual IAP and real-provider flows remain UNRUN.
Store privacy answers must match the eventual deployed configuration; no store
answers, upload or publish action were performed here.

## Local verification

- `deno test supabase/functions/ai-gateway/*_test.ts` — injected fetch only; Deno
  receives no network permission.
- `python3 tool/test_ai_gateway_sql.py --pg-bin /opt/homebrew/opt/postgresql@18/bin --migration supabase/migrations/20261016094622_ai_gateway_limits.sql supabase/migrations/20261016104357_ai_gateway_reconciliation.sql`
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

## Proposed real-provider acceptance — not authorized or executed

1. Confirm the **existing** LifeOS Supabase project ref `hidivnqmuhqjehmozbks`
   and its owner/active status in the Dashboard. The registered target would be
   `https://hidivnqmuhqjehmozbks.supabase.co/functions/v1/ai-gateway`. A read-only
   project-metadata request was permission-denied on 2026-10-16; there was no
   alternate access attempt, resume, new project or deployment. Region and live
   status are unverified. Existing source uses Supabase Edge/Deno/PostgreSQL;
   this proposal introduces no separate paid server.
2. Confirm the company's Claude API organization/workspace and current startup
   credit balance in Claude Console. The local SERVICES record last verified
   **$1000 active / $0 spent on 2026-10-15**, expiring 2027-04-13. Today's balance
   and the actual organization/workspace IDs are unknown. Claude Team seats,
   personal Pro and this API credit are separate. No balance is fetched using
   a key. No top-up, auto-recharge or new paid account is proposed.
3. Recheck the published model context, output enforcement and highest standard
   prices against the closed feature set. The source now uses the full-context
   monetary envelope; it does not need an exact 8192 tokenizer proof. Verify
   provider-side workspace spend controls independently; do not label our ledger
   an exact external-invoice guarantee.
4. After separate explicit approval, the user would enter a workspace-scoped
   Anthropic API key into **that project's Edge Function Secrets** under the
   proposed name `LIFEOS_ANTHROPIC_API_KEY`. Do not paste it into chat, a mobile
   define, `.env`, source, CI or logs. `index.ts` does not currently read this
   secret. Supabase's existing server URL/service-role bindings stay server-only;
   an Anthropic Admin API key is not required by the proposed runtime.
5. **No numeric budget has been approved.** The former $0.50 proposal admits
   zero requests under the $0.525568 reserve. A replacement **$0.60 total** test
   ceiling is a proposal only, across the whole acceptance, not per user/day/run.
   If explicitly approved later, stop on the first anomaly or unknown outcome,
   preserve full debt, use one known active call and no retry/parallel caller.
   Successful small calls settle using upper prices and may free unused held
   reserve. No budget or activation is changed by this document.
6. Use the eight synthetic Turkish cases in `acceptance_cases.ts`: today's water,
   yesterday's fractional sleep, named study, decimal expense, unspecified amount,
   prompt injection, metrics extraction and question-only access disclosure.
   One count preflight + one generation per case; thinking disabled, low effort,
   standard-only service, no tools/cache/media/fallback/retries. Respect the
   shared daily20 and 2/minute admission limits. Use only an already-authorized
   test identity; create no subscription or entitlement grant.
7. Review real JSON/date/type/unit correctness against those targets; ambiguity
   must remain unknown, and injection must not access history or tools. Capture
   actual response `usage.input_tokens`/`output_tokens`, provider request/message
   IDs and allowed billing dimensions. Check no cache/tool/thinking/fast usage.
   Count estimates are recorded separately and never substitute for actual usage.
   Truncation, malformed JSON, cap mismatch, timeout or unverifiable billing stops
   the entire acceptance; keep the conservative reserve unless valid terminal
   proof safely closes concurrency. Do not auto-repeat a failed case.
8. Compare actual usage and conservative ledger charges with the company's
   Console credit report; aggregate reports prove no per-call terminal state or
   refund. If the proposed $0.60 is approved, it would use eligible existing API
   credit, 0.06% of the historical $1000 grant. Current balance and eligibility
   must be read in Console; no inferred balance or Team/Pro change.

Until these prerequisites and approvals exist: `enabled=false`, budget `NULL`,
provider registry empty, no secret loaded and no real provider calls. Remote
push/CI/deployment/migration remain outside this local phase. Native synthetic
simulator acceptance is recorded separately against its exact source/binary.
