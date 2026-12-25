/// LIFE-099c2f1 — kapı dışı adlı muafiyetlerin (onarım, göç, yedekten geri
/// yükleme, kimliksiz bozuk satır silme) ortak kayıt kilidi sarmalı. Kapının
/// kendisi gibi `erase:<id>` anahtarını tutar: commit, kalıcı silme ve Recovery
/// ile serileşir. Geri alma/günlük verisi YAZMAZ. Çekirdek domain'e bağımlı
/// olmaz; kompozisyon kökü (`lib/app/di/write_gate_runtime.dart`) bağlar.
library;

import 'package:lifeos/core/services/account_switch_barrier.dart';

abstract final class RecordWriteLock {
  /// Kompozisyon kökü atar (`recordEraseLocker`); null = kilit yok, gövde
  /// doğrudan çalışır (test, erken açılış).
  static Future<T> Function<T>(Iterable<String> ids, Future<T> Function() body)?
  locker;

  /// [body] (tek kayıt yazımı + hesap denetimi) kilit içinde çalışır; hesap
  /// değişimi bariyerine kilitten ÖNCE girilir (`RecordErasureHook.guard` ile
  /// aynı sıra). Kayıt başına, kısa tutulur. The lock is re-entrant for its own
  /// call chain (`KeyedFifoLock`): a gate write inside [body] does not wait
  /// for it.
  static Future<T> run<T>(Iterable<String> ids, Future<T> Function() body) {
    final l = locker;
    return AccountSwitchBarrier.hold<T>(
      () => l == null ? body() : l<T>(ids, body),
    );
  }
}
