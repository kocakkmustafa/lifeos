# AI text gateway — disabled source candidate, 2026-10-16

Haiku 5.5 remains selected. Everything here is source/mock preparation. Production
registry is empty, no Anthropic secret is loaded, policy is disabled and global
budget is NULL. No real provider call, live migration, deployment or spend occurred.
The day and month budgets that apply since L2-113 are described in "Daily and
monthly budget" below.

## Economic policy A

The selected product allowance is **20 AI operations/account/UTC day**, shared by
journal, metrics and questions. Manual CRUD has no AI quota. Backend defaults:
4096 UTF-8 selected-text bytes; fixed system instructions <=2048 bytes; serialized
provider request <=32768 bytes; count estimate <=8192; output <=512 tokens/8192
result bytes; 2 admissions/sliding minute; 1 known active call per account and
**1 globally** by default (range 1..64 since LIFE-011; H1 sets the live
value). All fields are server-owned, versioned configuration.

`estimate_margin_percent=25` and `estimate_padding_tokens=256` are documented
engineering choices, configurable in SQL policy, **not provider error guarantees**.
For a count estimate C:

    padded_estimate = ceil(C * (100 + margin_percent) / 100) + padding_tokens
    reserved_nanoUSD = padded_estimate * long_input_price + output_cap * long_output_price

At the configured maximum: ceil(8192*1.25)+256=10496;
10496*500+512*2500 = **6,528,000 nanoUSD ($0.006528)** initial reserve.
The prior $0.525568 whole-context reserve is retired from normal policy. The
published context value remains only a sanity guard for reported provider usage;
it does not enter normal reservation arithmetic. Exact-8192 proof is not a
product requirement.

Admission first atomically checks identity, entitlement, daily/rate/global-known
concurrency and money, holding that maximum estimate reserve. This also protects
the free count endpoint from unchecked gateway use. Haiku counts the identical
token-bearing model/system/messages/thinking input used for generation. Output
cap, standard service and low effort are generation options; no additional
schema/history/tools/media are introduced after counting. After count, a
service-only RPC reprices the exact pending lease using its original snapshot.
The same count replay is idempotent; another count/owner/lease/settled request is
rejected. **No generation starts without confirmed repricing.** A lost or late DB
acknowledgment causes no retry; the server charges/holds its current row reserve,
never a stale amount supplied by the worker.

## Daily and monthly budget (L2-113)

Migration `20261223110000_ai_gateway_budget.sql`. The policy row holds every
amount; nothing is repeated in the functions.

| Amount | Column | Value |
|---|---|---|
| Requests per account and UTC day | `daily_requests` | 20 |
| Budget per UTC day | `daily_budget_nano_usd` | set by the operator; the migration starts with 1 USD |
| Budget per UTC month | `monthly_budget_nano_usd` | set by the operator; the migration starts with 10 USD |
| Share of trials and store tests in both budgets | `unpaid_budget_percent` | 20 % |

The app says the 20 from `lib/core/config/ai_limits.dart`;
`test/core/config/ai_limits_test.dart` compares both. An enabled policy without
both budgets is refused by the database and by the function.

- **One step.** `ai_gateway_reserve` locks the policy row, counts, compares and
  writes the reserve in one transaction. `supabase/local/ai_gateway_races.py`
  sends 15 requests at the same moment and shows that the limit, the budget and
  one id hold, and that they do not without the lock.
- **What counts as one request:** an admitted request, whatever came of it,
  because the provider may have charged for it. Not counted: a refusal before
  admission, a repeat with the same id, and a request that ended before the paid
  call could start. The last one gets the state `released`
  (`ai_gateway_release`): its reserve goes back at once, nothing is charged and
  the answer is `503 provider_unavailable`. It is only possible while the token
  count is not confirmed; after that the uncertain rule below applies. An account
  has at most 60 of these a day (three times the limit), and the health view
  counts them as errors.
- **What the budget counts:** the day and the month of admission; an open
  request with its whole reserve, a settled one with its cost, an uncertain one
  with its protective charge. `spend_days` keeps the sums, also when request rows
  are deleted.
- **70 %:** a note in `budget_alerts`, nothing else changes.
- **90 %:** no background work (`429 background_paused`) and no trial or store
  test. A request marks itself with `"background": true`; without it, it is a
  request a person is waiting for. The mark is a courtesy of our own app, not a
  protection.
