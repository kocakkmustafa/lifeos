import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/notices_zone_changed.dart';
import 'package:lifeos/app/reminder_done.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// L2-104 — notices follow what happens while the app is open or in the
/// background: a press on "Done" is written, and when the permission, the
/// time zone or the local day is another one than at the last plan,
/// everything is planned again. The same after a change of the rows notices
/// come from: a deleted routine loses its reminder, a new due date gets its
/// notice. Before, only a cold start did that.
class NoticesFollow {
  NoticesFollow(this._container, {this.settle = const Duration(seconds: 2)});

  final ProviderContainer _container;

  /// Rows often change several at a time (sync, a restored backup).
  final Duration settle;
  AppLifecycleListener? _life;
  StreamSubscription<Object?>? _rows;
  Timer? _soon;
  bool _disposed = false;
  String? _planned;
  Future<void> _last = Future<void>.value();

  /// After the start has planned: [situation] is the one it planned for.
  Future<void> start(String situation) {
    _planned = situation;
    if (_life == null) {
      _life = AppLifecycleListener(onResume: _again);
      ScopeService.changes.addListener(_onAccount);
      AwesomeRoutineNotificationService.onDonePressed = _again;
      kNoticeZoneChannel.setMethodCallHandler((_) async => _again());
      final db = _container.read(appDatabaseProvider);
      _rows = db
          .tableUpdates(
            TableUpdateQuery.onAllTables([
              db.routines,
              db.subscriptions,
              db.assetReminders,
              db.physicalAssets,
              // L2-229: where the rows of a handed-over owner are.
              db.records,
            ]),
          )
          .listen((_) {
            _planned = null;
            _soon?.cancel();
            _soon = Timer(settle, _again);
          });
    }
    return onReturn();
  }

  void _again() => unawaited(onReturn());

  /// A/1: the bills' notice follows the current finance owner. One turn later,
  /// so that the account lifetime has already moved on.
  void _onAccount() {
    unawaited(
      Future<void>(() async {
        if (_disposed) return;
        await _container
            .read(routineNotificationServiceProvider)
            .rearmFinanceDue();
      }),
    );
    _again();
  }

  void dispose() {
    _life?.dispose();
    _soon?.cancel();
    unawaited(_rows?.cancel());
    _disposed = true;
    ScopeService.changes.removeListener(_onAccount);
    if (AwesomeRoutineNotificationService.onDonePressed == _again) {
      AwesomeRoutineNotificationService.onDonePressed = null;
      kNoticeZoneChannel.setMethodCallHandler(null);
    }
  }

  /// One after the other; an error is left to the next return.
  Future<void> onReturn() =>
      _last = _last.then((_) => _run()).catchError((Object e) {
        debugPrint('NoticesFollow: put off: ${e.runtimeType}');
      });

  Future<void> _run() async {
    if (_disposed || BackupLifecycle.isWiping) return;
    final now = await AwesomeRoutineNotificationService.situation();
    if (now != _planned) {
      // Before the plan: rows changed while it runs ask for another one.
      _planned = now;
      try {
        await _container
            .read(routineNotificationServiceProvider)
            .rehydrateAll();
      } catch (_) {
        _planned = null;
        rethrow;
      }
    }
    if (_disposed || BackupLifecycle.isWiping) return;
    await writeRemindersDone(_container);
  }
}

/// Starts it, and again after an erasure or an export made every provider new:
/// both happen while the app goes on.
void followNotices(ProviderContainer container, String situation) {
  unawaited(container.read(noticesFollowProvider).start(situation));
  PrivateDataResources.register(_FollowAgain(container));
}

class _FollowAgain implements PrivateDataResource {
  _FollowAgain(this._container);

  final ProviderContainer _container;

  @override
  Future<void> closeForErasure() async {}

  @override
  Future<void> reopenAfterErasure() async {}

  // One turn later: the others are asked in the same turn.
  @override
  void invalidatePrivateState() => unawaited(
    Future<void>(() async {
      await _container.read(accountRowsFollowProvider).start();
      await _container.read(noticesFollowProvider).start('');
    }).catchError((Object e) {
      debugPrint('NoticesFollow: not started again: ${e.runtimeType}');
    }),
  );

  @override
  bool operator ==(Object other) =>
      other is _FollowAgain && identical(other._container, _container);

  @override
  int get hashCode => identityHashCode(_container);
}

final noticesFollowProvider = Provider<NoticesFollow>((ref) {
  final follow = NoticesFollow(ref.container);
  ref.onDispose(follow.dispose);
  return follow;
});
