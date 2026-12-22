# Final-binary data map draft · 22 October 2026 (source `90a923a7`), corrected 22 December 2026 (source `00278f7c`)

Rows marked "corrected" or "new" were checked against the code on 22 December 2026.

Draft answers for App Store privacy labels and Play Data Safety (lifeos-add-02),
derived from source, not from a console readback. Re-check against the signed
candidate's actual build defines (`SUPABASE_URL`/`SUPABASE_ANON_KEY`,
`SENTRY_DSN`, `ENABLE_AI_GATEWAY`, `TURNSTILE_SITE_KEY`, `ENABLE_CLOUD_SYNC`,
`ENABLE_MCP`) and its merged manifests before entering
anything. The owner decides the final answers; nothing here was submitted.

## Flows present in the binary

| # | Data | Trigger | Destination | Linked | Tracking |
|---|---|---|---|---|---|
| 1 | Email address (+ password to Supabase Auth) | user signs up / in | Supabase Auth | yes | no |
| 2 | Purchase history: product, status, expiry, transaction IDs, store payload incl. price/currency/storefront | each purchase/renewal (store webhooks; app sets `applicationUserName` = user id) | Supabase `subscriptions` via `apple-asn-v2` / `google-rtdn` | yes when signed in | no |
| 3 | IDs of erased trackers/entries | signed-in user permanently erases archived trackers | `erase_tracker_records` RPC, `tracker_erasure_markers` | yes | no |
| 4 | Account deletion request + receipt (user id) | user deletes account | `delete-account` edge function | yes (receipt retention UNKNOWN) | no |
| 5 | Exact user-approved text (corrected: chat entry, journal and Z-Report; no screen calls the question task, which could add up to 8 earlier messages). Client limit 16 KB; the server policy can be lower | **only if online AI is enabled**, the user has an account, gave AI consent with the finance class and health consent, and approves the exact text | `ai-gateway` → Anthropic Claude Haiku 5.5; the text goes to the provider twice, first to count tokens; server stores ids, SHA-256 of the text, task, usage/cost, timestamps and the consent record; when a settlement fails or the result is uncertain also the provider's request and message ids and SHA-256 of the reply — not raw text or reply | yes | no |
| 6 | Crash/error events, 20% performance traces | **only if `SENTRY_DSN` is set, the switch is on and the crash report consent is given** (corrected; both default off, the consent needs an account); user/extras/headers stripped, technical error context can remain | Sentry | no | no |
| 6b | Native crash/hang reports | corrected: the native handlers start only after the same switch and consent as row 6 (`lib/core/services/crash_reporting_runtime.dart`) | Sentry | possibly (installation id) | no |
| 7 | Provider API keys the user saves (Hugging Face, CoinGecko) | user saves a key in Settings | validated directly with that provider; key stays in Keychain/Keystore | no | no |
| 8 | new: robot check in a web view on the sign-in and "check your email" screens | **only if `TURNSTILE_SITE_KEY` is set** and one of these screens is opened | Cloudflare; a one-time token goes to Supabase Auth | owner decides | owner decides |
| 9 | new: Google ML Kit text recognition on Android; the library is bundled with the app and LifeOS sends no picture | receipt scan | the library's own diagnostics: owner decides | owner decides | owner decides |
| 10 | new: support mail and AI answer report | the user sends it from the own mail app | support mailbox | yes (email address) | no |
| 11 | new: voice while dictating | user starts voice typing; on-device recognition is not requested | speech service of Apple or Google | owner decides | no by LifeOS |

**Not in the binary's active flows (checked again at `00278f7c`):** cloud sync of trackers/entries
and Device ID (the readable upload path is closed in code and nothing can switch the
encrypted path on), weather/price/exchange services (code present, no caller), outside
AI access (MCP, disabled connection), finance data (never synced),
Apple Health / Health Connect data (read and stored locally only), location,
contacts, analytics, ads, Firebase, push (notifications are local). Speech
recognition uses the OS recognizer, so Apple/Google may process audio under
their own terms (not LifeOS servers).

## App Store privacy label (draft)

| Data type | Collected | Linked | Tracking | Purpose |
|---|---|---|---|---|
| Contact Info → Email Address | Yes | Yes | No | App Functionality |
| Identifiers → User ID | Yes | Yes | No | App Functionality |
| Purchases → Purchase History | Yes | Yes | No | App Functionality |
| User Content → Other User Content | Only if online AI ships enabled (approved text) | Yes | No | App Functionality |
| Diagnostics → Crash Data, Performance Data | Only if the release sets `SENTRY_DSN` | No | No | App Functionality |
| Health & Fitness | **No** for records (read locally, not transmitted). If online AI ships enabled, approved text can contain health information — **owner decides** | — | — | — |
| Identifiers → Device ID | **No** while sync is unreachable | — | — | — |
| Financial Info → Other Financial Info | **No** (refutes the current ASC entry) | — | — | — |
| Usage Data → Product Interaction | **No** (no analytics; refutes the current ASC entry) | — | — | — |