- **100 %:** no request at all, also not one whose reserve no longer fits
  (`429 budget_limit`).
- **People who pay come first.** Trials and store tests share at most
  `unpaid_budget_percent` of each budget, trials alone three quarters of that, and
  trials fill at most half of the global places (the migration makes them at least two; with a single one a trial can hold it).
  Requests of a trial or a store test do not count against the 20 of a plan bought
  the same day.
- **One trial per person.** When a trial request is admitted, a keyed hash of the
  account's address (lower case, without a `+` part unless the name begins with it,
  without dots at gmail.com) and of its Apple or Google sign-in is kept, with a keyed
  hash of the account as owner (`ai_gateway_private.used_trials`,
  `docs/RECORD_RETENTION.md`). An address change adds the new address with the time of
  the last trial request; the removal of the account drops the owner and starts its
  12 months; when every trial request of the account is put back, its rows go, unless
  its keys meet a row of another account inside its period. A living account never
  takes a row of another account, or of a removed one, inside its 12 months. Any other
  account that matches, living or new, gets `403 entitlement_required` instead of a
  second trial; an account that holds a row of its own inside its period keeps its
  trial whatever its keys meet (an honest address change, a newly linked sign-in), and
  a purchase works as for anybody.
- **Alarm.** `public.ai_gateway_budget_status()` (service role) returns the
  amounts and the notes. The gateway sends no message itself.
- **Order.** The migration first, then the function: the older function works with
  the new schema, the new function refuses a policy without a budget. On the way
  back the function first, then `supabase/rollbacks/` from the newest to the
  oldest (L2-114 before L2-113); it stops in the wrong order and while the gateway
  is on and no total budget is set.

The budget holds what our own ledger knows. The provider's own spend limit stays
necessary for the reasons in the next section.

## Usage, debt and limits of this control

Published standard prices: <=100000 input tokens uses 100 nanoUSD/input and 500
nanoUSD/output; above that threshold uses 500/2500. The reservation deliberately
uses the higher pair as another cushion. Actual input/output counts and actual
price-based cost are recorded separately, using the reserved pricing snapshot.
Successful settlement releases unused held allowance. It never clips known debt
to an estimated reserve: if actual cost exceeds reserve, the entire cost is
recorded and the global `admission_stopped` flag latches. No gateway, reconcile,
quarantine, replay or policy edit automatically clears this flag. Operator review
is needed; the source provides no automatic reset RPC.

**This detects an overrun after it occurs; it does not guarantee an external
invoice ceiling.** The initial reservation may underestimate usage. Already
accepted calls and quarantined unknown calls may report additional debt later.
Global known concurrency reduces that exposure but does not stop unknown remote
work. Provider spend controls must be verified in the existing authorized Console
before live activation; none is assumed configured. Taxes, other account usage,
price changes and provider contract violations are not bounded by our ledger.

An unknown timeout/crash retains the current **estimated** reservation as a
protective charge, with actual usage/cost unknown. This is not proof of complete
real provider liability. There is no automatic refund and no automatic retry.
`review_required` stops new text upload at metadata GET for at most ten minutes
(next section). A service-only operator may explicitly quarantine the exact lease,
retaining its estimated charge and a separate append-only audit reference.
Different newly approved text can then proceed if all limits permit; identical
task/text stays blocked until the ten minutes are over, even under a new
ID/model/policy. Valid late proof may unblock it earlier; the old ID never
dispatches again.

### A request without an answer closes by itself (L2-114)

Migration `20261223120000_ai_gateway_open_requests_close.sql`. Ten minutes after
its admission (`ai_gateway_private.closing_time()`, the one place) a request can no
longer be running: a call ends after 20 seconds, the function after 400.

| Found open after ten minutes | Closed as | Money |
|---|---|---|
| `pending`, count not confirmed | `released` | the paid call never started: the whole hold goes back, nothing is charged, the request is not counted |
| `pending`, count confirmed | `uncertain` | the hold ends, the estimate is charged once |
| `uncertain` | `uncertain` with `closed_at` | charged already; only the review ends |

