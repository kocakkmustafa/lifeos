# Stop switch for AI, sync and external access (L2-223)

One switch on the server stops three parts of the service, together or each
alone. It is read again for every request: a turn counts for the next request,
needs no new app and no new deploy of a function, and stays after a restart.
When the switch cannot be read, the answer is "stopped".

| Part | Where it is read | What a stopped request gets |
|---|---|---|
| `ai` | `ai-gateway` asks `public.service_open('ai')` before anything else | 503 `{"error":"service_paused"}`, `Retry-After: 900`. Giving and taking back consent (PUT, DELETE) still work: they reach no model and taking consent back is a right |
| `external` | `mcp` asks `public.service_open('external')` before anything else, the token exchange too | the same 503 |
| `sync` | the policy `sync_stop` on every table the app keeps account data in calls `public.sync_open()` | 423, code `PT423`, message `service_paused`, for every request that reaches a row of the account; a write is refused even with no row. Not 503 on purpose: the app's client library repeats a read that got 503 |

Not stopped, on purpose: sign-in, the purchase notices of the stores and the
plan the app reads (`subscriptions`), account deletion, and the alarms.

## Who may turn it

Only the owner of the database (`postgres`, the SQL editor of the project).
An account signed in through the app and the server functions' own key cannot
turn it, read it, or reach its table (`supabase/tests/service_stop_contract.sql`,
`tool/tests/test_service_stop.py`).

```sql
select * from ops_private.service_stop();                          -- all three
select * from ops_private.service_stop(array['ai'], 'reason');     -- one part
select * from ops_private.service_resume();                        -- all three back
select * from ops_private.service_stops;                           -- state and refused requests
select * from ops_private.service_stop_log order by id desc;       -- who turned what, when
```

A missing row counts as stopped: deleting a row is no way to open a part.

## Money and counting

A stopped AI or external request reaches no model, reserves no quota and
spends no budget. It is counted in `ops_private.service_stops.stopped_requests`
by the same call that refuses it. A refused sync request undoes its own
transaction, so it is counted only in the logs of the API.

## What the app does

| | App 1.6.1 (in the stores) | 2.0 |
|---|---|---|
| Sync | A server error as before: the minute timer tries once and once more, writes "error", keeps every local record and queued write; a manual sync shows the general error line. 423 is not repeated by its client library | Status `service_paused`: no second try, automatic sync waits 15 minutes, a manual sync asks again; Settings shows one quiet line that the data is safe on the device |
| AI | AI is not offered in this version | The entry points stay hidden while the server does not answer; a request that was already open shows one line that the text was kept and nothing was counted. Never retried automatically |
| External access | not part of the app | not part of the app; outside apps get 503 |

## Way back

`supabase/rollbacks/20261224000000_service_stop_switch.sql`, after the
functions are back at a version that does not ask the switch (a function that
asks a database without the switch answers "stopped").
