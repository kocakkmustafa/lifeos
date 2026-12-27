# Handover: setup, events, support

For somebody who takes over LifeOS and has only this repository. It says in which
order to do things and what the result has to look like; the detail stays in the
documents it names. Some of them, and the words of the `tool/` scripts, are in Turkish. Whoever has to guess at a step has found a fault of this
page: repair it in the same change.

It says what the code can do. What is switched on in a given project is not
written here; each document has a command that shows it.

## 1. Setup from zero

1. Install what [README.md](../README.md) lists under "Prerequisites", with
   exactly that Flutter version. `flutter --version` shows it.
2. Follow "Install" there. Right: both `pub get` commands end without an error
   and `git status --short` shows nothing.
3. `flutter analyze --no-pub --fatal-warnings --no-fatal-infos` ends with exit
   code 0. Lines that begin with `info` are allowed.
4. `flutter test test/architecture_test.dart` passes.
5. `flutter run` on a simulator starts the app without any setting: no account,
   no cloud, no AI. That is a complete app, not a broken one.
6. `bash tool/ci_local.sh --quick` (many minutes) ends with a line `CI-LOCAL HIZLI`.
   `UNRUN` behind a step names a tool or a condition that is missing; `FAIL` names a
   log file. The words: `HIZLI` is "quick, no acceptance", `EKSİK` is "incomplete:
   something was `UNRUN`", `PASS` comes only from the whole run without `--quick`.

Nothing above needs a secret. A server of your own for trying things runs on this
machine: [supabase/local/README.md](../supabase/local/README.md) (needs Docker).

## 2. Is this the same candidate?

A candidate is one commit and the packages built from it.

1. `git rev-parse HEAD` is the commit in the receipt (`RECEIPT.txt`, handed over
   with the packages, not in this repository), and `git status --short` is empty.
2. `shasum -a 256 <package>` is the digest in the receipt, for each package.
3. The version and the build number in the receipt are those of `version:` in
   `pubspec.yaml` (`1.7.0+34` is version 1.7.0, build 34), and the same as on the
   app's own page in the store console.
4. `bash tool/ci_local.sh` on that commit ends with `CI-LOCAL PASS` and the same
   `sha=`. It needs every tool of the README, the network and the local stack
   (`bash supabase/local/lifeos-local-stack.sh up` first); without them it says `EKSİK`.

One of the four differs: it is another candidate. Do not accept it on the others.

## 3. Something went wrong

Write down the time first. Then take the narrowest step that stops the harm; each
one is listed with its way back. Lines of SQL are run by the owner of the database in the
SQL editor of the project. A deploy needs the Supabase CLI, signed in to that project; a
rollout is stopped in the store console; a key is ended where it was made.

| What you see | Do | Way back |
|---|---|---|
| AI, sync or outside access does harm or costs money | `select * from ops_private.service_stop(array['ai'], 'reason');` with the part concerned: `ai`, `sync` or `external` ([SERVICE_STOP.md](SERVICE_STOP.md)) | `select * from ops_private.service_resume(array['ai']);` |
| A phone or a password was stolen; somebody is signed in who should not be | [END_SESSIONS.md](END_SESSIONS.md), the steps in their order, for one account or for all. Known password: "When the password is known" there | ended sessions do not come back; people sign in again |
| A key leaked | "What this does not do" in [END_SESSIONS.md](END_SESSIONS.md): a new key first, the old one gone, then the sessions | none |
| An alarm mail came, or the daily mail did not | "What an alarm asks for" below. `select public.ops_alarm_status();` shows whether the watcher works | the alarm ends by itself 15 minutes after the fault, `access_rights_changed` only after the next line |
| `access_rights_changed` | `select * from ops_private.rights_changed();` and look at each line. Your own migration did all of it: `select ops_private.accept_rights();`. Anything else: undo that change first; it accepts everything at once | – |
| An AI request without a clear end | [AI_GATEWAY_UNCERTAIN_RUNBOOK.md](AI_GATEWAY_UNCERTAIN_RUNBOOK.md) | there |
| A migration did harm | the file of the same name in `supabase/rollbacks/`; read its head first: it says what it cannot bring back and what has to go back **before** it (often the functions, sometimes a later migration). Most migrations have no such file: then write a new migration that repairs | run the migration again |
| A function does harm | deploy the version of the commit before (`supabase/functions/README.md`, "Deploy"). First read "Way back to such a version" there, under "Authority table": a version from before `20261223010000` is refused until that migration is rolled back | deploy the newer one again |
| The app itself does harm | the stores cannot take it off a phone. Stop the part on the server, stop the rollout in the store console, ship a new version | – |

