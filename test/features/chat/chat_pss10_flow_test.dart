// LIFE-UI-08d — PSS-10 sohbet akışı (AI kapalı). Kriz önce; geçersiz yanıt
// yeniden sorulur, uydurma/varsayılan yok; onaysız yazım yok; onayda TEK kayıt;
// ters puanlama 4,5,7,8; tıbbi yorum/bant yok; ağ/AI yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/local_pss10_intent.dart';
import 'package:lifeos/features/health/data/repositories/pss10_repository.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _MemPss extends Pss10Repository {
  final saved = <PSS10Result>[];
  @override
  Future<List<PSS10Result>> getAll() async => List.of(saved);
  @override
  Future<void> save(PSS10Result r) async {
    saved.removeWhere((x) => x.id == r.id);
    saved.add(r);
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
  _Env(this.repo, this.mem, this.container);
  final _MemPss repo;
  final _Mem mem;
  final ProviderContainer container;
}

Future<_Env> _pump(WidgetTester tester, {String lang = 'tr'}) async {
  final repo = _MemPss();
  final mem = _Mem();
  var network = false;
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => false),
      chatPendingStoreProvider.overrideWithValue(mem.store),
      pss10RepoProvider.overrideWithValue(repo),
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
  return _Env(repo, mem, container);
}

Future<void> _send(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const ValueKey('chat-input')), text);
  await tester.pump();
  await tester.tap(find.byKey(const ValueKey('chat-send')));
  await tester.pumpAndSettle();
}

Future<void> _answerAll(WidgetTester tester, List<String> answers) async {
  for (final a in answers) {
    await _send(tester, a);
  }
}

// 0 Hiçbir zaman · 1 Neredeyse hiç · 2 Bazen · 3 Oldukça sık · 4 Çok sık
const _answers = [
  '1',
  'bazen',
  '3',
  '0',
  'neredeyse hiç',
  '2',
  '3',
  '4',
  '0',
  '1',
];
// responses = [1,2,3,0,1,2,3,4,0,1]; ters: idx3→4, idx4→3, idx6→1, idx7→0
// düz: 1+2+3+2+0+1 = 9; ters: 4+3+1+0 = 8 → 17
const _expectedResponses = [1, 2, 3, 0, 1, 2, 3, 4, 0, 1];

