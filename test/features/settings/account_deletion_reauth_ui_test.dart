// LIFE-181: the real Settings deletion path. A server refusal for a stale
// sign-in opens the "sign in again" dialog; after a successful sign-in the
// deletion is retried exactly once; a second refusal shows an error and does
// not loop. The dialog meets the accessibility guidelines (light + dark).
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
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/account_deletion_safety_fakes.dart';
import '../../helpers/provider_credential_test_fakes.dart';

class _NoEntitlementRepair extends PremiumService {
  const _NoEntitlementRepair();

  @override
  bool get needsEntitlementRepair => false;
}

/// Scripted service: each call is a NEW request (the real service makes a
/// new idempotency key per call; account_deletion_service_test checks that).
class _ScriptedDeletion extends Fake implements AccountDeletionService {
  _ScriptedDeletion(this.results);

  final List<Object> results;
  int calls = 0;

  /// YENI-73: the flag each request carried (true only after a sign-in).
  final List<bool> afterFreshSignIn = [];

  @override
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    bool afterFreshSignIn = false,
    String? idempotencyKeyOverride,
    Directory? documentsDir,
  }) async {
    this.afterFreshSignIn.add(afterFreshSignIn);
    final result = results[calls++];
    if (result is AccountDeletionReceipt) return result;
    throw result;
  }
}

const _receipt = AccountDeletionReceipt(
  idempotencyKey: 'synthetic-confirmed-receipt',
  remoteSucceeded: true,
  localWipe: LocalWipeReceipt(
    databaseFilesDeleted: 0,
    secureKeysCleared: true,
    providerCredentials: [],
  ),
);

Future<void> _frames(WidgetTester tester, [int count = 6]) async {
  for (var frame = 0; frame < count; frame++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// Settings → delete row → confirm word → delete. Returns the localizations.
Future<AppLocalizations> _openAndConfirm(
  WidgetTester tester, {
  required _ScriptedDeletion service,
  required Future<bool> Function(BuildContext) signIn,
  required GoRouter Function(Widget settings) router,
  bool dark = false,
}) async {
  final calls = <String>[];
  final container = ProviderContainer(
    overrides: [
      authServiceProvider.overrideWithValue(SafetyTraceAuth(calls)),
      accountDeletionServiceProvider.overrideWithValue(service),
      privateDataErasureProvider.overrideWith((_) {
        throw StateError('Fixture forbids real resource access');
      }),
      providerCredentialServiceProvider.overrideWithValue(
        CredentialFixture.onlineAccepted().service,
      ),
      premiumServiceProvider.overrideWithValue(const _NoEntitlementRepair()),
      localePreferencesProvider.overrideWith(
        (_) => LocaleController(
          initial: const LocalePreferences(locale: Locale('en')),
          persist: (_) async {},
        ),
      ),
      appearancePreferencesProvider.overrideWith(
        (_) => AppearanceController(
          initial: const AppearancePreferences(),
          persist: (_) async {},
        ),
      ),
    ],
  );
  final goRouter = router(SettingsScreen(openSignInForAccountDeletion: signIn));
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    goRouter.dispose();
    container.dispose();
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: buildAppTheme(
          brightness: dark ? Brightness.dark : Brightness.light,
        ),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: goRouter,
      ),
    ),
  );
  await _frames(tester);
  final settings = find.byType(SettingsScreen);
  final l10n = AppLocalizations.of(tester.element(settings))!;
  final vertical = find.descendant(
    of: find.descendant(of: settings, matching: find.byType(ListView)),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.down,
    ),
  );
  final deleteRow = find.text(l10n.settingsRowDeleteAccountTitle);
  await tester.scrollUntilVisible(
    deleteRow,
    300,
    scrollable: vertical,
    maxScrolls: 30,
  );
  await tester.ensureVisible(deleteRow);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(deleteRow.hitTestable());
  await _frames(tester);
  final dialog = find.byType(AlertDialog);
  await tester.enterText(
    find.descendant(of: dialog, matching: find.byType(TextField)),
    l10n.settingsDeleteConfirmWord,
  );
  await tester.pump();
  final deleteButton = find.descendant(
    of: dialog,
    matching: find.widgetWithText(
      ElevatedButton,
      l10n.settingsDeleteAccountButton,
    ),
  );
  // The confirmation scrolls on a small screen, as a person would.
  await tester.ensureVisible(deleteButton);
  await tester.pump();
  await tester.tap(deleteButton.hitTestable());
  await _frames(tester, 10);
  return l10n;
}