`ios/Runner/PrivacyInfo.xcprivacy` currently declares Health, Fitness, Device ID
and Other User Content as collected. Align it with the final answers (remove
what the binary does not transmit, and add Crash/Performance Data if a DSN is set).

## Play Data Safety (draft)

- Data collected: Personal info → Email and User IDs; App info and performance → Crash logs and
  Diagnostics (only if DSN); Financial info → Purchase history; App activity →
  Other user-generated content (only if online AI is enabled). None shared for
  advertising; processing by Supabase, Sentry, Anthropic and Google Play is
  "service provider" processing — **owner/legal confirms** the "shared" answer.
- Rows 8 to 11 (robot check, ML Kit, support mail, voice): owner decides.
- Encrypted in transit: Yes (HTTPS). Deletion: in app (Me → Account → Delete account) and
  `https://yulalab.com/delete-account/lifeos`.
- Health Connect: read-only permissions for steps, heart rate, sleep, exercise,
  weight, oxygen saturation, menstruation (`AndroidManifest.xml:41`); data stays
  on device. The declaration form needs one rationale sentence per type.
- Library permissions in the last merged manifest (USE_BIOMETRIC,
  USE_CREDENTIALS, CREDENTIAL_MANAGER_SET_ORIGIN, FOREGROUND_SERVICE,
  RECEIVE_BOOT_COMPLETED) must be re-checked on the final AAB.

## Still UNKNOWN (owner/console)

Deployed Supabase region; which of the build switches above the release sets;
live AI policy state; retention of Supabase logs, store
payloads, deletion receipts and Anthropic API data.

---

# Current source boundary · 17 October 2026

This file's older form table below is historical research, not a current console
answer or a completed privacy audit. Do not paste its Yes/No values into a new
submission. Use the final identified binary, enabled backend configuration and
actual store readback together.

Current source facts: account/sync are optional; manual local entries do not need
AI. Crash reporting requires explicit opt-in, rather than the old table's opt-out
wording. Storage protection varies by platform/store; the older blanket encryption
claim is not an acceptance result. The API-first candidate keeps AI disabled,
provider registry empty and budget unset. If separately activated, only exact
user-approved text is sent through the authenticated gateway to the named
provider/model; saved records, audio and photos are not automatically attached.
The gateway retains request/account/session identifiers, SHA-256 of the text, quota
timestamps and usage/cost counters; when a settlement fails or the result is uncertain
also the provider's request and message ids and SHA-256 of the reply. It keeps no raw
prompts or model replies in its quota ledger.
The retired local inference route does not run at normal startup.

Reconcile provider processing, diagnostics, optional sync, actual collected data,
permission manifests and retention against the enabled release before selecting
store categories. Existing BYOK data-source credentials and the server AI secret
are separate paths. No new form answer, legal conclusion, API call or portal write
was performed by this source review.

Sources: [AI gateway](../AI_GATEWAY.md), [review notes](review-notes-template.md),
[submission checklist](submission-checklist-2026-06.md), EN/TR `legalPrivacyS1P7`
and `legalPrivacyS4P1` in `lib/l10n/app_{en,tr}.arb` (paths from the app root).

The active About your data, crash-report toggle, settings subtitle and legal
storage/service copy are reconciled in [source-privacy-parity.md](source-privacy-parity.md).
Do not infer an EU region from the old table: live project metadata is still
permission-denied. The final public policy and forms need the confirmed deployed
region, provider configuration and identified package. Local record restore,
backup restore, purchase restore and account/permanent deletion are separate paths.

## Historical matrix · June 2026 — not current submission answers

# Data Safety (Play) + Privacy Nutrition Label (Apple) Matrisi

Gerçek veri akışına göre (2026-06, cloud AI KAPALI build). Privacy policy ↔ form ↔ gerçek trafik üçlüsü birebir örtüşmeli — en sık red nedeni tutarsızlık.

## 1. Google Play Data Safety formu