After the step: look at the result with the command the document names, write what
was done and when, and only then look for the cause.

**Personal data in wrong hands** is also a matter of law with short deadlines. That
part is not in this repository. Whoever runs the company behind the app decides on it and
has the plan for it: tell them in the first hour, before the cause is known. If that is
you, ask for the plan when you take over, not on the day.

### What an alarm asks for

When each kind fires stands in [MAINTENANCE_TIMES.md](MAINTENANCE_TIMES.md).

| Kind | Do |
|---|---|
| `job_late`, `job_stuck` | `select jobname, active from cron.job;` and `select * from cron.job_run_details order by start_time desc limit 20;`: the message of the last run is the cause. The job is gone: the migration that made it names the schedule |
| `backup_late` | look at the machine that makes the backup; start one by hand. Change nothing risky in the database until one is there |
| `retention_overdue` | the job that deletes did not finish: as `job_late` |
| `access_refused` | many strangers at one door, or an app version that asks wrongly: look at the log of that function. They were turned away; stop the part only if it costs money or gets through |
| `budget_used` | see what uses it. Harm: `service_stop(array['ai'], ...)`. Place `stopped`: the AI runbook, `admission_stopped` |
| `mail_failing` | the mail account or its password; the notices wait and go by themselves later |
| `check_failed` | a rule broke; the mail gives only the number, the names stand in the log of the database (`alarm rule`). `budget_used` breaks as long as no amount is set (`watch_budget`) |

### Drills

They run on a throwaway database on this machine and touch nothing else. Do them once
before you need the steps. Right: the first two say `OK`, the third ends with `failed: 0`.

```bash
python3 -I tool/tests/test_service_stop.py   # stop, restart, open again (seconds)
python3 -I tool/tests/test_ops_alarms.py     # every alarm fires once and ends (minutes)
bash supabase/local/lifeos-local-stack.sh sessions   # ending sessions; needs Docker and `up` first
```

The first two need `initdb` and `psql`. Neither sends a mail: whether a mail
arrives shows only the first one from the real mailbox ("Switching on" in
MAINTENANCE_TIMES.md).

## 4. Support

People write to the address in the app's legal pages and in both stores,
`support@yulalab.com`; security reports come the way [SECURITY.md](../SECURITY.md) names.

| Somebody asks | Answer |
|---|---|
| I want my data, or I want to leave | In the app under "Me": "Download all my data (readable)" ("About your data") is everything; "Export" ("My data") is a table of the entries. Nobody has to send it for them |
| Delete my account | In the app: "Me", "Account", "Permanently delete my account". Without the app: "Deleting an account by hand" below. Never for a mail alone: anybody can write any sender into a mail |
| My records are gone | Ask: new phone, signed out, other account? Signed out: the records are on the phone and show after signing in to the same account ("What people see" in END_SESSIONS.md) |
| I paid and have no Premium | First "Restore" on the Premium page of the app, with the store account that paid. Refunds are given by the store, not by us |
| Sync is paused | "Sync is paused on our side" is the switch: `select * from ops_private.service_stops;`. Say so; their records are on the phone |
| The app fails | Version, phone, system, what they did last. A picture only when it shows no records |

Never ask for a password, a code, a recovery key or a backup file. Never paste a
mail or an address into an issue, a commit or a test: this repository can be read by anybody.
A record that is encrypted for sync cannot be read by us, and neither can a phone;
say that instead of promising to look.

### Deleting an account by hand

