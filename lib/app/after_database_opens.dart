import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/account_rows_follow.dart';
import 'package:lifeos/app/notices_follow.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/error/error_handler.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';

/// Faz 1.7: re-arms every persisted routine's reminder notification on app
/// boot. [RoutineNotificationService.rehydrateAll] itself is idempotent
/// (cancel-then-recreate per routine, reusing the same [schedule] path the
/// routine builder and onboarding use) and no-ops when notification
/// permission isn't granted — so it's safe to call unconditionally on every
/// launch, not just after onboarding.
///
/// Local storage is intentionally NOT opened in main's `bootstrap()` —
/// `BootScreen` (mounted by `runApp`) owns `HiveService.init()` plus the
/// plaintext→encrypted DB migration (`DatabaseBootManager` /
/// `MigrationOrchestrator`), which must finish before anything queries
/// `AppDatabase`. Querying earlier could race that migration (Drift's lazy
/// connection would create the encrypted file on first touch, making the
/// migrator believe migration already happened). So this waits for
/// [DatabaseBootManager.opened] before touching the routines table: a failed
/// boot (RecoveryScreen) that opens after a retry counts too.
///
/// The home widget and the daily clean-up of deleted memory facts follow in the
/// same turn, once per launch.
Future<void> runAfterDatabaseOpens(ProviderContainer container) async {
  try {
    // init() is otherwise only called from the onboarding "enable
    // reminders" step. On relaunch (no onboarding replay) the notification
    // CHANNEL must be re-created before rehydrate can schedule — but pass
    // requestPermission:false so this boot path never fires the OS permission
    // prompt out of context (onboarding still owns the contextual ask).
    // Idempotent by contract, internally try/catch-guarded.
    await container
        .read(routineNotificationServiceProvider)
        .init(requestPermission: false);

    // init() may have cancelled everything planned: also a start that needs
    // a retry or a long migration plans the reminders again.
    await DatabaseBootManager.opened;
    // Read only now: a retry opens a new database.
    final notifSvc = container.read(routineNotificationServiceProvider);
    final situation = await AwesomeRoutineNotificationService.situation();
    await container.read(accountRowsFollowProvider).start();
    // L2-104: later changes and presses on "Done" need no new start.
    unawaited(container.read(noticesFollowProvider).start(situation));
    // A/1: the finance-due reminder follows the current finance owner.
    // Deferred one turn so the account lifetime has already moved on.
    ScopeService.changes.addListener(
      () => Future<void>(notifSvc.rearmFinanceDue),
    );
    // v2 L9.2 — widget canlı kalsın: soğuk boot'ta bir kez ana ekran
    // widget'ını günceller (fire-and-forget, hatası burayı etkilemez).
    unawaited(container.read(homeWidgetServiceProvider).updateToday());
    // YENİ-61c: silinen hafıza olgularının 30 günlük süresi (günde en çok
    // bir kez). Hive ancak açılış başarılı olunca açıktır; hata açılışı
    // düşürmez, sonraki açılışta yeniden denenir.
    unawaited(
      container
          .read(memoryFactsServiceProvider)
          .purgeIfDue()
          .then((_) {}, onError: (Object _) {}),
    );
  } catch (e, s) {
    ErrorHandler.handle(e, s);
    if (kDebugMode) {
      debugPrint('[Notifications] rehydrate failed (graceful): $e');
    }
  }
}
