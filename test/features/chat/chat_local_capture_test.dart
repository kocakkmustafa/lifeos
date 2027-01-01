// LIFE-UI-08a — AI kapalıyken sohbet: yerel ayrıştırıcı → onay kartı → tek
// kayıt. Kriz kontrolü önce; belirsiz miktar sorulur; ağ/AI yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../helpers/health_value_gate_fake.dart';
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
      confidence: .2,
      actions: [
        AiAction(type: 'unknown', date: '', data: {'type': 'unknown'}),
      ],
    );
  }
}

class _Mem {
  Object? value;
  late final store = ChatPendingStore(
    read: (_) => value,
    write: (_, v) async => value = v,
  );
}

class _Env {
  _Env(this.sinks, this.mem, this.container);
  final _Sinks sinks;
  final _Mem mem;
  final ProviderContainer container;
}

Future<_Env> _pump(
  WidgetTester tester, {
  bool ai = false,
  String lang = 'tr',
  AiParseService? parse,
  String symbol = '₺',
  String code = 'TRY',
}) async {
  final sinks = _Sinks();
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => ai),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      currencySymbolProvider.overrideWith((ref) async => symbol),
      currencyCodeProvider.overrideWith((ref) async => code),
      captureCommitProvider.overrideWithValue(
        CaptureCommitService(
          store: InMemoryCaptureCandidateStore(),
          legacy: QuickCaptureApplyService(sinks),
        ),
      ),
      if (parse != null) aiParseServiceProvider.overrideWithValue(parse),
      if (!ai)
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
  return _Env(sinks, mem, container);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

