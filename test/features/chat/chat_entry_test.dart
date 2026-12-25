// L2-086 — one way into the chat: Today, the home screen, every area and
// every old shortcut end in one action (openChatEntry), through the app's
// real router (buildAppRouter, which binds the action) and the real chat page.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/chat/chat_entry.dart';
import 'package:lifeos/features/chat/chat_launch.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/today/domain/quick_capture_launch.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart' show LifeDomain;

class _App {
  _App(this.container, this.router);
  final ProviderContainer container;
  final GoRouter router;

  String get top =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;
  ChatEntryContext? get context => container.read(chatEntryContextProvider);
}

Future<_App> _pump(WidgetTester t, {String start = '/today'}) async {
  t.view.physicalSize = const Size(900, 3200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(
        ChatPendingStore(read: (_) => null, write: (_, _) async {}),
      ),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      aiGatewayClientProvider.overrideWith(
        (ref) => throw StateError('no network in this test'),
      ),
      // No asset store in a widget test: the empty list (the link shows
      // under the list, as on a new phone).
      assetsListProvider.overrideWith((ref) async => const []),
      healthPlatformServiceProvider.overrideWithValue(
        HealthPlatformServiceStub(),
      ),
    ],
  );
  final router = buildAppRouter();
  addTearDown(router.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  router.go(start);
  await t.pump(const Duration(milliseconds: 400));
  return _App(container, router);
}

final _link = find.byKey(const ValueKey('life-chat-link'));
final _input = find.byKey(const ValueKey('chat-input'));
final _bar = find.byKey(const ValueKey('chat-entry-bar'));

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _tapLink(WidgetTester t) async {
  await t.ensureVisible(_link.first);
  await t.tap(_link.first);
  await _settle(t);
}

/// A test on the real app: the widget tree and the providers end inside the
/// test, so their day timers do not outlive it.
void _appTest(
  String name,
  String start,
  Future<void> Function(WidgetTester t, _App app) body,
) {
  testWidgets(name, (t) async {
    final app = await _pump(t, start: start);
    await body(t, app);
    await t.pumpWidget(const SizedBox());
    app.container.dispose();
    await t.pump(const Duration(seconds: 1));
  });
}

