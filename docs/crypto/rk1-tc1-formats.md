# The formats RK1 and TC1, version 1

RK1 is the recovery code a person keeps for the encrypted sync. TC1 is the code
of one move to another phone. They look alike and never replace each other.
This paper is enough to write a reader without looking at the app; the script
`tool/crypto_formats/reference.mjs` is such a reader.

| What | Code | Examples |
|---|---|---|
| Text code, both kinds | `lib/core/crypto/human_code.dart`, `lib/core/transfer/transfer_code.dart`, `rust/crate/src/human_code` | `test/fixtures/human_code/vectors.json`, `refused_codes_v1.json` |
| What RK1 derives | `lib/core/crypto/sync_recovery_kit.dart` | `rk1_v1.json` |
| Kit text of 1.6.1 | the same file | `kit_written_by_1_6_1.json` |
| Closed root key | `lib/core/crypto/sync_recovery_protocol.dart` | both files above |
| Package opened by TC1 | `lib/core/transfer/transfer_format.dart` | `tc1_package_v1.json` |

Dart and Rust both read the text codes. Keys, the closed root key and the
package exist in Dart only; Rust holds no encryption. Their second
implementation is the script named above.

`0x00` below is one zero byte. Numbers in files are big-endian. HKDF is always
HKDF-SHA256 (RFC 5869, extract and expand), AES-GCM always has a 32-byte key,
a 12-byte nonce and a 16-byte tag.

## 1. The text code

```
RK1-000G-40R4-0M30-E209-185G-R38E-1WY9-PD5X
TC1-000G-40R4-0M30-E209-185G-R38E-1W91-BGSJ
```

| Part | Length | Content |
|---|---|---|
| Prefix | 3 | Kind (`RK` or `TC`) and version `1` |
| Data | 26 symbols | 16 random bytes, most significant bit first, then two zero bits; 5 bits per symbol |
| Check | 6 symbols | first 30 bits of SHA-256(`lifeos.human-code.v1.` + `recovery` or `transfer` + `0x00` + the 16 bytes) |

The alphabet is `0123456789ABCDEFGHJKMNPQRSTVWXYZ`. Written in 8 groups of 4,
43 characters in all. The bytes come from the secure generator of the system
and are never chosen by a person.

**Reading.** Spaces and `" ' ( ) [ ] < > . , ; :` are cut at both ends. Then
`a` to `z`, `ı` and `ſ` as capital letters, `O` as `0`, `I` and `L` as `1`; no other
letter is changed. Dropped anywhere: every Unicode
space and line end, `-`, U+2010 to U+2015, U+2212, U+FE58, U+FE63, U+FF0D,
U+200B to U+200D, U+2060 and U+FEFF. Nothing else is dropped; a soft hyphen
(U+00AD) or a direction mark (U+200F), for example, makes the code wrong. Then exactly the prefix
and 32 symbols must be left, the two filling bits must be zero and the check
must fit. A code is not searched inside other text.

**The check finds typing errors, it is no protection.** About one wrong code in
a thousand million passes it; the encryption then refuses it. A wrong code locks
nothing and deletes nothing.

## 2. What RK1 opens

The 16 bytes enter HKDF as they are. Salt:
`lifeos.option-c.v1` `0x00` account `0x00` generation (decimal text).
Each result has 32 bytes:

| Result | Info |
|---|---|
| wrapping key | `lifeos.option-c.rk1.wrap.v1` |
| locator | `lifeos.option-c.rk1.locator.v1` |
| confirmation | `lifeos.option-c.rk1.confirmation.v1` |
| rotation proof | `lifeos.option-c.rk1.rotation-proof.v1` |

The server keeps only the rotation verifier: base64url without `=` of
SHA-256(`lifeos.option-c.rotation-verifier.v1` `0x00` rotation proof), 43
characters, stored beside the wrapper of that generation.

The root key (32 bytes) is closed with AES-256-GCM and a random nonce. The key
is HKDF of the wrapping key with

- salt `lifeos.option-c.protocol.v1` `0x00` account `0x00` generation,
- info `root-wrap` `0x00` session `0x00` digest of the receiver's public key.

