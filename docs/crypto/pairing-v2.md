# Pairing, version 2

Replaces section 2 of `pairing-v1.md`; section 1 (one root) stays as written
there. Code: `lib/core/sync/sync_pairing.dart`; server:
`supabase/migrations/20261224100000_sync_pairing_v2.sql`. The encrypted sync
is switched off. We wrote and checked this ourselves; no outside expert has
checked it.

## 1. Why a version 2

In version 1 the new phone wrote its public key at once, and the eight digits
were a hash over that key. Whoever can change what the server answers could put
its own key in the place of the new phone's key and try keys until the eight
digits fit (about 10^8 keys; `pairing-v1.md`, section 3). Version 2 fixes the
order of the steps so that such a search has nothing to search on.

## 2. The steps

1. **Commitment.** The new phone makes an X25519 key pair for this request,
   in memory only, and writes only
   `commitment = base64url(SHA-256("lifeos.pairing.commit.v2" 0x00 account 0x00 public key text))`,
   43 characters without `=`. The server sets the end, ten minutes later.
2. **Answer.** An old phone of the account that holds the confirmed root makes
   its own key pair for this answer and writes its name and public key. Only one
   answer is accepted.
3. **Reveal.** Only after it has read an answer does the new phone write its
   public key and its SHA-256 (`digest`). The server refuses a key that does not
   fit the commitment (`LR003`); the old phone checks the same itself, against
   the commitment it read before it answered.
4. **Code.** Both phones show
   SHA-256(`lifeos.pairing.compare.v2` 0x00 account 0x00 request id 0x00 new phone's key 0x00 old phone's key),
   first four bytes as a number, modulo 10^8, written `1234 5678`.
5. **Yes.** The person compares the two codes. Only then the old phone reads
   the row again; if anything differs from what it showed, it sends nothing. It
   seals the confirmed root as in `rk1-tc1-formats.md` section 2 with the key of
   its answer and the revealed key (proof kind `pairedDevice`, generation 1,
   the request's id, digest and end). The message is `0x02`, the nonce, the 32
   closed bytes and the tag, base64url without `=` (82 characters).
6. **Use.** The new phone opens the message with the key of the answer it saw
   in step 3, never with a later one, compares the root with the account's
   claim, keeps it as pending, uses the request once, and makes it active, as
   in version 1.

Each phone keeps what it saw: the new phone the answer, the old phone the
commitment and its own key. A row that changes any of them later is refused
(`changed`). A row of version 1, or a message that starts with `0x01`, is
refused (`unclear`, `changed`); the server takes no new request and no step of
version 1 (`LR002`).

## 3. What the order gives, and what it does not

- Whoever answers in step 2 does not know the new phone's key yet, and the key
  opened in step 3 was fixed before the answer. Someone who sits between the
  phones and swaps both keys can choose its keys only before it knows the
  other side's: the eight digits then match with a chance of one in 10^8 per
  request, and every request ends after ten minutes. The test
  `test/core/sync/sync_pairing_swap_test.dart` plays such a server; it finds a
  key for two digits within its budget only when a step of this order is taken
  out.
- The code still only shows that both phones see the same two keys. It is no
  proof of who holds the old phone; someone with the sign-in can answer a
  request, and the person must compare the codes.
- An answer that blocks a request (someone with the sign-in answers first)
  costs a new request, no key.
- The other limits of `pairing-v1.md` section 3 stay: the phone name is a
  label, keys in memory cannot be promised to be wiped, the one-record proof of
  a `kept` key, `root_conflict` and the lost only phone (L2-124, next parts).
- The way back (`supabase/rollbacks/20261224100000_sync_pairing_v2.sql`) waits
  while a request of version 2 is live and removes ended ones; it is meant only
  while the encrypted sync is switched off.
