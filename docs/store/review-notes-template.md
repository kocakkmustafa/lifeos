# App Review Notes Template (ASC) — kopyala/yapıştır

```
OVERVIEW
LifeOS is an offline-first personal wellness & lifestyle tracker (health,
finance, education, life, vehicle) with an optional ON-DEVICE AI assistant.

NO LOGIN REQUIRED
The entire app works without creating an account. Optional email sign-up
only enables cloud sync/backup. In-app account deletion: Settings →
Account → Delete account. Web deletion: https://lifeos-legal.vercel.app/delete-account

IN-APP PURCHASES (auto-renewable subscriptions)
New sales use one Premium subscription with monthly/yearly store products.
Legacy Plus/Pro products are restore/migration-only and are not offered for new sale.
Where to find them: Settings → Account → Plans  → paywall screen.
The paywall shows store-fetched prices, a Restore Purchases button, and
functional Terms of Use + Privacy Policy links.
If products fail to load in the sandbox, the paywall shows a Retry state
(no cached/fake prices are displayed by design).

AI AND PROVIDER FEATURES (optional)
The app remains usable without a provider credential. A user may add their own
Hugging Face, CoinGecko, or Finnhub credential; it is stored in the device's
Keychain/Keystore and sent only to the selected provider for authentication.
LifeOS does not collect provider credentials and supplies no shared reviewer key.
Provider-backed features fail closed while a key is missing, unverified, offline,
revoked, or unavailable. Account authentication and Option C recovery do not
recover or transfer a provider credential.
AI features require an OPTIONAL ~2.4 GB model download: Settings → Brain
Settings → "Download Brain AI". A confirmation dialog disclosing the size
and recommending Wi-Fi is shown first (Guideline 4.2.3(ii)).
Every other feature of the app is fully functional WITHOUT this download —
you do not need to download the model to review the app.

HEALTH — HealthKit is a primary feature (addresses 2.5.1)
HealthKit sync is now front-and-center, reachable in two taps from launch:
  1. Finish the short onboarding → you land on the Today tab.
  2. Today shows a "Connect your health data" card (Apple Health) near
     the top — tap "Connect" → grant Health access → steps/sleep/heart
     rate/workouts are pulled and shown.
  3. The same card is pinned to the TOP of the Health tab (bottom nav →
     Health), where synced steps and the live data appear after granting.
The app READS steps/heart rate/sleep/workouts from HealthKit to build the
user's daily health summaries and to auto-complete health routines — this
is core functionality, not an isolated reference. It is a wellness
tracker, NOT a medical device (no diagnosis/treatment claims; disclaimers
in-app). Health data stays encrypted on device, never used for ads or
shared with third parties (5.1.3 compliant).

ONBOARDING (addresses 2.1(a) — "could not complete onboarding")
The onboarding flow was rebuilt for this version: a single linear 7-screen
flow (no per-domain sub-flows, where the previous "option error" occurred).
Tested on iPhone 17 Pro Max / iOS 26. Tap the privacy-consent row on the
first screen to enable "Get started", then proceed through the cards.

PRIVACY
Local database is SQLCipher-encrypted (hence encryption = standard
algorithms in export compliance). Crash reporting: Sentry with
sendDefaultPii=false and a PII-stripping beforeSend hook.

TEST TIPS
- Medical disclaimer + short onboarding appear on first run; both can be
  completed in under a minute.
- Quick add (water/weight/sleep): Today screen → quick-add chips.
- Routines: Today → Today's routines; reminders use local notifications.
```

## Reviewer reply şablonu (IAP "Ready to Submit" görünmüyor derse)

```
The Premium monthly/yearly products are attached to this version
via the "In-App Purchases and Subscriptions" section of the version page
and are in "Ready to Submit"/"Waiting for Review" state. The paywall is
reachable at Settings → Account → Plans without any login. Screenshots of
the paywall (simulator, [DEVICE/OS]) are attached. Prices on the paywall
are fetched live from StoreKit; in sandbox the products can take a few
seconds to load — a Retry state is shown until StoreKit returns metadata.
```
