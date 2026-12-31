import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_center.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../../helpers/consent_fixtures.dart';

class _Remote implements ConsentRemote {
  final calls = <String>[];
  bool fail = false;

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async {
    calls.add('PUT ${scope.join(',')}');
    if (fail) throw const ConsentRemoteFailure('unavailable');
  }

  @override
  Future<void> delete({required String account}) async {
    calls.add('DELETE');
    if (fail) throw const ConsentRemoteFailure('unavailable');
  }
}

class _Effects implements ConsentEffects {
  final calls = <String>[];
  @override
  Future<void> setCrashReporting(bool enabled) async =>
      calls.add('crash:$enabled');
  @override
  Future<void> healthWithdrawn() async => calls.add('health_withdrawn');
  @override
  Future<void> externalWithdrawn() async => calls.add('external_withdrawn');
}

class _Harness {
  _Harness({
    Set<ConsentPurpose> granted = const {},
    Set<AiDataClass> aiScope = const {},
    this.account = 'user-a',
    ConsentSnapshot? initial,
    // Every row is offered here; the switch itself has its own test below.
    this.counting = true,
  }) : store = InMemoryConsentStore(
         initial:
             initial ??
             consentFixture(
               granted: granted,
               accountId: account,
               aiScope: aiScope,
             ),
       );

  final InMemoryConsentStore store;
  final String? account;
  final remote = _Remote();
  final effects = _Effects();
  var notNow = 0;
  ConsentCopy copy = ConsentCopy.provisionalTr();

  Future<void> pump(WidgetTester tester) async {
    // Servis kuyrukları süreç geneli; her testWidgets kendi sahte-zaman
    // bölgesinde koşar: kuyruk TEST GÖVDESİ İÇİNDE sıfırlanmalı.
    ConsentService.debugResetQueues();
    tester.view.physicalSize = const Size(900, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          consentStoreProvider.overrideWithValue(store),
          consentAccountIdProvider.overrideWithValue(account),
          consentRemoteProvider.overrideWithValue(remote),
          consentEffectsProvider.overrideWithValue(effects),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ConsentCenter(
                copy: copy,
                onNotNow: () => notNow++,
                counting: counting,
              ),
            ),
          ),
        ),
      ),
    );
  }

  final bool counting;

  String status(ConsentPurpose p) =>
      (find.byKey(ValueKey('consent-status-${p.code}')).evaluate().single.widget
              as Text)
          .data!;
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  expect(f, findsOneWidget, reason: key);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

ConsentSnapshot _stale(ConsentPurpose p, String? account) => ConsentSnapshot([
  ConsentEntry(
    purpose: p,
    granted: true,
    textVersion: '${p.textVersion}-eski',
    scopeVersion: p.scopeVersion,
    decidedAt: DateTime.utc(2026, 1, 1),
    source: 'old',
    accountId: account,
  ),
]);