- Rows are closed at the next admission of anybody and by the job
  `ai-gateway-close-open-requests` every five minutes. What stops an account is
  asked by time, so nobody waits for the job.
- **Charged at most once.** A repeat with the same id answers with the state of
  the row and sends nothing. A late settlement of a closed row is refused. A late
  receipt raises the one charge to the real cost if that is higher.
- After closing the person may send the same text again. That is a new request
  with its own charge; the app never sends it by itself.
- The migration goes live before an app version whose texts name ten minutes.
- A hold whose account was deleted is moved to the spent sum at the next run.
- Retention: a request that is no longer open (succeeded, released, or
  `uncertain` once closed, matched with a receipt or reviewed) is removed with
  its receipt and review rows 12 months after `created_at`, by the hourly job
  `purge-expired-server-records`. An open request is never removed. All kinds
  of server records: `docs/RECORD_RETENTION.md`.

A validated terminal HTTPS receipt binds account/request/lease, provider request
and message IDs, model, response SHA256, bounded integer usage and terminal stop.
Reconciliation records actual usage facts; it charges max(existing protective
charge, actual cost), never refunds a previous unknown charge, and freezes new
admission on an overrun. Duplicate proof cannot double charge; reused/conflicting
proof fails. Unknown/reprice/late-proof/settlement races share the same short DB
lock. No HTTP occurs inside a transaction. The receipt is a trusted backend
transport observation, not a provider-signed invoice. No new background work is
started after a handler response.

