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
concurrency slot. Pending/uncertain requests never expire automatically. The
source now has a service-only `ai_gateway_reconcile` RPC: a validated terminal
HTTPS response receipt can release that slot while **retaining the entire
reservation as spent**. No financial refund is implemented. The receipt binds
account, request and lease plus provider request/message IDs, exact response
SHA-256, model, bounded integer usage and terminal stop reason. The adapter
observes these values from the fixed provider transport, never client JSON.
This is a trusted backend transport observation, not a provider-signed invoice.

Reconciliation uses the original pricing snapshot even after policy changes.
Identical duplicate proof is idempotent; conflicting/reused/other-owner proof
is rejected. The RLS receipt audit permits backend SELECT/INSERT only. Successful
settlement cannot be rewritten, and day/rate counts and request identity are not
reset. A receipt received after the handler has finished does not trigger
background DB work. Without durable valid proof, a timeout, crash, partial JSON,
abort, HTTP error, elapsed time or aggregate usage report cannot free a slot.
Account deletion removes receipt metadata with its owned request without
restoring the global spending allowance. No scheduled reconciler was created.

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
proof of a hard tokenizer bound. The `inputTokenBound` port is injected for local fixtures; its name does not
certify a tokenizer. As of the checked contract, there is no documented
`max_input_tokens` Messages parameter or supplied local Haiku 5.5 tokenizer
proof establishing our 8192-input ceiling. The 4096-byte input and `max_tokens`
output limits are enforceable; 8192 remains a policy ceiling requiring independent
provider/tokenizer evidence before registration. An estimate or local byte/token
heuristic cannot satisfy that release gate.

`index.ts` deliberately registers **no provider** and loads no provider secret.
A budget, verified tokenizer/input bound (including fixed instruction overhead),
actual model/usage/billing and safety acceptance, secret provisioning with explicit
authority, receipt pipeline verification and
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
3. Independently establish the hard tokenizer/input-bound prerequisite before
   activation. The existing 8192-token value and count preflight do not prove it.
   Provider enforcement and supported granularity of a separate workspace spend
   limit must also be verified; an application ledger ceiling is not proof of
   an exact external invoice ceiling.
4. After separate explicit approval, the user would enter a workspace-scoped
   Anthropic API key into **that project's Edge Function Secrets** under the
   proposed name `LIFEOS_ANTHROPIC_API_KEY`. Do not paste it into chat, a mobile
   define, `.env`, source, CI or logs. `index.ts` does not currently read this
   secret. Supabase's existing server URL/service-role bindings stay server-only;
   an Anthropic Admin API key is not required by the proposed runtime.
5. Proposed **total test ceiling: at most $0.50, once for the entire acceptance**,
   not per user/day/run. This is a proposal, not spending authority or an enabled
   budget. After approval only, the application ledger could reserve against
   500000000 nanoUSD, with one call at a time, no retry, no parallel callers and
   immediate stop on an anomaly. Require provider-side limit verification too;
   do not promise an exact $0.50 invoice cap from token estimates alone.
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
8. Compare actual usage/cost with the company's Console report before closing
   acceptance. Aggregate reports are useful for the total credit debit, not
   per-call terminal proof or refunds. Under the **unverified assumption** that
   all eight requests fit 8192 input + 512 output at the recorded standard prices,
   their arithmetic maximum would be $0.0086016; this is not a verified bound or
   invoice guarantee. The proposed $0.50 would be debited from eligible existing
   API credit: 0.05% of the historical $1000 grant. Current remaining credit must
   be read in Console, not inferred as $999.50. No Team-seat or Pro-plan change.

Until these prerequisites and approvals exist: `enabled=false`, budget `NULL`,
provider registry empty, no secret loaded and no real provider calls. Remote
push/CI/deployment/migration and native work are outside this local phase.
