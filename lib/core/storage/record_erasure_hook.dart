/// LIFE-099c2b1 — kalıcı silme kancası. Kayıt kalıcı silinince, kapının günlüğündeki
/// o kayda ait ters bilgi de silinir (Dayanak §3). Çekirdek/özellik katmanı
/// günlük deposunu BİLMEZ; kompozisyon kökü (`lib/app/di`) işleyiciyi bağlar.
/// İşleyici yoksa (test, erken açılış) sessiz geçer; hata silmeyi düşürmez.
library;

typedef RecordErasureHandler = Future<void> Function(String recordId);

abstract final class RecordErasureHook {
  /// Kompozisyon kökü tarafından bağlanır; null = kapı henüz açılmadı.
  static RecordErasureHandler? handler;

  /// Kayıt kalıcı silindikten sonra çağrılır. Asla fırlatmaz.
  static Future<void> erased(String recordId) async {
    final h = handler;
    if (h == null) return;
    try {
      await h(recordId);
    } catch (_) {
      // Ters bilgi temizliği silmeyi engellemez; saklama süresi yine boşaltır.
    }
  }
}
