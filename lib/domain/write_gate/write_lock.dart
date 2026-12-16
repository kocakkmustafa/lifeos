/// Süreç içi, anahtar başına FIFO kilit (LIFE-099a inceleme bulgusu 1).
///
/// `commitPlan` hedef kayıt ve günlük kimliği için kilit alır; böylece
/// `getJournal` → prior okuma → intent → adımlar → applied bölümü aynı kayıt
/// ya da aynı idempotencyKey için serileşir. Kilitler SIRALI (sözlük sırası)
/// alınır: iki commit ters sırada kilit beklemez, kilitlenme olmaz.
library;

import 'dart:async';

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
    final ordered = keys.toSet().toList()..sort();
    final releases = <void Function()>[];
    try {
      for (final k in ordered) {
        releases.add(await _acquire(k));
      }
      return await body();
    } finally {
      for (final r in releases.reversed) {
        r();
      }
    }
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