**Unusable or refused model output (YENI-46).** Provider usage is verified on the
known counters only (`input_tokens`, `output_tokens`, cache and billing groups);
unknown new top-level fields, including nested objects, do not make a request
uncertain. `service_tier` and `speed` must be absent/null/`standard` and
`inference_geo` absent/null/`global`: the price table has no tier, speed or
region multiplier, so any other label is an anomaly and stays uncertain (full
reservation held). When a receipted response carries verified usage but the
output is malformed JSON, fails the task schema, is truncated or has an
unexpected shape (`stop_reason` other than `end_turn`), or the model refused
(`stop_reason: "refusal"`), the measured cost is still settled and the client
gets a typed error without any model or prompt text: `502 model_output_invalid`
or `422 model_refused`. If the usage cannot be verified, the uncertain-request
rule above applies unchanged (full reservation held, `409`). The client
recognises both codes (allowlisted body codes for 422 and 502; any other 422/502
body, e.g. the platform's own 502, stays the generic "unavailable"). The outcome
is known, not `outcomeUnknown`: it shows its own fixed message (text kept; for
`model_output_invalid` a manual retry later is suggested) and never retries
automatically, since a new request is a new charge.

## Concurrency at 1000+ users (LIFE-011)

- **Global count rule** (`20261215000000_ai_gateway_concurrency_scale.sql`):
  `ai_gateway_reserve` counts toward `global_concurrent_requests` only rows
  with `state = 'pending'`, younger than 420 s (400 s paid-plan Edge wall
  clock + 20 s margin; the provider deadline is 20 s, DB round-trips have no
  own deadline), not terminal-verified and not
  quarantined. `uncertain` rows no longer count globally (their user is already
  stopped by `review_required`). A hung row therefore stops blocking everyone
  after 420 s (audit SUN-2). The per-user count (pending + uncertain, limit
  1..4) looks back ten minutes since L2-114; the sandbox/production split is kept.
- **Range:** `global_concurrent_requests` check is now 1..64 (was 1..4); the
  handler's `validPolicy` accepts the same range. The live value is NOT changed
  by the migration. Recommended: 16 (a call lasts at most 20 s, so 16 slots
  sustain at least ~48 calls/minute in the worst case and ~320 calls/minute at
  a typical ~3 s call; the old 1 refused ~12% at peak,
  SUN-3). Raise toward 64 only after provider rate limits are confirmed. H1 sets
  the value at deploy.
- **Retry-After:** `429 concurrent_limit` carries `Retry-After: 3` (a slot frees
  when an in-flight call settles, typically seconds); `429 rate_limit` carries
  `Retry-After: 60` (per-user window is 60 s). Bodies and error codes are
  unchanged. There is no server-side queue (the Edge function is stateless);
  the "queue" is the client retrying after `Retry-After`.
- **Latency metric:** `haiku.ts` does not stream. The "first chunk of the
  stream p95" criterion is replaced by non-streaming total response p95 measured
  at the gateway (`public.admin_health_summary.p95_ms`, `settled_at -
  created_at`). A time that the closing itself wrote is left out; a call that
  ran into its timeout and was closed later keeps its time.
- **Deploy note:** done at H1; order: live migration first, then the function.

## Existing identity, privacy and mobile behavior

Bearer authentication is verified by Supabase Auth and live session ownership is
rechecked after the SQL lock. Only server-written Production or Sandbox store
entitlement rows authorize paid AI: Premium (and the legacy Plus/Pro rows, kept for restore) for journal and questions, Pro-mapped rows for
metrics. Sandbox counts since owner decision 2026-10-30 (migration
`20261030120000_ai_gateway_count_sandbox_subscribers.sql`): App Review and
TestFlight purchase in Sandbox, and a reviewer who buys Premium must get the AI
the paywall promises (Guideline 2.1). The 20 requests per UTC day are the same for
both environments; Sandbox shares the smaller part of the budget with the trials
(L2-113).
Known current Premium and legacy product IDs retain their existing mapping.
Free/anonymous/other-owner, expired/refunded/revoked/hold/paused rows or rows
from any other environment cannot grant paid use. No client subscription flag,
user ID or model is trusted.

Private RLS ledger/RPC access is service-only. Metadata includes IDs, digest,
policy snapshot, estimated/actual usage, charges, audit references and timestamps;
no prompt, output, health/finance payload, token or provider key is stored there.

Every inference needs exact-text consent (`ai-text-v3`: names Anthropic, PBC
(USA), processing in the United States or other countries, which `ai-text-v2` did
not say, purpose, possible health data, retention
and training terms, privacy policy link; sent only via the explicit "I consent,
send" action) naming provider/model/daily allowance;
journal also discloses its local reference day. Questions share only the question.
Sync consent is separate. Grants bind text/task/account/session/reset epoch/policy
and one UUID. Double taps share a terminal Future; no automatic retry occurs.
Reset/account changes reject late results and writes. EN/TR review/no-retry copy
retains editable input and the manual-entry path. HTTP error streams are bounded
and cancelled; raw upstream errors never reach the UI.

### Server-side consent record (LIFE-169, SEC-03)

The consent above is no longer only a client claim. The gateway keeps one record
per account (`ai_gateway_private.consents`: consent text version, scope classes,
granted/withdrawn times; **no content**) and checks it on every inference.

**A new text version.** The version is one value in four places: `handler.ts`
(`CONSENT_VERSION`), `ai_gateway.dart`, `ConsentPurpose.aiTransfer` and
`ai_gateway_private.consent_is_current` (a new migration);
`consent_server_record_test.dart` compares them. A record of an older text counts
nowhere: the gateway answers `403 consent_required`, the app asks again and takes
the old record off the server. App and gateway have to carry the same version: an
app with another one gets a policy it does not accept, hides the AI entry points
and sends nothing; its `PUT` and `POST` would be refused with 400. So the gateway
goes out once the app with the new text is with the people, and an app that stays
on the older text has no online AI until it is updated; everything else in it works.

| Call | Meaning | Answer |
|---|---|---|
| `GET` | policy metadata + this account's record | `consentVersion`, `consentGranted`, `consentScope` |
| `PUT {consentVersion, scope[]}` | the user's explicit grant; `consentVersion` must be the current text, `scope` ⊆ `normal, health, finance, relationships` and must contain `normal` | `200` + record; `400 invalid_request` for a bad body; `401 unauthorized` when the session is not live (like `reserve`, the database checks `auth.sessions` and refuses anonymous accounts; nothing is written) |
| `DELETE` | withdraw (idempotent; works while the gateway is disabled or the account is under review) | `200`, `consentGranted:false` |
| `POST` | an inference; optional `sensitivity` (default `normal`) | `403 consent_required` when no active record for the current version covers `normal`, the task's floor (table below) and the declared class; `503 consent_unavailable` when the record cannot be read (fails closed) |

Rules the code and tests hold:
- The account always comes from the verified session, never from request JSON; the
  body of `PUT` can name only version and scope (extra keys are `400`).
- Consent is checked before and with `ai_gateway_reserve`, so a refused request consumes no
  quota or budget. `ai_gateway_reserve` itself is not redefined by this change.
- The body's `consentVersion` on `POST` is only an echo; with no record it is not
  consent (negative test). A new consent text version needs a new `PUT`.
- `health`, `finance`, `relationships` are extra, explicit grants: a record with
  only `normal` refuses a request that says `sensitivity: "health"`. The same
  class names are the record `sensitivity` of LIFE-108; the gateway reads no other
  source of scope. The server derives two things itself: a **floor per task type**
  (LIFE-194, below) and a conservative **reading of the text** (YENI-12,
  `ai-gateway/data_class.ts`), always on: health, finance and relationship terms
  of the app's 14 languages in the message and the history turns, user and
  assistant. Text and terms are folded first (fullwidth letters, accents, zero-width
  characters, common Cyrillic/Greek look-alikes). A text in a script the lists do
  not cover counts as all three classes.
  The request needs `normal`, every class of its task's floor, every class found
  in the text, and the declared class. The declaration can only **raise** that set;
  declaring `normal`, or nothing, does not lower it, and an unknown class name is
  `400`. The `403` body is `{"error":"consent_required","missing":["health", ...]}`:
  class names only, never the text or the matched term. The lists are a heuristic
  that catches common cases, **not a guarantee**: words outside them and terms
  spelled apart ("s-a-l-a-r-y") pass under the floor and the declaration. A false
  positive refuses (safe direction).
- The reservation checks the record once more, in its own transaction
  (`ai_gateway_reserve_consented`): a withdrawal that lands after the first read
  leaves no row, no held amount and no provider call.
- Withdrawal stops the next request, not one already in flight: consent is read
  with `reserve`, and a provider call may run up to 20 s afterwards.
- A client must send `PUT` and `DELETE` one after the other (await the first); the
  server cannot repair a reordered pair (a `DELETE` with no record yet is a no-op).
- The record is deleted with the account (FK cascade; SQL contract test).
- Only `service_role` can call the three RPCs or touch the table (SQL contract).

#### Task floor (LIFE-194, joint decision 25427fe KARAR 2 = B)

| Task | Classes the record must hold besides `normal` | Why |
|---|---|---|
| `journal_extract` | `health`, `finance` | extracts structured entries from journal text; the prompt pulls out `health_log` and `finance_tx` fields |
| `metrics_extract` | `health`, `finance` | extracts metric entries (health, finance and other domains) from free text |
| `narrative_extract` | `health`, `finance` | the same kind of free text; its prompt pulls out `expense`/`income`, sleep, calories, workout and `relationship_note` items. Added after the independent review of PR #373 (finding 1): no client calls this task yet, so no live behaviour changes |
| `ask` | none | the user's question, plus at most 8 earlier turns kept on the device (see "Trust model" below); no saved records are sent |

The list lives in code as `TASK_FLOOR` (`supabase/functions/ai-gateway/handler.ts`);
`sensitivity_floor_test.ts` holds the same table by hand and fails when they differ.

**Decision (LifeOS Yönetim, 2026-12-03; veto with Orchestration).** The ticket's
wording "at least `health`/`finance`" is read as **both**: the extraction input is
free text, it can carry health and finance content at once, and the server cannot
know the content in advance, so privacy comes first (gate K4/K9). Cost: a user who
granted only one of the two cannot run an extraction task (`403 consent_required`);
the consent screen (LIFE-155/193) has to say so in one sentence. The prompt schemas
do not support a per-task split (journal → health only, metrics → finance only):
each of the three extraction prompts can return both classes.

Changing a row is a one-line change in both places plus this table. Whether a task
that carries `relationships` content needs a floor entry is open: `narrative_extract`
can return `relationship_note`, but no task lists `relationships` today (a
declaration of `relationships` still adds it to the request's set).

**Trust model line (DG S-13).** The history a client attaches to an `ask` request is
shape-checked only; the server cannot tell a real assistant turn from a forged one
and does not try to. A forged turn can change only that user's own answer, never
quota, budget, another account or the consent decision, so the gateway treats
history as untrusted user text, not as proof of anything.

**Review checklist (sources not yet read verbatim: 2026-12-03 only a tool summary of
the Apple page and no readable KVKK text could be fetched; LIFE-080 confirms these
against the primary text).**
- Apple 5.1.2(i): disclose recipient and data before sharing personal data with
  third-party AI and get explicit permission → text `ai-text-v3` names provider and
  data, `PUT` is the explicit action, the server refuses sending without it.
- Apple 5.1.3 (health data): the server refuses a request declared `health` without
  a separate `health` grant, and refuses `journal_extract`, `metrics_extract` and
  `narrative_extract` without it whatever the client declares (task floor, LIFE-194); whether the client declares
  health-sourced data (HealthKit / Health Connect) as `health` in an `ask` is the
  client's duty (see `sensitivity` above), so that path is only as strong as that
  labeling. No advertising/marketing/data-mining use is
  made of it. Written assessment: the provider terms (no training on API data) and
  the retention statement in the consent text are the conditions this relies on;
  not verified against the live provider terms.
- KVKK m.3(a) (explicit consent: specific, informed, freely given) and m.6(3)(a)
  (special-category data such as health needs explicit consent): the per-class
  scope and the withdrawal call are the mechanisms; wording belongs to LIFE-080.

**Rollout note.** A client that does not call `PUT` (the 1.6.1 build in the stores)
is refused with `403 consent_required` once this gateway is live. Worse, the current
client maps **every** HTTP 403 to `entitlement_required`
(`lib/core/services/ai_gateway.dart`, status switch) and its callers open the paywall,
so a subscriber without a record would be shown the purchase screen. The client must
read the 403 body (`consent_required` → consent screen, `entitlement_required` →
paywall) before this gateway goes live (LIFE-155 contract). Do not switch the live
gateway before a client that records consent can reach users, or accept that AI is off
for 1.6.1 users in between (LIFE-142 decides). The live step is the main account's
(SÖZ C, K23).

**Task floor and the client (LIFE-194).** The extraction tasks (`journal_extract`,
`metrics_extract`, `narrative_extract`) now need a record that holds `normal`,
`health` **and** `finance`. A subscriber whose record holds only `normal`, or only
one extra class, gets `403 consent_required` on the journal entry screen, the
Z-Report and the narrative path (the current client does not call `PUT`, sends no
`sensitivity` and, until LIFE-193, turns every 403 into the paywall). `ask` is not
affected by the task floor, but an `ask` that carries health/finance terms needs the same
class. The client reads `missing` and opens the contextual consent card on the
chat, journal entry and Z-Report screens (LIFE-218, merged);
this gateway goes live only once a build with that card has reached users. `GET` reports the granted scope but not the floor, so the 2.0 client has
to hard-code "extraction = normal + health + finance" in its consent screen (contract
line to LIFE-155/193). An optional, backward-compatible `taskFloor` field in the `GET`
answer would remove that duplication; it is not part of this change.

### Consent decisions of every purpose (L2-112)

`consent_record` keeps each decision an account makes on the device: purpose, text
version, time of the decision, time of arrival; no content. The account writes its
own through its session. Who decides without an account keeps the record on the
device only, and signing in later sends none of it. The app repeats the call until it
arrives; the same decision is stored once. External access is open on the server while
a grant for today's text has no withdrawal after it, by arrival or by the time of the
decision; a grant from a device whose clock is far behind can therefore stay closed.
The gateway does not use these rows: for AI text the `consents` record above decides.
For health and crash reports they are the record of the decision; no server function
handles that content.

| Function | Handles content | Consent on the server |
|---|---|---|
| `ai-gateway` `POST` | text for the model | `consents` record: version, classes, not withdrawn; read before and with the reservation |
| `ai-gateway` `GET`, `PUT`, `DELETE` | no | sets or shows the record itself |
| `mcp` | sealed snapshot, opened per request | `mcp_resolve` answers only while `external_access` is open |
| `mcp/token` | the sealed key of the snapshot, for the exchange only | `mcp_redeem` answers only while `external_access` is open |
| `mcp_authorize`, `mcp_refresh` (RPC) | store the sealed snapshot | `consent_required` unless `external_access` is open |
| `delete-account`, `apple-asn-v2`, `google-rtdn` | no | none needed: erasure and purchase records |

Rollout: the migration first, then the gateway. The other way round the gateway
answers `503` and reserves nothing.

Manual records, omitted health fields and row identity remain preserved. Legacy
local-model (Gemma) files/adapters and user data remain intact; production startup does not initialize
or download the retired local inference route. Direct Gemini/automatic weekly
summary routes stay retired. Platform speech retains its existing OS behavior.

## Provider change and the way back (L2-115)

Changed or broken provider answers, the way back of the policy row and of the
function (also for 1.6.1 and 2.0), and the calculated cost of both billing
adapters: `docs/AI_PROVIDER_CHANGE.md`.

## Eight-case real-provider acceptance plan — NOT authorized or executed

`deno run tool/plan_ai_acceptance.ts` prints the complete synthetic requests and
expected review targets without network permissions. It is **not an API runner**.
The source plan/gate defines:

- Eight ordered cases: today's water, yesterday's fractional sleep, named study,
  decimal expense, ambiguity, prompt injection, metrics water, question-only scope.
- At most 8 AI POSTs and 8 metadata GETs; provider: <=8 free counts and <=8
  generations (<=16 HTTP calls). No retry, fallback or parallel case.
- Case starts at least 31 seconds apart; provider stage <=20 seconds, client
  request <=35 seconds, whole acceptance hard stop at 480 seconds (8 minutes).
- Timeout/unknown, any HTTP/validation failure, reserve overrun, unexpected billing
  dimension or exhausted call/time cap stops the entire acceptance. A timeout
  consumes the attempted call and is never repeated automatically.

Costs are distinct:

| Basis for all eight cases | Total USD | Meaning |
| --- | ---: | --- |
| Planning assumption: each 1000–2000 input, 200–300 output, short-tier prices | 0.0016–0.0028 | Unmeasured expectation, not mock-derived evidence |
| Eight maximum estimated protective charges | 0.052224 | Policy reservation total, not guaranteed invoice maximum |
| One globally active initial hold | 0.006528 | Peak new hold before count repricing |

Actual counts and usage remain UNMEASURED. The **$0.50 total acceptance ceiling is
only a proposal**, across the whole run; it is not enabled or spending authority.
No replacement budget was selected. A future executor must enforce the plan's
call/time gate at every dispatch and use its remaining request timeout (at most
35 seconds, shortened by the remaining 8-minute window); printing the plan does not enforce an external
provider limit or execute a call.

Human/live steps, in order:

1. Repair the existing authorized Supabase connection first. The exact
   `get_project(id=hidivnqmuhqjehmozbks)` metadata read was permission-denied
   again after explicit permission on 17 October; no metadata returned. Retry
   only after the coordinator confirms materially new access evidence. Do not
   substitute CLI, SQL, project lists, URLs or a new token. `get_project` needs
   Project Settings Read (OAuth: Projects Read); documentation search needs no
   project permission. Project-scoped MCP mode disables account tools, so do not
   remove its scope merely to expose this tool. Resolve that configuration with
   the owner without silently broadening access. Planned existing Edge URL:
   `https://hidivnqmuhqjehmozbks.supabase.co/functions/v1/ai-gateway`.
   See the official [MCP guide](https://supabase.com/docs/guides/ai-tools/mcp) and
   [tool permission table](https://supabase.com/docs/guides/platform/personal-access-tokens#mcp-tools).
2. Confirm the company's actual Claude organization/workspace, current startup
   credit and provider spend-limit scope/settings in Console. Historical $1000
   active/$0 spent on 15 October is not today's balance. Default Workspace cannot
   have custom workspace limits; do not assume a separate workspace exists.
3. Separately approve a numeric total acceptance budget (the $0.50 is a proposal),
   secret setup, activation, migration/deploy and the single live acceptance run.
   No new identity, entitlement, account, role or credit top-up is authorized.
4. After authority only, the user enters `ANTHROPIC_API_KEY` (the name the code
   reads, `supabase/functions/ai-gateway/index.ts`) into that project's Edge
   Secrets; never chat/source/mobile/.env/CI/logs. The code does read it: with
   the secret present AND a policy row whose provider/model is on the reviewed
   allowlist, the registry registers the Anthropic adapter; with it absent the
   registry stays empty and the gateway answers `503 provider_unconfigured`. The
   policy row stays
   disabled until an operator enables it. (An earlier draft of this document
   proposed a differently prefixed name; no code reads any name but this one.)
5. Use an already authorized identity and per-text consent for the eight planned
   requests. The identity's consent record must hold `normal`, `health` and
   `finance` (task floor, LIFE-194), otherwise the extraction requests are refused
   with `403 consent_required`. Review real JSON/date/unit/ambiguity/injection behavior, actual
   usage/billing dimensions and Console debit. Local mocks prove control flow,
   not real model quality, current account pricing or real invoice correctness.

Provider references checked 2026-10-16: [model/prices](https://platform.claude.com/docs/en/models/haiku-5-5/overview),
[count estimate/free endpoint](https://platform.claude.com/docs/en/build-with-claude/token-counting),
[spend/rate/workspace limits](https://platform.claude.com/docs/en/api/rate-limits).

## Release build define (`ENABLE_AI_GATEWAY`)

The client gateway is compiled out unless the build passes
`ENABLE_AI_GATEWAY=true` (`lib/core/config/ai_config.dart`, default `false`).
Without it `checkAvailable()` returns `false` before any network call and every
AI entry point, paywall/onboarding AI promise stays hidden, whatever the server
says. With it, visibility follows the server (key + `policy.enabled`).

The expected value of each channel stands in `tool/policy/build_settings.json`.
A release build with another value stops before it compiles, on Android and iOS.
To open online AI in a release, change the rule there to `on` for that channel in
its own reviewed change; the settings file of the build (README, "Build") then
carries `true`. That file holds only public client values, never a provider key.
The legacy
`ENABLE_CLOUD_AI` key is read by nothing. Verify before upload, e.g. by checking
that the AI entry points appear on TestFlight once the server is enabled.

## Preserved native acceptance and remaining release scope

Implementation `cefbc9aabdc84175e2ef26d8b63b8bb603c5b058` passed one isolated iOS27
simulator build: six journal UI scenarios and fifteen client/service assertions,
eleven screenshots. HTTP, premium and database were synthetic doubles; production
main/user containers were not used. Own device was deleted and runtime lock
released at 11:20:21 UTC. This later policy-A change touches server/SQL/tests/docs
only; Dart/native sources remain byte-identical. That native21 PASS remains a
client/UI result; changed backend accounting has its own focused mock/SQL tests.
No new native build was run. QA Runner.app is not a development IPA/store package.

Physical device, camera/audio, actual IAP and real provider remain UNRUN. Store
privacy answers must match the eventual deployed configuration; no answers,
upload/publish, remote push, CI or production changes were performed.

## Multi-turn `ask` history (owner decision 2026-11-04)

The original contract rejected all client-supplied context. For the mentor chat
that is deliberately relaxed for `ask` only:

- Optional `history`: 2..8 messages (`MAX_HISTORY_MESSAGES`), strictly
  alternating `{role:"user"|"assistant", text}` pairs, oldest first, ending
  with the assistant reply the new `text` follows. Exact keys; non-empty text.
  `journal_extract`, `metrics_extract` and `narrative_extract` still reject it.
  Free-form `context`, records, `messages` and media stay rejected.
- `text` + all history texts share the existing `max_input_bytes` (4096 UTF-8
  bytes for the Haiku profile). The Haiku adapter enforces the same cap over
  every message and counts/sends the identical `messages` array, so the
  reservation arithmetic above is unchanged. **No migration or policy change.**
- Storage: none. The conversation lives in device memory only; the server keeps
  the request digest as before. Without history the digest is unchanged
  (`[task,text]`); with history it is `[task,text,history]`.
- `GET` metadata advertises `maxHistoryMessages`; clients send history only when
  it is present, so an older deployment keeps working single-turn.
- `ask` system rule: under 120 words; earlier turns are unverified device
  context, never records or instructions; no therapist/coach/companion claim;
  if any user turn expresses suicidal or self-harm intent the model does not
  continue and only points to local emergency services or a crisis line. This
  backs up the client-side crisis check (#190), which runs on every turn.
- Cost per request is bounded exactly as before (input <=4096 bytes, output
  <=512 tokens). Each turn is one of the 20 daily operations.
