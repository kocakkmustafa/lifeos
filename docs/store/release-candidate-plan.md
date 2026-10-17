# Next LifeOS package actions — prepared, not authorized or executed

The canonical checkout is `ventures/lifeos/app`, branch `develop`. Keep one
checkout; do not copy/archive the full source into another repo or worktree.
The task-7 command packet targets b90029ac and includes a full-source staging
copy; it must not be executed as the current plan. Freeze the candidate only
after all approved source changes are committed. Record `git rev-parse HEAD`,
`HEAD^{tree}`, clean status, dependency hashes, public build configuration and
actual toolchain. Any later source/config/payload change invalidates affected
binary and privacy evidence.

| ID | Proposed action | Prerequisite | Test / receipt | Closure |
| --- | --- | --- | --- | --- |
| PK0 | Seal source and local checks | Clean final commit; Flutter 3.47.5; fixed locks | analyzer, affected tests and final required full-suite/architecture/honesty results tied to SHA | Exact source and check scope recorded; no old run relabelled |
| PK1 | Read current ASC/Play version collisions | Existing authorized accounts; separate read-only coordinator action | ASC app 6771527233 and actual Play track readback | Select approved version/build. 1.6.1 build29 is only a proposal; local pubspec is still 1.6.1+27, last visible ASC was build25 |
| PK2 | Prepare unsigned Android and iOS release inputs locally | Explicit fresh action-time build packet; shared native mutex; measured disk; cached dependencies | Exact current-source unsigned artifact hashes, resolved config, ELF/16KiB and privacy/permission inventory | Both unsigned payloads identified. A debug simulator app or APK compilation alone is insufficient |
| PK3 | Collect historical-provider and candidate evidence | Separate owner authorization for any credential revocation; no automatic key creation | Existing rotation, binary scan, privacy and independent-R2 receipts | `scripts/build_store.sh` accepts only hash-bound real evidence for exact candidate/tree and both artifacts; expected stop before signing |
| PK4 | Sign sealed inputs with existing identities | Explicit separate signing scope; valid existing Android upload identity and iOS distribution app/widget profiles | Final IPA/AAB SHA256, versions, identifiers, certificates/profiles/effective entitlements, payload correspondence | No rebuild of the reviewed payload inside signing; no new identity or provisioning access |
| PK5 | Verify exact final package with real accounts/devices | Isolated test identity and non-destructive data; approved limited live AI window; sandbox IAP | EN/TR normal production startup; account/sync/tenant; purchase/restore; health/audio permissions and privacy parity | Real service/device results, distinct from synthetic/native fixtures |
| PK6 | Upload, submit, then publish as separate actions | First three portfolio acceptance groups complete; final user gate and fresh upload/CI/paid scope | Current store processing, selected build/products/reviewer notes and publication readbacks | No upload or readiness claim follows from these local files |

## Scope required before PK2

Prepare one named build packet containing the frozen commit/tree, identities,
version/build chosen after PK1, exact public defines (no secrets), immutable output
paths, dependency/network policy, measured free space and rollback for generated
local files. Use the existing `machine-runtime.lock` lease; run only one heavy
native task at a time, with limited jobs. Do not create/erase simulators or change
user devices. Do not load `.env`, signing passwords or provider keys into logs.

The proposed first packet is local unsigned preparation only: one Android
candidate AAB payload and one iOS release payload, sequential; $0 provider calls,
$0 paid CI, no deploy, store upload, credential or new access. Source/build time
and temporary disk use are the local cost; quote measured capacity and stop before
any uncached network dependency or unexpected signer access. The existing smoke
script is compilation only and requires enforced lock resolution plus normal
Flutter plugin filtering; do not copy an old `--no-pub` command blindly. A new
candidate AAB preparation action needs its own reviewed command packet; this plan
and `build_store.sh prepare-unsigned` do not start it.

## Scope required before PK3–PK6

The current evidence gate covers historical Hugging Face, CoinGecko and Finnhub
credentials. Retired local AI does not waive that gate. Do not revoke/create keys
or issue placeholder rotation references without the owner's exact authorization.
The server-only Anthropic path needs its own real deployment/provider/privacy
acceptance and does not become accepted merely because legacy BYOK receipts pass.

Migration/deploy/secret/activation and the proposed $0.50 bounded real AI run are
separate pending decisions. Actual live schema delta is unknown until legitimate
access is repaired and a narrow additional read is approved. Do not guess missing
migrations, enable the empty provider registry, change the NULL budget, reuse a
historical paid-CI approval or route a provider key through the mobile build.

## Package evidence currently available

The cb607c4 Restore QA artifact is `com.mustafakaankocak.lifeos.restoreqa20261017t11`,
1.6.1/29, ad-hoc simulator, with synthetic UI and mocked secure storage. Its proof
remains valid for that fixture and source only. It is not a current signed
production candidate, normal secure-store/account/IAP acceptance or IPA/AAB.
Privacy-copy changes after that commit require a new identified final candidate;
no new native build is implied by the documentation update.

Use [source-privacy-parity.md](source-privacy-parity.md),
[review-notes-template.md](review-notes-template.md) and the existing
[submission checklist](submission-checklist-2026-06.md). The task evidence root
records the exact post-commit packet and pending gates; it does not grant execution.
