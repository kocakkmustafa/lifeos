// Real Settings pointer path: untrusted-target rejection, unexpected error,
// and the confirmed account-only deletion outcome (lifeos-02).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/account_deletion_safety_fakes.dart';
import '../../helpers/provider_credential_test_fakes.dart';

class _NoEntitlementRepair extends PremiumService {
  const _NoEntitlementRepair();

  @override
  bool get needsEntitlementRepair => false;
}

enum _UiResult {
  productionReject,
  unexpectedError,
  remoteFailure,
  markerStuck,
  confirmedReceipt,
}

// Injected service outcome for the UI only; the purge itself is covered by
// account_deletion_service_test.dart with real storage.
class _InjectedLegacyResult extends Fake implements AccountDeletionService {
  _InjectedLegacyResult(this.result);

  final _UiResult result;

  @override
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    bool afterFreshSignIn = false,
    String? idempotencyKeyOverride,
    Directory? documentsDir,
  }) async {
    if (result == _UiResult.unexpectedError) {
      throw StateError('synthetic-private-error-detail');
    }
    if (result == _UiResult.remoteFailure) {
      throw const AccountRemoteDeletionFailed();
    }
    if (result == _UiResult.markerStuck) {
      throw const AccountWipeMarkerStuck();
    }
    return const AccountDeletionReceipt(
      idempotencyKey: 'synthetic-confirmed-receipt',
      remoteSucceeded: true,
      localWipe: LocalWipeReceipt(
        databaseFilesDeleted: 0,
        secureKeysCleared: false,
        providerCredentials: [],
        ownerRecordsDeleted: 3,
      ),
    );
  }
}

