import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _FakeParse implements AiParseService {
  int calls = 0;
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async {
    calls++;
    return const AiParseResult(
      confidence: .9,
      actions: [
        AiAction(
          type: 'health_log',
          date: '2026-11-18',
          data: {'type': 'health_log', 'water_ml': 500},
        ),
      ],
    );
  }
}

class _FakeApply implements AiEntryApplyService {
  int applied = 0;
  @override
  Future<int> apply(
    AiParseResult result, {
    void Function()? checkCurrent,
  }) async {
    applied++;
    return result.actions.length;
  }
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  required bool ai,
  required _Mem mem,
  _FakeParse? parse,
  _FakeApply? apply,
  double scale = 1,
  Brightness brightness = Brightness.light,
}) async {
  var networkTouched = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => ai),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      if (!ai)
        aiGatewayClientProvider.overrideWith((ref) {
          networkTouched = true;
          throw StateError('AI kapalıyken ağ istemcisi okunmamalı');
        }),
      if (parse != null) aiParseServiceProvider.overrideWithValue(parse),
      if (apply != null) aiEntryApplyServiceProvider.overrideWithValue(apply),
    ],
  );
  addTearDown(container.dispose);
  addTearDown(() => expect(networkTouched, isFalse));
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: buildAppTheme(brightness: brightness),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ChatPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('boş durum: yalnız silik rehber cümle, örnek/öneri çipi yok', (
    tester,
  ) async {
    await _pump(tester, ai: true, mem: _Mem());
    expect(find.byKey(const ValueKey('chat-guide')), findsOneWidget);
    expect(find.textContaining('LifeOS kaydeder'), findsOneWidget);
    expect(find.byType(ActionChip), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byType(InputChip), findsNothing);
    expect(find.text('Mesaj'), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-plus')), findsOneWidget);
    expect(find.byKey(const ValueKey('chat-voice')), findsOneWidget);
    final field = tester.widget<TextField>(
      find.byKey(const ValueKey('chat-input')),
    );
    expect(field.style!.fontSize, 17);
  });

  testWidgets('D2: AI kapalıyken not yerelde saklanır, ağ yok', (tester) async {
    final mem = _Mem();
    final c = await _pump(tester, ai: false, mem: mem);
    expect(find.text('Yaz; sonra işlenir'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('chat-input')),
      'Öğlen salata yedim',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pumpAndSettle();
    expect(find.text('Şu an yapay zekâ kapalı'), findsOneWidget);
    expect(find.textContaining('not olarak sakladım'), findsOneWidget);
    expect(find.text('Bekleyen 1 not'), findsOneWidget);
    final saved = mem.store.load();
    expect(saved.single.text, 'Öğlen salata yedim');
    expect(c.read(chatPendingNotesProvider).length, 1);
  });

  testWidgets(
    'AI açık: kart çıkar, Onayla yazar, bekleyen not kaydı temizlenir',
    (tester) async {
      final mem = _Mem();
      await mem.store.save([
        ChatPendingNote(
          id: 'a',
          text: '500 ml su içtim',
          createdAt: DateTime(2026, 11, 18),
        ),
      ]);
      final parse = _FakeParse();
      final apply = _FakeApply();
      await _pump(tester, ai: true, mem: mem, parse: parse, apply: apply);
      expect(find.textContaining('Bekleyen 1 notunu'), findsOneWidget);
      await tester.tap(find.text('Şimdi işle'));
      await tester.pumpAndSettle();
      expect(parse.calls, 1);
      expect(find.text('Onayla'), findsOneWidget);
      expect(find.text('Düzelt'), findsOneWidget);
      expect(apply.applied, 0); // onaysız yazım yok
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(apply.applied, 1);
      expect(find.text('1 kayıt işlendi.'), findsOneWidget);
      expect(mem.store.load(), isEmpty);
    },
  );

  testWidgets('Düzelt: yazım yok, metin kutuya döner', (tester) async {
    final parse = _FakeParse();
    final apply = _FakeApply();
    await _pump(tester, ai: true, mem: _Mem(), parse: parse, apply: apply);
    await tester.enterText(
      find.byKey(const ValueKey('chat-input')),
      '500 ml su içtim',
    );
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('chat-send')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Düzelt'));
    await tester.pumpAndSettle();
    expect(apply.applied, 0);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('chat-input')))
          .controller!
          .text,
      '500 ml su içtim',
    );
  });

  for (final dark in [false, true]) {
    testWidgets(
      'a11y: 48 dp, etiketli, kontrast >=4.5 (${dark ? 'koyu' : 'açık'}), 2x metin',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          ai: true,
          mem: _Mem(),
          scale: 2,
          brightness: dark ? Brightness.dark : Brightness.light,
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(tester.takeException(), isNull);
        handle.dispose();
      },
    );
  }
}
