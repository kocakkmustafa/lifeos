# Android upload signing and signed build plan — draft, 22 October 2026

Source-based plan for REL-01 / lifeos-16. Nothing here creates a key, reads a
password, uploads a build or changes a console. Keys, passwords and
`android/key.properties` stay outside the repository (`.gitignore` already
excludes `key.properties`, `*.jks`, `*.keystore`).

## Current facts (from source and earlier receipts)

| Item | Value | Evidence |
|---|---|---|
| applicationId | `com.mustafakaankocak.lifeos` | `android/app/build.gradle.kts:93` |
| min / target SDK | 26 / 37 | `android/app/build.gradle.kts:96-97` |
| Version in source | `1.6.1+27` | `pubspec.yaml:19` |
| Last Android artifact | AAB 1.6.1(27), **unsigned**, from old source `2b5479c3` | workspace `lifecycle-audit-2026-10-19/release-operations.md:14` |
| Release signing guard | Release build fails without a complete `android/key.properties` and an existing store file; never falls back to debug signing | `android/app/build.gradle.kts:18-34, 114-116` |
| Store signing script | `scripts/build_store.sh sign` refuses unless the provider rotation, binary scan, privacy parity and independent R2 receipts plus the candidate commit/tree are supplied | `scripts/build_store.sh:4-63` |
| Play App Signing / upload certificate | **UNKNOWN**: not read back | REL-01 |

## Owner inputs required (cannot be produced by an agent)

1. **Upload identity.** Confirm in Play Console → *Test and release → App
   integrity → App signing* whether Play App Signing is enabled and copy only the
   **upload certificate SHA-256 fingerprint** (public value).
2. **Existing upload keystore.** Locate the keystore that matches that
   fingerprint. If it is lost, request an upload key reset in the same Play
   Console page; do not generate a replacement key without that request.
3. **Local secret placement.** Create `android/key.properties` locally (never
   committed) with `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Keep
   the keystore outside the repo or under an ignored path.
4. **Build number.** Read the highest used version code in Play (all tracks)
   and the highest build in ASC for 1.6.1. 27 is already used by the old
   artifacts, so the new candidate needs a version code of at least 28.

## Signed build sequence (after the inputs above)

1. Freeze the candidate: exact `develop` SHA with a clean tree, and its own
   full-suite + analyzer receipt (as for `90e6e76b`).
2. Bump `pubspec.yaml` to `1.6.1+28` (or `1.6.2+28`) in a dedicated commit.
3. `flutter pub get --enforce-lockfile`.
4. Produce the receipts `scripts/build_store.sh` requires: provider rotation,
   binary secret scan (`tool/provider_binary_secret_check.sh`), privacy parity,
   independent R2.
5. `python3 -I tool/build_settings.py write --channel store --out build/settings.json`,
   then `flutter build appbundle --release --dart-define-from-file=build/settings.json`.
   Any other setting stops the build (`tool/policy/build_settings.json`).
6. Verify:
   - `jarsigner -verify -verbose -certs build/app/outputs/bundle/release/app-release.aab`
     → `jar verified` and the certificate SHA-256 equals the Play upload
     fingerprint from step 1 of the owner inputs;
   - `bundletool dump manifest` → applicationId, versionCode 28, permissions
     equal to the data map in `data-safety-matrix.md`;
   - SHA-256 and size recorded in a receipt next to the source SHA.
7. Upload only after explicit owner approval to an internal or closed testing
   track. The closed test's 12 testers × 14 days requirement (lifeos-add-01)
   still gates production on a personal developer account.

## Not covered

- iOS signing. The signed IPA 1.6.1(27) belongs to old source `2b5479c3`; a
  new IPA needs the same freeze plus the Xcode archive and export flow.
- Physical device install/upgrade acceptance (lifeos-17).
