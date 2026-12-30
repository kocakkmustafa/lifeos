# Encrypted sync: stored amount, limit, and old deletions

`encrypted_sync_records` holds envelopes the server cannot read, so an account can only be limited by number and size. Parts 1 to 4 are built (L2-130). Whether the limit is enforced is one setting on the server (part 2); the count runs either way. Part 5, the removal of old deletions, is a draft.

## 1. What is counted
`ops_private.encrypted_sync_usage`, one row per account (migration `20261224840000_encrypted_sync_usage_quota.sql`):

| Field | Meaning |
|---|---|
| `live_records` | records that are not deleted |
| `deleted_records` | deletions other devices still have to read |
| `stored_bytes` | bytes of every text column of all of them: `ciphertext_b64`, `nonce_b64`, `content_hash`, `device_id`, `record_type` |

The count changes in the transaction of the write itself, so a write that fails leaves no trace and two devices at once are counted one after the other. It counts whether the limit is on or off. After a restore, or a job that ran without triggers (`TRUNCATE` too), `ops_private.encrypted_sync_recount()` counts again and answers how many accounts were wrong.

No client and no job role reads or writes the count or the setting.

## 2. The one setting
`ops_private.encrypted_sync_quota` has one row: `enforce`, `max_records`, `max_bytes`, `max_record_bytes`. A change holds for the next write, without a new app. No row means switched off: a fault here must not stop the sync. The migration creates the row with `enforce` false and starting values for the numbers.

| Number | Per | Value | Set by |
|---|---|---|---|
| `max_records` | account | 500,000 | `20261230100000_encrypted_sync_record_limit.sql` (200,000 before) |
| `max_bytes` | account | 268,435,456 (256 MB) | `20261224840000_encrypted_sync_usage_quota.sql` |
| `max_record_bytes` | record | 262,144 (256 KB) | `20261224840000_encrypted_sync_usage_quota.sql` |

The app holds none of these numbers; it acts on the answer of the server (part 4).

## 3. What is refused when it is on
Only a write that makes the account larger, when the account is then above a limit, or when that one record grows above the limit of a record.

- What is smaller or as large as before goes through, also far above a limit that was lowered.
- A deletion that replaces a record goes through always. A deletion of a record the server never had goes through until deletions alone fill twice the limit.
- A deletion that is written again and larger is held to twice the limit in the same way.
- Only live records count towards `max_records`, so a deletion makes room at once. A new record is also refused when live records and deletions together pass three times `max_records`: writing and deleting in turn does not go on without end. There a deleted plan makes no room, only removal in the Archive Center does. So `max_records` is not to be lowered below a third of the deletions an account holds.

The answer is HTTP 413, SQLSTATE `PT413`, message `sync_quota_exceeded`, with `records=5/4 deletions=0 bytes=250/1000` or `record_bytes=300 limit=200` as detail. Not 503: that would say "try again".

## 4. What the app does
Nothing on the device is lost or stopped. The refused record waits in the send queue; after a refusal new records of that size or larger are not asked in the same run, smaller ones are. Deletions, smaller versions and the changes of other devices go on. A deletion that made room, or a confirmed removal in the Archive Center, lets the waiting records try again in the next run. Room made in another way (another device, a raised limit) is noticed after half an hour at the latest, or at once with "Sync now". The state of the run is `quota_exceeded`, and the settings say what can be done. One record that is too large waits alone and says nothing about the account.

What makes room is a category removed for good in the Archive Center: its rows leave this table, with its entries and plans, and only their ids are kept elsewhere. A deleted plan makes room too, because only a small deletion stays of it. Archiving makes none, and neither does deleting a single entry: it stays as a record that says it is deleted.

## 5. Removal of old deletions (draft, not applied)
`supabase/migrations/DRAFT_encrypted_sync_tombstone_purge.sql.pending`; the migration scan does not take `.pending` files. Contract: `supabase/drafts/encrypted_sync_tombstone_purge_contract.sql`, run by `tool/tests/test_encrypted_sync_owner_key.py`. It would remove stored rows for good, so it is decided separately.

- Only rows with `record_type = 'tombstone'` go; a live record never does.
- The waiting time is measured by the server's own clock (`server_deleted_at`), not by the `deleted_at` a device writes.
- At least **37 days**: the offline limit of the app, 30 days (`kSyncOfflineGuardThreshold`, `lib/core/sync/sync_offline_guard.dart`), and 7 days on top. If one changes, the other changes too.
- Old plain rows of `trackers` and `tracker_entries` are removed first (`ops_private.plain_sync_remove`, L2-133). A plain row whose deletion is gone would bring the record back.
- Only the owner of the database can call it. The daily job is a separate step and starts switched off.

## 6. Checked and not checked
Checked on a local, throwaway PostgreSQL with invented rows (`tool/tests/test_encrypted_sync_usage_quota.py`) and in the app (`test/core/sync/sync_quota_run_test.dart`): counting after changes, deletions and broken writes; two devices at the edge; a limit lowered below the use; the way back (`supabase/rollbacks/20261224840000_encrypted_sync_usage_quota.sql`); the raised number of records at its edge, and its way back. These checks use invented rows; they say nothing about load.
