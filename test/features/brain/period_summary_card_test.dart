// LIFE-120d: dönem özeti kartı. Hassas alan anahtarı kapalıyken (ya da
// okunamazken) sağlık sayıları ekrana gelmez ve depoya sağlık için hiç
// sorulmaz; boş ve az veri durumu dürüst; açık/koyu ve 2x metinde
// erişilebilirlik kılavuzları ve taşma yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/period_digest.dart';
import 'package:lifeos/features/brain/domain/period_summary.dart';
import 'package:lifeos/features/brain/presentation/period_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/stable_text_contrast_guideline.dart';

/// Hangi alanlar için depoya sorulduğunu kaydeder.
class _SpyRepo extends InMemoryBrainRepository {
  final queried = <LifeDomain?>[];

  @override
  Future<List<Cell>> queryCells({
    LifeDomain? domain,
    CellFamily? family,
    String? kind,
    DateTime? since,
    DateTime? until,
  }) {
    queried.add(domain);
    return super.queryCells(
      domain: domain,
      family: family,
      kind: kind,
      since: since,
      until: until,
    );
  }
}

/// Tercih okunamıyor.
class _BrokenPrefs extends MemoryCategoryPreferences {
  @override
  Future<Set<String>> build() async => throw StateError('prefs unreadable');
}

// Çarşamba öğlen (cihaz saati): bu hafta Pazartesi 14 Aralık'ta başlar.
final _now = DateTime(2026, 12, 16, 12);

Cell _m(
  String id,
  LifeDomain domain,
  String kind,
  DateTime at, {
  double? value,
  bool absent = false,
}) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: domain,
  kind: kind,
  label: kind,
  occurredAt: at,
  recordedAt: at,
  provenance: Provenance.userStated,
  data: {'value': ?value, if (absent) 'absent': true},
);

Future<_SpyRepo> _repo(List<Cell> cells) async {
  final r = _SpyRepo();
  for (final c in cells) {
    await r.upsertCell(c);
  }
  return r;
}

/// Sağlık: bu hafta iki uyku değeri (4321 ve 4323 → ortalama 4322), geçen
/// hafta iki değer. Yaşam: bu hafta tek "reading" değeri, geçen hafta yok.
List<Cell> _cells() => [
  _m('h1', LifeDomain.health, 'sleep', DateTime(2026, 12, 14, 8), value: 4321),
  _m('h2', LifeDomain.health, 'sleep', DateTime(2026, 12, 15, 8), value: 4323),
  _m('h3', LifeDomain.health, 'sleep', DateTime(2026, 12, 7, 8), value: 4300),
  _m('h4', LifeDomain.health, 'sleep', DateTime(2026, 12, 8, 8), value: 4302),
  _m('l1', LifeDomain.life, 'reading', DateTime(2026, 12, 15, 20), value: 37),
];

/// L2-096: memory asks first; these tests start from a person who said yes
/// to every sensitive category, and an entry in `prefs` overrides it.
final Map<String, Object> _answeredYes = {
  for (final c in MemoryCategoryPreferences.categories)
    MemoryCategoryPreferences.key(c): true,
};

Widget _app(
  _SpyRepo repo, {
  Map<String, Object> prefs = const {},
  bool brokenPrefs = false,
  bool dark = false,
  double scale = 1,
  Locale locale = const Locale('tr'),
}) {
  SharedPreferences.setMockInitialValues({..._answeredYes, ...prefs});
  return ProviderScope(
    overrides: [
      brainRepositoryProvider.overrideWithValue(repo),
      periodSummaryNowProvider.overrideWithValue(() => _now),
      if (brokenPrefs)
        memoryCategoryPreferencesProvider.overrideWith(_BrokenPrefs.new),
    ],
    child: MaterialApp(
      theme: buildAppTheme(
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: const [PeriodSummaryCard()],
        ),
      ),
    ),
  );
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Sağlık kapalı: ilk görünür alan yaşamdır.
final Map<String, Object> _healthOff = {
  MemoryCategoryPreferences.key('health'): false,
};

AppLocalizations get _tr => lookupAppLocalizations(const Locale('tr'));