void main() {
  for (final result in _UiResult.values) {
    testWidgets('confirmed account request stays usable (${result.name})', (
      tester,
    ) async {
      AccountErasureUi.resetForTesting();
      ScopeService.setCurrentUserId('synthetic-safety-A');
      final fixture = (await tester.runAsync(AccountSafetyFixture.create))!;
      // Production service + an authenticated user who is NOT the current
      // scope: an untrusted target, rejected before any work.
      if (result == _UiResult.productionReject) {
        fixture.auth.userId = 'synthetic-safety-B';
      }
      final credentials = CredentialFixture.onlineAccepted();
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(fixture.auth),
          // The typed-rejection case uses the actual production provider. The
          // other two cases verify that untrusted outcomes never promise safety.
          if (result != _UiResult.productionReject)
            accountDeletionServiceProvider.overrideWithValue(
              _InjectedLegacyResult(result),
            ),
          // Any accidental resource graph access fails before native/real storage.
          privateDataErasureProvider.overrideWith((_) {
            fixture.calls.add('private-resource-access');
            throw StateError('Fixture forbids real resource access');
          }),
          providerCredentialServiceProvider.overrideWithValue(
            credentials.service,
          ),
          premiumServiceProvider.overrideWithValue(
            const _NoEntitlementRepair(),
          ),
          localePreferencesProvider.overrideWith(
            (_) => LocaleController(
              initial: const LocalePreferences(locale: Locale('en')),
              persist: (_) async {
                fixture.calls.add('locale-write');
              },
            ),
          ),
          appearancePreferencesProvider.overrideWith(
            (_) => AppearanceController(
              initial: const AppearancePreferences(),
              persist: (_) async {
                fixture.calls.add('appearance-write');
              },
            ),
          ),
        ],
      );
      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const Scaffold(body: Text('Synthetic home destination')),
          ),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
          GoRoute(
            path: '/onboarding',
            builder: (_, _) =>
                const Scaffold(body: Text('Synthetic onboarding destination')),
          ),
        ],
      );
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        router.dispose();
        container.dispose();
        AccountErasureUi.resetForTesting();
        ScopeService.setCurrentUserId(null);
        await tester.runAsync(fixture.dispose);
      });
      final files = (await tester.runAsync(fixture.fileBytes))!;
      final keys = Map<String, String>.from(fixture.keys);
      final records = Map<String, String>.from(fixture.records);
      final erasure = AccountErasureUi.state.value;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final settings = find.byType(SettingsScreen);
      expect(settings, findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(settings))!;
      final list = find.descendant(
        of: settings,
        matching: find.byType(ListView),
      );
      expect(list, findsOneWidget);
      final vertical = find.descendant(
        of: list,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      expect(vertical, findsOneWidget);
      final deleteRow = find.text(l10n.settingsRowDeleteAccountTitle);
      await tester.scrollUntilVisible(
        deleteRow,
        300,
        scrollable: vertical,
        maxScrolls: 30,
      );
      // The row can stop just under the bottom chrome; bring it fully inside
      // the viewport so the tap targets the real row.
      await tester.ensureVisible(deleteRow);
      await tester.pump(const Duration(milliseconds: 50));
      expect(deleteRow.hitTestable(), findsOneWidget);
      await tester.tap(deleteRow.hitTestable());
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      final dialog = find.byType(AlertDialog);
      expect(dialog, findsOneWidget);
      final field = find.descendant(
        of: dialog,
        matching: find.byType(TextField),
      );
      expect(field, findsOneWidget);
      await tester.enterText(field, l10n.settingsDeleteConfirmWord);
      await tester.pump();
      final confirm = find.descendant(
        of: dialog,
        matching: find.widgetWithText(
          ElevatedButton,
          l10n.settingsDeleteAccountButton,
        ),
      );
      expect(confirm, findsOneWidget);
      expect(tester.widget<ElevatedButton>(confirm).onPressed, isNotNull);
      // The confirmation scrolls on a small screen, as a person would.
      await tester.ensureVisible(confirm);
      await tester.pump();
      expect(confirm.hitTestable(), findsOneWidget);
      await tester.tap(confirm.hitTestable());
      expect(
        l10n.settingsAccountOwnerDeletionUnavailable,
        'Safe deletion limited to this account cannot be verified right now. '
        'The account and local records have not been deleted.',
      );
      if (result == _UiResult.confirmedReceipt) {
        final deleted = find.text(l10n.settingsAccountDeletedSnack);
        for (var frame = 0; frame < 20 && deleted.evaluate().isEmpty; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(deleted, findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        for (var frame = 0; frame < 10; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(router.routerDelegate.currentConfiguration.uri.path, '/');
        expect(find.text('Synthetic home destination'), findsOneWidget);
        expect(
          find.text(l10n.settingsAccountOwnerDeletionUnavailable),
          findsNothing,
        );
        expect(
          find.textContaining('synthetic-confirmed-receipt'),
          findsNothing,
        );
        expect(find.textContaining('synthetic-safety-A'), findsNothing);
        expect(tester.takeException(), isNull);
        return;
      }
      if (result == _UiResult.remoteFailure) {
        // The failure screen the dialog promises: what is still there, that
        // nothing was erased, and a new attempt. Closing it leaves Settings.
        final notDone = find.byKey(const Key('accountDeletionNotDone'));
        for (var frame = 0; frame < 20 && notDone.evaluate().isEmpty; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(notDone, findsOneWidget);
        expect(find.text(l10n.settingsDeleteNotDoneTitle), findsOneWidget);
        expect(find.text(l10n.settingsDeleteNotDoneBody), findsOneWidget);
        expect(
          find.byKey(const Key('accountDeletionTryAgain')),
          findsOneWidget,
        );
        expect(
          find.text(l10n.settingsAccountDeleteFailedSnack(l10n.genericError)),
          findsNothing,
        );
        await tester.tap(find.text(l10n.close));
        for (var frame = 0; frame < 6; frame++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(notDone, findsNothing);
        expect(find.byType(AlertDialog), findsNothing);
        expect(settings, findsOneWidget);
        expect(
          router.routerDelegate.currentConfiguration.uri.path,
          '/settings',
        );
        expect(find.text(l10n.settingsAccountDeletedSnack), findsNothing);
        expect(fixture.calls, isEmpty);
        expect(credentials.events, isEmpty);
        expect(await tester.runAsync(fixture.fileBytes), files);
        expect(fixture.keys, keys);
        expect(fixture.records, records);
        expect(AccountErasureUi.state.value, same(erasure));
        expect(tester.takeException(), isNull);
        return;
      }
      final failure = find.text(
        switch (result) {
          _UiResult.productionReject =>
            l10n.settingsAccountOwnerDeletionUnavailable,
          // The app does not know whether the account is gone: it says what
          // is known, never "could not delete".
          _UiResult.markerStuck => l10n.settingsDeleteUnconfirmedSnack,
          _ => l10n.settingsAccountDeleteFailedSnack(l10n.genericError),
        },
      );
      for (
        var frame = 0;
        frame < 20 &&
            (failure.evaluate().isEmpty || dialog.evaluate().isNotEmpty);
        frame++
      ) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(failure, findsOneWidget);
      if (result == _UiResult.markerStuck) {
        expect(
          find.text(l10n.settingsAccountDeleteFailedSnack(l10n.genericError)),
          findsNothing,
        );
        expect(find.text(l10n.settingsDeleteNotDoneBody), findsNothing);
      }
      if (result != _UiResult.productionReject) {
        expect(
          find.text(l10n.settingsAccountOwnerDeletionUnavailable),
          findsNothing,
        );
      }
      expect(find.byType(AlertDialog), findsNothing);
      expect(settings, findsOneWidget);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/settings');
      expect(find.text('Synthetic onboarding destination'), findsNothing);
      expect(find.text(l10n.settingsAccountDeletedSnack), findsNothing);
      expect(find.textContaining('AccountOwnerPurgeUnavailable'), findsNothing);
      expect(find.textContaining('synthetic-safety-A'), findsNothing);
      expect(find.textContaining('synthetic-owned'), findsNothing);
      expect(
        find.textContaining('synthetic-private-error-detail'),
        findsNothing,
      );
      expect(fixture.calls, isEmpty);
      expect(credentials.events, isEmpty);
      expect(await tester.runAsync(fixture.fileBytes), files);
      expect(fixture.keys, keys);
      expect(fixture.records, records);
      expect(AccountErasureUi.state.value, same(erasure));
      expect(AccountErasureUi.state.value.retry, isNull);
      expect(tester.takeException(), isNull);
    });
  }
}
