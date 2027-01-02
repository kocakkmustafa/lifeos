import 'package:lifeos/core/safety/crisis_signal.dart' show CrisisPause;
import 'package:lifeos/core/safety/device_country.dart' show readDeviceZone;
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/stored_locale.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Color, DartPluginRegistrant, PlatformDispatcher;

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications_schedules/awesome_notifications_schedules.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/mentor_notice_preferences.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/services/notice_store.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/mappers/cross_module/cross_module_mappers.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/thing_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart'
    show OwnerAtWrite;
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/domain/compute/finance_reflection.dart';
import 'package:lifeos/domain/compute/notice_budget.dart';
import 'package:lifeos/domain/compute/reengagement.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';

/// A tap opens the app and needs no work of its own. "Done" is kept as a press
/// ([NoticeStore.addDone]): it may come while the app and its encrypted
/// database are closed, so the app writes the log at its next start or return
/// (`reminder_done.dart`). The plugin asks for a top-level function; presses
/// it could not hand over yet are given to it once it is set.
@pragma('vm:entry-point')
Future<void> onReminderAction(ReceivedAction action) async {
  final id = action.id;
  if (id == null || action.buttonKeyPressed != kReminderDoneKey) return;
  DartPluginRegistrant.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  // iOS hands a press made while the app was closed over at the next start;
  // its plugin says when the button was pressed.
  final pressed = defaultTargetPlatform == TargetPlatform.iOS
      ? action.actionDate?.toLocal()
      : null;
  await NoticeStore.addDone(prefs, id, pressed ?? DateTime.now());
  AwesomeRoutineNotificationService.onDonePressed?.call();
}

/// The key of the button "Done".
const String kReminderDoneKey = 'ROUTINE_COMPLETE';

/// Boundary around the platform notification scheduler.
///
/// The plugin and the system keep a planned notice outside the encrypted
/// database, and the lock screen shows it. Titles, bodies, labels and payloads
/// are therefore fixed, neutral texts: no name a person gave, no value, no
/// health area. What the notice is about is read in the app.
///
/// Production binds [AwesomeRoutineNotificationService] (provider at the
/// bottom of this file) — reminders DO fire at OS level.
/// [NoOpRoutineNotificationService] remains as the test/E2E double so suites
/// run without platform channels.
abstract class RoutineNotificationService {
  /// One-time init at app boot (request permissions, configure channels).
  /// Idempotent — safe to call multiple times.
  /// Initialize the notification channel and, when [requestPermission] is
  /// true, ask for the OS notification permission if not yet decided. The
  /// onboarding "enable reminders" step uses the default (prompt in context);
  /// boot-time rehydrate passes false to set up channels WITHOUT a prompt so
  /// it never pre-empts that contextual ask.
  /// Returns the actual OS permission, not whether the request completed.
  Future<bool> init({bool requestPermission = true});

  /// Schedule (or reschedule) the daily reminder for [routine]. If the
  /// routine has no `metadata.reminderTime`, or the person switched notices
  /// off, any old schedule is cancelled.
  /// Returns plugin acknowledgement, not proof of delivery on a device.
  Future<bool> schedule(Routine routine);

  /// Cancel any pending notification for this routine id.
  /// Returns false on a platform failure so interactive callers can retry.
  Future<bool> cancel(String routineId);

  /// On app boot (or after sign-in / restore), iterate every active
  /// routine and re-call `schedule` so the OS scheduler matches our DB
  /// state. iOS / Android both wipe scheduled notifications on
  /// reinstall + many crashes, so rehydration is essential.
  Future<void> rehydrateAll();

  /// v2 L2.4 — tek bekleyen "geçmişine bak" yeniden-aktivasyon bildirimini
  /// [at] anına kurar (sabit id: her çağrı öncekini DEĞİŞTİRİR — aktivite
  /// sürdükçe an ileri kayar, aktif kullanıcı bunu hiç görmez).
  Future<void> scheduleReengagement(DateTime at);

  /// A/1: (re)arms the single finance-due reminder from the CURRENT finance
  /// owner's recurring items only, or cancels it when that owner has none.
  /// Call after an account/guest change so another owner's due timing is
  /// never kept armed.
  Future<void> rearmFinanceDue();

  /// FK1 / K5 — onaylı kayıtlardan türemiş bir hafıza olgusu varken tek bekleyen
  /// mentör bildirimini sabit metinle kurar. Sıklık kapalıysa ya da uygun olgu yoksa
  /// bekleyen bildirimi iptal eder. Hafıza ya da tercih değişince çağrılır.
  Future<void> rearmMentorNotice();