| Veri kategorisi | Toplanıyor? | Paylaşılıyor? | Opsiyonel? | Amaç | Not |
|---|---|---|---|---|---|
| Personal info → Email | EVET (yalnız hesap açılırsa) | Hayır | Evet | Account management | Supabase auth (service provider) |
| Health & fitness → Health info | EVET (yalnız sync açıksa: tracker/health log değerleri) | Hayır | Evet | App functionality | Supabase'e RLS ile; cihazda SQLCipher |
| App activity → App interactions | HAYIR | — | — | — | Analytics SDK yok |
| App info & performance → Crash logs | EVET (Sentry DSN build'e girerse) | Hayır | Evet (opt-out) | Analytics/diagnostics | sendDefaultPii=false, user=null |
| App info & performance → Diagnostics | EVET (Sentry ile) | Hayır | Evet | Diagnostics | |
| Device/other IDs | EVET (yalnız sync açıksa) | Hayır | Evet | App functionality | ⚠️ Rastgele **kurulum-başına UUID** (`uuid.v4`, secure storage — `DeviceIdService.getOrCreateDeviceId()`); Supabase `trackers`/`tracker_entries` satırlarına yazılır (`sync_service.dart`), çok-cihaz sync çakışma çözümü için. DONANIM/reklam/tracking ID DEĞİL. **Play Console formu bunu "Collected: Yes / App functionality / Not shared / Not for tracking" olarak GÜNCELLENMELİ** (eski "Hayır" beyanı gerçekle çelişiyordu). |
| Financial info | HAYIR (cihaz-içi; sync'te tracker değerleri "Health info" değil "Other app activity" altında değerlendirilebilir — formda "Other user-generated content" işaretle) | Hayır | Evet | App functionality | Banka bağlantısı YOK |
| Provider credentials (BYOK) | LifeOS tarafından TOPLANMAZ | Hayır | Evet | Kullanıcının seçtiği sağlayıcıya doğrudan kimlik doğrulama | Anahtar cihazın Keychain/Keystore alanında tutulur; LifeOS sunucusuna, sync'e, loglara veya telemetriye gönderilmez. İstek parametreleri seçilen sağlayıcı tarafından kendi politikasına göre işlenir. |

**BYOK sınırı:** LifeOS sağlayıcı anahtarlarını derleme zamanında gömmez ve ortak
reviewer anahtarı sunmaz. Kullanıcı bir sağlayıcıyı açıkça yapılandırmadığında
ilgili özellik kapalı kalır; hesabın veya Option C kurtarma kitinin doğrulanması
sağlayıcı anahtarını kurtarmaz ya da başka cihaza taşımaz.

**Data deletion bölümü:** "Yes, users can request data deletion" → Play taslağında hesap ve kısmi veri silme URL'si `https://yulalab.com/delete-account/lifeos`; in-app path ayrıca var. Taslak kaydı, Google incelemesine gönderim veya canlı yayın anlamına gelmez.
**Encryption in transit:** Yes (HTTPS/TLS). **All data encrypted at rest on device:** SQLCipher + Hive AES (formda sorulmaz ama policy'de yazsın).

## 2. Apple Privacy Nutrition Label

| Tip | Beyan | Linked to you? | Tracking? |
|---|---|---|---|
| Contact Info → Email | Collected (hesap açılırsa) | Yes | No |
| Health & Fitness | Collected (yalnız sync açıksa) | Yes | No |
| Diagnostics → Crash Data | Collected (Sentry varsa) | **No** (user=null) | No |
| Identifiers → Device ID | Collected (yalnız sync açıksa: kurulum-başına UUID, App Functionality) | Yes | No |
| Usage Data / Location | Not collected | — | — |

ATT (App Tracking Transparency): GEREKMEZ — device ID yalnız sync/uygulama-işlevi için; çapraz-uygulama tracking YOK, reklam SDK'sı YOK.

## 3. Health Connect izin gerekçeleri (Play declaration formuna)

Yalnız manifest'te kalan tipler için; şablon: *"[Veri] is read to [kullanıcıya görünen özellik]."*

| İzin | Gerekçe cümlesi |
|---|---|
| READ_STEPS | "Steps are read to show daily movement in the Health dashboard and to auto-complete step-based routines." |
| READ_SLEEP | "Sleep sessions are read to build the sleep summary and recovery insights on the Today/Health screens." |
| READ_HEART_RATE | "Heart rate is read to display resting/active heart-rate trends in Health analytics." |
| READ_EXERCISE | "Workouts are read to log training sessions and auto-complete workout routines." |
| READ_WEIGHT / BODY_* | "Weight and body measurements are read to chart progress in the Biology section." |
| (Diğer READ_* manifest'te kaldıysa) | Kullanılmıyorsa MANİFEST'TEN KALDIR — "excessive data access" reddi gerçek. |

**Background read:** İSTEME (READ_HEALTH_DATA_IN_BACKGROUND manifest'te olmamalı).
**Yasak kullanım beyanı:** sağlık verisi reklam/kredi/sigorta/istihdam değerlendirmesi için KULLANILMAZ.