void main() {
  late List<ChatEntryRequest> entries;

  setUp(() {
    entries = debugChatEntries = [];
    debugChatEntryContextOn = true;
  });

  tearDown(() {
    debugChatEntries = null;
    debugChatEntryContextOn = false;
  });

  test('the switch is off in the code', () {
    expect(kChatEntryContext, isFalse);
  });

  test('area of a screen (contract section 3)', () {
    const expected = <String, LifeDomain?>{
      '/health': LifeDomain.health,
      '/health/sleep': LifeDomain.health,
      '/today/health/water': LifeDomain.health,
      '/finance': LifeDomain.finance,
      '/finance/budget': LifeDomain.finance,
      '/settings/finance-rules': LifeDomain.finance,
      '/education': LifeDomain.education,
      '/education/courses/7/edit': LifeDomain.education,
      '/life-dashboard': LifeDomain.life,
      '/life/goals/new': LifeDomain.life,
      '/routines/insights': LifeDomain.life,
      '/programs': LifeDomain.life,
      '/trackers/3': LifeDomain.life,
      '/templates/library': LifeDomain.life,
      '/assets': LifeDomain.vehicle,
      '/assets/9/edit': LifeDomain.vehicle,
      '/today': null,
      '/today/lifecenter': null,
      '/home': null,
      '/search': null,
      '/settings': null,
      '/weekly': null,
      '/monthly': null,
      '/brain/insights': null,
      '/categories': null,
      '/financed': null,
      '/lifestyle': null,
      '/finance/': LifeDomain.finance,
      '/finance?x=1': LifeDomain.finance,
    };
    expected.forEach((path, area) {
      expect(areaForScreen(path), area, reason: path);
    });
    expect(ChatEntryRequest.fromScreen('/today').origin, ChatEntryOrigin.today);
    expect(ChatEntryRequest.fromScreen('/home').origin, ChatEntryOrigin.home);
    expect(
      ChatEntryRequest.fromScreen('/finance/budget'),
      const ChatEntryRequest(
        origin: ChatEntryOrigin.area,
        area: LifeDomain.finance,
        screen: '/finance/budget',
      ),
    );
  });

  group('through the real router', () {
    testWidgets('the router binds the one action', (t) async {
      ChatEntryPort.unbind();
      expect(ChatEntryPort.bound, isFalse);
      final app = await _pump(t);
      expect(ChatEntryPort.bound, isTrue);
      await t.pumpWidget(const SizedBox());
      app.container.dispose();
      await t.pump(const Duration(seconds: 1));
    });

    _appTest('Today and the home screen lead to the same action', '/today', (
      t,
      app,
    ) async {
      await _tapLink(t);
      expect(_input, findsOneWidget);
      expect(app.top, '/chat');
      expect(entries.single.origin, ChatEntryOrigin.today);
      expect(entries.single.area, isNull);
      expect(app.context, isNull);
      expect(_bar, findsNothing);
      app.router.pop();
      await _settle(t);
      expect(app.top, '/today');

      app.router.go('/home');
      await _settle(t);
      await _tapLink(t);
      expect(_input, findsOneWidget);
      expect(app.top, '/chat');
      expect(entries.last.origin, ChatEntryOrigin.home);
      expect(entries.last.area, isNull);
      expect(app.context, isNull);
      expect(_bar, findsNothing);
      app.router.pop();
      await _settle(t);
      expect(app.top, '/home');
    });

    _appTest('the dock logo on Today is the same action', '/today', (
      t,
      app,
    ) async {
      await t.tap(find.bySemanticsLabel('LifeOS').first);
      await _settle(t);
      expect(_input, findsOneWidget);
      expect(entries.single.origin, ChatEntryOrigin.dock);
      expect(app.context, isNull);
    });

    for (final (path, area, name) in const [
      ('/health', LifeDomain.health, 'From Health'),
      ('/finance', LifeDomain.finance, 'From Finance'),
      ('/education', LifeDomain.education, 'From Education & Work'),
      ('/life-dashboard', LifeDomain.life, 'From Life'),
      ('/assets', LifeDomain.vehicle, 'From Assets'),
    ]) {
      _appTest('the area screen $path opens the chat with its context', path, (
        t,
        app,
      ) async {
        await _tapLink(t);
        expect(_input, findsOneWidget);
        expect(app.top, '/chat');
        expect(entries.single.origin, ChatEntryOrigin.area);
        expect(entries.single.area, area);
        expect(entries.single.screen, path);
        expect(app.context?.area, area);
        expect(_bar, findsOneWidget);
        expect(find.text(name), findsOneWidget);
        // Only shown: nothing went into the input.
        expect(t.widget<TextField>(_input).controller!.text, isEmpty);
        // Hide closes the line; the chat stays.
        await t.tap(find.byKey(const ValueKey('chat-entry-bar-close')));
        await _settle(t);
        expect(_bar, findsNothing);
        expect(_input, findsOneWidget);
        // Back returns to the area.
        app.router.pop();
        await _settle(t);
        expect(app.top, path);
      });
    }

    _appTest('switch off: an area opens the chat with no line', '/finance', (
      t,
      app,
    ) async {
      debugChatEntryContextOn = false;
      await _tapLink(t);
      expect(_input, findsOneWidget);
      expect(entries.single.area, LifeDomain.finance);
      expect(app.context, isNull);
      expect(_bar, findsNothing);
    });

    _appTest('a later way in without an area clears the context', '/finance', (
      t,
      app,
    ) async {
      await _tapLink(t);
      expect(app.context?.area, LifeDomain.finance);
      app.router.pop();
      await _settle(t);
      app.router.go('/today');
      await _settle(t);
      await _tapLink(t);
      expect(app.context, isNull);
      expect(_bar, findsNothing);
    });

    _appTest('an owner change and an erase clear the context', '/health', (
      t,
      app,
    ) async {
      await _tapLink(t);
      expect(app.context?.area, LifeDomain.health);
      addTearDown(() => ScopeService.setCurrentUserId(null));
      ScopeService.setCurrentUserId('acct-b');
      await _settle(t);
      expect(app.context, isNull);
      expect(_bar, findsNothing);

      app.container
          .read(chatEntryContextProvider.notifier)
          .set(
            const ChatEntryContext(
              origin: ChatEntryOrigin.area,
              area: LifeDomain.finance,
            ),
          );
      await _settle(t);
      expect(_bar, findsOneWidget);
      await t.runAsync(() => BackupLifecycle.wipe(() async {}));
      await _settle(t);
      expect(app.context, isNull);
      expect(_bar, findsNothing);
    });

    _appTest(
      'Tell link (widget, Shortcuts, tile): same action, voice, '
          'Today under the chat, no context',
      '/finance',
      (t, app) async {
        await _tapLink(t);
        expect(app.context?.area, LifeDomain.finance);
        app.router.pop();
        await _settle(t);
        final handled = handleQuickCaptureLink(
          app.container,
          Uri.parse(kQuickCaptureUri),
          openChat: () => openChatForLaunch(
            app.router,
            container: app.container,
            origin: ChatEntryOrigin.tell,
          ),
        );
        expect(handled, isTrue);
        await _settle(t);
        expect(app.top, '/chat');
        expect(entries.last.origin, ChatEntryOrigin.tell);
        expect(app.context, isNull);
        app.router.pop();
        await _settle(t);
        expect(app.top, '/today');
      },
    );

    _appTest(
      'an open chat keeps its route and draft for every outside way',
      '/today',
      (t, app) async {
        await _tapLink(t);
        await t.enterText(_input, 'half');
        for (final origin in const [
          ChatEntryOrigin.tell,
          ChatEntryOrigin.share,
          ChatEntryOrigin.watch,
          ChatEntryOrigin.assistant,
        ]) {
          openChatForLaunch(
            app.router,
            container: app.container,
            origin: origin,
          );
          await _settle(t);
        }
        expect(entries.map((e) => e.origin).toList(), [
          ChatEntryOrigin.today,
          ChatEntryOrigin.tell,
          ChatEntryOrigin.share,
          ChatEntryOrigin.watch,
          ChatEntryOrigin.assistant,
        ]);
        expect(_input, findsOneWidget);
        expect(t.widget<TextField>(_input).controller!.text, 'half');
        app.router.pop();
        await _settle(t);
        expect(app.top, '/today');
      },
    );

    for (final path in const [
      '/journal',
      '/log/edit?date=2026-12-20',
      '/finance/quick-entry',
    ]) {
      _appTest('old way $path still opens its screen', path, (t, app) async {
        final match = app.router.routerDelegate.currentConfiguration;
        expect(match.isError, isFalse);
        expect(app.top, path == '/journal' ? '/today' : path.split('?').first);
        expect(find.byType(ChatPage), findsNothing);
      });
    }
  });
}
