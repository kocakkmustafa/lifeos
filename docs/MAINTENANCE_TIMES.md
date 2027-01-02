# Maintenance times and alarms

Which job runs when, how long it may take, what happens when two meet, and who
notices when one does not run (L2-148). This is the plan in the code. What is
switched on in a given project is not written here.

## Jobs

Istanbul is UTC+3 all year. "Late" and "stuck" are the limits in
`ops_private.rules`; a job that is late or stuck becomes an alarm.

| Job | UTC | Istanbul | May take | Late after | When two meet |
|---|---|---|---|---|---|
| `redrive-failed-subscription-writes`: repeats failed subscription writes | every 5 min (:00, :05, …) | the same minutes | 10 min | 30 min | pg_cron starts a job only once at a time; the next run waits and then repeats what is left, a write that landed is not made twice |
| `ai-gateway-close-open-requests`: closes AI requests that got no answer within 10 min | every 5 min (:00, :05, …) | the same minutes | 10 min | 20 min | a row that another run or the next admission holds is passed over and closed once |
| `mcp-end-ended-copies`: removes the sealed copy and the unredeemed key of an external access that ended | every minute | the same minutes | 5 min | 10 min | pg_cron starts it only once at a time; a row another statement holds (a code being exchanged) is passed over and looked at again in the next run; an exchange still waiting for its lock at the end of the code can be refused |
| `ops-alarm-check`: looks at every rule below | every 5 min (:00, :05, …) | the same minutes | 10 min | 20 min | the second check leaves at once, the first does the work |
| `ops-alarm-send`: calls the function that mails (only when switched on) | every 5 min (:02, :07, …) | the same minutes | 10 min; one mail 20 s | 20 min | the first caller holds the notices for 3 min, the second gets nothing |
| `purge-sync-pairing-sessions`: deletes old pairing rows | hourly at :17 | hourly at :17 | 10 min | 3 h | deleting twice deletes nothing more; no other job runs at :17 but the sending one, and they touch different tables |
| daily mail "the watcher works" | first send run from 06:00 | first send run from 09:00 | – | 25 h after the last | part of `ops-alarm-send` |
| backup of the database: runs outside this database | 00:30 and 12:30 | 03:30 and 15:30 | 1 h | 20 h after the last good one | the copy reads a snapshot, no job has to wait; a second backup does not start while one runs |

Changes to the database (migrations) are applied outside 00:30 to 01:30 and
12:30 to 13:30 UTC, so that no backup falls into the middle of one.

The backup runs outside this repository; the times are its plan. It calls
`select ops_private.backup_done();` as its **last** step, after the copy
was read back, and its database role gets EXECUTE on this one function (and
USAGE on the schema `ops_private`) and nothing else there. The two grants are a
changed right: look and accept ("After a migration" below). With only one backup
a day the limit has to be raised to 26 hours, otherwise it fires every day:
`update ops_private.rules set limit_time = '26 hours' where kind = 'backup_late';`

## Alarms

| Kind | Fires when | The number |
|---|---|---|
| `job_late` | no successful run within the limit; at once when the job is gone or switched off | minutes since the last good run |
| `job_stuck` | the newest run is not finished after 10 min | minutes |
| `backup_late` | no good backup within the limit, or never one since the watch began | hours |
| `retention_overdue` | rows are more than 3 h past the period in which they should have been deleted | rows |
| `access_refused` | 30 or more callers turned away at one door within an hour | callers |
| `access_rights_changed` | roles, rights, row rules, functions, triggers, buckets or jobs differ from the accepted state | differences |
| `budget_used` | 70, 90 or 100 percent of the amount for the day or the month (UTC) is spent or reserved for AI | percent |
| `budget_used`, place `stopped` | the gateway itself takes no more requests: it stopped, or one of its own limits (day, month, total) is used up | 1 |
| `mail_failing` | a notice waits for more than 30 min, or the daily mail did not go | waiting notices |
| `first_paid` | news, no fault: the first paid subscription is there. Said once ever, never open, without an end | subscriptions |
| `check_failed` | one of the rules itself broke; the others still ran | rules |

