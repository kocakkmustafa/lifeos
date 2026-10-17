# App Review Notes — source-based draft, not submission proof

Verify these paths on the exact signed candidate before copying the English
notes into App Store Connect. This file does not assert that a build is uploaded,
products are attached, review is approved or the app is publicly available.
Add a tested device/OS or console state only from its actual release receipt.

```
OVERVIEW
LifeOS is an offline-first personal tracking app with English and Turkish.
Its four bottom tabs are Today, Areas, Insights and Me. Areas contains Health,
Finance, Assets, Education and Life.

MANUAL REVIEW PATH
Complete the displayed onboarding and consent choices, then open Today.
Use Areas to open a tracker and add, edit or delete a manual entry.
In tracker details, the trash/restore button opens Deleted entries. Restore
adds the same value, date and note back as one active copy; the deleted source
is kept. This differs from quick-add Undo, backup import and purchase Restore.
Manual local tracking needs no account, online AI, AI quota or cloud sync.

ACCOUNT, STORAGE AND PRIVACY
Cloud sync requires a signed-in account and explicit opt-in. It covers supported
trackers and entries, not a complete backup of every area. Updates or deletions
can replace records across devices. Backup tools show their included data.
Storage protection depends on platform and storage type. Brain Settings shows
the current status, including a warning for temporary records.
Me -> About your data and the in-app privacy information explain these choices.
Crash reporting is off until explicitly enabled; user/email fields are removed
before sending, but technical error context may remain. Sync consent is separate
from online AI approval. No blanket anonymity or no-sharing claim is made.

SUBSCRIPTIONS
Me -> Plans / Upgrade opens the paywall.
New sales use one Premium subscription with monthly/yearly store products.
Product IDs: lifeos.premium.monthly and lifeos.premium.yearly.
Legacy Plus/Pro products are restore/migration-only and are not offered for new sale.
Prices and eligible offers come from the store; these
notes promise no trial or discount. Missing products show a retry state.
Purchase Restore and policy links are available in the paywall. Product approval,
version association and real purchase/restore must be confirmed separately.

OPTIONAL ONLINE FEATURES
Online AI is unavailable in the current source configuration. Manual entry
remains available. Do not run reviewer API requests until the deployed service
and limited live acceptance have been authorized and verified.
If activated separately, each request needs approval of the exact displayed text,
any reference date, provider and model. Saved history, audio and photos are not
automatically attached. The gateway keeps usage/account/session metadata for
access and quota control, without raw prompts/replies in its quota ledger.
Provider processing follows its applicable terms. No reviewer API key is supplied.
The retired local model route is not initialized during normal production startup.
Optional external data features require the user's own provider configuration.

HEALTH
Areas -> Health contains the health-data connection card. On supported devices,
Apple Health / Health Connect reads require permission; data availability depends
on supported types and grants. Manage access in the device health settings.
LifeOS is a wellness tracking tool, not a diagnosis or treatment service.
Simulator navigation does not establish real health permissions or device reads.
```

## Submission preparation notes — do not paste as completed results

- Verify the reviewer paths and labels in English on the exact final binary.
  Do not describe a separate Health bottom tab or promise a fixed number of
  onboarding screens, taps or seconds.
- Resolve and verify support, privacy, terms and deletion destinations against
  current in-app links and store metadata. Do not substitute an old URL here.
- Confirm Premium product identities, version associations and current states
  in the console. If a reviewer asks about IAP state, report only that readback;
  do not paste an unverified "attached", "Ready to Submit" or "Waiting for Review".
- Check final privacy labels and the permission/privacy manifests against runtime
  behavior. Optional encrypted-sync code is not evidence of default activation.
  Do not certify blanket SQLCipher coverage, zero sharing or compliance here.
- Unsigned smoke compilation, provider/privacy/R2 evidence, immutable-artifact
  signing, upload, processing, submission and publication are separate gates.
  Keep each receipt tied to the corresponding source and artifact identities.

## Candidate handoff

- Copy only the fenced English block after checking it against the final signed
  candidate. Its UTF-8 size must remain <=4000 bytes, the App Review Notes limit
  ([Apple reference](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/)).
- Keep review account/contact values in the secure ASC fields, never in this file.
- The source privacy map is [source-privacy-parity.md](source-privacy-parity.md).
  The next package action packet is [release-candidate-plan.md](release-candidate-plan.md).
- The 17 October ASC readback still had the old on-device-model notes on build25;
  editing this file did not update that console draft or upload a new binary.