The additional data is this JSON, in this order, without spaces:
`protocol` (`lifeos.option-c.local.v1`), `accountBinding`, `sourceDeviceId`,
`recipientDeviceId`, `generation`, `keyVersion`, `sessionId`,
`recipientPublicKeyDigest`, `expiresAt`, `proofKind` (`offlineKit`).
`generation` and `keyVersion` are JSON numbers. `expiresAt` is UTC with exactly
three digits after the second, `2100-01-01T00:00:00.000Z`, or six if it has
microseconds; the caller should give whole milliseconds. The caller passes the values it expects; the ones that came
with the data are only compared with them. An identifier with a zero byte is refused
when closing and when opening, because that byte separates the parts.

**End of a wrapper.** From `expiresAt` on it is refused, for closing and for
opening, even with the right code. For a pairing of two phones that is a few
minutes. For a code that a person keeps, the writer must set
`9999-12-31T23:59:59.000Z`; any nearer date makes the kept code useless one day.
Such a code is ended by removing its wrapper, never by the date: the date
is a rule our app keeps, a foreign reader with code and wrapper can ignore it. The writer also has
to store the other values of the additional data readable beside the wrapper: a
new phone cannot know them. Account and generation it must take from the sign-in
and the server, not from the stored wrapper.

**The stored wrapper** (`wrapper_b64` of `sync_recovery_wrappers`,
`wrapper_version` 1) is base64url without `=` of this JSON, keys in this order,
no spaces: `v` (`1`), `sourceDeviceId`, `recipientDeviceId` (`any-device` for a
kept code), `sessionId`, `recipientPublicKeyDigest` (`none` for a kept code),
`expiresAt`, `nonce` (12 bytes), `cipherText` (32 bytes), `mac` (16 bytes), the
last three as base64url without `=`. `proofKind` is always `offlineKit`.
Beside it the row holds `generation`, `key_version` (the root it closes),
`locator_b64` (the locator of this generation, base64url without `=`) and
`rotation_verifier_b64`.

A code of sixteen equal bytes is refused here: only a broken generator makes one.

### The kit text of 1.6.1

1.6.1 knows neither RK1 nor TC1. It contains an older spelling with 32 bytes:

`lifeos-rk` `.` `v1` `.` base64url(32 bytes) `.` base64url(SHA-256(`lifeos.option-c.recovery-kit.v1` `0x00` bytes))

without `=`. Refused are 32 equal bytes and 32 bytes that are all printable
ASCII (0x20 to 0x7E). It uses the same salt and the infos `lifeos.option-c.wrap.v1`,
`.locator.v1`, `.confirmation.v1` and `.rotation-proof.v1`, without `rk1`. It stays readable. Because
the infos differ, a kit and a code never derive the same keys.

## 3. The package that TC1 opens

| Part | Length | Content |
|---|---|---|
| Mark | 4 | `LXT1` |
| Header length | 4 | 1 to 65536 |
| Header | as named | JSON, below; readable without the code |
| Chunk, repeated | 4 + n | length n (16 to 65552), then the encrypted bytes and the 16-byte tag |

**Header**, exactly these keys in this order without spaces: `app` (`lifeos`),
`appVersion`, `createdAt`, `dbSchema` (1 or more), `fmt` (`1`), `salt` (16
random bytes, base64 with `=`). Any other spelling is refused.

**Keys**, both HKDF of the 16 code bytes with the salt of the header:

| Result | Length | Info |
|---|---|---|
| key | 32 | `lifeos.transfer.v1.enc` |
| nonce prefix | 4 | `lifeos.transfer.v1.nonce` |

**Chunk number i**, counted from 0: nonce = prefix + i (8 bytes); additional
data = SHA-256(header) + i (8 bytes) + one byte, 0x01 for the last chunk,
otherwise 0x00.

