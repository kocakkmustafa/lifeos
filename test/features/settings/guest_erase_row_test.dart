// L2-225 — Settings offers the erase that is true for the person at the
// phone: a guest erases this phone's records, a signed-in person deletes the
// account, and nothing is offered while that is not known. Invented data.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';

import '../../helpers/account_deletion_safety_fakes.dart';
import '../../helpers/provider_credential_test_fakes.dart';

class _Deletion extends Fake implements AccountDeletionService {
  int accountCalls = 0;
  int guestCalls = 0;
  Object? failure;
  Completer<void>? running;

  @override
  Future<LocalWipeReceipt> wipeLocalDevice({
    String? userId,
    Directory? documentsDir,
  }) async {
    expect(userId, isNull);
    guestCalls++;
    await running?.future;
    if (failure case final failure?) throw failure;
    return const LocalWipeReceipt(
      databaseFilesDeleted: 0,
      secureKeysCleared: false,
      providerCredentials: [],
    );
  }

  @override
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    bool afterFreshSignIn = false,
    String? idempotencyKeyOverride,
    Directory? documentsDir,
  }) async {
    accountCalls++;
    throw const AccountOwnerPurgeUnavailable();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Deletion deletion;
  late SafetyTraceAuth auth;
  late bool sessionRead;

  setUp(() {
    deletion = _Deletion();
    auth = SafetyTraceAuth([], userId: null);
    sessionRead = true;
    ScopeService.setCurrentUserId(null);
  });
  tearDown(() => ScopeService.setCurrentUserId(null));

  Future<AppLocalizations> pump(
    WidgetTester t, {
    String lang = 'en',
    double width = 800,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 12000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('START')),
        ),
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => false),
          authServiceProvider.overrideWithValue(auth),
          sessionReadProvider.overrideWithValue(() async => sessionRead),
          accountDeletionServiceProvider.overrideWithValue(deletion),
          providerCredentialServiceProvider.overrideWithValue(
            CredentialFixture.onlineAccepted().service,
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: Locale(lang),
          theme: buildAppTheme(brightness: Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: AppMessenger(child: child!),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return AppLocalizations.of(t.element(find.byType(SettingsScreen)))!;
  }

  Finder eraseButton(AppLocalizations l) => find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(ElevatedButton, l.guestEraseButton),
  );

  Future<void> confirm(WidgetTester t, AppLocalizations l) async {
    await t.tap(find.text(l.guestEraseDialogTitle));
    await t.pumpAndSettle();
    expect(find.text(l.guestEraseDialogIntro), findsOneWidget);
    expect(t.widget<ElevatedButton>(eraseButton(l)).onPressed, isNull);
    await t.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      l.settingsDeleteConfirmWord,
    );
    await t.pump();
  }

  testWidgets('a guest: the erase of this phone, never the account', (t) async {
    final l = await pump(t);
    expect(find.text(l.guestEraseDialogTitle), findsOneWidget);
    expect(find.text(l.settingsRowDeleteAccountTitle), findsNothing);
    await confirm(t, l);
    expect(deletion.guestCalls, 0, reason: 'nothing before the button');
    await t.tap(eraseButton(l));
    await t.pumpAndSettle();
    expect(deletion.guestCalls, 1);
    expect(deletion.accountCalls, 0);
    expect(find.text(l.guestErasedSnack), findsOneWidget);
    expect(find.text('START'), findsOneWidget, reason: 'the app begins anew');
  });

  for (final secondFails in [false, true]) {
    testWidgets('a guest erase that failed, tried again and '
        '${secondFails ? 'failed again' : 'done'}: the old warning does not '
        'come back', (t) async {
      deletion.failure = StateError('synthetic');
      final l = await pump(t);
      await confirm(t, l);
      await t.tap(eraseButton(l));
      await t.pumpAndSettle();
      final failed = find.text(l.guestEraseFailedSnack);
      expect(failed, findsOneWidget);

      if (!secondFails) deletion.failure = null;
      await confirm(t, l);
      await t.tap(eraseButton(l));
      await t.pumpAndSettle();
      expect(failed, secondFails ? findsOneWidget : findsNothing);
      await t.pump(const Duration(seconds: 10));
      await t.pumpAndSettle();
      expect(failed, secondFails ? findsOneWidget : findsNothing);
      if (secondFails) {
        await t.tap(find.byKey(const Key('stayingSnackBarClose')));
        await t.pumpAndSettle();
        expect(find.byType(SnackBar), findsNothing, reason: 'only once');
      }
    });
  }

  testWidgets('a guest who cancels erases nothing', (t) async {
    final l = await pump(t);
    await confirm(t, l);
    await t.tap(find.text(l.settingsCancelButton));
    await t.pumpAndSettle();
    expect(deletion.guestCalls, 0);
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('a signed-in person: the account deletion as before', (t) async {
    auth.userId = 'synthetic-A';
    final l = await pump(t);
    expect(find.text(l.settingsRowDeleteAccountTitle), findsOneWidget);
    expect(find.text(l.settingsRowDeleteAccountSub), findsOneWidget);
    expect(find.text(l.guestEraseDialogTitle), findsNothing);
    await t.tap(find.text(l.settingsRowDeleteAccountTitle));
    await t.pumpAndSettle();
    expect(find.text(l.settingsDeleteDialogTitle), findsOneWidget);
    expect(deletion.guestCalls, 0);
  });

  testWidgets('not known who is signed in: neither is offered', (t) async {
    sessionRead = false;
    final l = await pump(t);
    expect(find.text(l.settingsRowDeleteAccountTitle), findsNothing);
    expect(find.text(l.guestEraseDialogTitle), findsNothing);
  });

  testWidgets('records of an account are current, but no session: neither', (
    t,
  ) async {
    ScopeService.setCurrentUserId('synthetic-A');
    final l = await pump(t);
    expect(find.text(l.settingsRowDeleteAccountTitle), findsNothing);
    expect(find.text(l.guestEraseDialogTitle), findsNothing);
  });

  for (final (what, change) in <(String, void Function())>[
    ('somebody signed in', () => auth.userId = 'synthetic-A'),
    ('the session is no longer known', () => sessionRead = false),
    ('an account is current', () => ScopeService.setCurrentUserId('synthetic')),
  ]) {
    testWidgets('$what while the word was typed: nothing is erased', (t) async {
      final l = await pump(t);
      await confirm(t, l);
      change();
      await t.tap(eraseButton(l));
      await t.pumpAndSettle();
      expect(deletion.guestCalls, 0);
      expect(deletion.accountCalls, 0);
      expect(find.text(l.guestErasedSnack), findsNothing);
      expect(find.text('START'), findsNothing);
    });
  }

  testWidgets('while it runs nothing else can be tapped or left', (t) async {
    deletion.running = Completer<void>();
    final l = await pump(t);
    await confirm(t, l);
    await t.tap(eraseButton(l));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.bySemanticsLabel(l.loading), findsOneWidget);
    await t.tap(find.text(l.guestEraseDialogTitle), warnIfMissed: false);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.bySemanticsLabel(l.loading), findsOneWidget);
    deletion.running!.complete();
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(l.loading), findsNothing);
    expect(deletion.guestCalls, 1);
    expect(find.text('START'), findsOneWidget);
  });

  testWidgets('an erase that stops half way says so and stays', (t) async {
    deletion.failure = StateError('synthetic');
    final l = await pump(t);
    await confirm(t, l);
    await t.tap(eraseButton(l));
    await t.pumpAndSettle();
    expect(deletion.guestCalls, 1);
    expect(find.text(l.guestEraseFailedSnack), findsOneWidget);
    expect(find.text(l.guestErasedSnack), findsNothing);
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text(l.guestEraseDialogTitle), findsOneWidget);
  });

  for (final lang in ['en', 'de', 'ar']) {
    testWidgets('row and dialog hold large text on a narrow phone ($lang)', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      final l = await pump(t, lang: lang, width: 320, scale: 2);
      expect(
        t.getSemantics(find.text(l.guestEraseDialogTitle)),
        isSemantics(
          label: l.guestEraseDialogTitle,
          hasTapAction: true,
          isFocusable: true,
          textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        ),
      );
      t.view.physicalSize = const Size(320, 640);
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(l.guestEraseDialogTitle));
      await t.pumpAndSettle();
      await confirm(t, l);
      expect(t.takeException(), isNull);
      handle.dispose();
    });
  }
}
