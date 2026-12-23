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
   lost): the claim must name this key. Another key named: it stops
   (`root_conflict`) and keeps its key. No claim yet: the key must first open
   one encrypted record of the account (version 1, this account's name in the
   record). Only then is it claimed as `kept`. Records it cannot open, or a
   recovery wrapper without any record, mean another key: `root_conflict`, no
   claim. An account with nothing on the server lets the key be claimed as
   `kept` directly.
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

A key is never overwritten and never made again to "repair" something. Before
every write to the key store the phone checks that the account it works for is
still the one signed in; after a sign-out or a switch it writes nothing. A
refusal of the server leaves the app as its code only (SQLSTATE or HTTP
status); the text of the server is dropped.

## 2. Pairing

**Replaced by version 2 (`pairing-v2.md`, L2-124).** The app and the server
refuse this version; the section stays as the record of what it was.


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
6. The new phone opens it and compares the check value of the key with the
   claim of the account. It keeps the key as "pending", then uses the request
   (the server lets that happen once and erases the message), then makes the
   key active. A crash after the use leaves the pending key, and the next start
   makes it active because it matches the claim. A request the server refuses
   to use leaves no key: the pending one is removed. When the answer of the use
   is lost (no network, a server error), the pending key stays and the next
   start makes it active: it is the account's root and was sealed for the
   private key this phone held in memory only, so nobody else could open it.
   These steps run in the turn of the root decision of this phone, so that no
   decision reads or removes the pending key meanwhile.
7. When the server refuses an approval or a use, the phone reads the row again:
   approved or used means `used`, otherwise the server's clock ended it
   (`expired`).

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
- The proof of a `kept` key is one record, the one with the lowest id. In an
  account that two older keys already split before this protection, the key
  of that record wins and the other phone stays at `root_conflict`, with its
  data kept on the phone.
- A phone at `root_conflict` has no way out yet: pairing refuses a phone that
  holds a key. Its records stay on the phone. Two 1.6.1 phones with their own
  keys and nothing on the server lead there (the first one claims its key).
  The way out (replace a key that opened nothing through pairing, after the
  person agreed) belongs to L2-124 and its screen to L2-125.
- Eight digits are about 27 bits. A server (or someone in its place) that
  swaps the new phone's public key for its own can try keys until one gives the
  same eight digits: about 10^8 X25519 keys, within reach in the ten minutes of
  a request. Against such a server the code is no protection, only against a
  person with the sign-in who cannot change the server's answers. A comparison
  that commits to the key before the code is shown, or a longer code, needs a
  pairing version 2.
  Version 2 (`pairing-v2.md`) commits to the key before the code is shown.
- An account whose only phone is lost, with no recovery code made, stays at
  `needs_pairing` on every new phone: the data on the server cannot be opened,
  and no new root is made while it is there. The way out (recovery code, a new
  generation after a reset of the encrypted data) is the work of L2-124 and the
  screens of L2-125.
- The way back (`supabase/rollbacks/20261223234500_sync_root_claim.sql`) drops
  every claim. Phones that already hold a confirmed key do not ask the server
  again, so after the migration is applied again they do not claim their key
  anew. A new phone then still stops while the account has a record or a
  wrapper, but an account with nothing on the server could get a second root.
  The way back is meant only while encrypted sync is switched off; going
  forward again after it was in use needs the claims written back first.
- A new root after a code was seen (version 2) is the work of the generations
  (L2-124); the server accepts version 1 only until then.
