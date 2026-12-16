# AI gateway: uncertain request operator runbook (LIFE-010)

Audience: the backend operator. Running any step below against production is an H1 (founder-gated) task; this document only describes the path. Nothing here is automatic.

An `uncertain` request is one where the provider outcome is unknown (timeout, lost response). Its full worst-case reserve stays charged and it keeps blocking new admissions for that user and globally until an operator resolves it. See `docs/AI_GATEWAY.md` for the model.

All calls use the `service_role` key from a trusted backend shell. `anon` and `authenticated` cannot call any of them.

## 1. Read the queue

```sql
select * from public.ai_gateway_uncertain_review_queue();   -- oldest first
select public.ai_gateway_admission_stopped();
```

Queue columns: `user_id`, `request_id`, `lease`, `task`, `model`, `reserved_nano_usd`, `cost_nano_usd`, `created_at`, `age_seconds`. There is no prompt, text or response column. The queue lists only `state='uncertain'` rows with neither `terminal_verified_at` nor `quarantined_at`.

`ai_gateway_admission_stopped()` reports `totals.admission_stopped`, which can be true while the queue is empty.

## 2. For each row: late receipt?

Ask the provider side for a terminal receipt for that `request_id`.

- Receipt found: reconcile (step 3).
- No receipt can be obtained: quarantine (step 4).

## 3. Late receipt exists: reconcile

```sql
select public.ai_gateway_reconcile(:'user_id'::uuid, :'request_id'::uuid, :'lease'::uuid, :'receipt'::jsonb);
```

`true` means the row is marked `terminal_verified_at` and leaves the queue. `false` means the receipt was rejected or the row is no longer open: stop and re-read the queue.

## 4. No receipt: quarantine with an audit id

```sql
select public.ai_gateway_quarantine(:'user_id'::uuid, :'request_id'::uuid, :'lease'::uuid, :'review_ref'::uuid);
```

`review_ref` is a fresh UUID that you also record in your own audit trail (who decided, why, when). Quarantine keeps the full reserve charged, records `unknown_charged_no_retry`, and the row leaves the queue. Repeating the call with the same ids is idempotent; a different `review_ref` for an already reviewed row returns `false`.

## 5. admission_stopped

If `ai_gateway_admission_stopped()` is true, a settled cost exceeded its reserve and admission is closed. Nothing resets it automatically and no RPC clears it. Clear it only after a manual review of the budget and the overrun, and only as an explicit, founder-approved operator action with an audit note. Never script an automatic reset.

## Verify

Re-read the queue: handled rows are gone. Contract test: `supabase/tests/ai_gateway_uncertain_review_queue_contract.sql` (run by `tool/ci_local_extra.sh sql`).
