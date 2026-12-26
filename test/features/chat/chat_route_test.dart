// L2-053 — AI kapalıyken sohbet önce yönlendiriciye sorar: soru yanıtlanır
// ama yazılmaz, plan harcama olmaz, olumsuz cümle kaydedilmez, değişiklik
// tek kaydı adlandırır ya da sorar; karışık mesaj iki sonucu birden verir.
// Hiçbiri bekleyen nota da gitmez.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/story/story_surface.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/in_memory_capture_candidate_store.dart';

class _Sinks implements QuickCaptureSinks {
  final calls = <String>[];
  @override
  Future<void> addExpense(double a, String? n, DateTime d) async =>
      calls.add('expense:${a.toInt()}');
  @override
  Future<void> addFinance(String t, double a, String? n, DateTime d) async =>
      calls.add('$t:${a.toInt()}');
  @override
  Future<void> addHealthEntry(
    String t,
    double v,
    String? u,
    DateTime d,
  ) async => calls.add('health:$t:${v.toInt()}');
  @override
  Future<void> setMood(int m, DateTime d) async => calls.add('mood:$m');
  @override
  Future<void> brainIngest(CaptureType t, double a, DateTime d) async {}
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

class _Env {
  _Env(this.sinks, this.mem);
  final _Sinks sinks;
  final _Mem mem;
}

Future<_Env> _pump(WidgetTester tester, {String lang = 'tr'}) async {
  final sinks = _Sinks();
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      currencyCodeProvider.overrideWith((ref) async => 'TRY'),
      captureCommitProvider.overrideWithValue(
        CaptureCommitService(
          store: InMemoryCaptureCandidateStore(),
          legacy: QuickCaptureApplyService(sinks),
        ),
      ),
      aiGatewayClientProvider.overrideWith((ref) {
        network = true;
        throw StateError('AI kapalıyken ağ istemcisi okunmamalı');
      }),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(() => expect(network, isFalse));
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return _Env(sinks, mem);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

/// The strip took every record part (the other routes stay the chat's).
StoryTaken _records(RoutedMessage routed, {String rest = ''}) =>
    StoryTaken(rest, {
      for (final (i, p) in routed.parts.indexed)
        if (p.route == MessageRoute.record) i,
    });

void main() {
  final tr = AppLocalizationsTr();
  final en = AppLocalizationsEn();

  testWidgets('karışık mesaj: kayıt kartı VE soru yanıtı; onay yalnız '
      'harcamayı yazar, soru nota gitmez', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'dün 300 lira harcadım, bu ay ne kadar oldu?');
    expect(find.text(tr.routeQuestionOffline), findsOneWidget);
    expect(find.text('Onayla'), findsOneWidget);
    expect(e.sinks.calls, isEmpty, reason: 'onaysız yazma yok');
    expect(e.mem.store.load(), isEmpty, reason: 'soru bekleyen not olmaz');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, ['expense:300']);
  });

  for (final (lang, text) in [
    ('tr', 'bu ay ne kadar harcadım?'),
    ('tr', 'bugün su içtim mi'),
    ('en', 'how much did I spend this month?'),
  ]) {
    testWidgets('[$lang] soru "$text": yanıt, kart ve not yok', (tester) async {
      final e = await _pump(tester, lang: lang);
      await _send(tester, text);
      final l = lang == 'tr' ? tr : en;
      expect(find.text(l.routeQuestionOffline), findsOneWidget);
      expect(find.text(lang == 'tr' ? 'Onayla' : 'Approve'), findsNothing);
      expect(e.mem.store.load(), isEmpty);
      expect(e.sinks.calls, isEmpty);
    });
  }

  for (final (lang, text) in [
    ('tr', 'yarın 200 lira harcayacağım'),
    ('en', 'I will spend 200 on shoes tomorrow'),
  ]) {
    testWidgets('[$lang] plan "$text": harcama olmaz', (tester) async {
      final e = await _pump(tester, lang: lang);
      await _send(tester, text);
      final l = lang == 'tr' ? tr : en;
      expect(find.text(l.routePlanNotSaved), findsOneWidget);
      expect(find.text(lang == 'tr' ? 'Onayla' : 'Approve'), findsNothing);
      expect(e.mem.store.load(), isEmpty);
    });
  }

  testWidgets('olumsuz + kayıt: "su içmedim ama 3 kahve içtim" su kaydı '
      'üretmez, olumsuz yanıtı gelir', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'su içmedim ama 3 kahve içtim');
    expect(find.text(tr.routeNegationNotSaved), findsOneWidget);
    // Kayıt parçası eski yolda kalır (gerekirse bekleyen not); olumsuz
    // parça nota gitmez.
    expect(
      e.mem.store.load().map((n) => n.text),
      everyElement(isNot(contains('içmedim'))),
    );
    while (find.text('Onayla').evaluate().isNotEmpty) {
      await tester.tap(find.text('Onayla').first);
      await tester.pumpAndSettle();
    }
    expect(
      e.sinks.calls.where((c) => c.startsWith('health:hydration')),
      isEmpty,
    );
  });

  testWidgets('olumsuz "bugün harcama yapmadım": kart ve not yok', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'bugün hiç harcama yapmadım');
    expect(find.text(tr.routeNegationNotSaved), findsOneWidget);
    expect(find.text('Onayla'), findsNothing);
    expect(e.mem.store.load(), isEmpty);
  });

  testWidgets('değişiklik yeni kayıt olmaz: "300 değil 350 olacaktı" '
      'kayıt adlandırılamıyorsa sorulur', (tester) async {
    final e = await _pump(tester);
    await _send(tester, '300 değil 350 olacaktı');
    expect(find.text('Onayla'), findsNothing);
    expect(e.mem.store.load(), isEmpty);
    expect(e.sinks.calls, isEmpty);
    expect(find.text(tr.routeChangeAsk), findsOneWidget);
  });

  testWidgets('Türkçe telefonda "Mi salario 1200 €": soru sayılmaz, kart '
      'çıkar', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'Mi salario 1200 €');
    expect(find.text(tr.routeQuestionOffline), findsNothing);
    expect(find.textContaining('1200'), findsWidgets);
    expect(find.text('Onayla'), findsOneWidget);
    expect(e.sinks.calls, isEmpty);
  });

  testWidgets('yalnız kayıt: eski yol aynı ("500 ml su içtim" tek kart)', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, '500 ml su içtim');
    expect(find.text('Onayla'), findsOneWidget);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, ['health:hydration_ml:500']);
  });

  group('L2-062 story strip before the route', () {
    tearDown(() => StorySurface.debugRouted = null);

    testWidgets('strip takes every record: question still answered, no card', (
      tester,
    ) async {
      final seen = <String>[];
      StorySurface.debugRouted = (routed, text) async {
        seen.add(text);
        return _records(routed);
      };
      final e = await _pump(tester);
      await _send(tester, 'dün 300 lira harcadım, bu ay ne kadar oldu?');
      expect(seen, hasLength(1));
      expect(find.text(tr.routeQuestionOffline), findsOneWidget);
      expect(find.text('Onayla'), findsNothing);
      expect(e.mem.store.load(), isEmpty);
      expect(e.sinks.calls, isEmpty);
    });

    testWidgets('strip takes the record: negation and plan still answered', (
      tester,
    ) async {
      StorySurface.debugRouted = (routed, text) async => _records(routed);
      final e = await _pump(tester);
      await _send(tester, 'su içmedim ama 3 kahve içtim');
      expect(find.text(tr.routeNegationNotSaved), findsOneWidget);
      await _send(tester, 'yarın 200 lira harcayacağım');
      expect(find.text(tr.routePlanNotSaved), findsOneWidget);
      expect(e.sinks.calls, isEmpty);
    });

    testWidgets('strip takes some records: the rest goes the old way, the '
        'question is still answered', (tester) async {
      StorySurface.debugRouted = (routed, text) async =>
          _records(routed, rest: '500 ml su içtim');
      final e = await _pump(tester);
      await _send(tester, 'dün 300 lira harcadım, bu ay ne kadar oldu?');
      expect(find.text(tr.routeQuestionOffline), findsOneWidget);
      expect(find.text('Onayla'), findsOneWidget);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['health:hydration_ml:500']);
    });

    testWidgets('strip takes nothing (null): old path unchanged', (
      tester,
    ) async {
      StorySurface.debugRouted = (routed, text) async => null;
      final e = await _pump(tester);
      await _send(tester, '500 ml su içtim');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['health:hydration_ml:500']);
    });

    testWidgets('a strip that throws loses nothing: the message goes the '
        'old way', (tester) async {
      StorySurface.debugRouted = (routed, text) async =>
          throw StateError('strip');
      final e = await _pump(tester);
      await _send(tester, '500 ml su içtim');
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, ['health:hydration_ml:500']);
    });
  });
}
