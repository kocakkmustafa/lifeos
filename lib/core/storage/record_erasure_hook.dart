/// LIFE-099c2b1 — kalıcı silme kancası. Kayıt kalıcı silinince, kapının günlüğündeki
/// o kayda ait ters bilgi de silinir (Dayanak §3). Çekirdek/özellik katmanı
/// günlük deposunu BİLMEZ; kompozisyon kökü (`lib/app/di`) işleyiciyi bağlar.
/// İşleyici yoksa (test, erken açılış) sessiz geçer; hata silmeyi düşürmez.
library;

typedef RecordErasureHandler = Future<void> Function(String recordId);

abstract final class RecordErasureHook {
  /// Kompozisyon kökü tarafından bağlanır; null = kapı henüz açılmadı.
  static RecordErasureHandler? handler;

  /// Kompozisyon kökü atar (`writeGateLock` + `recordEraseLockKey`); null =
  /// kilit yok, gövde doğrudan çalışır. Çekirdek domain'e bağımlı olmaz.
  static Future<T> Function<T>(Iterable<String> ids, Future<T> Function() body)?
  locker;

  /// Kaydı silen bölüm + [erased] BU sarmalın içinde olmalı: Recovery aynı
  /// kayıt için araya girip silinmiş kaydı geri yazamaz. İç içe aynı kimlikle
  /// çağrılmaz (kilit yeniden girişli değildir).
  static Future<T> guard<T>(Iterable<String> ids, Future<T> Function() body) {
    final l = locker;
    if (l == null) return body();
    return l<T>(ids, body);
  }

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
