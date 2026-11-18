// LIFE-P0-05 — "Kayıtlarımdan sor": giriş → sheet → soru → cevap + kaynak;
// kayıtsız → dürüst metin; anlaşılmaz soru; sahip değişirken önceki sahibin
// cevabı yükleme sürerken görünmez.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/today/entities/today_view_model.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/widgets/memory_ask_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/in_memory_capture_candidate_store.dart';

/// Okumayı bir kapıya bağlayan depo (yükleme anını denetlemek için).
class _GatedStore implements CaptureCandidateStore {
  _GatedStore(this.inner);
  final InMemoryCaptureCandidateStore inner;
  Completer<void>? gate;

  @override
  Future<List<CaptureCandidate>> confirmedFor(String ownerRef) async {
    final g = gate;
    if (g != null) await g.future;
    return inner.confirmedFor(ownerRef);
  }

  @override
  Future<void> remove(String id, {required String ownerRef}) =>
      inner.remove(id, ownerRef: ownerRef);

  @override
  Future<CandidateWriteResult> write(
    CaptureCandidate candidate, {
    required String ownerRef,
    bool checkTwin = true,
    bool allowTwin = false,
  }) => inner.write(
    candidate,
    ownerRef: ownerRef,
    checkTwin: checkTwin,
    allowTwin: allowTwin,
  );
}

CaptureCandidate _bill(String raw, String ref, DateTime date) =>
    CaptureCandidate(
      kind: CandidateKind.bill,
      raw: raw,
      amount: 540.5,
      unit: 'TL',
      date: date,
      status: CandidateStatus.confirmed,
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        sourceRef: ref,
        createdAt: DateTime.now(),
        confidence: 1,
        userConfirmed: true,
        confirmedAt: DateTime.now(),
      ),
    );

DateTime _lastMonth15() {
  final n = DateTime.now();
  return DateTime(n.year, n.month - 1, 15);
}

const _vm = TodayViewModel(
  cards: [],
  overallProgress: 0.0,
  dayCompleted: false,
  dateKey: '2026-11-08',
  requiredCount: 0,
  completedCount: 0,
  routineCards: [],
  hasAnyHealth: true,
  hasEducation: false,
  hasFinance: false,
  hasLife: false,
);

