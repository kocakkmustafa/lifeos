# Fixed examples of the formats RK1 and TC1

**Test keys only.** Every code and key here was made for these files. None of
them ever protected anything, and none may be used outside the tests.

| File | Written by |
|---|---|
| `kit_written_by_1_6_1.json` | the unchanged source of tag `v1.6.1-30` |
| `tc1_package_v1.json` | `TransferFormat.write` of this repository when the example was made |
| `rk1_v1.json` | `tool/crypto_formats/reference.mjs`, not by the app |
| `refused_codes_v1.json` | by hand; read by Dart and Rust |
| `standards.json` | RFC 5869 and the paper on GCM |

1.6.1 has no RK1 and no TC1, so there is no such example from it.

`tc1_package_v1.json` proves the container only. It has no database and no real
`keys.json`, so a whole restore would refuse it; that way is tested in
`test/core/transfer/transfer_restore_service_test.dart`.

Rules:

1. An example is never changed or made anew to turn a test green. If one no
   longer opens, the code is wrong.
2. A new format gets new files beside these; the old ones stay.
3. Never a code, key or file of a real person, also not shortened. New keys are
   plain patterns (`00 01 02 …`) or come from a generator run for the example,
   and `_comment` starts with `TEST KEYS ONLY`.
4. Check with `node tool/crypto_formats/reference.mjs` and
   `flutter test test/core/crypto/crypto_formats_test.dart`.

The examples hold only the SHA-256 of a derived wrapping key. The published GCM
case uses the letters of its paper: K, IV, A (additional data), P, C, T.

The formats are described in `docs/crypto/rk1-tc1-formats.md`.