void main() {
  testWidgets('sağlık anahtarı kapalı: sağlık seçicide yok, sayısı yok, '
      'depoya sağlık için sorulmaz', (t) async {
    final repo = await _repo(_cells());
    await t.pumpWidget(
      _app(repo, prefs: {MemoryCategoryPreferences.key('health'): false}),
    );
    await _settle(t);

    expect(
      find.byKey(const ValueKey('period-summary-area-health')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('period-summary-area-life')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('period-summary-hidden-note')),
      findsOneWidget,
    );
    expect(find.textContaining('4.322'), findsNothing);
    expect(find.textContaining('4322'), findsNothing);
    expect(
      find.byKey(const ValueKey('period-summary-kind-sleep')),
      findsNothing,
    );
    // İlk görünür alan (yaşam) gösterilir.
    expect(
      find.byKey(const ValueKey('period-summary-kind-reading')),
      findsOneWidget,
    );
    expect(repo.queried, isNot(contains(LifeDomain.health)));
    expect(repo.queried, contains(LifeDomain.life));
  });

  testWidgets('tercih okunamazsa hassas alanlar kapalı sayılır', (t) async {
    final repo = await _repo(_cells());
    await t.pumpWidget(_app(repo, brokenPrefs: true));
    await _settle(t);

    expect(
      find.byKey(const ValueKey('period-summary-area-health')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('period-summary-area-finance')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('period-summary-kind-sleep')),
      findsNothing,
    );
    expect(repo.queried, isNot(contains(LifeDomain.health)));
    expect(repo.queried, isNot(contains(LifeDomain.finance)));
  });

  testWidgets('anahtar açıkken sayılar, kıyas ve kaynaklar görünür', (t) async {
    final repo = await _repo(_cells());
    await t.pumpWidget(_app(repo));
    await _settle(t);

    final l = _tr;
    expect(
      find.byKey(const ValueKey('period-summary-area-health')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('period-summary-hidden-note')),
      findsNothing,
    );
    expect(find.text(l.periodSummaryComputedNote), findsOneWidget);
    expect(find.text(l.periodSummaryWeekSoFar), findsOneWidget);
    expect(
      find.text(l.periodSummaryMean('4.322', '4.321', '4.323')),
      findsOneWidget,
    );
    expect(
      find.text(l.periodSummaryPrevious(l.periodSummaryRecords(2))),
      findsOneWidget,
    );
    expect(find.text(l.periodSummaryMeanChange('+21')), findsOneWidget);
    expect(find.text(l.periodSummarySources(2)), findsOneWidget);

    // Kaynaklar açılınca iki kayıt listelenir.
    await t.tap(find.text(l.periodSummarySources(2)));
    await _settle(t);
    expect(find.textContaining('4.321'), findsWidgets);
    expect(find.textContaining('4.323'), findsWidgets);
    // AI etiketi yok.
    expect(find.textContaining('AI'), findsNothing);
  });

  testWidgets('tek değer ve önceki dönem yok: ortalama ve kıyas uydurulmaz', (
    t,
  ) async {
    final repo = await _repo(_cells());
    await t.pumpWidget(_app(repo));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('period-summary-area-life')));
    await _settle(t);

    final l = _tr;
    expect(find.text(l.periodSummarySingleValue('37')), findsOneWidget);
    expect(find.text(l.periodSummaryNoPrevious), findsOneWidget);
    expect(find.textContaining(l.periodSummaryMeanChange('')), findsNothing);
    expect(find.text(l.periodSummaryMeanSame), findsNothing);
  });

  testWidgets('kayıt yoksa boş durum; sıfır gösterilmez', (t) async {
    final repo = await _repo(const []);
    await t.pumpWidget(_app(repo));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('period-summary-month')));
    await _settle(t);

    expect(find.byKey(const ValueKey('period-summary-empty')), findsOneWidget);
    expect(find.text(_tr.periodSummaryEmpty), findsOneWidget);
    expect(find.textContaining('0'), findsNothing);
    expect(find.byKey(const ValueKey('period-summary-sources')), findsNothing);
  });

  test(
    'sağlayıcı: kapalı hassas alan istenirse Hidden, depoya sorulmaz',
    () async {
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('health'): false,
        MemoryCategoryPreferences.key('finance'): false,
      });
      final repo = await _repo([
        ..._cells(),
        _m(
          'f1',
          LifeDomain.finance,
          'spend',
          DateTime(2026, 12, 15, 9),
          value: 250,
        ),
      ]);
      final container = ProviderContainer(
        overrides: [
          brainRepositoryProvider.overrideWithValue(repo),
          periodSummaryNowProvider.overrideWithValue(() => _now),
        ],
      );
      addTearDown(container.dispose);
      for (final area in [LifeDomain.health, LifeDomain.finance]) {
        final p = periodSummaryProvider((
          area: area,
          period: SummaryPeriodKind.week,
        ));
        container.listen(p, (_, _) {});
        final s = await container.read(p.future);
        expect(s, isA<PeriodSummaryHidden>(), reason: '$area');
      }
      expect(repo.queried, isNot(contains(LifeDomain.health)));
      expect(repo.queried, isNot(contains(LifeDomain.finance)));
    },
  );

  testWidgets('finans anahtarı kapalı: finans seçicide yok, sorgu yok', (
    t,
  ) async {
    final repo = await _repo([
      _m(
        'f1',
        LifeDomain.finance,
        'spend',
        DateTime(2026, 12, 15, 9),
        value: 250,
      ),
    ]);
    await t.pumpWidget(
      _app(repo, prefs: {MemoryCategoryPreferences.key('finance'): false}),
    );
    await _settle(t);
    expect(
      find.byKey(const ValueKey('period-summary-area-finance')),
      findsNothing,
    );
    expect(find.textContaining('250'), findsNothing);
    expect(repo.queried, isNot(contains(LifeDomain.finance)));
  });

  testWidgets('yalnız ilişkiler kapalıyken gizli alan notu çıkmaz', (t) async {
    final repo = await _repo(_cells());
    await t.pumpWidget(
      _app(
        repo,
        prefs: {MemoryCategoryPreferences.key('relationships'): false},
      ),
    );
    await _settle(t);
    expect(
      find.byKey(const ValueKey('period-summary-hidden-note')),
      findsNothing,
    );
  });

  testWidgets('kayan nokta gürültüsü değişim diye gösterilmez', (t) async {
    // Bu hafta 0,1 ve 0,2 (ortalama 0,15000000000000002); geçen hafta 0,15.
    final repo = await _repo([
      _m('a', LifeDomain.life, 'x', DateTime(2026, 12, 14, 8), value: 0.1),
      _m('b', LifeDomain.life, 'x', DateTime(2026, 12, 15, 8), value: 0.2),
      _m('c', LifeDomain.life, 'x', DateTime(2026, 12, 7, 8), value: 0.15),
      _m('d', LifeDomain.life, 'x', DateTime(2026, 12, 8, 8), value: 0.15),
    ]);
    await t.pumpWidget(_app(repo, prefs: _healthOff));
    await _settle(t);
    final l = _tr;
    expect(find.text(l.periodSummaryMeanSame), findsOneWidget);
    expect(find.textContaining(l.periodSummaryMeanChange('')), findsNothing);
  });

  testWidgets('küçük sıfır olmayan değer sıfır diye gösterilmez', (t) async {
    final repo = await _repo([
      _m('a', LifeDomain.life, 'x', DateTime(2026, 12, 14, 8), value: 0.004),
      _m('b', LifeDomain.life, 'y', DateTime(2026, 12, 14, 9), value: 1e-9),
    ]);
    await t.pumpWidget(_app(repo, prefs: _healthOff));
    await _settle(t);
    final l = _tr;
    expect(find.text(l.periodSummarySingleValue('0,004')), findsOneWidget);
    expect(
      find.text(l.periodSummarySingleValue(l.periodSummaryNearZero)),
      findsOneWidget,
    );
    expect(find.text(l.periodSummarySingleValue('0')), findsNothing);
  });

  testWidgets('yalnız "olmadı" kayıtları: ortalama/değer/kıyas yok', (t) async {
    final repo = await _repo([
      _m('a', LifeDomain.life, 'x', DateTime(2026, 12, 14, 8), absent: true),
      _m('b', LifeDomain.life, 'x', DateTime(2026, 12, 15, 8), absent: true),
      _m('c', LifeDomain.life, 'x', DateTime(2026, 12, 7, 8), value: 3),
      _m('d', LifeDomain.life, 'x', DateTime(2026, 12, 8, 8), value: 5),
    ]);
    await t.pumpWidget(_app(repo, prefs: _healthOff));
    await _settle(t);
    final l = _tr;
    expect(find.text(l.periodSummaryAbsent(2)), findsOneWidget);
    expect(find.text(l.periodSummaryMean('0', '0', '0')), findsNothing);
    expect(find.textContaining(l.periodSummaryMeanChange('')), findsNothing);
    expect(find.text(l.periodSummaryMeanTooLittle), findsNothing);
    expect(
      find.text(l.periodSummaryPrevious(l.periodSummaryRecords(2))),
      findsOneWidget,
    );
  });

  group('erişilebilirlik', () {
    for (final dark in [false, true]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${dark ? 'koyu' : 'açık'} ${scale}x', (t) async {
          final handle = t.ensureSemantics();
          t.view.physicalSize = Size(390, scale > 1 ? 4000 : 2000);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.reset);
          final repo = await _repo(_cells());
          await t.pumpWidget(_app(repo, dark: dark, scale: scale));
          await _settle(t);
          await t.tap(find.text(_tr.periodSummarySources(2)));
          await _settle(t);

          expect(t.takeException(), isNull, reason: 'taşma yok');
          expect(
            find.byKey(const ValueKey('period-summary-kind-sleep')),
            findsOneWidget,
          );
          await expectLater(t, meetsGuideline(androidTapTargetGuideline));
          await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(
            t,
            meetsGuideline(const StableTextContrastGuideline()),
          );
          handle.dispose();
        });
      }
    }

    testWidgets('İngilizce 2x taşma yok', (t) async {
      t.view.physicalSize = const Size(390, 4000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final repo = await _repo(_cells());
      await t.pumpWidget(_app(repo, scale: 2, locale: const Locale('en')));
      await _settle(t);
      expect(t.takeException(), isNull);
      final l = lookupAppLocalizations(const Locale('en'));
      expect(find.text(l.periodSummaryTitle), findsOneWidget);
    });
  });
}