Future<void> _pump(WidgetTester tester, CaptureCandidateStore store) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authUserProvider.overrideWith((ref) => Stream.value(null)),
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
        captureCandidateStoreProvider.overrideWithValue(store),
        todayViewModelProvider.overrideWith((ref) => _vm),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ListView(children: const [MemoryAskEntry()])),
      ),
    ),
  );
  for (var i = 0; i < 2; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _openSheet(WidgetTester tester) async {
  final entry = find.byKey(const ValueKey('memory-ask-entry'));
  await tester.scrollUntilVisible(
    entry,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(entry);
  await _settle(tester);
  expect(find.byKey(const ValueKey('memory-ask-sheet')), findsOneWidget);
}

Future<void> _ask(WidgetTester tester, String q) async {
  await tester.enterText(find.byKey(const ValueKey('memory-ask-field')), q);
  await tester.tap(find.byKey(const ValueKey('memory-ask-send')));
  await _settle(tester);
}

void main() {
  setUpAll(() {
    Hive.init(Directory.systemTemp.createTempSync('memory_ask_').path);
  });
  tearDown(() => ScopeService.setCurrentUserId(null));

  testWidgets('giriş → sheet → soru → cevap + kaynak maddeler + sınırlar', (
    tester,
  ) async {
    final store = InMemoryCaptureCandidateStore();
    await store.write(
      _bill('Elektrik faturası', 'e1', _lastMonth15()),
      ownerRef: currentCaptureOwnerRef(),
    );
    await _pump(tester, store);
    await _openSheet(tester);
    await _ask(tester, 'Geçen ay hangi faturaları ödedim?');

    expect(find.byKey(const ValueKey('memory-answer')), findsOneWidget);
    expect(find.text('1 fatura kaydı'), findsOneWidget);
    expect(find.text('Elektrik faturası'), findsOneWidget);
    // Ödeme durumu tutulmaz: açık sınır.
    expect(
      find.text(
        'Faturalarda ödeme durumu tutulmaz; hangilerinin ödendiğini söyleyemem.',
      ),
      findsOneWidget,
    );
    expect(find.text('Yalnız onayladığın kayıtlar sayılır.'), findsOneWidget);

    // Maddeye dokununca kaynak ayrıntı: tutar kayıttaki gibi.
    await tester.tap(find.text('Elektrik faturası'));
    await _settle(tester);
    expect(find.byKey(const ValueKey('memory-source-sheet')), findsOneWidget);
    expect(find.text('540,5 TL'), findsOneWidget);
    expect(
      find.text('Kullanıcı girişi'),
      findsNothing,
    ); // yalnız kayıt alanları
    expect(find.text('Onay zamanı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'fatura + varlık niyeti: "Evet" yok, tarafsız başlık, sınır başlığın altında',
    (tester) async {
      final store = InMemoryCaptureCandidateStore();
      await store.write(
        _bill('Elektrik faturası', 'e1', _lastMonth15()),
        ownerRef: currentCaptureOwnerRef(),
      );
      await _pump(tester, store);
      await _openSheet(tester);
      for (final q in [
        'Geçen ay ödediğim fatura var mı?',
        'Geçen ay faturam var mı?',
      ]) {
        await _ask(tester, q);
        expect(find.text('Evet'), findsNothing, reason: q);
        expect(find.text('Hayır'), findsNothing, reason: q);
        final headline = tester.getTopLeft(find.text('1 fatura kaydı')).dy;
        final limit = tester.getTopLeft(
          find.byKey(const ValueKey('memory-bill-limit')),
        );
        final item = tester.getTopLeft(find.text('Elektrik faturası')).dy;
        expect(limit.dy, greaterThan(headline), reason: q);
        expect(limit.dy, lessThan(item), reason: q);
        // Sınır tek kez (altta yinelenmez).
        expect(
          find.text(
            'Faturalarda ödeme durumu tutulmaz; hangilerinin ödendiğini söyleyemem.',
          ),
          findsOneWidget,
          reason: q,
        );
      }
    },
  );

  testWidgets(
    'ekrandaki tüm sayılar girdi adaylarından biçimlenmiş sayılardır',
    (tester) async {
      final store = InMemoryCaptureCandidateStore();
      final d1 = _lastMonth15();
      final d2 = DateTime(d1.year, d1.month, 20);
      await store.write(
        _bill('Elektrik faturası', 'e1', d1),
        ownerRef: currentCaptureOwnerRef(),
      );
      await store.write(
        CaptureCandidate(
          kind: CandidateKind.bill,
          raw: 'Su faturası',
          amount: 99.9,
          unit: 'TL',
          date: d2,
          status: CandidateStatus.confirmed,
          provenance: SourceProvenance(
            source: CaptureSource.userManual,
            sourceRef: 'e2',
            createdAt: DateTime.now(),
            confidence: 1,
            userConfirmed: true,
            confirmedAt: DateTime.now(),
          ),
        ),
        ownerRef: currentCaptureOwnerRef(),
      );
      await _pump(tester, store);
      await _openSheet(tester);
      await _ask(tester, 'geçen ay faturalarım');

      final mat = MaterialLocalizations.of(
        tester.element(find.byKey(const ValueKey('memory-answer'))),
      );
      final numberRe = RegExp(r'\d+(?:[.,]\d+)?');
      // Beklenen: girdi adaylarının alanlarından biçimlenmiş dizgelerden çıkan
      // sayılar + madde sayısı (2). Motor/cevap koduna bakılmaz.
      final allowed = <String>{
        for (final d in [d1, d2])
          ...numberRe
              .allMatches(mat.formatMediumDate(d))
              .map((m) => m.group(0)!),
        '540,5',
        '99,9',
        '2',
      };
      final texts = tester.widgetList<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('memory-answer')),
          matching: find.byType(Text),
        ),
      );
      var fabricated = 0;
      var seen = 0;
      for (final t in texts) {
        for (final m in numberRe.allMatches(t.data ?? '')) {
          seen++;
          if (!allowed.contains(m.group(0))) fabricated++;
        }
      }
      expect(seen, greaterThan(0));
      expect(
        fabricated,
        0,
        reason: 'ekranda girdiden gelmeyen tarih/tutar sayısı',
      );
      expect(find.textContaining('540,5 TL'), findsWidgets);
      expect(find.textContaining('99,9 TL'), findsWidgets);
    },
  );

  testWidgets('kayıtsız konu: dürüst "bilmiyorum" metni, uydurma yok', (
    tester,
  ) async {
    final store = InMemoryCaptureCandidateStore();
    await _pump(tester, store);
    await _openSheet(tester);
    await _ask(tester, 'Garantisi yaklaşan cihazım var mı?');
    expect(
      find.text(
        'Henüz onayladığın bir garanti kaydı yok, bu yüzden bilmiyorum.',
      ),
      findsOneWidget,
    );
    expect(find.text('Evet'), findsNothing);
    expect(store.length, 0);
  });

  testWidgets('anlaşılmaz soru: örnek sorular; soru kayda dönüşmez', (
    tester,
  ) async {
    final store = InMemoryCaptureCandidateStore();
    await _pump(tester, store);
    await _openSheet(tester);
    await _ask(tester, 'hava nasıl olacak');
    expect(find.byKey(const ValueKey('memory-not-understood')), findsOneWidget);
    expect(
      find.text('Bunu anlayamadım. Şunları sorabilirsin:'),
      findsOneWidget,
    );
    expect(find.text('Geçen ay hangi faturalarım vardı?'), findsOneWidget);
    expect(store.length, 0);
  });

  testWidgets(
    'sahip değişirken yükleme sürerken önceki sahibin cevabı görünmez',
    (tester) async {
      ScopeService.setCurrentUserId('memory-user-a');
      final inner = InMemoryCaptureCandidateStore();
      await inner.write(
        _bill('A faturası', 'a1', _lastMonth15()),
        ownerRef: currentCaptureOwnerRef(),
      );
      final store = _GatedStore(inner);
      await _pump(tester, store);
      await _openSheet(tester);
      await _ask(tester, 'geçen ay faturalarım');
      expect(find.text('A faturası'), findsOneWidget);

      // Hesap B'ye geçilir; okuma kapıda bekler.
      store.gate = Completer<void>();
      ScopeService.setCurrentUserId('memory-user-b');
      await _settle(tester);
      expect(find.byKey(const ValueKey('memory-loading')), findsOneWidget);
      expect(find.text('A faturası'), findsNothing);
      expect(find.byKey(const ValueKey('memory-answer')), findsNothing);

      store.gate!.complete();
      await _settle(tester);
      expect(find.text('A faturası'), findsNothing);
      expect(
        find.text(
          'Henüz onayladığın bir fatura kaydı yok, bu yüzden bilmiyorum.',
        ),
        findsOneWidget,
      );
    },
  );
}