void main() {
  final cases = <(String, String, String, List<String>)>[
    ('tr', '500 ml su içtim', 'su', ['health:hydration_ml:500']),
    ('en', 'drank 500 ml water', 'water', ['health:hydration_ml:500']),
    ('tr', '7 saat uyudum', 'uyku', ['health:sleep_tst_min:420']),
    ('en', 'slept 7 hours', 'sleep', ['health:sleep_tst_min:420']),
    ('tr', '120 TL market', 'market', ['expense:120']),
    ('en', 'spent 120 TL on groceries', 'groceries', ['expense:120']),
    ('tr', 'ruh halim 4', 'ruh', ['mood:4']),
    ('en', 'mood 4', 'mood', ['mood:4']),
  ];

  for (final (lang, text, _, writes) in cases) {
    testWidgets('[$lang] "$text": kart çıkar, onaysız yazım yok, Onayla → tek '
        'kayıt, bekleyen not yok', (tester) async {
      final e = await _pump(tester, lang: lang);
      await _send(tester, text);
      final approve = lang == 'tr' ? 'Onayla' : 'Approve';
      expect(find.text(approve), findsOneWidget);
      expect(e.sinks.calls, isEmpty, reason: 'onaysız yazma YOK');
      expect(e.mem.store.load(), isEmpty);
      await tester.tap(find.text(approve));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, writes);
      expect(
        find.text(lang == 'tr' ? '1 kayıt işlendi.' : '1 record saved.'),
        findsOneWidget,
      );
      expect(e.mem.store.load(), isEmpty);
    });
  }

  testWidgets('L2-173: a health value the person did not agree to save: '
      'nothing kept, no failure said, the card stays', (tester) async {
    bindFakeHealthGate();
    final e = await _pump(tester, lang: 'en');
    await _send(tester, 'drank 500 ml water');
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    expect(e.sinks.calls, isEmpty);
    expect(find.text(l.chatNothingApplied), findsNothing);
    expect(find.text(l.chatFailedBeforeWrite), findsNothing);
    expect(find.text('Approve'), findsOneWidget);
  });

  // Sim kusuru: hesap USD iken "50 TL market harcadım" kartta "$50" gösterip
  // Onayla'da belirsiz "Hiçbir şey yazılmadı" veriyordu. Artık kart metindeki
  // para birimini gösterir, uyuşmazlığı açıkça söyler; yazılmaz, dönüştürülmez.
  testWidgets('USD profil + "50 TL market": kart ₺50 + uyuşmazlık notu; '
      'Onayla açıklayıcı mesaj, kayıt YOK', (tester) async {
    final e = await _pump(tester, symbol: r'$', code: 'USD');
    await _send(tester, '50 TL market harcadım');
    expect(find.textContaining('₺50'), findsOneWidget);
    expect(find.textContaining(r'$50'), findsNothing);
    expect(find.textContaining('TRY'), findsOneWidget);
    expect(find.textContaining('USD'), findsOneWidget);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, isEmpty);
    expect(find.textContaining('Hiçbir şey yazılmadı'), findsNothing);
    expect(find.textContaining('birimi değiştirmeden'), findsWidgets);
  });

  testWidgets('USD profil + "50 dolar market": kart \$50, Onayla → yazılır', (
    tester,
  ) async {
    final e = await _pump(tester, symbol: r'$', code: 'USD');
    await _send(tester, '50 dolar market');
    expect(find.textContaining(r'$50'), findsOneWidget);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, ['expense:50']);
  });

  testWidgets('TRY profil + "50 dolar market": ₺ UYDURULMAZ; \$50 + uyarı, '
      'yazılmaz', (tester) async {
    final e = await _pump(tester);
    await _send(tester, '50 dolar market');
    expect(find.textContaining(r'$50'), findsOneWidget);
    expect(find.textContaining('₺50'), findsNothing);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, isEmpty);
  });

  testWidgets(
    'TRY profil + "maaşım 3000 dolardı": USD açık, uyuşmazlık, yazım yok',
    (tester) async {
      final e = await _pump(tester);
      await _send(tester, 'maaşım 3000 dolardı');
      expect(find.textContaining('USD'), findsWidgets);
      await tester.tap(find.text('Onayla'));
      await tester.pumpAndSettle();
      expect(e.sinks.calls, isEmpty);
      expect(find.textContaining('birimi değiştirmeden'), findsWidgets);
    },
  );

  testWidgets(
    '"CL\$ 50 market": desteklenmeyen birim: profil simgesi uydurulmaz, kart/yazım yok',
    (tester) async {
      final e = await _pump(tester, symbol: r'$', code: 'USD');
      await _send(tester, r'CL$ 50 market');
      expect(find.textContaining(r'$50'), findsNothing);
      expect(find.text('Onayla'), findsNothing);
      expect(e.sinks.calls, isEmpty);
    },
  );

  // L2-059: GBP is read now; on a USD profile it is shown and never saved.
  testWidgets('USD profil + "50 GBP market": kart GBP, Onayla → yazım yok', (
    tester,
  ) async {
    final e = await _pump(tester, symbol: r'$', code: 'USD');
    await _send(tester, '50 GBP market');
    expect(find.textContaining(r'$50'), findsNothing);
    expect(find.textContaining('GBP'), findsWidgets);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, isEmpty);
    expect(find.textContaining('birimi değiştirmeden'), findsWidgets);
  });

  testWidgets('"Euro 2024 izledim" ve "dolar kuru 50": yazım yok', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'Euro 2024 izledim');
    await _send(tester, 'dolar kuru 50');
    expect(e.sinks.calls, isEmpty);
  });

  testWidgets('"50 market" (birim ve tür yok): kart/yazım yok', (tester) async {
    final e = await _pump(tester, symbol: r'$', code: 'USD');
    await _send(tester, '50 market');
    expect(find.text('Onayla'), findsNothing);
    expect(e.sinks.calls, isEmpty);
  });

  testWidgets('vazgeç (Düzelt): kayıt YOK', (tester) async {
    final e = await _pump(tester);
    await _send(tester, '500 ml su içtim');
    await tester.tap(find.text('Düzelt'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, isEmpty);
    expect(find.text('Onayla'), findsNothing);
  });

  for (final (lang, text) in [
    ('tr', 'biraz su içtim'),
    ('tr', 'market harcaması yaptım'),
    ('tr', 'Kaydet: ruh halim'),
    ('en', 'I spent some money on groceries'),
    ('en', 'slept a lot'),
    ('en', 'log my mood'),
  ]) {
    testWidgets('[$lang] belirsiz miktar "$text": soru, kart/kayıt/not yok', (
      tester,
    ) async {
      final e = await _pump(tester, lang: lang);
      await _send(tester, text);
      expect(
        find.textContaining(lang == 'tr' ? 'tam miktar lazım' : 'exact amount'),
        findsOneWidget,
      );
      expect(find.text(lang == 'tr' ? 'Onayla' : 'Approve'), findsNothing);
      expect(e.sinks.calls, isEmpty);
      expect(e.mem.store.load(), isEmpty, reason: 'varsayılan miktar yok');
    });
  }

  // Yazıyla söylenen sayı da miktardır: "bir bardak" = "1 bardak".
  testWidgets('[tr] "bir bardak su içtim": kart var, onayla 250 ml', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'bir bardak su içtim');
    expect(find.textContaining('tam miktar lazım'), findsNothing);
    expect(e.sinks.calls, isEmpty, reason: 'onaydan önce yazım yok');
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.sinks.calls, ['health:hydration_ml:250']);
  });

  // Düşük güven: sözcükten sayı TÜRETİLMEZ (reviewer ENGEL 1). Kart yok,
  // yazım yok, soru var; anlamlı ham metin bekleyen notta kalır.
  for (final (lang, text) in [
    ('tr', 'ruh halim iyi değil'),
    ('tr', 'ruh halim çok iyi değil'),
    ('tr', 'kahve 45'),
    ('en', 'mood good'),
  ]) {
    testWidgets(
      '[$lang] düşük güven "$text": kart yok, sayı türetilmez, soru',
      (tester) async {
        final e = await _pump(tester, lang: lang);
        await _send(tester, text);
        expect(find.text(lang == 'tr' ? 'Onayla' : 'Approve'), findsNothing);
        expect(e.sinks.calls, isEmpty);
        expect(
          find.textContaining(
            lang == 'tr' ? 'tam miktar lazım' : 'exact amount',
          ),
          findsOneWidget,
        );
      },
    );
  }

  testWidgets('karışık metin: her aday KENDİ kartında (çift yazım yok)', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, '500 ml su içtim, 120 TL market');
    expect(find.text('Onayla'), findsNWidgets(2));
    expect(e.sinks.calls, isEmpty);
    await tester.tap(find.text('Onayla').first);
    await tester.pumpAndSettle();
    expect(e.sinks.calls, hasLength(1), reason: 'yalnız onaylanan kart yazar');
    expect(find.text('Onayla'), findsOneWidget);
  });

  testWidgets('uzun serbest günlük cümlesi: soru + ham metin bekleyen notta', (
    tester,
  ) async {
    final e = await _pump(tester);
    const diary =
        'Bugün sabah erken kalktım, kahvaltı yaptım ve gün boyu uyku '
        'düzenimi düşündüm, işe gitmek istemedim';
    await _send(tester, diary);
    expect(e.sinks.calls, isEmpty);
    expect(e.mem.store.load().single.text, contains('uyku düzenimi'));
  });

  // Kapsam dışı türler yerel yola GİRMEZ → bekleyen not (eskisi gibi).
  for (final text in [
    '2 kahve içtim',
    '30 dk koşu yaptım',
    '8000 adım attım',
    'elektrik faturası 450 TL',
  ]) {
    testWidgets('kapsam dışı "$text": kart yok, bekleyen not', (tester) async {
      final e = await _pump(tester);
      await _send(tester, text);
      expect(find.text('Onayla'), findsNothing);
      expect(e.sinks.calls, isEmpty);
      expect(e.mem.store.load(), isNotEmpty);
    });
  }

  testWidgets('tanınmayan metin → bekleyen not (eskisi gibi)', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'Öğlen salata yedim');
    expect(find.text('Şu an yapay zekâ kapalı'), findsOneWidget);
    expect(e.mem.store.load().single.text, 'Öğlen salata yedim');
    expect(e.sinks.calls, isEmpty);
  });

  testWidgets('karışık: tanınan kart + tanınmayan parça bekleyen nota', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, '500 ml su içtim, salata yedim');
    expect(find.text('Onayla'), findsOneWidget);
    expect(e.mem.store.load().single.text, contains('salata'));
    expect(e.sinks.calls, isEmpty);
  });

  testWidgets('kriz metni yerel ayrıştırmaya girmez: kart/yazım/not yok', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, '500 ml su içtim, intihar etmek istiyorum');
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.text('Onayla'), findsNothing);
    expect(e.sinks.calls, isEmpty);
    expect(e.mem.store.load(), isEmpty);
  });

  testWidgets('AI açıkken yerel yol çalışmaz: metin AI hattına gider', (
    tester,
  ) async {
    final parse = _FakeParse();
    final e = await _pump(tester, ai: true, parse: parse);
    await _send(tester, '500 ml su içtim');
    expect(parse.calls, 1, reason: 'AI açık yol aynen çalışır');
    expect(find.text('Onayla'), findsNothing, reason: 'yerel kart yok');
    expect(e.sinks.calls, isEmpty);
  });
}