The page <https://yulalab.com/delete-account/lifeos> promises this to people without the app.

1. Suggest the app first: installed again and signed in, it deletes at once, and it is the
   only way that also clears a phone.
2. Otherwise prove the mailbox: write a **new** mail (not a reply) with a word you make up
   to the address of the account, and ask for that word back. No right word, no deletion.
   Say in it that a subscription is ended in the store, not by this.
3. `select id from auth.users where lower(email) = lower('...');`. No line: there is no
   account with that address; say so.
4. In the SQL editor, with that id twice and the proven address once. It does everything or
   nothing, and nothing when id and address are not of one account:

```sql
do $$
declare
  who constant uuid := 'USER_ID';
  proven constant text := 'ADDRESS';
  step text;
begin
  if (select count(*) from auth.users where id = who and lower(email) = lower(proven)) <> 1 then
    raise exception 'no account with this id and this address';
  end if;
  insert into public.account_deletion_receipts(idempotency_key, user_id)
    values ('by-hand-' || who, who) on conflict do nothing;
  foreach step in array array[
    'invitation-consumer', 'invitation-inviter', 'household-membership', 'owned-household',
    'tracker-entries', 'trackers', 'profile', 'weekly-insights', 'ai-memory', 'subscriptions',
    'device-health-kit', 'webhook-ledger-identity'] loop
    perform public.delete_account_cleanup_step(who, step);
  end loop;
  delete from auth.users where id = who;
  update public.account_deletion_receipts set completed_at = now(), tables_processed = 12
    where idempotency_key = 'by-hand-' || who;
end $$;
select count(*) as left_over from auth.users where id = 'USER_ID';
```

5. No error and `left_over` is 0: write that it is done. The steps are those of `cleanupSteps` in
   `supabase/functions/delete-account/deletion_contract.ts`; a test compares them.

## 5. Writing to many people

For an event that concerns many accounts. People without an account have given no
address; they are reached by a notice on the site and the next version's notes.

1. Write the letter: first line `Subject: ...`, an empty line, the text. Both
   languages, Turkish and English, in one letter: the account does not say which one
   somebody reads. No picture, no link that asks for a sign-in.
2. The owner reads it and says yes. Nothing goes out before that.
3. The addresses, only of the accounts concerned, only now. In the SQL editor:
   `select email from auth.users where email is not null and email_confirmed_at is not null and deleted_at is null order by email;`
   (all accounts; narrow it with `and id in (...)`). Save them, one per line without a
   heading, in a folder outside every git folder. Run the same line with `count(*)` instead
   of `email` and without `order by`: the script has to show that number as "People". An
   editor may show or save only the first rows.
4. Look at it without sending, from the root of this repository:
   `python3 -I supabase/ops/write_to_many.py --letter ~/letter/letter.txt --to ~/letter/people.txt --log ~/letter/sent.tsv`
   (the three files in one folder outside every git folder; the log is made by the script).
5. Read the sending limit of the mailbox today at its provider. More people than
   that: the script stops when the provider says no and goes on the next day with
   the same command.
6. Set `WRITE_HOST`, `WRITE_USER` and `WRITE_FROM` (the mail server has to take TLS on port 465); the password is one made for this
   use, not the one of the account. First a list with only your own address and
   another log file, with `--send`. It has to arrive in the inbox, not in spam, and
   the answer address has to be right.
7. The real list with `--send`. The script asks for the number of people.
8. Read the last lines; they name people by their place in the list. `waiting`: run
   the same command again later; after three days without a change write to that person by hand. `no such address`: the server says so; that person needs
   another way. `unsure`: the connection broke, the letter may have arrived; a second one
   by hand is better than none. Read the mailbox for returned mail for two days:
   `sent` only means that the server took it.
9. A mistake in the letter that is already out: write a new letter that says so, with a new
   log. The old log refuses a changed text, so that nobody gets nearly the same mail twice.
10. Delete the list of addresses, take back the password. The log holds no address, but
    whoever has the letter can ask it for one: keep it private, as proof.

Each person gets a mail of their own. Never put the list into "To" or "Cc" of one mail.
