# One root key per account and pairing, version 1

How a phone gets the root key of the encrypted sync, and how a second phone
gets the same key from the first one. Code: `lib/core/sync/sync_root_gate.dart`,
`lib/core/sync/sync_pairing.dart`; server: `20261223234500_sync_root_claim.sql`
and the pairing table of `20261203100000_sync_recovery_registry.sql`. The
recovery code (RK1) is in `rk1-tc1-formats.md`. We wrote and checked this
ourselves; no outside expert has checked it.

## 1. One root

The server keeps one claim per account: a check value of the root key, never
the key.

`check = base64url(HMAC-SHA256(root key, "lifeos.sync-root.check.v1" 0x00 account 0x00 version))`,
without `=`, 43 characters.

A phone decides in this order:

1. It holds the key with its marker, or without the marker (the marker was
   lost): the claim must name this key. No claim yet: it claims the key as
   `kept`. Another key named: it stops (`root_conflict`) and keeps its key.
2. It holds no key, and the server has a claim, an encrypted record or a
   recovery wrapper of the account: it stops (`needs_pairing`) and writes
   nothing. Only pairing or the recovery code helps.
3. The server has nothing: the phone makes a key, keeps it as "pending" first,
   then sends its claim as `new`. Only when the server stored that claim is the
   key used. The server refuses a `new` claim while the account has an
   encrypted record or a recovery wrapper (`LR001`), and its primary key lets
   only one claim in. A phone that lost the race throws its pending key away
   and asks for pairing.
4. No network, a server error or an answer of an unknown form stops the sync
   with that error. A lost answer to the claim is no problem: the next start
   reads the claim and goes on with the same pending key.

A key is never overwritten and never made again to "repair" something.

## 2. Pairing

1. The new phone makes an X25519 key pair for this one request and keeps it in
   memory only. It writes the public key and its SHA-256 (`digest`) into a
   request row; the server sets the end, ten minutes later.
2. Both phones show the same eight digits:
   SHA-256(`lifeos.pairing.compare.v1` 0x00 account 0x00 request id 0x00 public key text),
   first four bytes as a number, modulo 10^8, written `1234 5678`.
3. The old phone shows the code, the name the new phone gave itself and the
   time. Only after the person confirms that both codes are the same does it
   read the row again; if anything differs from what it showed, it sends
   nothing. It never seals a key that is not the confirmed root of the account.
4. The old phone makes its own key pair for this answer, derives the shared
   secret and closes the root key as in `rk1-tc1-formats.md` section 2, with
   proof kind `pairedDevice`, generation 1, `sourceDeviceId` the old phone,
   `recipientDeviceId` the new phone, and the request's id, digest and end.
5. The message is `0x01`, the 12-byte nonce, the 32 closed bytes and the 16-byte
   tag, base64url without `=` (82 characters). Nothing else travels in it; the
   new phone takes every other value from the row and the sign-in.
6. The new phone opens it, compares the check value of the key with the claim
   of the account, then uses the request (the server lets that happen once and
   erases the message). Only then does it store the key.

Refused, with a fixed word and nothing else: a request that was approved or
used (`used`), that ended (`expired`), whose row, message or key differs from
what was shown or sent (`changed`), of another account (`foreign`), of a phone
that already holds the key or was finished (`repeated`), not confirmed by the
person (`notConfirmed`), or in an unknown form (`unclear`). No key, code,
message or id goes into a log, a notice, the clipboard or a crash report.

## 3. Limits

- The code shows that both phones see the same request. Someone with the sign-in
  of the account can open requests; the person must compare the code.
- Someone with the sign-in can use an approved request before the new phone
  does. The key stays closed to them, the new phone sees `used` and starts again.
- The phone name is a label the new phone chose, no proof.
- The app cannot promise that keys are wiped from memory.
- A new root after a code was seen (version 2) is the work of the generations
  (L2-124); the server accepts version 1 only until then.
