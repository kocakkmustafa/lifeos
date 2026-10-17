# App Review Notes — source-based draft, not submission proof

Verify these paths on the exact signed candidate before copying the English
notes into App Store Connect. This file does not assert that a build is uploaded,
products are attached, review is approved or the app is publicly available.
Add a tested device/OS or console state only from its actual release receipt.

```
OVERVIEW
LifeOS is an offline-first personal tracking app with five areas:
Health, Finance, Assets, Education and Life.
The four bottom tabs are Today, Areas, Insights and Me.
The app supports English and Turkish.

ACCOUNT AND STORAGE
Basic local tracking is available without creating an account.
Cloud sync requires a signed-in account and explicit opt-in. It covers supported
trackers and entries; it is not a complete backup of every area.
Records are kept on the device. Storage protection depends on the platform and
storage type; this is not a claim that every record or cloud path is encrypted.
Brain settings show storage status, including a warning when records are temporary.
See Me -> About your data and the in-app privacy information for the available paths.

IN-APP PURCHASES
New sales use one Premium subscription with monthly/yearly store products. Product IDs:
`lifeos.premium.monthly` and `lifeos.premium.yearly`.
The 17 October read-only ASC inventory shows both as Prepare for Submission;
it does not establish an approved or attached sale product. The approved historical
Plus/Pro monthly records must not replace the new-sale catalog.
Legacy Plus/Pro products are restore/migration-only and are not offered for new sale.
Open Me -> Plans / Upgrade to reach the paywall.
Prices come from the store. The paywall includes restore and policy links;
unavailable products show a retry state rather than a fabricated price.
An introductory offer, if any, depends on store availability and eligibility;
these notes promise no trial period or discount.

OPTIONAL ONLINE AI AND PROVIDERS
The current API-first source candidate keeps AI disabled: the provider registry
is empty, no provider secret is loaded and the global AI budget is unset.
Manual local entries do not require AI, an AI quota or cloud sync.
The selected gateway policy is 20 AI operations per account per UTC day, shared
by journal extraction, metrics and questions; this is source/mock preparation,
not evidence that the online service is available to a reviewer.
If separately activated and accepted, the app asks the user to review and approve
the exact text before sending it through the authenticated LifeOS gateway to
the named provider/model. Saved records, audio and photos are not automatically
attached. Usage/account/session metadata is retained for access and quota control;
raw prompts and model replies are not stored in the quota ledger. Provider
processing remains subject to its applicable terms.
The retired local model download/inference route is not initialized at normal
production startup. Existing model files and adapters are retained; they do not
establish that offline AI is available in this candidate.
Optional external data features may require the user's own provider credential.
No shared reviewer credential is supplied. Missing credentials, disabled AI and
local mocks are not evidence of successful external-service acceptance.

HEALTH
Open Areas -> Health to find the health-data connection card.
On supported platforms it requests access to Apple Health or Health Connect.
Available data depends on the device, supported data types and granted permissions.
Access can be managed in the device's health settings.
LifeOS is a wellness tracking tool, not a diagnosis or treatment service.
Permission approval and physical-device health reads must be tested separately
from simulator navigation.

REVIEW PATHS
- Complete the displayed onboarding and consent choices, then open Today.
- Use Areas to open Health, Finance, Assets, Education or Life.
- Use Me -> Plans / Upgrade for subscription products and restore.
- Use Me -> Brain Settings for the displayed AI availability and storage status.
- Keep manual entry available when AI is disabled; do not attempt reviewer API calls
  until the exact deployed candidate and live-test authorization are verified.
- Use the account and privacy controls under Me for their displayed actions.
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
