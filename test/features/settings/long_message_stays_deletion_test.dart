// A long message stays until the person closes it; a short one goes by itself.
// The real Settings deletion path.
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

  testWidgets('the unconfirmed deletion stays until it is closed, by a button '
      'with a spoken name', (tester) async {
    final handle = tester.ensureSemantics();
    final l10n = await _openAndConfirm(
      tester,
      service: _ScriptedDeletion([const AccountRemoteDeletionUnclear()]),
      signIn: (_) async => false,
      router: _router,
    );
    final message = find.text(l10n.settingsDeleteUnconfirmedSnack);
    expect(message, findsOneWidget);
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    expect(message, findsOneWidget);
    expect(
      tester.getSemantics(message),
      isSemantics(isLiveRegion: true),
      reason: 'announced',
    );
    final close = find.byKey(const Key('stayingSnackBarClose'));
    expect(close.hitTestable(), findsOneWidget);
    expect(
      tester.getSemantics(close),
      isSemantics(
        label: MaterialLocalizations.of(
          tester.element(message),
        ).closeButtonLabel,
        isButton: true,
        hasTapAction: true,
      ),
      reason: 'a button with a spoken name',
    );
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(message, findsNothing);
    handle.dispose();
  });

  testWidgets('a short message of the same path still goes by itself', (
    tester,
  ) async {
    final l10n = await _openAndConfirm(
      tester,
      service: _ScriptedDeletion([const AccountReauthenticationRequired()]),
      signIn: (_) async => false,
      router: _router,
    );
    // The sign-in dialog: cancelled by the person.
    await tester.tap(find.text(l10n.settingsCancelButton).last);
    await tester.pumpAndSettle();
    final message = find.text(l10n.settingsReauthCancelled);
    expect(message, findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(message, findsNothing);
  });
}
