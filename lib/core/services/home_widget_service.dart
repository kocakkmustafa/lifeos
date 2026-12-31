import 'package:lifeos/core/localization/stored_locale.dart';
import 'dart:async' show Completer;
import 'dart:convert' show utf8;
import 'dart:ui' show PlatformDispatcher;

import 'package:crypto/crypto.dart' show sha256;

import 'package:flutter/foundation.dart'
    show debugPrint, kDebugMode, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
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

  /// L2-162: writing, clearing and the start check use the shared store one
  /// after the other: each of them needs several answers of the platform, and
  /// two at a time could take away each other's keys. [_queue] is the end of
  /// the one that came last, null when none runs.
  static Future<void>? _queue;
  static int _turns = 0;
  static int _turn = 0;

  /// Only for a platform call that never answers: the next one then goes on,
  /// so that a sign-out still clears (callers wait five seconds for it).
  static const _stuckAfter = Duration(seconds: 3);

  /// Runs [body] when those before it have ended. `passed` turns true when
  /// the next one did not wait any longer ([_stuckAfter]).
  static Future<T> _alone<T>(
    Future<T> Function(bool Function() passed) body,
  ) async {
    final before = _queue;
    final ended = Completer<void>();
    final mine = _queue = ended.future;
    final turn = ++_turns;
    if (before != null) await before.timeout(_stuckAfter, onTimeout: () {});
    _turn = turn;
    try {
      return await body(() => _turn != turn);
    } finally {
      ended.complete();
      if (identical(_queue, mine)) _queue = null;
    }
  }

  /// L2-162: updates still running.
  static int _updatesRunning = 0;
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
  ///
  /// L2-162: records that are being erased are not counted: an update waits
  /// for the end of an erasure and reads again when one began meanwhile.
  Future<void> updateToday() async {
    _updatesRunning++;
    try {
      final generation = _generation;
      final owner = ScopeService.currentUserId();
      bool dropped() =>
          generation != _generation || owner != ScopeService.currentUserId();
      while (!dropped()) {
        await _erasuresEnded();
        final erasure = BackupLifecycle.erasureRevision;
        bool erased() => erasure != BackupLifecycle.erasureRevision;
        await _writeToday(owner, () => dropped() || erased());
        if (!erased()) return;
      }
    } finally {
      _updatesRunning--;
    }
  }

  static Future<void> _erasuresEnded() async {
    while (BackupLifecycle.isWiping) {
      final ended = Completer<void>();
      void changed() {
        if (!BackupLifecycle.isWiping && !ended.isCompleted) ended.complete();
      }

      BackupLifecycle.erasureChanges.addListener(changed);
      await ended.future;
      BackupLifecycle.erasureChanges.removeListener(changed);
    }
  }

  /// One reading and writing; stops before the next write once [stale].
  Future<void> _writeToday(String? owner, bool Function() stale) async {
    try {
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

      await _alone((_) async {
        if (stale()) return;
        await HomeWidget.saveWidgetData<String>('summary', summary);
        if (stale()) return;
        await HomeWidget.saveWidgetData<String>('date', dateLabel);
        if (stale()) return;
        await HomeWidget.saveWidgetData<String>(
          ownerKey,
          widgetOwnerTag(owner),
        );
        if (stale()) return;
        await HomeWidget.updateWidget(
          androidName: _androidWidgetName,
          iOSName: _iosWidgetKind,
        );
        if (kDebugMode) debugPrint('[HomeWidget] wrote "$summary"');
      });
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

  /// L2-162: key of the owner tag written beside the summary. The widget
  /// shows a summary only with a tag (`LifeOSTodayWidget.swift`); the app
  /// clears a summary whose tag is not the signed-in owner's at start.
  static const ownerKey = 'owner';

  /// L2-162: at start, before any update, a stored summary of another owner
  /// (or one without a tag, written before tags existed) is cleared, so the
  /// widget never keeps showing the account that was signed in before (a
  /// sign-out or an account change while the app was not running). It only
  /// clears: the boot update after the database opened writes the signed-in
  /// owner's summary (`after_database_opens.dart`); nothing here touches the
  /// database. [stillCurrent] false right before the clear (the account
  /// changed meanwhile, and that change clears by itself) leaves it alone.
  /// An update that runs meanwhile is not dropped: it writes after the clear.
  /// Returns true when it cleared. Never throws.
  static Future<bool> settleOwner(
    String? userId, {
    bool Function()? stillCurrent,
  }) => _alone((passed) async {
    final want = widgetOwnerTag(userId);
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      final tag = await HomeWidget.getWidgetData<String>(ownerKey);
      if (tag == want) return false;
      final summary = await HomeWidget.getWidgetData<String>('summary');
      // Without a tag nothing of it is shown, and an update that runs brings
      // its own.
      if (tag == null && (summary == null || _updatesRunning > 0)) return false;
    } catch (e) {
      _log.fine('settleOwner read failed (clearing): $e');
    }
    // What was read is no longer what is stored.
    if (passed()) return false;
    if (stillCurrent != null && !stillCurrent()) return false;
    await _removeAll();
    return true;
  });

  /// [clear] without a service instance: the full wipe (L2-013) runs while the
  /// providers are closed.
  static Future<void> clearStored() async {
    // YENİ-32: önce nesli artır; uçuştaki güncellemeler artık yazmaz.
    _generation++;
    await _alone((_) => _removeAll());
  }

  /// Only inside [_alone]. The tag first: without it the widgets show nothing
  /// of the rest. Each step on its own, so one that fails does not leave the
  /// others undone. Never throws.
  static Future<void> _removeAll() async {
    var failed = false;
    for (final step in <Future<Object?> Function()>[
      () => HomeWidget.setAppGroupId(_appGroupId),
      for (final key in const [ownerKey, 'summary', 'date'])
        () => HomeWidget.saveWidgetData<String>(key, null),
      () => HomeWidget.updateWidget(
        androidName: _androidWidgetName,
        iOSName: _iosWidgetKind,
      ),
    ]) {
      try {
        await step();
      } catch (e) {
        failed = true;
        _log.fine('clear failed (ignoring): $e');
        if (kDebugMode) debugPrint('[HomeWidget] clear FAILED: $e');
      }
    }
    if (kDebugMode && !failed) debugPrint('[HomeWidget] cleared');
  }
}