Each alarm writes one notice when it starts and one when it is over. Over means
15 quiet minutes, so a fault that comes and goes is one alarm. Only
`access_rights_changed` and `check_failed` write again while they are open, when
the changes or the broken rules are not the same as before: a second one must
not hide behind the first. The amounts
for `budget_used` are set with `watch_budget()` and warn only, they stop nothing;
without them the rule breaks and becomes `check_failed`. `first_paid` counts the
rows of the store's real environment that were neither refunded nor revoked; a
free first period given by the store looks the same there and counts too. The cost is read from the
gateway's running total: a reservation of an earlier day that is given back today
makes today look smaller by that much. A message holds
kind, place, start, end and the number, in words of
`supabase/functions/ops-alarm/message.ts`; it never holds a text, name, address
or id from a row.

**Silence is not "all is well".** One mail comes every morning even when nothing
is wrong. If it does not come, the watcher or its mail is down. When the check
itself hangs for 15 minutes, the sending job says so; when the hanging check
also holds the watcher's own row, no mail goes at all, and the missing morning
mail and the 503 below are the sign. A mail that could
not go is kept and tried again every five minutes. `GET` on the function (with
its key) answers 200 only while the watcher works and 503 otherwise, for a look
from outside. A fault that takes the whole database down is noticed by the
missing morning mail, so up to a day later.

A mail can come twice when the function dies between "taken by the mail server"
and "marked as sent". It is never lost that way.

## What the access alarms do not see

- A stolen but valid sign-in or token: it is not refused.
- `delete-account` and `ai-gateway`: the platform refuses callers without a
  valid session before our code starts.
- Someone who already has the owner's rights in the database can also accept
  their own change. The alarm is for the change that was not meant, not for a
  careful owner of the database.
- A role of the platform's command line tool (`cli_login_…`) that is valid for
  less than a day and has no power of its own: one is made at each sign-in.
- Reads by a person with access to the platform's dashboard.

## Switching on

Each step needs the ones before it.

1. Migration `20261223100000_ops_alarms.sql`. Of the others it needs those up to
   `20261203100000`; the later ones can follow it, each then shows as a changed
   right. `20261223010000` waits for the functions ("Authority table" in
   `supabase/functions/README.md`), and `20261223140000` for `20261223120000`, whose
   job it watches.
2. The values of `ops-alarm` (same file), then deploy it. The three functions
   that count refused callers are deployed when their own values and migrations
   are in place; until then their doors are not counted, the rest works.
3. In the database's store for secrets: `ops_alarm_url` (the address of the
   function) and `ops_alarm_call_key` (the same value as `OPS_CALL_KEY`). The
   extension pg_net is on.
4. `select ops_private.watch_budget(<US dollars a day>, <US dollars a month>);`
5. `select * from ops_private.rights_changed();`, look at each line, then
   `select ops_private.accept_rights();` and `select ops_private.alarm_mail_on();`
   It stops with the name of what is missing. Otherwise the first mail comes
   within a minute; when it does not, the function's log has the number of the
   mail server's answer.
6. `select public.ops_alarm_status();` shows `"watching": true`.

`select ops_private.alarm_mail_off();` stops the mail; the alarms are still
written down. The way back of the whole is
`supabase/rollbacks/20261223100000_ops_alarms.sql`.

## After a migration

A migration that adds or changes a table, right, rule or function is a changed
right. Look first, then accept:

```sql
select * from ops_private.rights_changed();
select ops_private.accept_rights();
```

A new job gets its two rows (`job_late`, `job_stuck`) in `ops_private.rules` and
its line in the table above. A new deletion period gets its count in
`ops_private.measure()` and one row `retention_overdue`; without the count the
rule breaks and becomes `check_failed`, it is not silently skipped. A new kind or
place also needs its words in `message.ts` and one entry in `testdata/take.json`;
`tool/tests/test_ops_alarms.py` compares the lists.
