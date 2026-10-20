import 'package:lifeos/core/localization/stored_locale.dart';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/routine_repository.dart';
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
  HomeWidgetService(this._routines);

  final RoutineRepository _routines;
  final _log = Logger('HomeWidgetService');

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
  Future<void> updateToday() async {
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      final now = DateTime.now();
      final active = await _routines.listActive();
      final done = await _routines.countCompletedOn(now);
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

      await HomeWidget.saveWidgetData<String>('summary', summary);
      await HomeWidget.saveWidgetData<String>('date', dateLabel);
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
  Future<void> clear() async {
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

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  return HomeWidgetService(repo);
});
