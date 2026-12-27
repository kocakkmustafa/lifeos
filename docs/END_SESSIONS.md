# Ending sessions at once

For one account (a lost phone, a stolen password) or for every account (a breach).
Script: `supabase/ops/end_sessions.py`. Proof on the local stack: `bash supabase/local/lifeos-local-stack.sh sessions`.

The script has no default target. `--target local` runs on the local stack. With the reference of a hosted
project it only prints the SQL for that project's SQL editor; it never connects to one and reads no key.

```bash
python3 -I supabase/ops/end_sessions.py count --account <user id> --target <reference>   # paste what it prints
```

The reference is the part of the project's address before `.supabase.co`. The user id:
`select id from auth.users where lower(email) = lower('...');`

## What stops, and when

| What is out there | After `end` | With the guard on |
|---|---|---|
| Refresh token (the phone's session) | dead at once | dead at once |
| Open recovery, sign-in or confirmation mail (link and code) | dead at once | dead at once |
| Assistant (MCP) token | dead at once | dead at once |
| Access token at Auth, account deletion, purchase check, AI gateway | refused at once: they look the session up | refused at once |
| **Access token at the data API** | **works until it runs out**: the token life (3600 s in `config.toml`; read the project's own value) plus up to 30 s | refused at once |

Tried on the local stack: a token 25 s past its end was still accepted, one 45 s past it was refused. The guard
answered within a second of being set and of being taken away; a hosted project was never tried, so the steps below
allow it a minute.

The data API checks only the signature and the end time of an access token. The guard is a small check the API runs
before every request: the token's session must still exist. It costs one indexed lookup per request.

Without the guard an old access token can also still make a new assistant token until it runs out. So without the
guard, run `end` once more after the token life. The guard covers the data API only, not file storage or live updates;
the app uses neither.

## What this does not do

- **A leaked signing key**: somebody who has it makes new tokens, also service tokens, which the guard lets through.
  A new key alone does not help, because the project goes on trusting the old one until it is **revoked**. Then end
  the sessions.
- **A leaked service key**: it does not need a session. Make a new one, move the functions to it, delete the old one.
  The legacy service key is itself a signed token: disable the legacy keys, then revoke the legacy signing secret.
- **A known password**: whoever knows it signs in again. The person has to set a new one: "When the
  password is known" below.
- Data that was already read stays read.
- **An assistant program that is itself the problem**: `end` cuts its accesses, but people can allow it again. Set
  `disabled_at` of its row in `mcp_private.clients`.
- An anonymous account can never sign in again, so it is left out unless `--include-anonymous` is given. The result
  says how many were left out; their sessions live on.

## Steps

`WHO` is `--account <user id>` or `--all`. Run every step with the same `--target`.

1. If a key leaked: make a new one and revoke or delete the old one before anything else.
2. `count WHO`: read the numbers. For one account, `accounts` is 1.
3. `guard-on`. Wait until the API has read it (seconds; at most a minute), then check that a signed-in app still
   syncs. If it does not, go to "The way back"; nobody has lost a session yet.
4. `end WHO`. Keep the result: `at` is the moment.
5. A minute later run `end WHO` once more: it takes a sign-in that was under way at the first run. Whoever signed in
   in between does it once more. Then `count WHO`: everything is 0, or `oldest_session` is later than the second `at`.
6. Wait for the token life plus five minutes, counted from the second `at`.
7. `guard-off`. Check that a signed-in app still syncs.
8. Ten minutes later: `guard-clean`.

### When the password is known

`end` alone is not enough: the old password works until there is a new one, and a fresh sign-in may also delete the
account. So the old one is made useless first. Do not wait for the person.

1. In the SQL editor, before step 3 above: take the password away. It has to answer with one line.

```sql
update auth.users set encrypted_password = ''
where id = 'USER_ID' and lower(email) = lower('ADDRESS') returning id;
```

2. All the steps above, to the end; the guard does not stay on.
3. After the second `end`, not earlier because `end` also kills the mail that is on its way: the person asks for a new
   password in the app ("Forgot my password"). If somebody else reads their mailbox, the mailbox comes first.

Somebody who signs in with Apple or Google has no password here: it is changed there.
Step 1 is tried on a throwaway database only, not against a running Auth server.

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
- Keys for outside services that the person entered stay on the phone and work again after signing in to the same
  account. Another account cannot use them. The app's own "Sign out" deletes them. Two limits: there is one place per
  service, so another account that enters or removes a key of its own there deletes the first one; and a key that was
  entered while signed out, or before the app knew owners, goes to the account that is signed in next.
