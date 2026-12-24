# AI provider change: what is refused, the way back, cost of both adapters (L2-115)

Nothing here is live. The gateway is a disabled candidate (`docs/AI_GATEWAY.md`);
no provider call, deployment or spend was made for this page.

## 1. A changed provider answer never becomes a record

`supabase/functions/ai-gateway/provider_change_test.ts` drives one table of changed
answers through the real handler and the real adapter (`haiku.ts`) over a scripted
fetcher: missing, renamed, extra and wrong-typed fields, a body cut off mid-JSON,
an extraction cut mid-array or half valid, unknown stop reasons, another model name
in the answer, changed usage blocks (cache counters, service tier), empty answers,
the older Text Completions form, an HTML page with status 200, and the same for the
token count call. Each row names its exact status, error code and money outcome:

| outcome | meaning |
|---|---|
| `measured` | the answer is fully valid; settled once at the measured cost |
| `uncertain` | the paid call happened but its answer or usage cannot be trusted; no result is returned, settled once as `uncertain` at the confirmed hold, nothing refunded (as L2-114 does it) |
| `released` | refused before the paid call; the hold is given back |
| `held_no_release` | refused before the paid call and the database refused the release: the whole maximum hold stays, as `uncertain` |

A result reaches the app only when the whole answer is valid; there is no partial
record. The test checks what the handler hands to the database; that the database
keeps the hold of an `uncertain` row (the transport marks the row, it sends no
amount) is proven by the L2-114 contracts. Fields the provider adds later and that carry no money are ignored.

## 2. The way back

A provider or model change has two parts, and each has its own way back.

**The policy row** (`ai_gateway_private.policy`): provider, model, billing version
and prices. Changed by a migration, or in the SQL editor of the project as
`postgres` (the server role cannot write it); a live change, so only through the
release steps. The row has a new `version`; the gateway reads the row on every
request, so the change counts from the next request on, with no deploy.

- A request admitted before the switch carries its `billing_snapshot` and is
  settled once at the prices it was admitted under.
- A request whose app still holds the old `version` is refused with
  `400 invalid_request` before any hold or paid call. The app reads the policy again
  before each new request (`AiGateway.prepare`), so the next try uses the new row.
- A row naming a model the adapter was not reviewed for (`SUPPORTED_MODELS`) is
  answered `503 provider_unconfigured` before any hold; the reviewed model under
  another billing version, or with prices below its floors, `503 gateway_disabled`
  (also `haiku_estimate_profile` in SQL). A wrong row therefore stops paid calls; it
  never charges at the wrong price.
- Way back: set the row to its former values with a new `version`. Tried in
  `provider_change_test.ts` ("way back", switch while a call is under way).

**The function** (`supabase/functions/ai-gateway`): deploy the former version from
its commit (`supabase functions deploy ai-gateway`), through the release steps. One deploy
command; its time was not measured here, so plan a window of some minutes and read
back with one request that the former version answers. A call under way finishes on the instance that
started it; its row closes as in section 1 or by the L2-114 rule after ten minutes.
Migrations and functions go back in the order of `docs/AI_GATEWAY.md` ("Order"):
the function first, then `supabase/rollbacks/` from the newest to the oldest.
`20261224310000` was tried that way on a throwaway copy: forward, back (the
functions are byte for byte those of `20261224300000`), forward again (the same as
the first time), contract green.

**Which former version.** The way back is the newest earlier version that knows
every field the apps in use send:

| app | sends | answered by |
|---|---|---|
| 1.6.1 (`v1.6.1-30`) | `id`, `task`, `text`, `consentVersion`, `policyVersion` | every version of the function since then |
| 2.0 | the same, plus `history` for a question with context | only versions that know `history`; the function of `v1.6.1-30` refuses any other key with `400 invalid_request` |

So once 2.0 is out, the function never goes back further than the first version
that knows `history`. 1.6.1 keeps working with every version, because its body is
a subset.

## 3. Cost of both adapters (calculated, not measured)

The history of the code has two billing adapters for the same model:

- **envelope** (`20261016110204`): flat 500 / 2,500 nanoUSD per input / output
  token; every request held the whole published context (1,048,576 tokens) plus
  the output cap.
- **estimate** (`20261016112952`, billing version
  `haiku55-estimate-margin-20261016`, in force): 100 / 500 nanoUSD per token up to
  100,000 input tokens and 500 / 2,500 above; the hold is the counted input with
  25 % margin and 256 tokens padding, at the long price, plus 512 output tokens at
  the long price.

The prices of the estimate adapter are those of the provider's price page (0.10 /
0.50 USD per million tokens up to 100,000 input tokens, 0.50 / 2.50 above; read
2026-12-24). The envelope's flat price is the long price.

Made-up requests, counted input = billed input (an assumption). nanoUSD; 1,000,000
nanoUSD = 0.001 USD.

| size | input / output tokens | estimate: hold | estimate: charge | envelope: hold | envelope: charge |
|---|---|---|---|---|---|
| small | 300 / 80 | 1,595,500 | 70,000 | 525,568,000 | 350,000 |
| medium | 2,000 / 300 | 2,658,000 | 350,000 | 525,568,000 | 1,750,000 |
| large | 8,000 / 512 | 6,408,000 | 1,056,000 | 525,568,000 | 5,280,000 |

The estimate adapter charges a fifth of the envelope for each size and holds about
1.2 % of it at most; a day of 20 large requests (0.021 USD) costs less than one
envelope hold (0.53 USD). `provider_cost_compare_test.ts` computes this table from
the code and fails when it drifts.
