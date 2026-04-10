# LifeOS — App Review Notes

> Test instructions for App Store / Google Play reviewers.

---

## App Overview

LifeOS is an offline-first personal life tracking app. It helps users track health, finances, habits, goals, education, and more — all stored locally on the device.

## Test Account

- **No login required.** The app works fully offline with local storage.
- On first launch, a local user profile is created automatically.
- No server-side authentication is needed for core functionality.

## Key Features to Test

### 1. Onboarding
- Launch the app for the first time
- Complete the onboarding flow (name, preferences)
- Verify the dashboard loads correctly

### 2. Today Screen
- Navigate to the Today tab
- View the daily AI-generated summary (on-device AI via Gemma 4)
- Note: AI model download may take a moment on first use

### 3. Health Tracking
- Navigate to Settings > Saglik
- Add hydration entry
- Add body composition entry
- Use the barcode scanner for food items

### 4. Finance
- Navigate to Settings > Finans
- Add a budget envelope
- Add an expense entry
- View Net Worth screen

### 5. Habits & Routines
- Navigate to Settings > Rutinler
- Create a new routine
- Mark habits as complete

### 6. Journal
- Navigate to Life Journal
- Create a text journal entry
- Verify entries persist after app restart

### 7. AI Coach
- Navigate to AI Koc
- Send a message
- Verify on-device AI responds (no network required)

### 8. Account Deletion
- Navigate to Settings > Hesabi Sil
- Check the confirmation checkbox
- Tap "Hesabi Kalici Olarak Sil"
- Confirm in the dialog
- Verify the app returns to the previous screen

### 9. Privacy Policy
- Navigate to Settings > Gizlilik Politikasi
- Verify the placeholder text is displayed

## In-App Purchases

- **Premium subscription** is available via the Paywall screen
- RevenueCat integration is planned but not yet active
- Restore Purchases functionality will be added with RevenueCat

## Permissions Used

| Permission | Reason |
|------------|--------|
| Camera | Barcode scanning for food nutrition lookup |
| Location (optional) | Location-based insights and place tagging |
| Notifications | Daily reminders and habit nudges |

## Network Requirements

- **The app works fully offline.** No internet connection is required for core features.
- Optional: Cloud sync via Supabase (user must opt-in in settings)
- Optional: Font loading via google_fonts (falls back to system fonts)

## Known Limitations

- AI model (Gemma 4) requires initial download (~2 GB) on first AI feature use
- Cloud sync is opt-in and requires a Supabase account
- RevenueCat in-app purchases are not yet active (stub only)

## Device Requirements

- Android: minSdk 21, targetSdk 36
- iOS: iOS 13+
- Storage: ~200 MB for app + ~2 GB if AI model is downloaded

---

*Last updated: 2026-04-10*
