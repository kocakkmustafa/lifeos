import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/compute/widget_summary.dart';

/// v2 L9.2 — Android ana ekran widget'ının (`TodayWidgetProvider`, bkz.
/// `android/app/src/main/kotlin/.../TodayWidgetProvider.kt`) verisini besler.
///
/// `home_widget` paketi Flutter ↔ native köprüsünü SharedPreferences
/// (Android) üzerinden kurar; iOS tarafı (UserDefaults + App Group) L9.1'in
/// Xcode ortak oturumunda bağlanacak (bkz. `lifeos-v2-workspace/
/// IOS-WIDGET-ORTAK-OTURUM.md`) — `HomeWidget.updateWidget` çağrısı iOS adı
/// olmadan Android'i etkilemez, bu yüzden burada değişiklik gerekmiyor.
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

  /// Bugünün done/planned sayılarını hesaplar ve widget verisini yazıp
  /// native tarafı günceller. "Planned" şu an Today ekranının gösterdiği
  /// AYNI kaynaktan gelir (`listActive()`) — bu kod yazıldığı sırada
  /// rutinler için gün-bazlı (frequencyType/specificDays) bir filtreleme
  /// hiçbir yüzeyde uygulanmıyor, dolayısıyla "bugün planlı" = "aktif
  /// rutinler" (bkz. widget hattı görev dökümündeki sapma notu).
  Future<void> updateToday() async {
    try {
      final now = DateTime.now();
      final active = await _routines.listActive();
      final done = await _routines.countCompletedOn(now);
      final planned = active.length;
      final localeCode = PlatformDispatcher.instance.locale.languageCode;

      final summary = planned == 0
          ? widgetEmptyLine(localeCode)
          : widgetSummaryLine(
              done: done, planned: planned, localeCode: localeCode);
      final dateLabel = DateFormat('dd.MM').format(now);

      await HomeWidget.saveWidgetData<String>('summary', summary);
      await HomeWidget.saveWidgetData<String>('date', dateLabel);
      await HomeWidget.updateWidget(androidName: _androidWidgetName);
    } catch (e) {
      // Widget güncellemesi uygulamayı asla kırmaz — kullanıcı widget
      // eklemediyse veya platform kanalı yoksa (test ortamı) sessiz no-op.
      _log.fine('updateToday failed (ignoring): $e');
    }
  }
}

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  return HomeWidgetService(repo);
});
