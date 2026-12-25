// L2-142: deleting the account does not end a store subscription, so the
// deletion confirmation opens the store's own subscriptions page in one tap,
// before anything is deleted.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/settings/account_deletion_dialog.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/store_subscriptions.dart';

class _Auth extends Fake implements AuthService {
  @override
  AuthUser? get currentUser =>
      const AuthUser(id: 'user-a', email: 'a@example.com');
}

Future<void> _open(
  WidgetTester tester,
  Future<bool> Function() openSubscriptions,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authServiceProvider.overrideWithValue(_Auth())],
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => showAccountDeletion(
                context,
                ref,
                openSubscriptions: openSubscriptions,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the confirmation opens the store subscriptions page and '
      'deletes nothing', (tester) async {
    var opened = 0;
    await _open(tester, () async {
      opened++;
      return true;
    });
    final link = find.byKey(const Key('accountDeletionManageSubscription'));
    expect(link, findsOneWidget);
    expect(find.text('Manage subscription'), findsOneWidget);
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(opened, 1);
    // The confirmation stays open: nothing was confirmed or deleted.
    expect(find.text('Manage subscription'), findsOneWidget);
    expect(
      find.byKey(const Key('accountDeletionSubscriptionsUnavailable')),
      findsNothing,
    );
  });

  testWidgets('a page that cannot be opened says so', (tester) async {
    await _open(tester, () async => false);
    final link = find.byKey(const Key('accountDeletionManageSubscription'));
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pumpAndSettle();
    // Inside the dialog, where it can be seen.
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byKey(
          const Key('accountDeletionSubscriptionsUnavailable'),
        ),
      ),
      findsOneWidget,
    );
  });

  test('the page is the store of the platform', () async {
    expect(
      storeSubscriptionsUrl(TargetPlatform.android),
      'https://play.google.com/store/account/subscriptions',
    );
    expect(
      storeSubscriptionsUrl(TargetPlatform.iOS),
      'https://apps.apple.com/account/subscriptions',
    );
    Uri? asked;
    expect(
      await openStoreSubscriptions(
        launch: (url) async {
          asked = url;
          return true;
        },
      ),
      isTrue,
    );
    expect(asked, isNotNull);
    expect(
      await openStoreSubscriptions(launch: (_) async => throw StateError('x')),
      isFalse,
    );
  });
}
