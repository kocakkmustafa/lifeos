/// Süreç içi, anahtar başına FIFO kilit (LIFE-099a inceleme bulgusu 1).
///
/// `commitPlan` hedef kayıt ve günlük kimliği için kilit alır; böylece
/// `getJournal` → prior okuma → intent → adımlar → applied bölümü aynı kayıt
/// ya da aynı idempotencyKey için serileşir. Kilitler SIRALI (sözlük sırası)
/// alınır: iki commit ters sırada kilit beklemez, kilitlenme olmaz.
library;

import 'dart:async';

/// Re-entrant per async call chain: a body that already holds a key (its
/// zone, set by [KeyedFifoLock.synchronized]) takes it again without waiting.
/// A write that the holder of a record's lock makes itself (the mood screen
/// writes the day's cell under `erase:mood:<day>`, and the gate's commit asks
/// for that key again) runs instead of waiting for itself. Work the body left
/// running after it returned is no longer covered: it waits like any other.
class KeyedFifoLock {
  KeyedFifoLock();

  /// Her anahtarın kuyruk sonu.
  final Map<String, Future<void>> _tails = {};

  /// Kuyruğu olan anahtar sayısı (iş bitince 0 olmalı; test gözlemi).
  int get pendingKeyCount => _tails.length;

  /// Tek anahtar: sıra gelince döner; dönen işlev kilidi bırakır.
  Future<void Function()> _acquire(String key) async {
    final previous = _tails[key];
    final mine = Completer<void>();
    final tail = mine.future;
    _tails[key] = tail;
    if (previous != null) await previous;
    return () {
      if (identical(_tails[key], tail)) _tails.remove(key);
      mine.complete();
    };
  }

  /// Anahtarları sıralı alır, [body]'yi çalıştırır, hata olsa da bırakır.
  Future<T> synchronized<T>(
    Iterable<String> keys,
    Future<T> Function() body,
  ) async {
    final outer = Zone.current[this];
    final held = outer is _Held ? outer : null;
    final ordered =
        keys.toSet().where((k) => !(held?.holds(k) ?? false)).toList()..sort();
    final releases = <void Function()>[];
    final mine = _Held(ordered.toSet(), held);
    try {
      for (final k in ordered) {
        releases.add(await _acquire(k));
      }
      return await runZoned(body, zoneValues: {this: mine});
    } finally {
      mine.live = false;
      for (final r in releases.reversed) {
        r();
      }
    }
  }
}

/// The keys one [KeyedFifoLock.synchronized] call holds, and the call it runs
/// inside. [live] ends with the call: a future its body left behind then
/// holds nothing.
final class _Held {
  _Held(this.keys, this.parent);
  final Set<String> keys;
  final _Held? parent;
  bool live = true;

  bool holds(String key) {
    for (_Held? h = this; h != null; h = h.parent) {
      if (h.live && h.keys.contains(key)) return true;
    }
    return false;
  }
}

/// Kayıt silme anahtarı: kalıcı silmenin kayıt silme adımı (kapı commit'i bu
/// anahtarı kendisi alır), `RecordErasureHook.erased` adımı (ayrı tutuş) ve
/// Recovery'nin o kayda ait satırı işlemesi aynı anahtarla serileşir.
String recordEraseLockKey(String recordId) => 'erase:$recordId';

/// Süreç genelinde tek örnek (depo da süreç başına tektir).
final KeyedFifoLock writeGateLock = KeyedFifoLock();

/// YENİ-66b — `commitPlan`'ın hesap değişimi bariyeri kancası. Domain core'u
/// bilmez: kompozisyon kökü (`lib/app/di`) `AccountSwitchBarrier.hold`'u bağlar.
/// null = bariyer yok (test, erken açılış): commit doğrudan kilide gider.
/// Bariyere kilitten ÖNCE girilir (`RecordErasureHook.guard` ile aynı sıra):
/// geçiş beklerken kapıda bekleyen commit hiçbir kilit tutmaz. Recovery bu
/// kancayı kullanmaz (`runSteps`/`compensate` doğrudan; uzun Recovery geçişi
/// geciktirmez, kendi kapsam denetimine dayanır).
abstract final class WriteGateBarrier {
  static Future<T> Function<T>(Future<T> Function() body)? hold;
}
