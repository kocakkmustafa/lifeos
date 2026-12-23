# Ending sessions at once

For one account (a lost phone, a stolen password) or for every account (a breach).
Script: `supabase/ops/end_sessions.py`. Proof on the local stack: `bash supabase/local/lifeos-local-stack.sh sessions`.

The script has no default target. `--target local` runs on the local stack. With the reference of a hosted
project it only prints the SQL for that project's SQL editor; it never connects to one and reads no key.

## What stops, and when

| What is out there | After `end` | With the guard on |
|---|---|---|
| Refresh token (the phone's session) | dead at once | dead at once |
| Open recovery, sign-in or confirmation link | dead at once | dead at once |
| Assistant (MCP) token | dead at once | dead at once |
| Access token at Auth, account deletion, purchase check, AI gateway | refused at once: they look the session up | refused at once |
| **Access token at the data API** | **works until it runs out**: the token life (3600 s in `config.toml`; read the project's own value) plus up to 30 s | refused at once |

The data API checks only the signature and the end time of an access token. The guard is a small check the API runs
before every request: the token's session must still exist. It costs one indexed lookup per request.

## What this does not do

- **A leaked signing key or service key**: somebody who has one makes new tokens. Replace the key first; that alone
  also makes the tokens signed with it worthless. Then end the sessions.
- **A known password**: whoever knows it signs in again. The person has to set a new one.
- Data that was already read stays read.
- An anonymous account can never sign in again, so it is left out unless `--include-anonymous` is given. The result
  says how many were left out; their sessions live on.

## Steps

`WHO` is `--account <user id>` or `--all`. Run every step with the same `--target`.

1. If a key leaked: replace it before anything else.
2. `count WHO`: read the numbers. For one account, `accounts` is 1.
3. `guard-on`. Wait until the API has read it (seconds; at most a minute), then check that a signed-in app still
   syncs. If it does not, go to "The way back"; nobody has lost a session yet.
4. `end WHO`. Keep the result: `at` is the moment.
5. `count WHO` again. `sessions` is 0, or `oldest_session` is later than `at` (somebody signed in again).
6. Wait for the token life plus five minutes, counted from `at`.
7. `guard-off`. Check that a signed-in app still syncs.
8. Ten minutes later: `guard-clean`.

## The way back

- **The guard**: `guard-off` at any time. It is one setting; the API works as before within a minute. Never run
  `guard-clean` before that: while the setting is on, every request needs the function, and the script refuses.
- **`end` cannot be undone.** Deleted sessions do not come back; people sign in again. Their records are not touched,
  on the server or on the phone. Somebody waiting for a confirmation or recovery mail asks for a new one, and an
  assistant connection has to be made again.
- `end` does everything or nothing. After an error nothing has changed.

## What people see

The app notices at the next renewal of its token, or at the next start. It says that the person was signed out, that
the records are still on the phone, and offers the sign-in. After signing in to the **same** account everything is
there again, including what was written without a connection before. App versions without this message turn to the
signed-out view without a word; the records stay on the phone there too.

- What somebody records while signed out stays in the signed-out view; it does not move into the account.
- If the account itself no longer exists (deleted on another phone, or an anonymous account ended with
  `--include-anonymous`), its records stay on the phone but no sign-in can show them again. The app gets the same
  answer from the server as for an ended session and shows the same message.
- Keys for outside services that the person entered stay on the phone, as they do not belong to the session. The app's
  own "Sign out" deletes them.
