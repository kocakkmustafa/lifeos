import 'package:flutter/foundation.dart';

// Beklenen değerler, geliştirme / kapalı test / mağaza için tek listede:
// `tool/policy/build_settings.json` (L2-199). Listede olmayan anahtar CI'da düşer.
const bool kE2E = bool.fromEnvironment('E2E');
const bool kForceAuthOnStart = kE2E;

/// Hiçbir ekranın bağlanmadığı ekranlar (`/quick-add`, `/health/pss10`): yayın
/// derlemesinde rotaları yoktur, dışarıdan gelen bağlantı da açamaz.
const bool kUnlinkedScreens = !kReleaseMode;

/// Bulut eşzamanlama bu sürümde sunulmuyor (gizlilik politikası: "bu sürümde
/// bulut eşzamanlama sunulmuyor"). Mevcut senkron yolu kayıtları şifresiz
/// tablolara yazar; şifreli yol (encrypted_sync_records) henüz kapalı.
/// Bayrak kapalıyken senkron hiçbir koşulda çalışmaz ve eski sürümlerden
/// kalan `syncEnabled` tercihi sıfırlanır. Açmak ayrı karar + politika
/// güncellemesi ister: `--dart-define=ENABLE_CLOUD_SYNC=true`.
const bool kCloudSyncAvailable = bool.fromEnvironment('ENABLE_CLOUD_SYNC');

/// L2-132: rows of the record store (tasks, budgets, goals …) travel with the
/// encrypted sync. Off in every build; counts only with `ENABLE_CLOUD_SYNC`.
/// Off, no record is read for it, written down or sent. To try it:
/// `--dart-define=ENABLE_CLOUD_SYNC=true --dart-define=ENABLE_RECORD_SYNC=true`.
const bool kRecordSyncAvailable = bool.fromEnvironment('ENABLE_RECORD_SYNC');

/// LIFE-UX-04: "Gün Nehri" etkileşimli prototipi (ADR-D01). Varsayılan KAPALI:
/// kapalıyken `/nehir` rotası yoktur ve mevcut rota/açılış davranışı değişmez.
/// Açmak: `--dart-define=ENABLE_NEHIR=true`.
const bool kNehirPrototype = bool.fromEnvironment('ENABLE_NEHIR');

/// LIFE-P2-02: ürünler arası izinli olay köprüsü (yalnız yerel çekirdek; kanal
/// yok, ağ yok, kullanıcıya görünen arayüz yok). Varsayılan KAPALI: kapalıyken
/// `EventBridgeService` tüm çağrılarda no-op'tur. Mağaza derleme betiklerine
/// geçirilmez. Açmak: `--dart-define=ENABLE_EVENT_BRIDGE=true`.
const bool kEventBridgeEnabled = bool.fromEnvironment(
  'ENABLE_EVENT_BRIDGE',
  defaultValue: false,
);

/// Finans nakit akışı ekranı ve olası aralık satırı (LIFE-P1-03c, LIFE-P2-01).
/// Varsayılan KAPALI (14 Kas: UI bayrak arkasında): kapalıyken finans
/// ekranında giriş satırı yoktur ve `/finance/forecast` rotası tanımsızdır;
/// motor ve provider'lar yerinde kalır. Açmak:
/// `--dart-define=ENABLE_CASHFLOW_FORECAST=true`.
const bool kCashflowForecast = bool.fromEnvironment('ENABLE_CASHFLOW_FORECAST');

/// L2-118: mail links of the earlier form (`code`) are no longer opened; the
/// link screen says that the link has expired and offers a new mail. Off in
/// every build: turned on once all mails carry the present form
/// (`token_hash`) and no earlier one can still be valid. To try it:
/// `--dart-define=CLOSE_OLD_AUTH_LINKS=true`.
const bool kOldAuthLinksClosed = bool.fromEnvironment('CLOSE_OLD_AUTH_LINKS');