/// L2-162: the tag of an owner in the widget's shared store. Opaque (a hash,
/// never the account id itself); the guest has its own tag.
String widgetOwnerTag(String? userId) => sha256
    .convert(utf8.encode('lifeos.widget.owner/${userId ?? ''}'))
    .toString()
    .substring(0, 16);

/// YENİ-32: kimlik değişimini widget'a bağlar. Kullanıcı kimliği DEĞİŞİRSE
/// (A→B, A→null çıkış, null→A) önce [HomeWidgetService.clear] (nesli artırır,
/// önceki hesabın özetini siler), sonra yeni hesap için güncelleme tetikler.
/// Çıkışta (null) yalnız temizlenir: oturumsuz kapsamda gösterilecek hesap
/// verisi yok, widget boş kalır. Aynı kimlik tekrar bildirilirse (token
/// yenileme) hiçbir şey yapılmaz.
///
/// L2-162: the app does not listen while records are erased, so an account can
/// come or go unheard. [ScopeService.generation] tells: the same identity
/// after an unheard change counts as a change.
///
/// L2-162: the service is asked for at every update, never kept: the start of
/// the app replaces the database, and a service made before it reads a closed
/// one. [databaseOpened] holds the update back until the new one is open.
class WidgetAccountSync {
  WidgetAccountSync(this._service, {String? initialUserId, this.databaseOpened})
    : _lastUserId = initialUserId,
      _lastGeneration = ScopeService.generation;

  final HomeWidgetService Function() _service;
  final Future<void>? databaseOpened;
  String? _lastUserId;
  int _lastGeneration;

  /// L2-162: called once at start (`app.dart`): clears a stored summary of
  /// another owner. The signed-in owner's is written by the boot update once
  /// the database is open, never from here.
  Future<bool> settleAtStart() {
    final owner = _lastUserId;
    return HomeWidgetService.settleOwner(
      owner,
      stillCurrent: () => owner == _lastUserId,
    );
  }

  /// [rowsClaimed]: the first account takes over the records of the guest at
  /// its sign-in; its summary counts them only after that.
  Future<void> onUserChanged(
    String? userId, {
    Future<void>? rowsClaimed,
  }) async {
    final generation = ScopeService.generation;
    if (userId == _lastUserId && generation == _lastGeneration) return;
    _lastUserId = userId;
    _lastGeneration = generation;
    try {
      await HomeWidgetService.clearStored();
      if (userId == null) return;
      await databaseOpened;
      await rowsClaimed;
    } finally {
      // A later change of account writes its own summary; an erasure must not
      // meet a database that is opened again.
      if (userId != null &&
          userId == _lastUserId &&
          !BackupLifecycle.isWiping) {
        await _service().updateToday();
      }
    }
  }
}

final homeWidgetServiceProvider = Provider<HomeWidgetService>((ref) {
  final repo = ref.watch(routineRepositoryProvider);
  return HomeWidgetService(repo);
});
