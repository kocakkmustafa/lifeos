# App Review Notes — source-based draft, not submission proof

Verify these paths on the exact signed candidate before copying the English
notes into App Store Connect. This file does not assert that a build is uploaded,
products are attached, review is approved or the app is publicly available.
Add a tested device/OS or console state only from its actual release receipt.

```
OVERVIEW
LifeOS is an offline-first personal tracking app in 14 languages (English,
Turkish, Spanish (Latin America), Portuguese (Brazil), German, French,
Japanese, Arabic, Italian, Korean, Indonesian, Polish, Hindi, Simplified
Chinese); it follows the device language. Bottom tabs: Today, Areas, Insights,
Me. Areas contains Health, Finance, Assets, Education and Life.

MANUAL REVIEW PATH
Complete onboarding and the consent choices, then open Today. In Areas, open a
tracker and add, edit or delete an entry. Manual tracking needs no account,
online AI or cloud sync. Finance records stay on the device and are never synced.

ACCOUNT DELETION
Me -> ACCOUNT ACTIONS -> "Permanently delete my account". The app first asks
the server to delete the online account and synced records; only after that
succeeds does it clear this account's data on the device and sign out. If
online deletion cannot be confirmed, nothing local is removed and a separate
warning offers a retry. On a shared device, other accounts' and guest data are
kept. Web request: https://yulalab.com/delete-account/lifeos

ACCOUNT, STORAGE AND PRIVACY
An email account is optional (Me -> Sign in / Sign up); it is used for
purchases, account deletion and, if enabled, online AI. Cloud sync is not
offered in this build. Crash reporting is off until enabled in Me -> Privacy;
user/email fields are removed before sending. Me -> About your data explains
these choices. No blanket anonymity or no-sharing claim is made.

SUBSCRIPTIONS
Me -> Plans / Upgrade opens the paywall.
New sales use one Premium subscription with one monthly store product.
Product ID: lifeos.premium.monthly.
Yearly and legacy Plus/Pro products are restore/migration-only and are not offered for new sale.
Prices come from the store. Restore and policy links are in the paywall.

ONLINE AI
[VARIANT A - AI OFF] Online AI is not active for this review: its entry
points (journal analysis, Z-Report, Ask the brain) and the AI rows of the
paywall are hidden. Manual entry is unaffected.
[VARIANT B - AI ON] AI text features (journal analysis, Z-Report, Ask the
brain) appear for signed-in users and use the company's Claude API
(Anthropic, Claude Haiku) through the LifeOS server. After an account is created there is a 1-day trial with up to
20 AI requests; after that, AI is for Premium subscribers only, up to 20
requests per day. A Sandbox Premium purchase (App Review/TestFlight) counts as
a subscription. Every request first shows the exact text, the provider
(Anthropic, PBC, USA), model, purpose, processing in the United States or other countries and privacy policy link
("Share this text with AI?"), and nothing is sent without the explicit
"I consent, send" action.
Saved history, audio and photos are never attached automatically, and every AI
result is reviewed before anything is saved. Manual entry is unlimited.

HEALTH
Areas -> Health has the health-data card. Apple Health / Health Connect reads
need permission and depend on the granted types. LifeOS is a wellness tracker,
not a diagnosis or treatment service.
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
- 22 October rewrite (source `90a923a7`): 14 languages, account-only deletion,
  and the online AI rule (1-day / 20-request trial after account creation, then
  Premium only, 20 per day). Paste **exactly one** ONLINE AI variant: A while the
  gateway policy is off, B only after lifeos-14 activation has been accepted.
  Remove the bracketed variant labels before pasting.
- **AI visibility (owner rule 2026-10-23, implemented):** the app asks the
  gateway for metadata only (signed-in GET, no user text). AI entry points,
  the paywall AI rows and the onboarding AI promise appear only when the server
  reports a configured provider. Until the Anthropic key is stored as the Edge
  secret and the policy is enabled, use VARIANT A. Afterwards AI appears without
  a new build; then use VARIANT B. Signed-out users never see AI.
- **Crash-reporting precondition:** the in-app switch gates Dart-side Sentry
  events, but native crash handling is not disabled. If the release build sets
  `SENTRY_DSN`, verify on the signed build that no native crash or hang report
  is sent while the switch is off. Fix it, or adjust the privacy copy, before
  pasting "Crash reporting is off until enabled".
- **Sync:** at `90a923a7` no UI calls `SyncService.setEnabled`, so sync cannot be
  turned on. If a sync toggle ships before submission, restore the opt-in sync
  sentence and the Device ID and user-content rows of the data map.
