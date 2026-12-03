# `manifestSha256` in the independent review receipt

This document defines one field of the receipt that `scripts/build_store.sh`
consumes as `PROVIDER_INDEPENDENT_R2_RECEIPT`. It adds no behavior: the gate
and `tool/provider_release_receipt_check.py` are unchanged.

## What the checker enforces today

The independent review receipt must contain exactly four fields:

```json
{
  "verdict": "ACCEPTED_PROVIDER_BYOK_LOCAL_R2",
  "commit": "<40 hex: candidate commit>",
  "tree": "<40 hex: tree of that commit>",
  "manifestSha256": "<64 hex>"
}
```

`tool/provider_release_receipt_check.py` requires `manifestSha256` to be 64
lowercase hex characters. It does not recompute it. The definition below is
therefore a contract between the author of the unsigned packages and the
independent reviewer, not something the checker verifies yet.

## Definition

`manifestSha256` is the SHA-256 of `manifest.txt`, the checksum list of the two
UNSIGNED packages handed to `build_store.sh` as `UNSIGNED_ANDROID_ARTIFACT`
and `UNSIGNED_IOS_ARTIFACT`.

- `manifest.txt` has exactly one line per package, in this form:
  `<sha256><two spaces><file name>` (the `shasum -a 256` output format).
- File names are the base names, without a directory.
- Lines are sorted by file name in the C locale.
- No header, comment or blank line. The file ends with a single newline.
- Signed outputs are not part of the manifest. The gate binds the unsigned
  bytes; the link from the signed outputs to the unsigned bytes belongs in the
  separate receipt written after signing (`RECEIPT.txt`), not in the provider
  receipts that the gate consumes.

## How to compute it

Run in the directory that holds the two unsigned packages:

```sh
shasum -a 256 lifeos-<version>-<build>-unsigned.aab lifeos-<version>-<build>-unsigned.ipa > manifest.txt
shasum -a 256 manifest.txt | awk '{print $1}'
```

The printed value is `manifestSha256`.

`shasum` does not sort. List the file names on the command line in C-locale
order by file name. With the example names above, `…-unsigned.aab` comes
before `…-unsigned.ipa`; if real names differ in a way that changes that
order, reorder the arguments.

The independent reviewer recomputes it from the packages themselves and
compares it with the value the author supplies. They must not copy the value.

## Cross-checks for the reviewer

1. Each `manifest.txt` hash equals the `outer/<file name>` row of the binary
   scan inventory and the entry under `artifacts` in the binary scan receipt
   whose key is the path given as `UNSIGNED_ANDROID_ARTIFACT` or
   `UNSIGNED_IOS_ARTIFACT` (the gate forwards it to the checker as `--artifact`).
2. `commit` and `tree` equal the frozen release candidate
   (`git rev-parse HEAD`, `git rev-parse HEAD^{tree}`), and equal the values
   passed to the gate as `EXPECTED_CANDIDATE_COMMIT` and
   `EXPECTED_CANDIDATE_TREE`.
3. The receipt contains no other field and no secret material.

## Out of scope

Having the checker recompute `manifestSha256` (for example through a
`--manifest` argument) is a possible follow-up. It needs its own change and a
full test run, and it is not part of this document.
