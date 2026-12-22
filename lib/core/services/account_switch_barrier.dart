/// YENİ-66a — hesap değişimi bariyeri.
///
/// Kimlik değişimi ([ScopeService.setCurrentUserId]) yalnız buradan uygulanır.
/// Kalıcı silme gövdeleri [hold] ile sarılır (RecordErasureHook.guard ve
/// CaptureRecordEraser.erase). [switchTo] önce kapıyı kapatır: yeni [hold]
/// çağrıları geçiş uygulanana dek bekler (sonra yeni kapsamda başlar); süren
/// [hold] sayısı 0'a inince ya da [timeout] dolunca geçiş uygulanır, kapı açılır.
/// Süre dolarsa süren iş nesil denetimiyle `interrupted` döner (K2c); kalan
/// adımları kalıcı niyet tamamlar (YENİ-66c: açılış adımı ve [onSwitched]).
///
/// Sıra: süren iş yokken geçiş EŞZAMANLI uygulanır (dönüş `void`), böylece
/// açılış ve olağan oturum olayları bugünkü gibi aynı karede kapsamı görür.
/// Bekleyen geçiş varsa yenisi onun ardına sıralanır (A → B → A korunur).
///
/// Yeniden giriş: [hold] içinden [hold] doğrudan çalışır (Zone işareti; kapı
/// kapalıyken iç içe bekleme kilitlenme olurdu). [hold] içinden [switchTo]
/// StateError atar. Süreç içidir. Kapı commit'i (`commitPlan`) YENİ-66b ile bu
/// sayaca girer (kompozisyon kökü `WriteGateBarrier.hold`'a bağlar); Recovery
/// girmez.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/scope_service.dart';

abstract final class AccountSwitchBarrier {
  static final Object _zoneKey = Object();

  /// Geçişin süren işi bekleme üst sınırı (tasarım: 3 sn).
  static Duration timeout = const Duration(seconds: 3);

  /// YENİ-66c: kapsam değişip kapı açılınca çağrılır. Yeni hesapta yarım
  /// kalmış silme yoksa null (geçiş eşzamanlı kalır); varsa tamamlama işini
  /// döndürür ve [switchTo] onu en çok [timeout] bekler: [whenApplied] ekranları
  /// tamamlanmış veriyle tazeler. Güvenli silme (force) çağırmaz.
  static Future<void>? Function()? onSwitched;

  static int _active = 0;
  static Completer<void>? _drained;
  static Completer<void>? _closed;
  static Future<void>? _tail;
  static int _pending = 0;
  static int _timeouts = 0;
  static int _holdEpoch = 0;
  static int _switchEpoch = 0;

  /// Süren [hold] sayısı (tanı ve test).
  static int get activeCount => _active;

  /// Süre aşımıyla uygulanan geçiş sayısı (içeriksiz tanı sayacı).
  static int get timeoutCount => _timeouts;

  // Bölge işareti hold bitince söner: bölgede başlamış geç iş içeride sayılmaz.
  static bool get _inside {
    final t = Zone.current[_zoneKey];
    return t is _HoldToken && !t.released;
  }

  /// [body] süresince kimlik geçişini bekletir.
  static Future<T> hold<T>(Future<T> Function() body) async {
    if (_inside) return body();
    while (_closed != null) {
      await _closed!.future;
    }
    _active++;
    final epoch = _holdEpoch;
    final token = _HoldToken();
    try {
      return await runZoned(body, zoneValues: {_zoneKey: token});
    } finally {
      token.released = true;
      // Zaman aşımında terk edilen hold sayaçtan zaten düşüldü.
      if (epoch == _holdEpoch) {
        _active--;
        if (_active == 0) {
          final d = _drained;
          _drained = null;
          d?.complete();
        }
      }
    }
  }

  /// Kimliği [userId]'ye geçirir. Süren iş yoksa eşzamanlı uygular.
  ///
  /// [force] (güvenli silme): beklemeden eşzamanlı uygular; kuyruktaki eski
  /// geçişler düşer (silmeden sonra eski hesaba dönülmez). Süren silme nesil
  /// denetimiyle `interrupted` döner; veri zaten tümden silinmektedir.
  static FutureOr<void> switchTo(String? userId, {bool force = false}) {
    if (_inside) {
      throw StateError('AccountSwitchBarrier.switchTo inside hold');
    }
    if (force) {
      _switchEpoch++;
      ScopeService.setCurrentUserId(userId);
      return null;
    }
    final before = ScopeService.generation;
    if (_pending == 0 && _active == 0) {
      ScopeService.setCurrentUserId(userId);
      return _settle(before);
    }
    // Kapı EŞZAMANLI kapanır: bu çağrıdan sonra başlayan hold geçişi bekler.
    _pending++;
    _closed ??= Completer<void>();
    final prev = _tail ?? Future<void>.value();
    final epoch = _switchEpoch;
    // Bir geçişin hatası zinciri zehirlemez: sonraki geçişler yine uygulanır.
    final next = prev
        .catchError((Object _) {})
        .then((_) => _apply(userId, epoch));
    _tail = next;
    final opened = next.whenComplete(() {
      _pending--;
      if (_pending == 0) {
        _tail = null;
        final c = _closed;
        _closed = null;
        c?.complete();
      }
    });
    // Kapı açıldıktan SONRA: tamamlama işi [hold] kullanır.
    return opened.then((_) => _settle(before));
  }

  /// Kapsam değişmediyse (belirteç yenileme) ya da sırada geçiş varsa null.
  static Future<void>? _settle(int before) {
    if (ScopeService.generation == before || _pending > 0) return null;
    return onSwitched
        ?.call()
        ?.timeout(timeout, onTimeout: () {})
        .catchError((Object _) {});
  }

  /// [switchTo] dönüşünün ardından [then]: geçiş eşzamanlı uygulandıysa hemen
  /// (aynı karede), beklediyse geçiş UYGULANINCA (app.dart açılış ve oturum
  /// olayı; kapsama bağlı işler eski kapsamda koşmaz).
  static void whenApplied(FutureOr<void> switched, void Function() then) {
    if (switched is Future<void>) {
      unawaited(switched.then((_) => then()));
    } else {
      then();
    }
  }

  static Future<void> _apply(String? userId, int epoch) async {
    if (epoch != _switchEpoch) return;
    if (_active > 0) {
      final drained = _drained ??= Completer<void>();
      try {
        await drained.future.timeout(timeout);
      } on TimeoutException {
        if (epoch != _switchEpoch) return; // force/sıfırlama sonrası bayat
        // Takılı hold'lar terk edilir: sonraki geçişler onları yeniden
        // beklemez (süre geçiş başına değil, takılı iş başına bir kez).
        _timeouts++;
        _holdEpoch++;
        _active = 0;
        _drained = null;
        debugPrint('[AccountSwitchBarrier] switch applied after timeout');
      }
    }
    if (epoch != _switchEpoch) return;
    ScopeService.setCurrentUserId(userId);
  }

  @visibleForTesting
  static void debugReset() {
    _holdEpoch++;
    _switchEpoch++;
    _active = 0;
    _drained = null;
    final c = _closed;
    _closed = null;
    if (c != null && !c.isCompleted) c.complete();
    _tail = null;
    _pending = 0;
    _timeouts = 0;
    timeout = const Duration(seconds: 3);
    onSwitched = null;
  }
}

final class _HoldToken {
  bool released = false;
}
