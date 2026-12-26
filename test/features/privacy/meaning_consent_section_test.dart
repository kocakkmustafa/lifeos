// L2-190 / L2-174: the separate meaning consent in the consent center.
// Switched off (as shipped) it takes no space; the guest never sees it; with
// the stand-in bound, "I agree" stores the owner's consent and "Withdraw"
// stores the withdrawal and asks the service to forget the account.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/meaning_remote_binding.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/meaning/fake_meaning_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';
import 'package:lifeos/features/privacy/consent/meaning_consent_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppDatabase db;
  late Map<String, Map<String, dynamic>> box;
  late FakeMeaningProvider service;

  setUp(() {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    box = {};
    service = FakeMeaningProvider();
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  Future<void> pump(WidgetTester tester, {bool bound = true}) =>
      tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            if (bound) meaningProviderProvider.overrideWithValue(service),
            meaningConsentStoreProvider.overrideWithValue(
              MeaningConsentStore(
                read: ({scope}) => box[scope] ?? const {},
                write: (data, {scope}) async =>
                    box[scope!] = {...?box[scope], ...data},
                isOpen: () => true,
              ),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(child: MeaningConsentSection()),
            ),
          ),
        ),
      );

  testWidgets('switched off: not shown', (tester) async {
    await pump(tester, bound: false);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('consent-card-meaning')), findsNothing);
  });

  testWidgets('the guest never sees it', (tester) async {
    ScopeService.setCurrentUserId(null);
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('consent-card-meaning')), findsNothing);
  });

  testWidgets('agree, then withdraw: stored per owner, service forgets', (
    tester,
  ) async {
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Not allowed'), findsOneWidget);
    expect(find.textContaining(service.recipient), findsWidgets);
    expect(find.textContaining(service.country), findsOneWidget);
    expect(box, isEmpty);

    await tester.tap(find.byKey(const ValueKey('consent-meaning-grant')));
    await tester.pumpAndSettle();
    expect(find.text('Allowed'), findsOneWidget);
    expect(box['a']![meaningConsentKey], containsPair('granted', true));
    expect(box['b'], isNull);

    await tester.tap(find.byKey(const ValueKey('consent-meaning-withdraw')));
    await tester.pumpAndSettle();
    expect(find.text('Not allowed'), findsOneWidget);
    expect(
      box['a']![meaningConsentKey],
      allOf(containsPair('granted', false), containsPair('forget', false)),
    );
    expect(service.forgotten, {'acct:a'});
  });

  testWidgets('another owner sees their own state', (tester) async {
    await pump(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('consent-meaning-grant')));
    await tester.pumpAndSettle();
    expect(find.text('Allowed'), findsOneWidget);
    ScopeService.setCurrentUserId('b');
    await tester.pumpAndSettle();
    expect(find.text('Not allowed'), findsOneWidget);
  });

  testWidgets('a consent to an older text shows Withdraw too', (tester) async {
    box['a'] = {
      meaningConsentKey: {'v': 'meaning-v0', 'granted': true},
    };
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Not allowed'), findsOneWidget);
    expect(find.byKey(const ValueKey('consent-meaning-grant')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('consent-meaning-withdraw')));
    await tester.pumpAndSettle();
    expect(box['a']![meaningConsentKey], containsPair('granted', false));
    expect(service.forgotten, {'acct:a'});
    expect(
      find.byKey(const ValueKey('consent-meaning-withdraw')),
      findsNothing,
    );
  });
}
