// Age lock: account deletion is reachable from the lock screen itself, with
// the same confirmation, failure screen and new attempt as in Settings.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/onboarding/age_gate_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

/// Answers each deletion request with the next scripted result.
class _ScriptedDeletion extends Fake implements AccountDeletionService {
  _ScriptedDeletion(this.results);

  final List<Object> results;
  int calls = 0;
  int localWipes = 0;
  Object? localWipeFailure;

  @override
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    Directory? documentsDir,
  }) async {
    expect(userId, isNull, reason: 'only the guest area');
    localWipes++;
    if (localWipeFailure case final failure?) throw failure;
    return const LocalWipeReceipt(
      databaseFilesDeleted: 0,
      secureKeysCleared: false,
      providerCredentials: [],
      ownerRecordsDeleted: 2,
    );
  }

  @override
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    bool afterFreshSignIn = false,
    String? idempotencyKeyOverride,
    Directory? documentsDir,
  }) async {
    final result = results[calls++];
    if (result is AccountDeletionReceipt) return result;
    throw result;
  }
}

const _confirmed = AccountDeletionReceipt(
  idempotencyKey: 'synthetic-receipt',
  remoteSucceeded: true,
  localWipe: LocalWipeReceipt(
    databaseFilesDeleted: 0,
    secureKeysCleared: true,
    providerCredentials: [],
  ),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;

  Future<(GoRouter, AppLocalizations)> pumpLocked(
    WidgetTester t,
    _ScriptedDeletion service, {
    SafetyTraceAuth? auth,
    bool sessionRead = true,
  }) async {
    await t.runAsync(() async {
      dir = Directory.systemTemp.createTempSync('age_gate_delete_');
      await HiveService.initForTesting(dir.path);
      await HiveService.writeAgeDeclaration('under18');
    });
    addTearDown(() async {
      await t.runAsync(() async {
        await Hive.close();
        if (dir.existsSync()) dir.deleteSync(recursive: true);
      });
    });
    t.view.physicalSize = const Size(800, 2000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      initialLocation: '/age-gate',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('ROOT')),
        GoRoute(
          path: '/age-gate',
          builder: (_, _) => AgeGateScreen(
            openSignInForAccountDeletion: (_) async =>
                fail('no fresh sign-in expected'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          authServiceProvider.overrideWithValue(auth ?? SafetyTraceAuth([])),
          accountDeletionServiceProvider.overrideWithValue(service),
          sessionReadProvider.overrideWithValue(() async => sessionRead),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
        ),
      ),
    );
    await t.pumpAndSettle();
    final l10n = AppLocalizations.of(
      t.element(find.byKey(const Key('ageGateLocked'))),
    )!;
    return (router, l10n);
  }

  Future<void> confirmDeletion(WidgetTester t, AppLocalizations l10n) async {
    await t.tap(find.byKey(const Key('ageGateDeleteAccount')));
    await t.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(find.text(l10n.settingsDeleteDialogTitle), findsOneWidget);
    await t.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      l10n.settingsDeleteConfirmWord,
    );
    await t.pump();
    await t.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(
          ElevatedButton,
          l10n.settingsDeleteAccountButton,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('the lock offers export and deletion, nothing else', (t) async {
    final service = _ScriptedDeletion([_confirmed]);
    await pumpLocked(t, service);
    expect(find.byKey(const Key('ageGateExport')), findsOneWidget);
    expect(find.byKey(const Key('ageGateDeleteAccount')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('ageGateLocked')),
        matching: find.byType(InkWell),
      ),
      findsNWidgets(2),
    );
    expect(service.calls, 0);
  });

  testWidgets('deletion from the lock: failure screen, then a new attempt', (
    t,
  ) async {
    final service = _ScriptedDeletion([
      const AccountRemoteDeletionFailed(),
      _confirmed,
    ]);
    final (router, l10n) = await pumpLocked(t, service);
    await confirmDeletion(t, l10n);
    expect(service.calls, 1);
    expect(find.byKey(const Key('accountDeletionNotDone')), findsOneWidget);
    expect(find.text(l10n.settingsDeleteNotDoneTitle), findsOneWidget);
    expect(find.text(l10n.settingsDeleteNotDoneBody), findsOneWidget);
    // The lock screen is still there under the failure screen.
    expect(find.byKey(const Key('ageGateLocked')), findsOneWidget);
    expect(HiveService.readAgeDeclaration(), 'under18');

    await t.tap(find.byKey(const Key('accountDeletionTryAgain')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 50));
    expect(service.calls, 2);
    expect(find.text(l10n.settingsAccountDeletedSnack), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(t.takeException(), isNull);
  });

  testWidgets('closing the failure screen keeps the lock and its data', (
    t,
  ) async {
    final service = _ScriptedDeletion([const AccountRemoteDeletionFailed()]);
    final (router, l10n) = await pumpLocked(t, service);
    await confirmDeletion(t, l10n);
    await t.tap(find.text(l10n.close));
    await t.pumpAndSettle();
    expect(service.calls, 1);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byKey(const Key('ageGateLocked')), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/age-gate');
    expect(HiveService.readAgeDeclaration(), 'under18');
  });

  testWidgets('a new attempt never deletes an account that was not confirmed', (
    t,
  ) async {
    final auth = SafetyTraceAuth([]);
    final service = _ScriptedDeletion([
      const AccountRemoteDeletionFailed(),
      _confirmed,
    ]);
    final (router, l10n) = await pumpLocked(t, service, auth: auth);
    await confirmDeletion(t, l10n);
    expect(find.byKey(const Key('accountDeletionNotDone')), findsOneWidget);
    // Another account became current while the failure screen was open.
    auth.userId = 'synthetic-safety-B';
    await t.tap(find.byKey(const Key('accountDeletionTryAgain')));
    await t.pumpAndSettle();
    expect(service.calls, 1);
    expect(find.text(l10n.settingsDeleteOtherAccountNow), findsOneWidget);
    expect(find.text(l10n.settingsAccountDeletedSnack), findsNothing);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/age-gate');
    expect(HiveService.readAgeDeclaration(), 'under18');
  });

  testWidgets('another account before the confirmation: nothing starts', (
    t,
  ) async {
    final auth = SafetyTraceAuth([]);
    final service = _ScriptedDeletion([_confirmed]);
    final (_, l10n) = await pumpLocked(t, service, auth: auth);
    await t.tap(find.byKey(const Key('ageGateDeleteAccount')));
    await t.pumpAndSettle();
    auth.userId = 'synthetic-safety-B';
    final dialog = find.byType(AlertDialog);
    await t.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      l10n.settingsDeleteConfirmWord,
    );
    await t.pump();
    await t.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(
          ElevatedButton,
          l10n.settingsDeleteAccountButton,
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(service.calls, 0);
    expect(find.text(l10n.settingsDeleteOtherAccountNow), findsOneWidget);
  });

  testWidgets('a marker that stays says the deletion is not confirmed, never '
      'that the phone was not erased or that nothing was deleted', (t) async {
    final service = _ScriptedDeletion([const AccountWipeMarkerStuck()]);
    final (_, l10n) = await pumpLocked(t, service);
    await confirmDeletion(t, l10n);
    expect(service.calls, 1);
    expect(find.byKey(const Key('accountDeletionNotDone')), findsNothing);
    expect(find.text(l10n.settingsDeleteUnconfirmedSnack), findsOneWidget);
    expect(
      find.text(l10n.settingsAccountDeleteFailedSnack(l10n.genericError)),
      findsNothing,
    );
  });

  group('a person without an account on the lock', () {
    Future<AppLocalizations> pumpGuest(
      WidgetTester t,
      _ScriptedDeletion service,
    ) async {
      final (_, l10n) = await pumpLocked(
        t,
        service,
        auth: SafetyTraceAuth([], userId: null),
      );
      return l10n;
    }

    Future<Finder> openErase(WidgetTester t) async {
      await t.tap(find.byKey(const Key('ageGateEraseGuestData')));
      await t.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      return dialog;
    }

    Finder eraseButton(Finder dialog, AppLocalizations l10n) => find.descendant(
      of: dialog,
      matching: find.widgetWithText(ElevatedButton, l10n.guestEraseButton),
    );

    Future<void> typeWordAndErase(
      WidgetTester t,
      Finder dialog,
      AppLocalizations l10n,
    ) async {
      await t.enterText(
        find.descendant(of: dialog, matching: find.byType(TextField)),
        l10n.settingsDeleteConfirmWord,
      );
      await t.pump();
      await t.tap(eraseButton(dialog, l10n));
      await t.pumpAndSettle();
    }

    testWidgets('is offered to erase this phone, not an account that '
        'cannot be verified', (t) async {
      final service = _ScriptedDeletion([]);
      final l10n = await pumpGuest(t, service);
      expect(find.byKey(const Key('ageGateDeleteAccount')), findsNothing);
      expect(find.byKey(const Key('ageGateEraseGuestData')), findsOneWidget);
      // The third one signs in first (test/app/age_lock_sign_in_test.dart).
      expect(find.byKey(const Key('ageGateSignInToDelete')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('ageGateLocked')),
          matching: find.byType(InkWell),
        ),
        findsNWidgets(3),
      );
      final dialog = await openErase(t);
      expect(find.text(l10n.guestEraseDialogIntro), findsOneWidget);
      expect(find.text(l10n.guestEraseDialogBulletBackups), findsOneWidget);
      expect(
        find.text(l10n.settingsAccountOwnerDeletionUnavailable),
        findsNothing,
      );
      // Nothing before the typed word.
      expect(
        t.widget<ElevatedButton>(eraseButton(dialog, l10n)).onPressed,
        isNull,
      );
      await t.tap(find.text(l10n.settingsCancelButton));
      await t.pumpAndSettle();
      expect(service.localWipes, 0);
      expect(service.calls, 0);
    });

    testWidgets('not known who is signed in: only the export', (t) async {
      await pumpLocked(
        t,
        _ScriptedDeletion([]),
        auth: SafetyTraceAuth([], userId: null),
        sessionRead: false,
      );
      expect(find.byKey(const Key('ageGateExport')), findsOneWidget);
      expect(find.byKey(const Key('ageGateEraseGuestData')), findsNothing);
      expect(find.byKey(const Key('ageGateDeleteAccount')), findsNothing);
      expect(find.byKey(const Key('ageGateSignInToDelete')), findsNothing);
    });

    testWidgets('erases only after the typed word, once', (t) async {
      final service = _ScriptedDeletion([]);
      final l10n = await pumpGuest(t, service);
      final dialog = await openErase(t);
      await typeWordAndErase(t, dialog, l10n);
      expect(service.localWipes, 1);
      expect(service.calls, 0, reason: 'no account deletion request');
      expect(find.text(l10n.guestErasedSnack), findsOneWidget);
      expect(find.byKey(const Key('ageGateLocked')), findsOneWidget);
    });

    testWidgets('a failed erase never says nothing was erased', (t) async {
      final service = _ScriptedDeletion([])
        ..localWipeFailure = const AccountOwnerPurgeUnavailable();
      final l10n = await pumpGuest(t, service);
      final dialog = await openErase(t);
      await typeWordAndErase(t, dialog, l10n);
      expect(service.localWipes, 1);
      expect(find.text(l10n.guestEraseFailedSnack), findsOneWidget);
      expect(find.text(l10n.guestErasedSnack), findsNothing);
      expect(
        find.text(l10n.settingsAccountOwnerDeletionUnavailable),
        findsNothing,
      );
    });
  });
}