void main() {
  testWidgets('L2-220a: counting switched off, R5 is not offered', (
    tester,
  ) async {
    final off = _Harness(counting: false);
    await off.pump(tester);
    expect(find.byKey(const ValueKey('consent-card-R5')), findsNothing);
    expect(find.byKey(const ValueKey('consent-card-R4')), findsOneWidget);
  });

  testWidgets('L2-220a: counting switched off, a given R5 can still be taken '
      'back', (tester) async {
    final given = _Harness(
      counting: false,
      granted: {ConsentPurpose.usageCount},
    );
    await given.pump(tester);
    expect(find.byKey(const ValueKey('consent-R5-withdraw')), findsOneWidget);
    await _tap(tester, 'consent-R5-withdraw');
    expect(
      given.store
          .read()
          .entry(ConsentPurpose.usageCount, accountId: 'user-a')!
          .granted,
      isFalse,
    );
    // Taken back, the row is gone again.
    expect(find.byKey(const ValueKey('consent-card-R5')), findsNothing);
  });

  testWidgets('L2-177: every consent card says where its data goes, before '
      'it is given', (tester) async {
    final h = _Harness();
    h.copy = ConsentCopy.fromL10n(lookupAppLocalizations(const Locale('en')));
    await h.pump(tester);
    for (final p in ConsentPurpose.values) {
      final line = find.byKey(ValueKey('consent-destination-${p.code}'));
      expect(line, findsOneWidget, reason: p.code);
      expect(
        (line.evaluate().single.widget as Text).data,
        h.copy.purposes[p]!.destination,
      );
      expect(h.status(p), h.copy.statusNotAsked);
    }
    expect(
      h.copy.purposes[ConsentPurpose.crashReport]!.destination,
      'Where it goes: Sentry, the crash report service.',
    );
  });

  testWidgets('dört izin AYRI satır; toplu kabul yok; hepsi kapalı başlar', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    for (final p in ConsentPurpose.values) {
      expect(find.byKey(ValueKey('consent-card-${p.code}')), findsOneWidget);
      expect(find.byKey(ValueKey('consent-${p.code}-grant')), findsOneWidget);
      expect(h.status(p), h.copy.statusNotAsked);
    }
    expect(find.textContaining('Hepsini'), findsNothing);
    expect(find.textContaining('Tümünü'), findsNothing);
    // Bir izni vermek ötekileri açmaz.
    await _tap(tester, 'consent-R2-grant');
    expect(h.status(ConsentPurpose.health), h.copy.statusGranted);
    for (final p in ConsentPurpose.values.where(
      (p) => p != ConsentPurpose.health,
    )) {
      expect(h.status(p), h.copy.statusNotAsked, reason: p.code);
    }
  });

  for (final p in ConsentPurpose.values) {
    group('${p.code} bileşen: ver, geri çek, yeniden rıza', () {
      testWidgets('ver → açık + kayıt; geri çek → geri çekildi + kayıt', (
        tester,
      ) async {
        final h = _Harness();
        await h.pump(tester);
        await _tap(tester, 'consent-${p.code}-grant');
        expect(h.status(p), h.copy.statusGranted);
        final e = h.store.read().entry(p, accountId: 'user-a')!;
        expect(e.granted, isTrue);
        expect(e.textVersion, p.textVersion);
        expect(e.source, 'consent.center');
        expect(find.byKey(ValueKey('consent-${p.code}-grant')), findsNothing);

        await _tap(tester, 'consent-${p.code}-withdraw');
        expect(h.status(p), h.copy.statusWithdrawn);
        expect(h.store.read().entry(p, accountId: 'user-a')!.granted, isFalse);
        expect(find.byKey(ValueKey('consent-${p.code}-grant')), findsOneWidget);
      });

      testWidgets('metin değişti → yeniden onay iste → onayla → açık', (
        tester,
      ) async {
        final h = _Harness(initial: _stale(p, 'user-a'));
        await h.pump(tester);
        expect(h.status(p), h.copy.statusNeedsReconsent);
        expect(
          find.text(h.copy.purposes[p]!.reconsent),
          findsOneWidget,
          reason: 'düğme yeniden onay metnini taşır',
        );
        await _tap(tester, 'consent-${p.code}-grant');
        expect(h.status(p), h.copy.statusGranted);
        expect(
          h.store.read().entry(p, accountId: 'user-a')!.textVersion,
          p.textVersion,
        );
      });

      testWidgets('"Şimdi değil": kayıt yok, ağ yok, etki yok, izin kapalı', (
        tester,
      ) async {
        final h = _Harness();
        await h.pump(tester);
        await _tap(tester, 'consent-${p.code}-notnow');
        expect(h.notNow, 1);
        expect(h.store.read(), ConsentSnapshot.empty);
        expect(h.remote.calls, isEmpty);
        expect(h.effects.calls, isEmpty);
        expect(h.status(p), h.copy.statusNotAsked);
      });
    });
  }

  testWidgets('R1 ver → PUT; geri çek → DELETE (sunucuya sırayla)', (
    tester,
  ) async {
    final h = _Harness();
    await h.pump(tester);
    await _tap(tester, 'consent-R1-grant');
    await _tap(tester, 'consent-R1-withdraw');
    expect(h.remote.calls, ['PUT normal', 'DELETE']);
  });

  testWidgets('sunucu iletemezse kullanıcı bunu görür, yerel karar sürer', (
    tester,
  ) async {
    final h = _Harness();
    h.remote.fail = true;
    await h.pump(tester);
    await _tap(tester, 'consent-R1-grant');
    expect(find.byKey(const ValueKey('consent-note-R1')), findsOneWidget);
    expect(find.text(h.copy.outcomeServerPending), findsOneWidget);
    expect(h.status(ConsentPurpose.aiTransfer), h.copy.statusGranted);
  });

  testWidgets(
    'oturum yokken hesaba bağlı hiçbir izin verilmez ve nedeni söylenir; R2 hesapsız kişiye de açık',
    (tester) async {
      final h = _Harness(account: null);
      await h.pump(tester);
      await _tap(tester, 'consent-R1-grant');
      expect(find.text(h.copy.outcomeSignedOut), findsOneWidget);
      expect(h.status(ConsentPurpose.aiTransfer), h.copy.statusNotAsked);
      expect(h.store.read(), ConsentSnapshot.empty);
      // R6, R3, R4 de hesaba bağlıdır (sahip değişimi kararı c127c4d).
      for (final code in ['R6', 'R3', 'R4']) {
        await _tap(tester, 'consent-$code-grant');
        expect(find.text(h.copy.outcomeSignedOut), findsWidgets, reason: code);
      }
      expect(h.store.read(), ConsentSnapshot.empty);
      // R2 (L2-173): elle yazılan sağlık değerleri hesapsız da kaydedilir;
      // karar o kişinin kendisinindir, hiçbir hesap için geçmez.
      await _tap(tester, 'consent-R2-grant');
      expect(h.status(ConsentPurpose.health), h.copy.statusGranted);
      expect(h.store.read().log.single.accountId, isNull);
      expect(
        h.store.read().isGranted(ConsentPurpose.health, accountId: 'user-a'),
        isFalse,
      );
      await _tap(tester, 'consent-R2-withdraw');
      expect(h.store.read().isGranted(ConsentPurpose.health), isFalse);
      expect(h.remote.calls, isEmpty);
    },
  );

  group('LIFE-194: sağlık+finans birlikte (günlük/ölçü çıkarımı)', () {
    String state(WidgetTester t, String task) => (t.widget<Text>(
      find.byKey(ValueKey('consent-task-$task-state')),
    )).data!;

    testWidgets(
      'yalnız sağlık izni (R1 + R6, finans yok): iki görev kapalı + tek cümle neden + nasıl verilir',
      (tester) async {
        final h = _Harness(
          granted: {ConsentPurpose.aiTransfer, ConsentPurpose.aiHealth},
        );
        await h.pump(tester);
        for (final task in ['journal_extract', 'metrics_extract']) {
          expect(
            state(tester, task),
            endsWith(h.copy.taskClosed),
            reason: task,
          );
          expect(
            find.byKey(ValueKey('consent-task-$task-reason')),
            findsOneWidget,
            reason: 'sessizce kapanmaz: neden yazılı',
          );
          // Yol görünür: yalnız eksik olan (finans) için düğme.
          expect(
            find.byKey(ValueKey('consent-task-$task-grant-finance')),
            findsOneWidget,
          );
          expect(
            find.byKey(ValueKey('consent-task-$task-grant-health')),
            findsNothing,
          );
        }
        expect(find.text(h.copy.extractionNeedsBoth), findsNWidgets(2));
        // Sohbet (ask) etkilenmez.
        expect(state(tester, 'ask'), endsWith(h.copy.taskOpen));
        expect(
          find.byKey(const ValueKey('consent-task-ask-reason')),
          findsNothing,
        );

        // Yolu izle: finansı ver → iki görev de açılır, neden kalkar.
        await _tap(tester, 'consent-task-journal_extract-grant-finance');
        for (final task in ['journal_extract', 'metrics_extract']) {
          expect(state(tester, task), endsWith(h.copy.taskOpen), reason: task);
          expect(
            find.byKey(ValueKey('consent-task-$task-reason')),
            findsNothing,
          );
        }
        expect(h.remote.calls.last, 'PUT normal,health,finance');
      },
    );

    testWidgets(
      'yalnız R6 (R1 kapalı): iki görev kapalı; eksik R1 ve finans yolu görünür',
      (tester) async {
        final h = _Harness(granted: {ConsentPurpose.aiHealth});
        await h.pump(tester);
        for (final task in ['journal_extract', 'metrics_extract']) {
          expect(state(tester, task), endsWith(h.copy.taskClosed));
          expect(
            find.byKey(ValueKey('consent-task-$task-grant-aiTransfer')),
            findsOneWidget,
          );
          expect(
            find.byKey(ValueKey('consent-task-$task-grant-finance')),
            findsOneWidget,
          );
          expect(
            find.byKey(ValueKey('consent-task-$task-reason')),
            findsOneWidget,
          );
        }
        // R1 + finans tek dokunuşla (finans düğmesi R1'i de finansla verir).
        await _tap(tester, 'consent-task-metrics_extract-grant-finance');
        expect(state(tester, 'metrics_extract'), endsWith(h.copy.taskOpen));
        expect(state(tester, 'journal_extract'), endsWith(h.copy.taskOpen));
      },
    );

    testWidgets('yalnız finans seçimi (R6 yok): kapalı, yol sağlık izni', (
      tester,
    ) async {
      final h = _Harness(
        granted: {ConsentPurpose.aiTransfer},
        aiScope: {AiDataClass.finance},
      );
      await h.pump(tester);
      expect(state(tester, 'journal_extract'), endsWith(h.copy.taskClosed));
      expect(
        find.byKey(const ValueKey('consent-task-journal_extract-grant-health')),
        findsOneWidget,
      );
      await _tap(tester, 'consent-task-journal_extract-grant-health');
      expect(state(tester, 'journal_extract'), endsWith(h.copy.taskOpen));
    });

    testWidgets('R6 geri çekilince çıkarım görevleri kapanır, neden yazılır', (
      tester,
    ) async {
      final h = _Harness(
        granted: {ConsentPurpose.aiTransfer, ConsentPurpose.aiHealth},
        aiScope: {AiDataClass.finance},
      );
      await h.pump(tester);
      expect(state(tester, 'journal_extract'), endsWith(h.copy.taskOpen));
      await _tap(tester, 'consent-R6-withdraw');
      expect(state(tester, 'journal_extract'), endsWith(h.copy.taskClosed));
      expect(state(tester, 'metrics_extract'), endsWith(h.copy.taskClosed));
      expect(
        find.byKey(const ValueKey('consent-task-journal_extract-reason')),
        findsOneWidget,
      );
      expect(state(tester, 'ask'), endsWith(h.copy.taskOpen));
      expect(h.effects.calls, isEmpty, reason: 'telefondaki sağlık bağı sürer');
    });
  });
}
