const bool kE2E = bool.fromEnvironment('E2E');
const bool kForceAuthOnStart = kE2E;

/// Bulut eşzamanlama bu sürümde sunulmuyor (gizlilik politikası: "bu sürümde
/// bulut eşzamanlama sunulmuyor"). Mevcut senkron yolu kayıtları şifresiz
/// tablolara yazar; şifreli yol (encrypted_sync_records) henüz kapalı.
/// Bayrak kapalıyken senkron hiçbir koşulda çalışmaz ve eski sürümlerden
/// kalan `syncEnabled` tercihi sıfırlanır. Açmak ayrı karar + politika
/// güncellemesi ister: `--dart-define=ENABLE_CLOUD_SYNC=true`.
const bool kCloudSyncAvailable = bool.fromEnvironment('ENABLE_CLOUD_SYNC');
