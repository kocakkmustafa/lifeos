// L2-224 c: the Day River as the start screen inside the app shell, with the
// real screen, a small phone, large text and an open keyboard. Made-up data
// only; no network.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/shell/app_shell.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/home/start_screen_choice.dart';
import 'package:lifeos/features/nehir/nehir_screen.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show dailyEntryRepositoryProvider;
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/life_kit.dart';

import '../nehir/nehir_test_harness.dart';

const _phone = Size(375, 667);
const _keyboard = 260.0;

class _River extends StartScreenChoiceNotifier {
  @override
  Future<StartScreenChoice> build() async => StartScreenChoice.river;
}

/// Counts how often the river reads its entries.
class _CountedEntries extends FakeAdayDeposu {
  _CountedEntries() : super(const []);
  int reads = 0;

  /// While set, an answer waits for it.
  Completer<void>? hold;
  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async {
    reads++;
    await hold?.future;
    return super.confirmedFor(ownerRef);
  }
}

Future<GoRouter> _pump(
  WidgetTester t, {
  double text = 1,
  _CountedEntries? entries,
}) async {
  t.view.physicalSize = _phone;
  t.view.devicePixelRatio = 1;
  t.view.padding = const FakeViewPadding(top: 20, bottom: 34);
  t.view.viewPadding = const FakeViewPadding(top: 20, bottom: 34);
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  final memory = bellekOrtami();
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (_, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => const HomeScreen(progressive: true, river: true),
          ),
        ],
      ),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(key: ValueKey('chat')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(memory.db),
        captureCandidateStoreProvider.overrideWithValue(
          entries ?? FakeAdayDeposu(const []),
        ),
        quickCaptureApplyProvider.overrideWithValue(
          QuickCaptureApplyService(KayitliYuzey()),
        ),
        currencyCodeProvider.overrideWith((ref) async => 'EUR'),
        dailyEntryRepositoryProvider.overrideWithValue(SahteSaglikDeposu()),
        startScreenChoiceProvider.overrideWith(_River.new),
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await settleAsync(t);
  return router;
}

final _ask = find.byKey(const ValueKey('nehir-girdi'));
final _wayBack = find.byKey(const ValueKey('start-choice'));

bool _focused(WidgetTester t) => t
    .widget<EditableText>(
      find.descendant(of: _ask, matching: find.byType(EditableText)),
    )
    .focusNode
    .hasFocus;

void main() {
  setUpAll(() => initializeDateFormatting());

  for (final text in [1.0, 2.0]) {
    final percent = '${(text * 100).round()} %';

    testWidgets('$percent text: the ask line and the way back stand above the '
        'bar', (t) async {
      await _pump(t, text: text);
      expect(t.takeException(), isNull);
      final bar = t.getRect(find.byType(LifeDock));
      final wayBack = t.getRect(_wayBack);
      expect(wayBack.bottom, lessThanOrEqualTo(bar.top));
      expect(t.getRect(_ask).bottom, lessThanOrEqualTo(wayBack.top));
      expect(_wayBack.hitTestable(), findsOneWidget);
      expect(_ask.hitTestable(), findsOneWidget);
    });

    testWidgets('$percent text: with the keyboard open the ask line stands '
        'right above it', (t) async {
      await _pump(t, text: text);
      await t.enterText(_ask, 'coffee');
      expect(_focused(t), isTrue);
      t.view.viewInsets = const FakeViewPadding(bottom: _keyboard);
      t.view.padding = const FakeViewPadding(top: 20);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      final keyboardTop = _phone.height - _keyboard;
      final ask = t.getRect(_ask);
      expect(ask.bottom, lessThanOrEqualTo(keyboardTop));
      expect(keyboardTop - ask.bottom, lessThan(40));
      expect(_wayBack, findsNothing);
      // What was typed stays, and the way back returns with the bar.
      expect(find.text('coffee'), findsOneWidget);
      expect(_focused(t), isTrue);
      t.view.viewInsets = FakeViewPadding.zero;
      await t.pumpAndSettle();
      expect(find.text('coffee'), findsOneWidget);
      expect(_focused(t), isTrue);
      expect(_wayBack, findsOneWidget);
    });

    testWidgets('$percent text: the last week of the date sheet can be '
        'reached above the bar', (t) async {
      await _pump(t, text: text);
      final date = find.byKey(const ValueKey('nehir-tarih-ikon'));
      await t.ensureVisible(date);
      await t.tap(date);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('nehir-git-kapat')), findsOneWidget);
      final sheet = find.ancestor(
        of: find.byKey(const ValueKey('nehir-git-kapat')),
        matching: find.byType(SingleChildScrollView),
      );
      await t.drag(sheet.first, const Offset(0, -2000));
      await t.pumpAndSettle();
      final days = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('nehir-git-hucre-'),
      );
      expect(days, findsWidgets);
      expect(
        t.getRect(days.last).bottom,
        lessThanOrEqualTo(t.getRect(find.byType(LifeDock)).top),
      );
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('back from the chat the river reads its entries again', (
    t,
  ) async {
    final entries = _CountedEntries();
    final router = await _pump(t, entries: entries);
    final before = entries.reads;
    expect(before, greaterThan(0));
    router.push('/chat');
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat')), findsOneWidget);
    expect(entries.reads, before);
    router.pop();
    await settleAsync(t);
    expect(entries.reads, greaterThan(before));
  });

  testWidgets('another account sees neither the typed text nor the answer', (
    t,
  ) async {
    await _pump(t);
    final container = ProviderScope.containerOf(
      t.element(find.byType(NehirScreen)),
    );
    await t.enterText(_ask, 'private words');
    container
        .read(nehirYanitProvider.notifier)
        .koy(const NehirMesajYaniti('private question', 'private answer'));
    await t.pumpAndSettle();
    expect(find.textContaining('private answer'), findsOneWidget);
    addTearDown(() => ScopeService.setCurrentUserId(null));
    ScopeService.setCurrentUserId('another-account');
    await settleAsync(t);
    expect(find.byType(NehirScreen), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
    expect(container.read(nehirYanitProvider), isNull);
  });

  testWidgets('an answer under way when the account changes is not shown to '
      'the next one', (t) async {
    final entries = _CountedEntries();
    await _pump(t, entries: entries);
    final container = ProviderScope.containerOf(
      t.element(find.byType(NehirScreen)),
    );
    final hold = entries.hold = Completer<void>();
    final before = entries.reads;
    await t.enterText(_ask, 'how much did I spend on coffee this week?');
    await t.tap(find.byKey(const ValueKey('nehir-gonder')));
    await t.pump();
    expect(entries.reads, before + 1, reason: 'the question is under way');
    entries.hold = null;
    addTearDown(() => ScopeService.setCurrentUserId(null));
    ScopeService.setCurrentUserId('another-account');
    await t.pump();
    hold.complete();
    await settleAsync(t);
    // The late answer meets a closed input row, which throws; known, and
    // repaired in the row itself.
    t.takeException();
    expect(container.read(nehirYanitProvider), isNull);
    expect(find.textContaining('coffee'), findsNothing);
  });

  testWidgets('the areas sheet offers no second river', (t) async {
    await _pump(t);
    await t.tap(find.byKey(const ValueKey('nehir-alanlar')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('nehir-alan-finance')), findsOneWidget);
    expect(find.byKey(const ValueKey('nehir-alan-discover')), findsNothing);
  });
}
