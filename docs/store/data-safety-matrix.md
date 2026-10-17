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
The gateway retains request/account/session identifiers, quota timestamps and
usage/cost counters, without raw prompts or model replies in its quota ledger.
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
