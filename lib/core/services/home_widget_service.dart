import 'package:lifeos/core/localization/stored_locale.dart';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart'
    show debugPrint, kDebugMode, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/compute/widget_summary.dart';

/// v2 L9.2 (Android) + L9.1 (iOS) — ana ekran widget'larının verisini besler:
/// Android `TodayWidgetProvider` (SharedPreferences) ve iOS `LifeOSTodayWidget`
/// (UserDefaults + App Group; Xcode target kurulumu için bkz.
/// `ventures/lifeos/workspace/IOS-WIDGET-ORTAK-OTURUM.md`).
///
/// iOS tarafında App Group kimliği `ios/LifeOSWidget/LifeOSTodayWidget.swift`
/// içindeki `lifeOSWidgetGroupId` ile birebir aynı olmalı; `setAppGroupId`
/// Android'de zararsız no-op'tur (platform dallandırması gerekmez).
///
/// Hata her zaman YUTULUR: widget güncellemesi uygulamayı asla kilitlemez /
/// çökertmez. Kullanıcı hiç widget eklemediyse, ya da test ortamında
/// platform kanalı hiç bağlı değilse (`MissingPluginException`), servis
/// sessizce no-op olur.
class HomeWidgetService {
  HomeWidgetService(
    this._routines, {
    @visibleForTesting Future<void> Function()? afterRead,
    // A named parameter cannot be private, so the private field is set here.
    // ignore: prefer_initializing_formals
  }) : _afterRead = afterRead;

  final RoutineRepository _routines;

  /// Test kancası: veri okuması ile yazım arasındaki gecikmeyi simüle eder.
  final Future<void> Function()? _afterRead;

  /// Silme/çıkış temizliği her çağrıda artırır. Statik: servis örneği
  /// yeniden kurulsa da uçuştaki güncelleme eski nesli taşır.
  static int _generation = 0;
  static final _log = Logger('HomeWidgetService');

  /// `android/app/src/main/kotlin/.../TodayWidgetProvider.kt` sınıf adıyla
  /// birebir eşleşmeli.
  static const _androidWidgetName = 'TodayWidgetProvider';

  /// `ios/LifeOSWidget/LifeOSTodayWidget.swift` içindeki `kind` ile birebir
  /// eşleşmeli — `WidgetCenter.reloadTimelines(ofKind:)` bu adı hedefler.
  static const _iosWidgetKind = 'LifeOSTodayWidget';

  /// Runner + LifeOSWidget target'larının ortak App Group'u
  /// (`LifeOSTodayWidget.swift` içindeki `lifeOSWidgetGroupId` ikizi).
  static const _appGroupId = 'group.com.mustafakaankocak.lifeos';

  /// Bugünün done/planned sayılarını hesaplar ve widget verisini yazıp
  /// native tarafı günceller. "Planned" şu an Today ekranının gösterdiği
  /// AYNI kaynaktan gelir (`listActive()`) — bu kod yazıldığı sırada
  /// rutinler için gün-bazlı (frequencyType/specificDays) bir filtreleme
  /// hiçbir yüzeyde uygulanmıyor, dolayısıyla "bugün planlı" = "aktif
  /// rutinler" (bkz. widget hattı görev dökümündeki sapma notu).
  ///
  /// YENİ-32: güncelleme başlarken nesli ve hesap sahibini yakalar; paylaşılan
  /// depoya HER yazımdan hemen önce yeniden denetler. Silme/çıkış temizliği
  /// ([clear]) nesli artırır, hesap değişimi sahibi değiştirir; ikisinde de
  /// gecikmiş güncelleme yazmadan çekilir (silinmiş/başka hesabın verisi
  /// ortak depoya sızmaz).
  Future<void> updateToday() async {
    try {
      final generation = _generation;
      final owner = ScopeService.currentUserId();
      bool stale() =>
          generation != _generation || owner != ScopeService.currentUserId();
      await HomeWidget.setAppGroupId(_appGroupId);
      final now = DateTime.now();
      final active = await _routines.listActive();
      final done = await _routines.countCompletedOn(now);
      final hook = _afterRead;
      if (hook != null) await hook();
      final planned = active.length;
      final localeCode = storedOrDeviceLocale(
        PlatformDispatcher.instance.locales,
      ).toLanguageTag();

      final summary = planned == 0
          ? widgetEmptyLine(localeCode)
          : widgetSummaryLine(
              done: done,
              planned: planned,
              localeCode: localeCode,
            );
      final dateLabel = DateFormat.MMMd(localeCode).format(now);

      if (stale()) return;
      await HomeWidget.saveWidgetData<String>('summary', summary);
      if (stale()) return;
      await HomeWidget.saveWidgetData<String>('date', dateLabel);
      if (stale()) return;
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iosWidgetKind,
      );
      if (kDebugMode) debugPrint('[HomeWidget] wrote "$summary"');
    } catch (e) {
      // Widget güncellemesi uygulamayı asla kırmaz — kullanıcı widget
      // eklemediyse veya platform kanalı yoksa (test ortamı) sessiz no-op.
      _log.fine('updateToday failed (ignoring): $e');
      if (kDebugMode) debugPrint('[HomeWidget] updateToday FAILED: $e');
    }
  }

  /// LIFEOS-P0-03 "delete my data" flow. Nulls out both widget keys and
  /// tells the native side to redraw, so a deleted account's home-screen
  /// widget goes blank instead of keeping stale data on display. Same
  /// silent-no-op-on-failure contract as [updateToday] — a widget update
  /// must never be the reason the wipe flow fails.
  Future<void> clear() => clearStored();

  /// [clear] without a service instance: the full wipe (L2-013) runs while the
  /// providers are closed.
  static Future<void> clearStored() async {
    // YENİ-32: önce nesli artır; uçuştaki güncellemeler artık yazmaz.
    _generation++;
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      await HomeWidget.saveWidgetData<String>('summary', null);
      await HomeWidget.saveWidgetData<String>('date', null);
      await HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iosWidgetKind,
      );
      if (kDebugMode) debugPrint('[HomeWidget] cleared');
    } catch (e) {
      _log.fine('clear failed (ignoring): $e');
      if (kDebugMode) debugPrint('[HomeWidget] clear FAILED: $e');
    }
  }
}

/// YENİ-32: kimlik değişimini widget'a bağlar. Kullanıcı kimliği DEĞİŞİRSE
/// (A→B, A→null çıkış, null→A) önce [HomeWidgetService.clear] (nesli artırır,
/// önceki hesabın özetini siler), sonra yeni hesap için güncelleme tetikler.
/// Çıkışta (null) yalnız temizlenir: oturumsuz kapsamda gösterilecek hesap
/// verisi yok, widget boş kalır. Aynı kimlik tekrar bildirilirse (token
/// yenileme) hiçbir şey yapılmaz.
class WidgetAccountSync {
  WidgetAccountSync(this._service, {String? initialUserId})
    : _lastUserId = initialUserId;

  final HomeWidgetService _service;
  String? _lastUserId;

  Future<void> onUserChanged(String? userId) async {
    if (userId == _lastUserId) return;
    _lastUserId = userId;
    await _service.clear();
    if (userId != null) await _service.updateToday();
  }
}

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  return HomeWidgetService(repo);
});