void main() {
  group('saf yardımcılar', () {
    test('açık PSS-10 ifadeleri tanınır; sıradan metin tanınmaz', () {
      for (final t in [
        'PSS-10 yapalım',
        'pss10',
        'algılanan stres ölçeği',
        'Stres Ölçeği yapalım',
        'perceived stress scale',
        'PSS yapalım',
      ]) {
        expect(wantsPss10(t), isTrue, reason: t);
      }
      for (final t in [
        'çok stresliyim',
        'su içtim 500 ml',
        'ruh halim iyi',
        'stres testi',
        'stres testi sonucumu sil',
        'kardiyak stres testi yaptırdım',
        'stress test',
        'cardiac stress test results',
        'PSS-10 sonucumu sil',
        'delete my PSS-10 result',
        'PSS-10 sonucunu düzelt',
      ]) {
        expect(wantsPss10(t), isFalse, reason: t);
      }
    });

    test('yanıt: yalnız 0-4 ya da etiket; gerisi geçersiz', () {
      expect(
        [
          for (final t in ['0', '1', '2', '3', '4']) parsePss10Answer(t),
        ],
        [0, 1, 2, 3, 4],
      );
      expect(parsePss10Answer('Hiçbir zaman'), 0);
      expect(parsePss10Answer('Neredeyse hiç'), 1);
      expect(parsePss10Answer('bazen'), 2);
      expect(parsePss10Answer('Oldukça sık'), 3);
      expect(parsePss10Answer('çok sık.'), 4);
      // Yerelleştirilmiş etiket (örn. Almanca) kabul edilir; bilinmeyen reddedilir.
      const de = ['Nie', 'Fast nie', 'Manchmal', 'Ziemlich oft', 'Sehr oft'];
      expect(parsePss10Answer('Manchmal', localizedLabels: de), 2);
      expect(parsePss10Answer('sehr oft.', localizedLabels: de), 4);
      expect(parsePss10Answer('Vielleicht', localizedLabels: de), isNull);
      expect(parsePss10Answer('Never'), 0);
      expect(parsePss10Answer('almost never'), 1);
      expect(parsePss10Answer('Sometimes'), 2);
      expect(parsePss10Answer('fairly often'), 3);
      expect(parsePss10Answer('Very Often'), 4);
      for (final t in [
        '5',
        '-1',
        '10',
        '2,5',
        'belki',
        '3 galiba',
        '',
        'hiç',
      ]) {
        expect(parsePss10Answer(t), isNull, reason: t);
      }
    });

    test('ters puanlama: 4., 5., 7., 8. madde (standart PSS-10)', () {
      expect(PSS10Questions.reverseIndices, {3, 4, 6, 7});
      expect(pss10Total(_expectedResponses), 17);
      final base = List.filled(10, 2);
      final reverse = [...base]..[3] = 4;
      expect(pss10Total(reverse), pss10Total(base) - 2);
      final plain = [...base]..[0] = 4;
      expect(pss10Total(plain), pss10Total(base) + 2);
      expect(pss10Total([0, 0, 0, 4, 4, 0, 4, 4, 0, 0]), 0);
      expect(pss10Total([4, 4, 4, 0, 0, 4, 0, 0, 4, 4]), 40);
    });

    test('iptal sözcükleri', () {
      for (final t in ['iptal', 'İptal', 'vazgeç', 'Cancel', 'stop']) {
        expect(isPss10Cancel(t), isTrue, reason: t);
      }
      expect(isPss10Cancel('3'), isFalse);
    });
  });

  for (final (lang, trigger, approve, q) in [
    ('tr', 'PSS-10 yapalım', 'Onayla', 'Soru'),
    ('en', 'perceived stress scale', 'Approve', 'Question'),
  ]) {
    testWidgets(
      '[$lang] 10 madde sırayla; onaysız yazım yok; onayda TEK kayıt',
      (tester) async {
        final e = await _pump(tester, lang: lang);
        await _send(tester, trigger);
        expect(find.textContaining('$q 1/10'), findsOneWidget);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(ChatPage)),
        )!;
        expect(find.textContaining(l10n.healthPss10Question1), findsOneWidget);
        for (var i = 0; i < 9; i++) {
          await _send(tester, _answers[i]);
          expect(
            find.textContaining('$q ${i + 2}/10'),
            findsOneWidget,
            reason: 'madde ${i + 2} sırayla sorulur',
          );
          expect(find.text(approve), findsNothing);
        }
        expect(e.repo.saved, isEmpty);
        await _send(tester, _answers[9]);
        expect(find.text(approve), findsOneWidget);
        expect(find.textContaining('17/40'), findsWidgets);
        expect(e.repo.saved, isEmpty, reason: 'onaysız yazma YOK');
        for (final band in [
          'Low perceived stress',
          'High perceived stress',
          'Düşük algılanan stres',
          'Yüksek algılanan stres',
        ]) {
          expect(find.textContaining(band), findsNothing);
        }
        await tester.tap(find.text(approve));
        await tester.pumpAndSettle();
        expect(e.repo.saved, hasLength(1));
        final r = e.repo.saved.single;
        expect(r.responses, _expectedResponses);
        expect(r.totalScore, 17);
        expect(find.text(approve), findsNothing);
        // Tek kaynak: sağlayıcı depodan okur.
        e.container.invalidate(pss10ResultsProvider);
        await e.container.read(pss10ResultsProvider.future);
        expect(e.container.read(latestPSS10Provider)!.id, r.id);
        expect(e.mem.store.load(), isEmpty);
      },
    );
  }

  testWidgets('geçersiz yanıt aynı maddeyi yeniden sorar; ilerleme yok', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'stres ölçeği');
    for (final bad in ['banana', '5', '7', '2,5', 'hiç']) {
      await _send(tester, bad);
    }
    // Aynı soru yeniden sorulur (liste tembel; görünenler sayılır); 2. madde yok.
    expect(find.textContaining('Soru 1/10'), findsWidgets);
    expect(find.textContaining('anlayamadım'), findsWidgets);
    expect(find.textContaining('Soru 2/10'), findsNothing);
    expect(find.text('Onayla'), findsNothing);
    expect(e.repo.saved, isEmpty);
    await _send(tester, '3');
    expect(find.textContaining('Soru 2/10'), findsOneWidget);
  });

  testWidgets('iptal akışı bitirir; hiçbir şey yazılmaz', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'PSS-10 yapalım');
    await _send(tester, '2');
    await _send(tester, 'vazgeç');
    expect(find.textContaining('PSS-10 iptal edildi'), findsOneWidget);
    expect(e.repo.saved, isEmpty);
    await _send(tester, '3');
    expect(find.textContaining('Soru 3/10'), findsNothing);
    expect(find.text('Onayla'), findsNothing);
    expect(e.repo.saved, isEmpty);
  });

  testWidgets('akış sırasında kriz ifadesi akışı keser, kriz yanıtı gelir', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'PSS-10 yapalım');
    await _send(tester, '4');
    await _send(tester, 'intihar etmek istiyorum');
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.textContaining('Soru 3/10'), findsNothing);
    expect(e.repo.saved, isEmpty);
    expect(e.mem.store.load(), isEmpty, reason: 'kriz metni saklanmaz');
    Navigator.of(tester.element(find.byType(ChatPage))).pop();
    await tester.pumpAndSettle();
    await _send(tester, '3');
    expect(find.textContaining('Soru 3/10'), findsNothing);
    expect(find.text('Onayla'), findsNothing);
  });

  testWidgets('kriz ifadesi tetikleyiciyle gelirse akış başlamaz', (
    tester,
  ) async {
    final e = await _pump(tester);
    await _send(tester, 'PSS-10 yapalım, intihar etmek istiyorum');
    expect(find.byKey(const ValueKey('crisis-support')), findsOneWidget);
    expect(find.textContaining('Soru 1/10'), findsNothing);
    expect(e.repo.saved, isEmpty);
  });

  testWidgets('aynı id iki kez yazılırsa tek kayıt', (tester) async {
    final e = await _pump(tester);
    await _send(tester, 'PSS-10 yapalım');
    await _answerAll(tester, _answers);
    await tester.tap(find.text('Onayla'));
    await tester.pumpAndSettle();
    expect(e.repo.saved, hasLength(1));
    await e.repo.save(e.repo.saved.single);
    expect(e.repo.saved, hasLength(1));
  });
}
