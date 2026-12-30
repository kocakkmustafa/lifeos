# A copy of the database, and the way back

`backup.py` makes one encrypted copy, `restore.py` brings it into an empty database and compares it, `drill.py`
tries both with made-up rows on two local databases. Only new files are written; the database is read. A copy can
be opened only with the secret key, and that key is not needed to make one.

## Steps, in this order

1. **Install** `age` (<https://github.com/FiloSottile/age>) and PostgreSQL programs that are at least as new as the
   database server (`psql`, `pg_dump`, `pg_restore`).
2. **Make the key**, once, on your own computer, outside every repository: `age-keygen -o lifeos-copy-key.txt`.
   It prints the public key (`age1...`).
3. **Keep the key.** Put the whole file into the password manager and a second time on paper or on a disk that lies
   somewhere else; then delete the file. Without it no copy can ever be opened; with it anyone can read all of them.
   Never into a repository, a chat, an e-mail or the folder of the copies.
4. **Put the public key** alone into a file on the machine that makes the copies (`LIFEOS_BACKUP_RECIPIENTS`). Two
   lines with two keys are allowed: then either key opens the copies.
5. **Try it with made-up rows:** `bash supabase/local/lifeos-local-stack.sh up`, then
   `python3 -I supabase/ops/backup/drill.py`.
6. **Make a copy:** set the settings below, then `python3 -I supabase/ops/backup/backup.py`. The last line must begin
   with `Copy made`. A line `The copy is whole, but ...` above it means: the copy is good, only removing old ones or
   reporting it did not work.
7. **Try that copy** right after the first time and then every few months: start an empty local project, get the key
   file out of the password manager, run `restore.py`, delete the key file and the local project.
8. **Carry a second copy elsewhere.** The folder is encrypted and can lie in any storage. One disk is not a backup.
9. **How often:** the plan is in `docs/MAINTENANCE_TIMES.md`. `backup.py` asks nothing, so a timer can run it.
10. **How long:** decide the days and set `LIFEOS_BACKUP_KEEP_DAYS`. As long as an old copy exists, rows that were
    deleted since are still in it, so `docs/RECORD_RETENTION.md` depends on this number. Copies carried elsewhere
    are not removed by it.

## Settings

They are read from the environment only. Nothing is printed of the address, the password or a key.

| Name | For | Meaning |
|---|---|---|
| `LIFEOS_BACKUP_DB_URL` | copy | `postgresql://user:password@host:port/name`; other signs in the password as `%40` and so on |
| `LIFEOS_BACKUP_TARGET` | copy | an address that is not local is refused unless this is exactly `live` |
| `LIFEOS_BACKUP_CA` | copy | certificate file of the server; needed with `live`, the server must prove who it is |
| `LIFEOS_BACKUP_RECIPIENTS` | copy | file with the public key |
| `LIFEOS_BACKUP_DIR` | copy | folder for the copies; not inside a repository |
| `LIFEOS_BACKUP_KEEP_DAYS` | copy | older copies are removed after a new one is whole; not set: none is removed |
| `LIFEOS_BACKUP_REPORT` | copy | `yes`: calls `ops_private.backup_done()` at the end, the only write. Not set: no write |
| `LIFEOS_RESTORE_DB_URL`, `_TARGET`, `_CA` | restore | the same for the empty database; the word for the copy does not count here |
| `LIFEOS_RESTORE_KEY` | restore | file with the secret key |
| `LIFEOS_PG_BIN` | both | folder of the PostgreSQL programs, when the newest installed ones are not the right ones |

Type a password so that it does not land in the history of the shell, for example
`read -rs LIFEOS_BACKUP_DB_URL && export LIFEOS_BACKUP_DB_URL`. Use the session connection (port 5432), not the
transaction one (6543). The user must be allowed to read every row (`postgres`).

## The way back

1. Make a new, empty project with the same or a newer PostgreSQL. Do not start the app's migrations on it.
2. `python3 -I supabase/ops/backup/restore.py <folder lifeos-...>`. When an extension or a role is missing it names it
   and stops; switch it on and run it again.
3. It works in one transaction. Only when the number of rows, the contents of the app's tables, rights, row rules,
   triggers and functions are the same as in the copy is the result kept (`Restored and equal`); otherwise the
   database stays empty. The accounts (`auth` tables) are compared by the number of rows only, not by content: those
   tables belong to the platform, and in a newer project they can have more columns.
4. Do by hand what the copy does not hold (next section); the names of missing jobs, buckets and publications are
   printed.
5. **Repeat every account deletion that was carried out after the copy was made**, before anyone can sign in.

## What a copy holds, and what not

It holds the app's schemas (`public`, `ai_gateway_private`, `mcp_private`, `ops_private`, `supabase_migrations`) with
tables, rows, functions, rights and row rules, and the rows of the platform's `auth` schema: accounts, password
hashes, sign-in methods, sessions, together with the app's own triggers, row rules and column rights there. A schema
that is in neither list of `shared.py` stops the copy, so that nothing is left out silently.

It does **not** hold:

- roles and their passwords. Rights name only roles the platform makes itself; a role of our own has to be made first;
- the tables of the `auth` schema themselves; the new project brings them, so it must not be older;
- scheduled jobs (`cron`), database secrets (`vault`), publications, event triggers, the extensions themselves;
- files in storage, their buckets and rules;
- server functions and their secrets, sign-in settings, mail templates, API keys and signing keys, network settings.

Supabase's own `supabase db dump` leaves out `auth`, `storage` and the schemas of extensions, and roles unless
`--role-only` is given (read 2026-12-30):
[db dump](https://supabase.com/docs/reference/cli/supabase-db-dump),
[backup and restore](https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore).

## Good to know

- `backup.py` ends with 0: the copy is whole; 1: no copy was made; 2: the copy is whole and stays, but old copies were
  not removed or it was not reported; 3: a setting is missing or not allowed, nothing was started.
- One folder is one copy: three parts and `manifest.age`, which holds the counts and the check sums. All four belong
  together. All parts come from the same moment, even while people use the app.
- `backup.py` cannot open what it wrote, because it has no secret key. That a copy can be used is shown only by step 7.
- age shows that a copy was not changed or cut, not who made it. Take copies only from your own storage.
- Numbers of rows and names of tables are printed, never a stored value.