  /// LIFEOS-P0-03: cancels EVERY scheduled notification this service can
  /// own — every per-routine reminder plus the fixed one-offs
  /// (reengagement/early-window/finance-due/reflection/asset-due). Used by
  /// the "delete my data" flow; unlike [cancel] this needs no routine id
  /// enumeration first, so it still works after local routine rows are
  /// already gone.
  Future<void> cancelAll();
}

/// Test/E2E double — logs the intent but does nothing platform-side.
/// Production uses [AwesomeRoutineNotificationService] below.
class NoOpRoutineNotificationService implements RoutineNotificationService {
  NoOpRoutineNotificationService(this._db);

  final AppDatabase _db;
  final _log = Logger('NoOpRoutineNotificationService');

  @override
  Future<bool> init({bool requestPermission = true}) async {
    _log.fine('init() — noop');
    return false; // A test/no-op implementation cannot prove OS permission.
  }

  @override
  Future<bool> schedule(Routine routine) async {
    final t = _extractReminderTime(routine.metadataJson);
    if (t == null) {
      _log.fine('schedule(${routine.id}) — no reminderTime, skipping');
      return false;
    }
    _log.info(
      'schedule(${routine.id}) — would fire daily at $t (no-op until faz 1.1.2)',
    );
    return false;
  }

  @override
  Future<bool> cancel(String routineId) async {
    _log.fine('cancel($routineId) — noop');
    return false;
  }

  @override
  Future<void> scheduleReengagement(DateTime at) async {
    _log.fine('scheduleReengagement($at) — noop');
  }

  @override
  Future<void> cancelAll() async {
    _log.fine('cancelAll() — noop');
  }

  @override
  Future<void> rearmFinanceDue() async {
    _log.fine('rearmFinanceDue() — noop');
  }

  @override
  Future<void> rearmMentorNotice() async {
    _log.fine('rearmMentorNotice() — noop');
  }

  @override
  Future<void> rehydrateAll() async {
    final rows = await (_db.selectOwn(
      _db.routines,
    )..where((r) => r.deletedAt.isNull())).get();
    int withReminder = 0;
    for (final row in rows) {
      final r = RoutineMapper.fromData(row);
      final t = _extractReminderTime(r.metadataJson);
      if (t != null) {
        withReminder++;
        await schedule(r);
      }
    }
    _log.info(
      'rehydrateAll — ${rows.length} routines scanned, $withReminder with reminders',
    );
  }

  static String? _extractReminderTime(String metadataJson) {
    try {
      final decoded = jsonDecode(metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['reminderTime'];
        if (t is String && t.isNotEmpty) return t;
      }
    } catch (_) {}
    return null;
  }
}

/// Real impl backed by `awesome_notifications` (faz 1.1.2). Schedules a
/// repeating daily notification for every routine that has a
/// `metadata.reminderTime`. Handles permission, channel registration,
/// and rehydration on app boot.
class AwesomeRoutineNotificationService implements RoutineNotificationService {
  AwesomeRoutineNotificationService(this._db);

  final AppDatabase _db;
  static final _log = Logger('AwesomeRoutineNotificationService');
  static const _channelKey = 'lifeos_routines';

  /// v2 L2.4 — yeniden-aktivasyon ("geçmişine bak") daveti: ayrı, düşük
  /// önemli kanal + sabit id (tek bekleyen davet; reschedule = replace).
  static const _reengageChannelKey = 'lifeos_reengage';
  static const _reengageNotifId = 900001;

  /// v2 L2.6 — ilk-66-gün penceresi tek-seferlik dokunuşu (2. hafta).
  static const _earlyWindowNotifId = 900002;

  /// v2 L4 — finans vade hatırlatması (en yakın gelecek vade sabahı).
  static const _financeDueNotifId = 900003;

  /// v2 L4.5 — haftalık kakeibo-yansıma daveti (Pazar 20:00).
  static const _reflectionNotifId = 900004;

  /// v2 L5 — varlık vade hatırlatması (en yakın gelecek hatırlatma/garanti/
  /// sigorta tarihi sabahı).
  static const _assetDueNotifId = 900005;
  static const _mentorNoticeNotifId = 900006;

  /// Raise the number when planned texts change in a way that must not wait
  /// for the next change of a reminder. 2: plans left by the plugin before
  /// its version 1.0.0 are replaced once.
  static const _textsKey = 'reminder_texts_version';
  static const _textsVersion = 2;

  /// Context-free copy follows the stored UI override, then the device.
  static AppLocalizations _l10n() => lookupAppLocalizations(
    AppLocale.resolve([
      storedOrDeviceLocale(PlatformDispatcher.instance.locales),
    ], AppLocalizations.supportedLocales),
  );

