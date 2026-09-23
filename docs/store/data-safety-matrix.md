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
