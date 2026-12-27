// L2-225 — asked to delete everything, the chat deletes nothing and leads to
// the erase Settings has for this person, by the name it has there.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = AppLocalizationsEn();
  const way = ValueKey('chat-open-erase');

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ScopeService.setCurrentUserId(null);
  });

  Future<void> askToDeleteAll(
    WidgetTester t, {
    String? userId,
    bool sessionRead = true,
    double width = 390,
    double scale = 1,
  }) async {
    t.view.physicalSize = Size(width, 1200);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Object? held;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ChatPage()),
        GoRoute(
          path: '/settings',
          builder: (_, _) => const Scaffold(body: Text('SETTINGS')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          aiAvailableProvider.overrideWith((ref) async => false),
          authServiceProvider.overrideWithValue(
            SafetyTraceAuth([], userId: userId),
          ),
          sessionReadProvider.overrideWithValue(() async => sessionRead),
          chatPendingStoreProvider.overrideWithValue(
            ChatPendingStore(
              read: (_) => held,
              write: (_, v) async => held = v,
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: Brightness.light),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(
      find.byKey(const ValueKey('chat-input')),
      'delete all my records',
    );
    await t.pump();
    await t.tap(find.byKey(const ValueKey('chat-send')));
    await t.pumpAndSettle();
    expect(find.text(en.chatEditBulk), findsOneWidget);
  }

  Finder named(String label) =>
      find.descendant(of: find.byKey(way), matching: find.text(label));

  testWidgets('a guest is led to the erase of this phone', (t) async {
    await askToDeleteAll(t);
    expect(named(en.guestEraseDialogTitle), findsOneWidget);
    expect(find.text(en.settingsRowDeleteAccountTitle), findsNothing);
    await t.tap(find.byKey(way));
    await t.pumpAndSettle();
    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('a signed-in person is led to the account deletion', (t) async {
    await askToDeleteAll(t, userId: 'synthetic-A');
    expect(named(en.settingsRowDeleteAccountTitle), findsOneWidget);
    expect(find.text(en.guestEraseDialogTitle), findsNothing);
    await t.tap(find.byKey(way));
    await t.pumpAndSettle();
    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('not known who is signed in: no button', (t) async {
    await askToDeleteAll(t, sessionRead: false);
    expect(find.byKey(way), findsNothing);
  });

  testWidgets('the button holds large text on a narrow phone', (t) async {
    await askToDeleteAll(t, width: 320, scale: 2);
    await t.ensureVisible(find.byKey(way));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(named(en.guestEraseDialogTitle), findsOneWidget);
  });
}