  /// Faz 1.8: hatırlatma gövdesi mentor personasının sesinden gelir —
  /// bildirim "sistemden" değil karakterden gelince ton suçlamasız
  /// kalır (Finch pattern'i).
  /// L2-104: after the crisis card was shown, no voice pushes.
  static String _personaBody(AppLocalizations l10n) =>
      switch (CrisisPause.active
      ? MentorPersona.calm
      : MentorPersonaService.currentSync()) {
        MentorPersona.calm => l10n.routineReminderBodyCalm,
        MentorPersona.tough => l10n.routineReminderBodyTough,
        MentorPersona.stoic => l10n.routineReminderBodyStoic,
      };

  @override
  Future<bool> init({bool requestPermission = true}) async {
    try {
      final l10n = _l10n();
      await AwesomeNotifications().initialize(
        // Use the default app icon (null = resource://drawable/app_icon
        // on Android, or the bundled iOS icon).
        null,
        [
          NotificationChannel(
            channelKey: _channelKey,
            channelName: l10n.routineReminderChannelName,
            channelDescription: l10n.routineReminderChannelDesc,
            defaultColor: const Color(0xFFC86B3C),
            importance: NotificationImportance.High,
            channelShowBadge: true,
          ),
          NotificationChannel(
            channelKey: _reengageChannelKey,
            channelName: l10n.reengageChannelName,
            channelDescription: l10n.reengageChannelDesc,
            defaultColor: const Color(0xFFC86B3C),
            // Bilinçli düşük önem: dönüş daveti acil değildir (anti-nag).
            importance: NotificationImportance.Default,
            channelShowBadge: false,
          ),
        ],
        debug: false,
      );

      await _refreshPlanned();
      await _readZone();

      // Permissions are opt-in — only prompt if the caller wants an
      // interactive ask AND the user hasn't decided. Boot rehydrate passes
      // requestPermission:false so it never pre-empts onboarding's prompt;
      // channels are already set up above so already-granted users still work.
      var allowed = await AwesomeNotifications().isNotificationAllowed();
      if (requestPermission && !allowed) {
        // After an earlier refusal the system asks no more; the settings of
        // the app open instead.
        await AwesomeNotifications().requestPermissionToSendNotifications(
          openSettingsWhenDenied: true,
        );
        allowed = await AwesomeNotifications().isNotificationAllowed();
      }
      return allowed;
    } catch (e) {
      _log.warning('init failed (ignoring): $e');
      return false;
    }
  }

