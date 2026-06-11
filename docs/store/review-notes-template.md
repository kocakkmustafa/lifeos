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
Two subscriptions: LifeOS Plus and LifeOS Pro (monthly).
Where to find them: Settings → Account → Plans  → paywall screen.
The paywall shows store-fetched prices, a Restore Purchases button, and
functional Terms of Use + Privacy Policy links.
If products fail to load in the sandbox, the paywall shows a Retry state
(no cached/fake prices are displayed by design).

AI FEATURES (optional, on-device only)
All AI runs on device (Gemma via MediaPipe). NO user data is sent to any
third-party AI service — the cloud path is compile-time disabled.
AI features require an OPTIONAL ~2.4 GB model download: Settings → Brain
Settings → "Download Brain AI". A confirmation dialog disclosing the size
and recommending Wi-Fi is shown first (Guideline 4.2.3(ii)).
Every other feature of the app is fully functional WITHOUT this download —
you do not need to download the model to review the app.

HEALTH
The app READS steps/heart rate/sleep/workouts from HealthKit with user
permission to display summaries; it is a wellness tracker, NOT a medical
device (no diagnosis/treatment claims; disclaimers shown in-app). Health
data stays encrypted on device; it is never used for ads or shared with
third parties (5.1.3 compliant).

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
The subscriptions (LifeOS Plus, LifeOS Pro) are attached to this version
via the "In-App Purchases and Subscriptions" section of the version page
and are in "Ready to Submit"/"Waiting for Review" state. The paywall is
reachable at Settings → Account → Plans without any login. Screenshots of
the paywall (simulator, [DEVICE/OS]) are attached. Prices on the paywall
are fetched live from StoreKit; in sandbox the products can take a few
seconds to load — a Retry state is shown until StoreKit returns metadata.
```
