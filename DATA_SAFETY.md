# LifeOS — Data Safety Declaration

> Google Play Data Safety Section & Apple Privacy Labels reference.

---

## Data Collected

| Data Type | Collected | Stored | Shared | Purpose |
|-----------|-----------|--------|--------|---------|
| **Health & Fitness** (sleep, hydration, body composition, workout) | Yes | On-device (Drift/SQLCipher) | No | Core tracking features |
| **Financial Info** (budget, expenses, net worth, investments, debt) | Yes | On-device (Drift/SQLCipher) | No | Financial tracking |
| **Personal Info** (name, user preferences) | Yes | On-device (Drift/SQLCipher) | No | App personalization |
| **App Activity** (habits, goals, routines, journal entries) | Yes | On-device (Drift/SQLCipher) | No | Core tracking features |
| **Location** (approximate, user-configured places) | Yes | On-device (Drift/SQLCipher) | No | Location-based insights |
| **Photos/Media** (journal attachments, vault files) | Yes | On-device (encrypted storage) | No | Journal & vault features |
| **Device Info** (device model, OS version for crash context) | Minimal | On-device only | No | Debugging |

## Data NOT Collected

- Contacts / Address book
- Browsing history
- SMS / Call logs
- Audio recordings (beyond user-initiated journal voice notes stored locally)
- Advertising identifiers
- Purchase history outside the app

## Storage & Security

- **Primary storage:** Local SQLite database encrypted with SQLCipher
- **Sensitive data:** Stored via `flutter_secure_storage` (Keychain on iOS, EncryptedSharedPreferences on Android)
- **AI processing:** On-device only via Gemma 4 (flutter_gemma) — no data sent to external AI services
- **Optional cloud sync:** Supabase with Last-Write-Wins conflict resolution. Data encrypted in transit (HTTPS/TLS). User must explicitly opt-in.
- **No analytics SDK** (no Firebase Analytics, no Mixpanel, etc.)
- **No advertising SDK**

## Data Deletion

- Users can delete their account and all associated data via Settings > Hesabi Sil
- All local data is permanently removed upon account deletion
- If cloud sync is enabled, server-side data is also purged

## Data Sharing

- **LifeOS does not share any user data with third parties.**
- No ads, no analytics vendors, no data brokers.

## Third-Party SDKs

| SDK | Purpose | Data Access |
|-----|---------|-------------|
| flutter_gemma | On-device AI | Processes prompts locally, no network calls |
| Supabase (optional) | Cloud sync | User data (encrypted in transit) — opt-in only |
| RevenueCat (planned) | In-app purchases | Purchase receipts — no personal data |
| google_fonts | Typography | Font files downloaded at build time |

---

*Last updated: 2026-04-10*
