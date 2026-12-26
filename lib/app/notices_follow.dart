import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/reminder_done.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// L2-104 — notices follow what happens while the app is open or in the
/// background: a press on "Done" is written, and when the permission, the
/// time zone or the local day is another one than at the last plan,
/// everything is planned again. Before, only a cold start did that.
class NoticesFollow {
  NoticesFollow(this._container);

  final ProviderContainer _container;
  AppLifecycleListener? _life;
  String? _planned;
  Future<void> _last = Future<void>.value();

  /// After the start has planned: [situation] is the one it planned for.
  Future<void> start(String situation) {
    _planned = situation;
    _life ??= AppLifecycleListener(onResume: () => unawaited(onReturn()));
    return onReturn();
  }

  void dispose() => _life?.dispose();

  /// One after the other; an error is left to the next return.
  Future<void> onReturn() =>
      _last = _last.then((_) => _run()).catchError((Object e) {
        debugPrint('NoticesFollow: put off: ${e.runtimeType}');
      });

  Future<void> _run() async {
    if (BackupLifecycle.isWiping) return;
    final now = await AwesomeRoutineNotificationService.situation();
    if (now != _planned) {
      await _container.read(routineNotificationServiceProvider).rehydrateAll();
      _planned = now;
    }
    if (BackupLifecycle.isWiping) return;
    await writeRemindersDone(_container);
  }
}

final noticesFollowProvider = Provider<NoticesFollow>((ref) {
  final follow = NoticesFollow(ref.container);
  ref.onDispose(follow.dispose);
  return follow;
});
