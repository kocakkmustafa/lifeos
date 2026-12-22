# LifeOS — Store submission verification checklist

Updated for the current source candidate. The historical filename is retained.
This is a verification checklist, not evidence of upload, approval or publication.
Do not copy old console answers, build numbers or product states into a new release.

Store claim texts for 2.0, with the screen and limit behind each one, and the
open 18+ store declaration: [claims-draft-2.0.md](claims-draft-2.0.md).

## 1. Seal the candidate and its evidence

- [ ] Record the exact clean candidate commit/tree, Flutter 3.47.5 executable,
  dependency locks, build configuration and unsigned artifact hashes.
- [ ] Complete analyze, the full test suite, architecture and honesty gates.
  Record a fresh normal-user device run; old binaries and E2E/auth-bypass runs
  do not establish current release behavior.
- [ ] Check English and Turkish UI, onboarding, errors, native permissions and
  store-language parity. The app supports EN/TR, not ten languages.
- [ ] Capture store screenshots from the final identified binary in English.
  Preserve the four tabs (Today, Areas, Insights, Me) and five areas
  (Health, Finance, Assets, Education, Life); Health is not a bottom tab.

## 2. Unsigned preparation is not signing

- [ ] For compilation smoke, explicitly supply an absolute
  `LIFEOS_FLUTTER_BIN` pointing to Flutter 3.47.5:
  `LIFEOS_FLUTTER_BIN=/absolute/sdk/bin/flutter bash scripts/release_build_smoke.sh`.
  Add `BUILD_IOS=1` for iOS. This command forces unsigned preparation even if
  Android signing keys are present, and uses `--no-codesign` for iOS.
- [ ] Treat APK/iOS compilation smoke as compilation only. For the actual Android
  candidate, verify the AAB's native ELF 16 KiB alignment and the final installable
  package's alignment separately; do not substitute a prior artifact's report.
- [ ] Before signing, supply the hash-bound provider-rotation, binary-scan,
  privacy-parity and independent-R2 receipts required by
  `scripts/build_store.sh`. Bind them to the candidate commit/tree and exact
  unsigned Android/iOS artifacts. Never fabricate missing provider evidence.
- [ ] A successful evidence check still exits 3 without building or signing.
  Use a separately authorized workflow that signs the sealed inputs and verifies
  the resulting package's identity and contents. If packaging changes any reviewed
  payload, invalidate the affected evidence and repeat the checks.
- [ ] Verify the real Android upload-key identity and iOS distribution identity
  and app/widget profiles. Debug, stub-signed and unsigned artifacts are not
  store-ready. Do not embed provider credentials or E2E flags.
- [ ] Record upload, processing, submission, review and public availability as
  separate states with their own readbacks; none follows from a local green test.

## 3. App Store Connect — account-holder verification

- [ ] Read the actual version/build and product states in the selected app.
  New sales are Premium monthly/yearly only. Legacy Plus/Pro are restore-only;
  do not attach or re-enable them for new sales from an old checklist.
- [ ] Confirm the current Premium products and any required version association
  in the console. Check live store-fetched prices, restore, unavailable-product
  retry and links. Do not invent a trial, price, entitlement or approval state.
- [ ] Verify current age-rating, export-compliance, trader/territory and other
  account declarations with the account holder using the final package and
  current console requirements. This checklist supplies no legal acceptance,
  territory decision or prefilled compliance answer.
- [ ] Reconcile the final binary, privacy manifest, nutrition labels, in-app
  privacy text and support/privacy/deletion URLs. Confirm URL content as well as
  status codes. Do not claim all storage or optional cloud sync is encrypted
  by default; protection depends on the platform, storage and enabled path.
- [ ] Adapt `review-notes-template.md` only after verifying each described path
  on the final candidate. Record real device/OS observations separately.

## 4. Google Play — account-holder verification

- [ ] Verify current track/access status, testing eligibility and required
  console declarations. Record actual evidence; do not assume a production gate
  has elapsed or that an old tester count is current.
- [ ] List only permissions and Health Connect data types present in the final
  merged manifest and working feature paths. Check grant, denial and revocation
  on a supported device; emulator success is not physical-device proof.
- [ ] Reconcile Data safety, health-app declarations, content rating, account
  deletion and EN/TR metadata with the final runtime and approved legal text.
  Do not treat the older data-safety matrix as an automatically current answer.
- [ ] Keep wellness/non-diagnostic wording consistent across supported locales.
  The checklist does not certify medical, privacy or store-policy compliance.

## 5. Local checks versus live readback

- [ ] Run `bash tool/store_metadata_check.sh --local-files-only` for local
  consistency. Its result is not current App Store or Play evidence.
- [ ] Supply fresh sealed store readbacks before claiming live metadata parity.
  Do not replace historical `tool/store_claims.json` facts with desired states.
- [ ] Archive exact source/build/check/readback receipts and list unresolved
  manual/account/legal/device gates explicitly before any publication claim.