  /// Planned reminders carry the current texts: once per version of the texts
  /// everything planned is cancelled, also without permission and for routines
  /// that are gone; [rehydrateAll] plans what is still wanted. If cancelling
  /// fails, the next start tries again; the handler is set at every start.
  static Future<void> _refreshPlanned() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getInt(_textsKey) == _textsVersion;
      if (!current) {
        await AwesomeNotifications().cancelAll();
        await prefs.setInt(_textsKey, _textsVersion);
      }
      await AwesomeNotifications().setListeners(
        onActionReceivedMethod: onReminderAction,
      );
    } catch (e) {
      _log.warning('planned reminders not refreshed: ${e.runtimeType}');
    }
  }

  /// The app was replaced by an update while closed (Android tells it): the
  /// plugin learns whom to hand a press on "Done" to, before the app is opened
  /// once. Plans and channels stay as they are; no database is opened.
  static Future<void> listenAfterUpdate() async {
    await AwesomeNotifications().initialize(null, [], debug: false);
    await AwesomeNotifications().setListeners(
      onActionReceivedMethod: onReminderAction,
    );
  }

  /// The zone the phone is in now. The phone itself is asked: the plugin can
  /// go on giving the zone of the app's start, and planned in that one every
  /// notice keeps its old moment. Its answer is only the second choice.
  static Future<String> _zoneNow() async =>
      await readDeviceZone() ??
      await AwesomeNotifications().getLocalTimeZoneIdentifier();

  /// The plugin keeps the zone of the app's start; after a journey notices
  /// are planned by the clock the person now lives by.
  static Future<void> _readZone() async {
    try {
      AwesomeNotifications.localTimeZoneIdentifier = await _zoneNow();
    } catch (e) {
      _log.fine('time zone not read: ${e.runtimeType}');
    }
  }

  /// What the plan was made for: permission, zone and local day. When it is
  /// another one than at the last plan, everything is planned again.
  static Future<String> situation() async {
    final now = clock();
    Object? allowed, zone;
    try {
      allowed = await AwesomeNotifications().isNotificationAllowed();
      zone = await _zoneNow();
    } catch (e) {
      _log.fine('situation not read: ${e.runtimeType}');
    }
    return '$allowed|$zone|${offsetOf(now).inMinutes}|'
        '${now.year}-${now.month}-${now.day}';
  }

  /// L2-104 — the phone changed its zone while the app is closed (Android
  /// tells it): every planned notice keeps its hour on the new clock. Works
  /// without the encrypted database, from what the system holds; the next
  /// start of the app plans everything anew. A single one whose hour has
  /// passed there is taken away, not sent late.
  static Future<void> movePlanned() async {
    if (await _off()) return;
    final zone = await readDeviceZone();
    if (zone == null) return;
    final prefs = await SharedPreferences.getInstance();
    final now = clock();
    final held = await AwesomeNotificationsSchedules()
        .listScheduledNotifications();
    // First what is remembered: cut in between, no bill counts as told.
    await NoticeStore.toNewClock(prefs, now: now);
    for (final n in held) {
      final id = n.content?.id;
      final plan = n.schedule;
      if (id == null || plan is! NotificationCalendar) continue;
      if (plan.timeZone == zone) continue;
      if ((plan.year, plan.month, plan.day)
          case (final int year, final int month, final int day)
          when !DateTime(
            year,
            month,
            day,
            plan.hour ?? 0,
            plan.minute ?? 0,
            plan.second ?? 0,
          ).isAfter(now)) {
        await AwesomeNotificationsSchedules().cancelSchedule(id);
        continue;
      }
      // The same number replaces the old plan; if it fails, that one stays.
      try {
        await AwesomeNotifications().createNotification(
          content: n.content!,
          extensions: [plan..timeZone = zone],
          actionButtons: n.actionButtons,
        );
      } catch (e) {
        _log.warning('a plan stays on the old clock: ${e.runtimeType}');
      }
    }
    await NoticeStore.setPlanOffset(prefs, offsetOf(now), zone: zone, now: now);
  }

  @override
  Future<bool> schedule(Routine routine) => _scheduleRoutine(routine);

  /// [mentorNote]: taşıyıcı hatırlatmada mentör notu ([rearmMentorNotice]);
  /// "günde en fazla 1 bildirim" vaadi için ayrı bildirim yerine buraya eklenir.
  Future<bool> _scheduleRoutine(Routine routine, {String? mentorNote}) async {
    final reminder = reminderTimeOf(routine.metadataJson);
    if (reminder == null || await _off()) {
      // Make sure any stale schedule is cancelled when the reminder
      // is cleared via edit.
      return cancel(routine.id);
    }
    final parts = reminder.split(':');
    if (parts.length != 2) return false;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return false;

    final id = noticeIdOf(routine.id);
    try {
      final l10n = _l10n();
      // Only the plan: a reminder on the screen stays, with its "Done".
      await AwesomeNotificationsSchedules().cancelSchedule(id);
      final answered = await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: _channelKey,
          title: l10n.routineReminderTitle,
          body: mentorNote == null
              ? _personaBody(l10n)
              : '${_personaBody(l10n)}\n$mentorNote',
          notificationLayout: NotificationLayout.Default,
        ),
        extensions: [
          NotificationCalendar(
            hour: hour,
            minute: minute,
            second: 0,
            repeats: true,
            preciseAlarm: true,
          ),
        ],
        actionButtons: [
          NotificationActionButton(
            key: kReminderDoneKey,
            label: l10n.routineReminderActionDone,
            // With the app alive the press runs in the app itself, where
            // plugins answer; with the app closed, in the plugin's isolate.
            actionType: ActionType.SilentAction,
          ),
        ],
      );
      // Switched off while the system planned it.
      if (await _off()) {
        await cancel(routine.id);
        return false;
      }
      final created = answered || await _isPlanned(id);
      if (created) {
        _log.info('scheduled ${routine.id} at $reminder');
      } else {
        _log.warning('the system holds no reminder after planning it');
      }
      return created;
    } catch (e) {
      _log.warning('schedule(${routine.id}) failed: $e');
      return false;
    }
  }

  /// Whether the system holds the reminder. The plugin's answer alone is not
  /// trusted (before 1.0.0 it was "false" on Android for every planned notice
  /// that worked), so a "false" is checked against what is really planned.
  static Future<bool> _isPlanned(int id) async =>
      (await AwesomeNotificationsSchedules().listScheduledNotifications()).any(
        (n) => n.content?.id == id,
      );

  @override
  Future<bool> cancel(String routineId) async {
    final id = noticeIdOf(routineId);
    try {
      await AwesomeNotifications().cancel(id);
      return true;
    } catch (e) {
      _log.fine('cancel($routineId) noop / failed: $e');
      return false;
    }
  }

  /// Set while the app runs: a press can be written at once.
  static void Function()? onDonePressed;

  @visibleForTesting
  static DateTime Function() clock = DateTime.now;

  /// The offset of the phone's zone; another one after a journey and when
  /// summer time begins or ends.
  @visibleForTesting
  static Duration Function(DateTime) offsetOf = _offset;
  static Duration _offset(DateTime d) => d.timeZoneOffset;

  /// Days with a date the person set, also those the system is not told of
  /// yet: only the nearest is planned, but invitations keep off all of them.
  List<DateTime> _financeDays = const [];
  List<DateTime> _assetDays = const [];

  /// Nine in the morning of a due date, when its notice comes.
  static DateTime _dueAt(DateTime d) => DateTime(d.year, d.month, d.day, 9);

  Future<void> _planning = Future<void>.value();

  /// Switched off, or everything is being erased.
  static Future<bool> _off() async =>
      BackupLifecycle.isWiping ||
      NoticeStore.isOff(await SharedPreferences.getInstance());

  /// One plan after the other: start, return and account change may meet.
  @override
  Future<void> rehydrateAll() => _inTurn(_rehydrate);

  Future<void> _inTurn(Future<void> Function() plan) {
    final run = _planning.then((_) => plan());
    _planning = run.then((_) {}, onError: (Object _) {});
    return run;
  }

  Future<void> _rehydrate() async {
    if (BackupLifecycle.isWiping) return;
    if (await _off()) {
      // Also what another part planned meanwhile.
      await _cancelPlanned();
      return;
    }
    // Faz 1.7: skip the DB scan + reschedule loop entirely when the user
    // hasn't granted notification permission — rehydration would be pure
    // overhead (every schedule() call below would fail at the OS level
    // anyway). Fails OPEN on an inconclusive permission check (still try)
    // so a transient plugin glitch never blocks a legitimate rehydrate.
    var allowed = true;
    try {
      allowed = await AwesomeNotifications().isNotificationAllowed();
    } catch (e) {
      _log.fine('rehydrateAll — permission check failed, proceeding: $e');
    }
    final prefs = await SharedPreferences.getInstance();
    if (!allowed) {
      // What the phone does not let through takes no room.
      await NoticeStore.forgetPlanned(prefs, now: clock());
      _log.fine('rehydrateAll — notifications not permitted, skipping');
      return;
    }

    await _readZone();
    // Every invitation chooses anew below, in the order of this method.
    await NoticeStore.forgetPlanned(prefs, now: clock());
    await NoticeStore.setPlanOffset(
      prefs,
      offsetOf(clock()),
      zone: AwesomeNotifications.localTimeZoneIdentifier,
      now: clock(),
    );

    final rows = await _db.selectOwn(_db.routines).get();
    int scheduled = 0;
    for (final row in rows) {
      final r = RoutineMapper.fromData(row);
      if (row.deletedAt == null && reminderTimeOf(r.metadataJson) != null) {
        await schedule(r);
        scheduled++;
      } else {
        // Deleted, or its time taken away, while nobody told the system.
        await cancel(r.id);
      }
    }
    _log.info('rehydrateAll — $scheduled reminders re-armed');

    // Dates the person set come first: invitations keep off their days.
    await _rearmFinanceDue();
    await _rearmAssetDue();

    // v2 L4.5: haftalık kakeibo-yansıma — Pazar 20:00'a tek davet; her boot
    // ileri kurulur (idempotent re-arm), geçmişe asla kurulmaz.
    try {
      final l10n = _l10n();
      await _invite(
        id: _reflectionNotifId,
        everyDays: 7,
        title: l10n.financeReflectNotifTitle,
        body: l10n.financeReflectNotifBody,
        at: weeklyReflectionFireTime(now: clock()),
        label: 'weekly-reflection',
      );
    } catch (e) {
      _log.fine('reflection scheduling skipped: $e');
    }

    // v2 L2.4: yeniden-aktivasyon davetini son GERÇEK log tarihine göre
    // ileri kur (aktivite sürdükçe hiç ateşlenmez; pasiflikte 7. günde
    // "geçmişine bak" der — tekrar-logla baskısı değil).
    try {
      final lastRow =
          await (_db.selectOwn(_db.routineLogs)
                ..orderBy([(l) => OrderingTerm.desc(l.date)])
                ..limit(1))
              .getSingleOrNull();
      final last = lastRow == null ? null : DateTime.tryParse(lastRow.date);
      await scheduleReengagement(
        reengagementFireTime(now: clock(), lastLogDate: last),
      );
    } catch (e) {
      _log.fine('reengagement scheduling skipped: $e');
    }

    // v2 L2.6: ilk-66-gün penceresi — onboarding'den 14 gün sonra tek
    // seferlik affedici dokunuş (an geçmişse hiç kurulmaz).
    try {
      final ob = await (_db.select(
        _db.onboardingStates,
      )..limit(1)).getSingleOrNull();
      final touchAt = earlyWindowTouchTime(
        now: clock(),
        onboardingCompletedAt: ob?.completedAt,
      );
      if (touchAt != null) {
        final l10n = _l10n();
        await _invite(
          id: _earlyWindowNotifId,
          title: l10n.earlyWindowTitle,
          body: l10n.earlyWindowBody,
          at: touchAt,
          label: 'early-window',
        );
      } else {
        // Its time has passed; the one moved to a later hour goes too.
        await _dropOneOff(_earlyWindowNotifId);
      }
    } catch (e) {
      _log.fine('early-window scheduling skipped: $e');
    }

    await rearmMentorNotice();
  }

  Future<void> _rearmAssetDue() async {
    // v2 L5: varlık vade hatırlatması — aktif hatırlatmaların dueDate'i +
    // tüm varlıkların garanti/sigorta tarihleri arasından en yakın GELECEK
    // tarih. Detay ekranındaki hatırlatma bölümü asıl yüzeydir; bu nazik bir
    // yedek — bildirim hiçbir şey KAYDETMEZ, spesifik varlık adı vermez.
    try {
      final now = clock();
      final prefs = await SharedPreferences.getInstance();
      // After a journey west a morning that was told can lie ahead once more.
      final come = {
        for (final t in NoticeStore.times(prefs, now: now))
          if (t.id == _assetDueNotifId && t.come) t.at,
      };
      final days = <DateTime>[];
      DateTime? earliest;
      void consider(String? iso) {
        if (iso == null) return;
        final d = DateTime.tryParse(iso);
        if (d == null || !_dueAt(d).isAfter(now)) return;
        days.add(_dueAt(d));
        if (come.contains(_dueAt(d))) return;
        if (earliest == null || d.isBefore(earliest!)) earliest = d;
      }

      final rows = ThingRows(_db);
      final who = OwnerAtWrite.now();
      for (final r in await rows.reminders(who)) {
        consider(r.dueDate);
      }

      for (final a in await rows.things(who)) {
        consider(a.warrantyUntil);
        consider(a.insuranceRenewal);
      }

      _assetDays = days;
      if (earliest != null) {
        final l10n = _l10n();
        await _armOneOff(
          id: _assetDueNotifId,
          title: l10n.assetsDueNotifTitle,
          body: l10n.assetsDueNotifBody,
          at: assetDueFireTime(now: now, dueDate: earliest!),
          label: 'asset-due',
        );
      } else {
        await _dropOneOff(_assetDueNotifId);
      }
    } catch (e) {
      _log.fine('asset-due scheduling skipped: $e');
    }
  }

  @override
  Future<void> rearmMentorNotice() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final fireAt = mentorNoticeFireTime(
        now: clock(),
        frequency: MentorNoticePreferences.read(prefs),
      );
      final enabled = MemoryCategoryPreferences.enabledIn(prefs);
      final fact = fireAt == null
          ? null
          : pickMentorNoticeFact(
              MemoryFactsService().all(),
              fireAt: fireAt,
              enabledSensitive: enabled,
            );
      final l10n = _l10n();
      // Only that there is something to read; the sentence stands in the app.
      final body = fact == null || mentorNoticeSampleSize(fact) == null
          ? null
          : l10n.mentorNoticeBody;

      // "Günde en fazla 1 bildirim": rutin hatırlatması varsa not ayrı
      // gitmez, mentör saatine en yakın hatırlatmanın metnine eklenir.
      final reminders = <String, Routine>{};
      final minutes = <String, int>{};
      final rows = await (_db.selectOwn(
        _db.routines,
      )..where((r) => r.deletedAt.isNull())).get();
      for (final row in rows) {
        final r = RoutineMapper.fromData(row);
        final parts = reminderTimeOf(r.metadataJson)?.split(':');
        final h = parts?.length == 2 ? int.tryParse(parts![0]) : null;
        final m = parts?.length == 2 ? int.tryParse(parts![1]) : null;
        if (h == null || m == null) continue;
        reminders[r.id] = r;
        minutes[r.id] = h * 60 + m;
      }
      final carrier = mentorNoticeCarrier(minutes);
      if (CrisisPause.active &&
          MentorPersonaService.currentSync() != MentorPersona.calm) {
        for (final r in reminders.values) {
          if (r.id != carrier) await _scheduleRoutine(r);
        }
      }
      if (carrier != null) {
        final merge =
            body != null &&
            mentorNoticeMergesIntoRoutine(MentorNoticePreferences.read(prefs));
        await _scheduleRoutine(
          reminders[carrier]!,
          mentorNote: merge ? body : null,
        );
        if (merge) {
          await _dropOneOff(_mentorNoticeNotifId);
          _log.fine('mentor notice merged into routine reminder');
          return;
        }
        // Haftalık: taşıyıcı notsuz kalır; not aşağıda kendi gününe kurulur.
      }

      if (fireAt == null || body == null) {
        await _dropOneOff(_mentorNoticeNotifId);
        _log.fine('mentor notice cancelled (off or nothing grounded)');
        return;
      }
      await _invite(
        id: _mentorNoticeNotifId,
        everyDays:
            MentorNoticePreferences.read(prefs) == MentorNoticeFrequency.weekly
            ? 7
            : 1,
        title: l10n.mentorNoticeTitle,
        body: body,
        at: fireAt,
        label: 'mentor-notice',
      );
    } catch (e) {
      _log.fine('mentor notice scheduling skipped: $e');
    }
  }

  @override
  Future<void> scheduleReengagement(DateTime at) => _invite(
    id: _reengageNotifId,
    title: _l10n().reengageTitle,
    body: _l10n().reengageBody,
    at: at,
    label: 'reengagement',
  );

  @override
  Future<void> rearmFinanceDue() => _inTurn(_rearmFinanceDue);

  Future<void> _rearmFinanceDue() async {
    final owner = FinanceOwner.tryCapture();
    try {
      if (owner == null) {
        _financeDays = const [];
        await _dropOneOff(_financeDueNotifId);
        await NoticeStore.tellAt(
          await SharedPreferences.getInstance(),
          const [],
          null,
          now: clock(),
        );
        return;
      }
      // L2-229: an owner whose rows are records is read from there.
      final records = SingleStoreRows(_db, _db.subscriptions);
      final subs = await records.holds(owner.ref)
          ? [
              for (final s in await records.active(owner.ref))
                if (s.nextChargeDate != null) s,
            ]
          : await (_db.select(_db.subscriptions)
                  ..where((t) => t.ownerRef.equals(owner.ref))
                  ..where((t) => t.deletedAt.isNull())
                  ..where((t) => t.nextChargeDate.isNotNull()))
                .get();
      // A newer call owns the new finance owner's reminder.
      if (!owner.isCurrent) return;
      final now = clock();
      final prefs = await SharedPreferences.getInstance();
      final told = NoticeStore.told(prefs, now: now);
      final waiting = <int, DateTime>{};
      final days = <DateTime>[];
      DateTime? earliest;
      for (final s in subs) {
        final d = DateTime.tryParse(s.nextChargeDate!);
        if (d == null) continue;
        final due = _dueAt(d);
        final bill = noticeIdOf('${owner.ref}|${s.id}|${s.nextChargeDate}');
        if (due.isAfter(now)) days.add(due);
        // After a journey west its morning can lie ahead once more.
        if (told.contains(bill)) continue;
        if (!due.isAfter(now) &&
            due.isBefore(DateTime(now.year, now.month, now.day - 13))) {
          // From then on the card in the app shows it.
          continue;
        }
        final at = financeDueFireTime(now: now, dueDate: d);
        waiting[bill] = at;
        if (earliest == null || at.isBefore(earliest)) earliest = at;
      }
      _financeDays = days;
      // Before the bills are marked: what fails here marks none.
      final l10n = _l10n();
      await NoticeStore.tellAt(
        prefs,
        [
          for (final MapEntry(:key, :value) in waiting.entries)
            if (value == earliest) key,
        ],
        earliest,
        now: now,
      );
      if (earliest == null) {
        await _dropOneOff(_financeDueNotifId);
        return;
      }
      final armed = await _armOneOff(
        id: _financeDueNotifId,
        title: l10n.financeDueNotifTitle,
        body: l10n.financeDueNotifBody,
        at: earliest,
        label: 'finance-due',
      );
      if (!armed) {
        // Switched off or not taken: nobody is told, so it is told later.
        await NoticeStore.tellAt(prefs, const [], null, now: now);
      }
      if (!owner.isCurrent) {
        // The owner changed while the native arm was in flight: revoke the
        // stale timing, then arm again for whoever is current now.
        await _dropOneOff(_financeDueNotifId);
        unawaited(rearmFinanceDue());
      }
    } catch (e) {
      _log.fine('finance-due scheduling skipped: $e');
    }
  }

  /// One account leaves the phone: the switch belongs to the phone, and a
  /// press may be another account's.
  @override
  Future<void> cancelAll() => _cancelPlanned();

  /// Veri tabanı olmadan da çalışır: tam silme (L2-013) sağlayıcılar
  /// kapalıyken çağırır. Hata atmaz.
  static Future<void> cancelEverything() async {
    try {
      await AwesomeNotifications().cancelAll();
      _log.info('cancelAll — every scheduled notification cancelled');
    } catch (e) {
      _log.warning('cancelAll failed: $e');
    }
    try {
      await NoticeStore.clear(await SharedPreferences.getInstance());
    } catch (e) {
      _log.warning('notice store not cleared: ${e.runtimeType}');
    }
  }

  /// Nothing planned is left; the switch, the presses and what has come stay.
  static Future<void> _cancelPlanned() async {
    try {
      await AwesomeNotifications().cancelAll();
      await NoticeStore.forgetPlanned(
        await SharedPreferences.getInstance(),
        now: clock(),
      );
    } catch (e) {
      _log.warning('planned notices not cancelled: ${e.runtimeType}');
    }
  }

  /// Plans an invitation where the week and the day have room
  /// ([invitationTime]); without room it is cancelled.
  Future<void> _invite({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String label,
    int everyDays = 1,
  }) async {
    final now = clock();
    final prefs = await SharedPreferences.getInstance();
    final others = [
      for (final t in NoticeStore.times(prefs, now: now))
        // An own time that has come counts, the own plan is replaced.
        if (t.id != id || t.come) t,
    ];
    bool due(PlannedNotice t) =>
        t.id == _financeDueNotifId || t.id == _assetDueNotifId;
    final free = invitationTime(
      at,
      now: now,
      everyDays: everyDays,
      invited: [
        for (final t in others)
          if (!due(t)) t.at,
      ],
      due: [
        ..._financeDays,
        ..._assetDays,
        for (final t in others)
          if (due(t)) t.at,
      ],
    );
    if (free == null) return _dropOneOff(id);
    await _armOneOff(id: id, title: title, body: body, at: free, label: label);
  }

  static Future<void> _dropOneOff(int id) async {
    await AwesomeNotifications().cancel(id);
    await NoticeStore.plan(
      await SharedPreferences.getInstance(),
      id,
      null,
      now: clock(),
    );
  }

  /// Nazik kanalda tek-seferlik bildirim kurar; aynı [id] ile tekrar çağrı
  /// öncekini değiştirir (idempotent re-arm). False: nothing is planned.
  Future<bool> _armOneOff({
    required int id,
    required String title,
    required String body,
    required DateTime at,
    required String label,
  }) async {
    try {
      if (await _off()) {
        await _dropOneOff(id);
        return false;
      }
      final taken = await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: _reengageChannelKey,
          title: title,
          body: body,
          notificationLayout: NotificationLayout.Default,
        ),
        extensions: [
          NotificationCalendar.fromDate(
            date: at,
            preciseAlarm: false,
            allowWhileIdle: false,
          ),
        ],
      );
      // Not taken, or switched off while the system planned it.
      if (!(taken || await _isPlanned(id)) || await _off()) {
        await _dropOneOff(id);
        return false;
      }
      await NoticeStore.plan(
        await SharedPreferences.getInstance(),
        id,
        at,
        now: clock(),
      );
      _log.info('$label invite armed for $at');
      return true;
    } catch (e) {
      _log.warning('$label scheduling failed: $e');
      return false;
    }
  }

  /// Awesome Notifications requires a non-negative 32-bit int id; we
  /// hash the UUID string deterministically so the same routine always
  /// maps to the same notification id (idempotent reschedule + cancel).
  static int noticeIdOf(String routineId) {
    int hash = 0;
    for (final code in routineId.codeUnits) {
      hash = (hash * 31 + code) & 0x7FFFFFFF;
    }
    return hash;
  }

  /// `HH:mm` of the routine's reminder, or null.
  static String? reminderTimeOf(String metadataJson) =>
      NoOpRoutineNotificationService._extractReminderTime(metadataJson);
}

/// Production override target. Returns the awesome_notifications impl;
/// tests can override to a no-op via Riverpod's `overrideWithProvider`.
final routineNotificationServiceProvider = Provider<RoutineNotificationService>(
  (ref) {
    final db = ref.watch(appDatabaseProvider);
    final service = AwesomeRoutineNotificationService(db);
    // L2-103: once the crisis card was shown, the mentor note already
    // planned is cancelled at once (rearm sees the pause).
    CrisisPause.bind(service.rearmMentorNotice);
    return service;
  },
);
