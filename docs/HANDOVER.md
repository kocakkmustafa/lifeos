# Handover: setup, events, support

For somebody who takes over LifeOS and has only this repository. It says in which
order to do things and what the result has to look like; the detail stays in the
documents it names. Whoever has to guess at a step has found a fault of this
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
   `UNRUN` behind a step names a tool that is not installed; `FAIL` names a log
   file. The words: `HIZLI` is "quick, no acceptance", `PASS` comes only from the
   whole run without `--quick`.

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
   `sha=`.

One of the four differs: it is another candidate. Do not accept it on the others.

## 3. Something went wrong

Write down the time first. Then take the narrowest step that stops the harm; each
one has a way back. All of them are done by the owner of the database, in the SQL
editor of the project.

| What you see | Do | Way back |
|---|---|---|
| AI, sync or outside access does harm or costs money | `select * from ops_private.service_stop(array['ai'], 'reason');` with the part concerned: `ai`, `sync` or `external` ([SERVICE_STOP.md](SERVICE_STOP.md)) | `select * from ops_private.service_resume(array['ai']);` |
| A phone or a password was stolen; somebody is signed in who should not be | [END_SESSIONS.md](END_SESSIONS.md), the steps in their order, for one account or for all | ended sessions do not come back; people sign in again |
| A key leaked | "What this does not do" in [END_SESSIONS.md](END_SESSIONS.md): a new key first, the old one gone, then the sessions | none |
| An alarm mail came, or the daily mail did not | the kind in the table of [MAINTENANCE_TIMES.md](MAINTENANCE_TIMES.md). `select public.ops_alarm_status();` shows whether the watcher works | the alarm ends by itself 15 minutes after the fault |
| `access_rights_changed` | `select * from ops_private.rights_changed();` and look at each line. Accept only what your own migration did | – |
| An AI request without a clear end | [AI_GATEWAY_UNCERTAIN_RUNBOOK.md](AI_GATEWAY_UNCERTAIN_RUNBOOK.md) | there |
| A migration did harm | the file of the same name in `supabase/rollbacks/`; its head says what it cannot bring back. No file of that name: there is no prepared way back, write a new migration | run the migration again |
| A function does harm | deploy the version of the commit before (`supabase/functions/README.md`, "Deploy"; it names the order with the migrations) | deploy the newer one again |
| The app itself does harm | the stores cannot take it off a phone. Stop the part on the server, stop the rollout in the store console, ship a new version | – |

After the step: look at the result with the command the document names, write what
was done and when, and only then look for the cause.

**Personal data in wrong hands** is also a matter of law with short deadlines. That
part is not in this repository: call the owner of the project at once.

### Drills

They run on a throwaway database on this machine and touch nothing else. Do them once
before you need the steps. Right: the last line is `OK`.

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
| I want my data, or I want to leave | Settings, the export there. Nobody has to send it for them |
| Delete my account | Settings, delete account. Without the app: the page <https://yulalab.com/delete-account/lifeos>. Never delete an account for a mail alone: anybody can write a name into a mail. Have them do it signed in |
| My records are gone | Ask: new phone, signed out, other account? Signed out: the records are on the phone and show after signing in to the same account ("What people see" in END_SESSIONS.md) |
| I paid and have no Premium | First "Restore" on the Premium page of the app, signed in to the same store account. Refunds are given by the store, not by us |
| Sync is paused | Is the switch on (`service_stops`)? Then say so; their records are on the phone |
| The app fails | Version, phone, system, what they did last. A picture only when it shows no records |

Never ask for a password, a code, a recovery key or a backup file. Never paste a
mail or an address into an issue, a commit or a test: this repository can be read by anybody.
A record that is encrypted for sync cannot be read by us, and neither can a phone;
say that instead of promising to look.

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
   heading, in a folder outside every git folder.
4. Look at it without sending, from the root of this repository:
   `python3 -I supabase/ops/write_to_many.py --letter ~/letter/letter.txt --to ~/letter/people.txt --log ~/letter/sent.tsv`
   (the three files in one folder outside every git folder; the log is made by the script).
5. Read the sending limit of the mailbox today at its provider. More people than
   that: the script stops when the provider says no and goes on the next day with
   the same command.
6. Set `WRITE_HOST`, `WRITE_USER` and `WRITE_FROM`; the password is one made for this
   use, not the one of the account. First a list with only your own address and
   another log file, with `--send`. It has to arrive in the inbox, not in spam, and
   the answer address has to be right.
7. The real list with `--send`. The script asks for the number of people.
8. Read the last lines; they name people by their place in the list. `waiting`: run
   the same command again later. `no such address`: the server says so; that person needs
   another way. `unsure`: the connection broke, the letter may have arrived; a second one
   by hand is better than none. Read the mailbox for returned mail for two days:
   `sent` only means that the server took it.
9. A mistake in the letter that is already out: write a new letter that says so, with a new
   log. The old log refuses a changed text, so that nobody gets nearly the same mail twice.
10. Delete the list of addresses, take back the password. The log holds no address, but
    whoever has the letter can ask it for one: keep it private, as proof.

Each person gets a mail of their own. Never put the list into "To" or "Cc" of one mail.