- Chunk 0 is the list: `{"files":[{"name":…,"sha256":…,"size":…}]}`, spelled
  exactly so, keys in this order, no spaces. `sha256` is 64 small hex digits,
  `size` a number. At most 65536 bytes, 1 to 256 files, at most 16 GiB each. A name has at most 128
  characters out of `A-Z a-z 0-9 . _ -`, starts with a letter or digit, has no
  `..`, and is unique without regard to capitals.
- The later chunks are all files one after another. The writer cuts every 65536
  bytes; only the last one is shorter, none is empty. The reader also
  takes a shorter or an empty chunk in the middle, if it was sealed with the
  right code; it checks sizes and hashes of the files. If all files are empty there is
  only chunk 0.

Code and salt are new for every package. That is a duty of the writer: the same
pair used twice would repeat nonces.

**What a restore accepts.** The container above takes any safe name. The restore
takes only these files and refuses the package as damaged otherwise:

| Name | |
|---|---|
| `lifeos_encrypted.sqlite` | required, the main database |
| `keys.json` | required, kept in memory only |
| `brain.sqlite` | optional |
| any other name ending in `.hive` | optional |

`keys.json` is one JSON object of texts: `lifeos_db_active_key_id` (1 to 32
letters or digits), `lifeos_db_key_` + that id (16 to 128 characters out of
`A-Z a-z 0-9 _ - =`), `lifeos_hive_encryption_key` (32 bytes, base64url with its
`=`), and
possibly further `lifeos_db_key_…`. Any other key is refused.

**Refusals.** Nothing is left behind in any of them.

| Case | Answer |
|---|---|
| Not our file, or empty | `notAPackage` |
| Header damaged or with an unknown field | `malformedHeader` |
| `fmt` or `dbSchema` newer than the app | `newerFormat` |
| Wrong code or changed byte (cannot be told apart) | `wrongCodeOrCorrupted` |
| Cut file; bytes after the end | `truncated`; `trailingData` |
| List or content does not fit | `manifestInvalid`; `entryMismatch` |

A cut or a changed byte in the mark, the header or one of the length fields may
get another name of this table. It is always a refusal.

## 4. Later versions

1. Version 1 never changes. Another length, alphabet, key derivation or cipher
   is a new version with new infos. The same holds for a new kind of file in the
   package and a new key in `keys.json`: they raise `fmt`, otherwise an older app
   says "damaged, copy it again", and copying never helps.
2. A later version of a code has the prefix `RK2` to `RK9` or `TC2` to `TC9`,
   at least 16 symbols of the same alphabet, and any length. **It must use its own
   check domain** (`lifeos.human-code.v2.…`). With the old domain the same bytes
   would look like a mistyped version 1 and get the wrong answer (rule 5).
3. A later version of the package keeps `LXT1`, the header length (at most 65536)
   and a JSON header with `app` and `fmt`. It raises `fmt`, a whole number, and
   may then change everything else.
4. An older app opens nothing of it and answers "update the app". For a TC code
   and for the package this is built in. For an RK code the screen that asks
   for it has to use `HumanCode.looksNewer`.
5. If only the version digit is mistyped and the rest is a right code of
   version 1, the answer is "that does not look like a transfer code", not
   "update". A known limit: a mistyped version digit together with a second error
   does say "update"; the two cannot be told apart.
6. The header can be read and changed by anyone until the code is checked. A
   changed `fmt` can therefore cause the wrong message, never an opened file.
7. A newer app keeps reading version 1 for as long as a package or a recovery
   code of version 1 can exist.

## 5. Keeping the codes safe

### RK1, the recovery code

It is the only way to the synced data when no phone of the person is left.

- **Where:** on paper, in a place other than the phone; or in a password manager
  that also opens without this phone. Two places are better than one.
- **Not:** a screenshot, a photo, a chat or mail, a note on the same phone, or
  together with the sign-in password. Nobody of ours ever asks for the code.
- **Lost, and a phone still opens the data:** make a new code there, after a fresh
  sign-in. Nothing is lost.
- **Lost, and no phone is left:** nobody can open the synced data, we neither.
  The app says so before the code is made, not only afterwards.
