/// YENİ-66a — hesap değişimi bariyeri.
///
/// Kimlik değişimi ([ScopeService.setCurrentUserId]) yalnız buradan uygulanır.
/// Kalıcı silme gövdeleri [hold] ile sarılır (RecordErasureHook.guard ve
/// CaptureRecordEraser.erase). [switchTo] önce kapıyı kapatır: yeni [hold]
/// çağrıları geçiş uygulanana dek bekler (sonra yeni kapsamda başlar); süren
/// [hold] sayısı 0'a inince ya da [timeout] dolunca geçiş uygulanır, kapı açılır.
/// Süre dolarsa süren iş nesil denetimiyle `interrupted` döner (K2c);
/// yakınsama ayrı dilimdir (YENİ-66c).
///
/// Sıra: süren iş yokken geçiş EŞZAMANLI uygulanır (dönüş `void`), böylece
/// açılış ve olağan oturum olayları bugünkü gibi aynı karede kapsamı görür.
/// Bekleyen geçiş varsa yenisi onun ardına sıralanır (A → B → A korunur).
///
/// Yeniden giriş: [hold] içinden [hold] doğrudan çalışır (Zone işareti; kapı
/// kapalıyken iç içe bekleme kilitlenme olurdu). [hold] içinden [switchTo]
/// StateError atar. Süreç içidir; Recovery ve kapı commit'i bu sayaca girmez.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:lifeos/core/services/scope_service.dart';

abstract final class AccountSwitchBarrier {
  static final Object _zoneKey = Object();

  /// Geçişin süren işi bekleme üst sınırı (tasarım: 3 sn).
  static Duration timeout = const Duration(seconds: 3);

  static int _active = 0;
  static Completer<void>? _drained;
  static Completer<void>? _closed;
  static Future<void>? _tail;
  static int _pending = 0;
  static int _timeouts = 0;

  /// Süren [hold] sayısı (tanı ve test).
  static int get activeCount => _active;

  /// Süre aşımıyla uygulanan geçiş sayısı (içeriksiz tanı sayacı).
  static int get timeoutCount => _timeouts;

  static bool get _inside => Zone.current[_zoneKey] == true;

  /// [body] süresince kimlik geçişini bekletir.
  static Future<T> hold<T>(Future<T> Function() body) async {
    if (_inside) return body();
    while (_closed != null) {
      await _closed!.future;
    }
    _active++;
    try {
      return await runZoned(body, zoneValues: {_zoneKey: true});
    } finally {
      _active--;
      if (_active == 0) {
        final d = _drained;
        _drained = null;
        d?.complete();
      }
    }
  }

  /// Kimliği [userId]'ye geçirir. Süren iş yoksa eşzamanlı uygular.
  static FutureOr<void> switchTo(String? userId) {
    if (_inside) {
      throw StateError('AccountSwitchBarrier.switchTo inside hold');
    }
    if (_pending == 0 && _active == 0) {
      ScopeService.setCurrentUserId(userId);
      return null;
    }
    // Kapı EŞZAMANLI kapanır: bu çağrıdan sonra başlayan hold geçişi bekler.
    _pending++;
    _closed ??= Completer<void>();
    final prev = _tail ?? Future<void>.value();
    final next = prev.then((_) => _apply(userId));
    _tail = next;
    return next.whenComplete(() {
      _pending--;
      if (_pending == 0) {
        _tail = null;
        final c = _closed;
        _closed = null;
        c?.complete();
      }
    });
  }

  static Future<void> _apply(String? userId) async {
    if (_active > 0) {
      final drained = _drained ??= Completer<void>();
      try {
        await drained.future.timeout(timeout);
      } on TimeoutException {
        _timeouts++;
        debugPrint('[AccountSwitchBarrier] switch applied after timeout');
      }
    }
    ScopeService.setCurrentUserId(userId);
  }

  @visibleForTesting
  static void debugReset() {
    _active = 0;
    _drained = null;
    final c = _closed;
    _closed = null;
    if (c != null && !c.isCompleted) c.complete();
    _tail = null;
    _pending = 0;
    _timeouts = 0;
    timeout = const Duration(seconds: 3);
  }
}