GoRouter _router(Widget settings) => GoRouter(
  initialLocation: '/settings',
  routes: [
    GoRoute(
      path: '/',
      builder: (_, _) =>
          const Scaffold(body: Text('Synthetic home destination')),
    ),
    GoRoute(path: '/settings', builder: (_, _) => settings),
  ],
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId('synthetic-safety-A');
  });
  tearDown(() {
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId(null);
  });

  testWidgets('a stale sign-in opens the dialog; after signing in the '
      'deletion is retried exactly once', (tester) async {
    final service = _ScriptedDeletion([
      const AccountReauthenticationRequired(),
      _receipt,
    ]);
    var signIns = 0;
    final l10n = await _openAndConfirm(
      tester,
      service: service,
      signIn: (_) async {
        signIns++;
        return true;
      },
      router: _router,
    );
    expect(service.calls, 1);
    expect(find.text(l10n.settingsReauthTitle), findsOneWidget);
    expect(find.text(l10n.settingsReauthBody), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.settingsReauthButtonSemantics), findsOne);
    expect(signIns, 0);

    await tester.tap(find.text(l10n.settingsReauthButton).hitTestable());
    final deleted = find.text(l10n.settingsAccountDeletedSnack);
    for (var frame = 0; frame < 20 && deleted.evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(signIns, 1);
    expect(service.calls, 2);
    // YENI-73: only the request after the sign-in skips the device check.
    expect(service.afterFreshSignIn, [false, true]);
    expect(deleted, findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await _frames(tester, 10);
    expect(find.text('Synthetic home destination'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a second refusal after signing in shows an error and does '
      'not ask again', (tester) async {
    final service = _ScriptedDeletion([
      const AccountReauthenticationRequired(),
      const AccountReauthenticationRequired(),
      _receipt,
    ]);
    var signIns = 0;
    final l10n = await _openAndConfirm(
      tester,
      service: service,
      signIn: (_) async {
        signIns++;
        return true;
      },
      router: _router,
    );
    await tester.tap(find.text(l10n.settingsReauthButton).hitTestable());
    final error = find.text(l10n.settingsReauthStillRequired);
    for (var frame = 0; frame < 20 && error.evaluate().isEmpty; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(error, findsOneWidget);
    // Let the closed dialog finish its exit animation; no new one opens.
    await _frames(tester, 10);
    expect(signIns, 1);
    expect(service.calls, 2);
    expect(find.text(l10n.settingsReauthTitle), findsNothing);
    expect(find.text(l10n.settingsAccountDeletedSnack), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'cancelling the dialog keeps the account and sends nothing more',
    (tester) async {
      final service = _ScriptedDeletion([
        const AccountReauthenticationRequired(),
        _receipt,
      ]);
      var signIns = 0;
      final l10n = await _openAndConfirm(
        tester,
        service: service,
        signIn: (_) async {
          signIns++;
          return true;
        },
        router: _router,
      );
      await tester.tap(find.text(l10n.settingsCancelButton).hitTestable());
      final message = find.text(l10n.settingsReauthCancelled);
      for (var frame = 0; frame < 20 && message.evaluate().isEmpty; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(message, findsOneWidget);
      expect(signIns, 0);
      expect(service.calls, 1);
    },
  );

  for (final dark in [false, true]) {
    testWidgets('the sign-in-again dialog meets the a11y guidelines '
        '(${dark ? 'dark' : 'light'})', (tester) async {
      final semantics = tester.ensureSemantics();
      await _openAndConfirm(
        tester,
        service: _ScriptedDeletion([const AccountReauthenticationRequired()]),
        signIn: (_) async => false,
        router: _router,
        dark: dark,
      );
      expect(find.byType(AlertDialog), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}
