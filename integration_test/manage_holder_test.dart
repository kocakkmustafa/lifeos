// Screen test for the iPhone simulator. It is not run by `flutter test`:
// integration_test/ios_manage_holder_trial.py builds the app with this file as
// its entry point and starts it once, with the phone's text size at its
// largest. The two screens are the app's own; the sign-in and
// the plan are stand-ins, so no purchase and no server is involved.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/features/settings/account_deletion_dialog.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import 'helpers/nothing_cut.dart';
import 'helpers/pump_app.dart' show pumpFor;

class _Holder extends PremiumService {
  const _Holder(this.tier);
  final PremiumTier tier;

  @override
  PremiumTier get currentTier => tier;

  @override
  bool get isEntitlementVerified => true;
}

class _SignedIn extends Fake implements AuthService {
  @override
  AuthUser? get currentUser =>
      const AuthUser(id: 'sample', email: 'sample@example.com');
}

var _storePageAsked = 0;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('manage entry and holder screen', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final result = File('${documents.path}/trial_result');
    // Every screen is looked at, so one run shows every fault.
    final faults = <String>[];
    for (final language in ['tr', 'ar']) {
      for (final screen in ['plus', 'premium', 'delete']) {
        final name = '$screen-$language';
        try {
          await _check(tester, documents, name, screen, language);
        } catch (error) {
          faults.add('$name: $error');
          await _picture(tester, documents, '$name-failed');
        }
      }
    }
    await result.writeAsString(
      faults.isEmpty ? 'PASS' : 'FAIL: ${faults.join(' | ')}',
      flush: true,
    );
    expect(faults, isEmpty);
  });
}

Future<void> _check(
  WidgetTester tester,
  Directory documents,
  String name,
  String screen,
  String language,
) async {
  _storePageAsked = 0;
  await tester.pumpWidget(_app(screen, language));
  await pumpFor(tester, const Duration(seconds: 2));
  final at = tester.element(find.byType(Scaffold).first);
  expect(Localizations.localeOf(at).languageCode, language);
  // The largest size of iOS is a little over three times the usual one.
  expect(MediaQuery.textScalerOf(at).scale(10), greaterThan(27));

  if (screen == 'delete') {
    await _checkManageEntry(tester, documents, name);
  } else {
    // A holder is offered no second plan.
    expect(find.byKey(const ValueKey('premium-purchase-button')), findsNothing);
    await _checkWholeScreen(
      tester,
      documents,
      name,
      find.byType(PaywallScreen),
      find.byType(ListView),
    );
  }
}

Widget _app(String screen, String language) => ProviderScope(
  // A new one for each screen: nothing of the screen before stays.
  key: UniqueKey(),
  overrides: [
    authServiceProvider.overrideWithValue(_SignedIn()),
    aiAvailableProvider.overrideWith((ref) async => false),
    subscriptionProductsProvider.overrideWith((ref) async => const []),
    premiumServiceProvider.overrideWithValue(
      _Holder(screen == 'plus' ? PremiumTier.plus : PremiumTier.pro),
    ),
  ],
  child: MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: screen == 'delete'
        ? Scaffold(
            body: Consumer(
              builder: (context, ref, _) => Center(
                child: TextButton(
                  key: const ValueKey('open-deletion'),
                  onPressed: () => showAccountDeletion(
                    context,
                    ref,
                    openSubscriptions: () async {
                      _storePageAsked++;
                      return true;
                    },
                  ),
                  child: const Text('•'),
                ),
              ),
            ),
          )
        : const PaywallScreen(),
  ),
);

/// The deletion question offers the store's subscriptions page; a tap on it
/// deletes nothing and the question stays.
Future<void> _checkManageEntry(
  WidgetTester tester,
  Directory documents,
  String name,
) async {
  await tester.tap(find.byKey(const ValueKey('open-deletion')));
  await pumpFor(tester);
  final link = find.byKey(const Key('accountDeletionManageSubscription'));
  expect(link, findsOneWidget);
  await _checkWholeScreen(
    tester,
    documents,
    name,
    find.byType(AlertDialog),
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(SingleChildScrollView),
    ),
  );
  await tester.ensureVisible(link);
  await pumpFor(tester);
  await _picture(tester, documents, '$name-manage-entry');
  await tester.tap(link);
  await pumpFor(tester);
  expect(_storePageAsked, 1);
  expect(link, findsOneWidget);
}

/// Scrolls [list] from its top to its end, takes a picture of each part and
/// fails with every text under [root] that was cut anywhere on the way.
Future<void> _checkWholeScreen(
  WidgetTester tester,
  Directory documents,
  String name,
  Finder root,
  Finder list,
) async {
  final position = tester
      .state<ScrollableState>(
        find.descendant(of: list, matching: find.byType(Scrollable)).first,
      )
      .position;
  final step = position.viewportDimension * 0.8;
  expect(step, greaterThan(40), reason: 'no room left to read in');
  final cut = <String>{};
  for (var page = 0; ; page++) {
    expect(page, lessThan(60), reason: 'no end');
    final offset = page * step;
    position.jumpTo(offset.clamp(0, position.maxScrollExtent));
    await pumpFor(tester, const Duration(milliseconds: 500));
    cut.addAll(cutTexts(tester, root));
    await _picture(tester, documents, '$name-$page');
    if (offset >= position.maxScrollExtent) break;
  }
  expect(cut, isEmpty);
}

/// Asks the host for a picture of the whole screen, status bar included.
Future<void> _picture(
  WidgetTester tester,
  Directory documents,
  String name,
) async {
  final request = File('${documents.path}/trial_shot');
  await request.writeAsString(name, flush: true);
  for (var i = 0; i < 300 && request.existsSync(); i++) {
    await pumpFor(tester, const Duration(milliseconds: 200));
  }
  expect(request.existsSync(), isFalse, reason: 'no picture: $name');
}