- **Seen by somebody:** make a new code at once and change the password of the
  account. The old code can still work for at least a week, but only together
  with access to the account or to a copy of the stored wrapper. A copy that
  somebody already took cannot be taken back.

A new code by itself does not end the old one. The server keeps the earlier
wrapper for at least seven days on purpose: a stolen sign-in must not be able to
take the recovery away from its owner. Nothing removes it by itself afterwards.
**Duties of L2-124:** remove the old wrapper after that time; when a code was
seen, close later data with a new root key, because somebody who opened the old
wrapper could otherwise read later data too; encrypt again what must stay
protected; set the end date of section 2. No text may promise more than this.

**Duties of the screen, L2-125:** it hides the code when the app goes to the
background, never copies it by itself, never writes it into a log or a crash report, lets
the person enter it once more before the sync starts, and shows
`HumanCode.looksNewer` as "update the app". The words stand ready in
`lib/l10n` under `rk1Title`, `rk1Why`, `rk1Keep`, `rk1Avoid`, `rk1Lost`,
`rk1Seen`, `rk1Confirm`, `rk1Invalid` and `rk1Newer`. No screen shows them yet.
For an account without a password (sign-in with Apple or Google) it names that
sign-in instead. The screen also says that opening the data on a new phone needs
the sign-in.

### TC1, the transfer code

It opens one file and nothing else, and every file has its own. The app shows it
once and keeps it nowhere. The screen says (`xferExportCodeNote`): write it down
or keep it safe, the file cannot be opened without it, the app does not keep it,
do not send it together with the file. If it is lost, make a new file on the old
phone. If somebody has both the code and the file, they can read everything in it;
there is no way to end a file that was given away. After the move the file and
the code are best deleted.

## 6. What we chose, and why

We compared the design with published standards ourselves. No outside expert
has checked it.

| Choice | Compared with | Reason |
|---|---|---|
| 16 random bytes | age file format: a file key has 16 bytes from a secure generator | 128 bits cannot be tried out. Longer codes cost typing errors and add nothing in practice |
| No stretching to 32 bytes before HKDF | RFC 5869 takes input of any length; age derives its payload key from 16 bytes in one step | An extra step adds no strength. An AES-256 key derived this way is as strong as 128 bits, not 256 |
| No slow password function | Those exist for secrets people choose | The code is random; slowing down would only cost waiting |
| Salt | RFC 5869, 3.1 | TC1: random per package. RK1: account and generation, so that equal codes of two accounts derive different keys |
| Own info for every purpose | RFC 5869, 3.2 | RK1, TC1 and the older kit can never open each other's data |
| Chunks of 64 KiB with counter and last mark | age; the STREAM construction (Hoang, Reyhanitabar, Rogaway, Vizár, 2015) | Finds a cut, a swap and a repetition without holding the file in memory. The last mark is in the additional data, not in the nonce as in STREAM; each number is sealed once, so both bind it |
| Counter as nonce | NIST SP 800-38D, 8.2.1 | No repetition within a package |
| Crockford's alphabet, own check | Crockford Base32 | His check is a single symbol out of 37. Six symbols of a hash find more and tell RK1 and TC1 apart |

Checked against known results: HKDF with the three SHA-256 cases of RFC 5869,
AES-256-GCM with case 16 of its original paper (`standards.json`), and every
example with the second implementation, which uses OpenSSL.

Run once and not kept here: the public Wycheproof cases for AES-256-GCM with our
lengths (66) and for HKDF-SHA256 (86), right and wrong ones. The Dart package
answered all of them as expected.

**What is not sure, or not covered**

- AES-GCM does not bind the key: someone who knows two keys can build one
  ciphertext that opens under both. With random codes we see no use for it, but
  a later format should not rely on "it opened, so it is the only key".
- The app cannot promise that a code is wiped from memory: Dart copies and
  frees memory on its own.
- The Dart comparison of codes is written without an early end, but not
  measured. It guards only the typing check.
- The package shows its size, date, app version and database version to anyone.
- An RK1 code opens the data for whoever holds it. An old code
  becomes useless when its wrapper is removed on the server, not by this format.
