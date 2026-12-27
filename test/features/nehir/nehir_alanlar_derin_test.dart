// LIFE-UX-05e — Alanlar derin katmanı: açılır/kapanır, boş veri, her alan için
// satır + özet, Semantics/48dp, bayrak KAPALI iken /nehir yok.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/nehir/nehir_alan_ozet.dart';

import 'nehir_test_harness.dart';

const _anahtarlar = [
  'finance',
  'health',
  'education',
  'life',
  'assets',
  'discover',
];

Future<void> _ac(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('nehir-alanlar')));
  await t.pumpAndSettle();
}

void main() {
  testWidgets('açılır ve kapanır; her alan + Keşfet için satır var', (t) async {
    final o = bellekOrtami();
    await pumpNehir(t, o);
    expect(find.byKey(const ValueKey('nehir-alan-finance')), findsNothing);
    await _ac(t);
    for (final k in _anahtarlar) {
      expect(find.byKey(ValueKey('nehir-alan-$k')), findsOneWidget, reason: k);
    }
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('nehir-alan-finance')), findsNothing);
    expect(find.byKey(const ValueKey('nehir-girdi')), findsOneWidget);
  });

  testWidgets('boş veri: özet satırı çizilmez, satırlar kalır', (t) async {
    final o = bellekOrtami();
    await pumpNehir(t, o);
    await _ac(t);
    for (final k in _anahtarlar) {
      expect(find.byKey(ValueKey('nehir-alan-ozet-$k')), findsNothing);
      expect(find.byKey(ValueKey('nehir-alan-$k')), findsOneWidget);
    }
  });

  testWidgets('okunamayan kaynak: özet yok, hata fırlamaz', (t) async {
    final o = bellekOrtami();
    await pumpNehir(
      t,
      o,
      ekOverride: [
        nehirAlanOzetProvider.overrideWith(
          (ref) async => throw StateError('x'),
        ),
      ],
    );
    await _ac(t);
    expect(find.byKey(const ValueKey('nehir-alan-ozet-finance')), findsNothing);
    expect(find.byKey(const ValueKey('nehir-alan-finance')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('veri varken her alan kendi özetini gösterir', (t) async {
    final o = bellekOrtami();
    await pumpNehir(
      t,
      o,
      ekOverride: [
        nehirAlanOzetProvider.overrideWith(
          (ref) async => const NehirAlanOzeti(
            islemBugun: 2,
            saglikBugun: 1,
            calismaDk: 25,
            rutin: 3,
            varlik: 4,
            varlikVade: 1,
          ),
        ),
      ],
    );
    await _ac(t);
    String ozet(String k) =>
        (t.widget(find.byKey(ValueKey('nehir-alan-ozet-$k'))) as Text).data!;
    expect(ozet('finance'), 'Bugün 2 işlem');
    expect(ozet('health'), 'Bugün 1 sağlık kaydı');
    expect(ozet('life'), '3 aktif rutin');
    expect(ozet('education'), '25 dk bugün');
    expect(ozet('assets'), '4 varlık · Vadesi gelen: 1');
    expect(
      find.byKey(const ValueKey('nehir-alan-ozet-discover')),
      findsNothing,
    );
  });

  testWidgets('satır: Semantics tek eylem, ≥48dp, durum çift okunmaz', (
    t,
  ) async {
    final h = t.ensureSemantics();
    final o = bellekOrtami();
    await pumpNehir(
      t,
      o,
      ekOverride: [
        nehirAlanOzetProvider.overrideWith(
          (ref) async => const NehirAlanOzeti(islemBugun: 2),
        ),
      ],
    );
    await _ac(t);
    for (final k in _anahtarlar) {
      final f = find.byKey(ValueKey('nehir-alan-$k'));
      expect(t.getSize(f).height, greaterThanOrEqualTo(48), reason: k);
      expect(t.getSize(f).width, greaterThanOrEqualTo(48), reason: k);
      final d = t.getSemantics(f);
      final v = d.getSemanticsData();
      expect(v.flagsCollection.isButton, isTrue, reason: k);
      expect(d.label.toLowerCase(), isNot(contains('seçili')), reason: k);
      expect(v.hasAction(SemanticsAction.tap), isTrue, reason: k);
    }
    final v = t
        .getSemantics(find.byKey(const ValueKey('nehir-alan-finance')))
        .getSemanticsData();
    expect(v.label, 'Finans, Bugün 2 işlem');
    h.dispose();
  });

  testWidgets('satır dokunuşu mevcut rotayı açar, geri nehre döner', (t) async {
    final o = bellekOrtami();
    final router = await pumpNehir(
      t,
      o,
      ekOverride: [
        nehirAlanOzetProvider.overrideWith(
          (ref) async => const NehirAlanOzeti(islemBugun: 1),
        ),
      ],
    );
    await _ac(t);
    await t.tap(find.byKey(const ValueKey('nehir-alan-finance')));
    await t.pumpAndSettle();
    expect(find.text('HEDEF:/finance'), findsOneWidget);
    router.pop();
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('nehir-girdi')), findsOneWidget);
  });

  testWidgets('bayrak KAPALI: /nehir (ve Alanlar katmanı) erişilemez', (
    t,
  ) async {
    final r = buildAppRouter(nehirEnabled: false);
    addTearDown(r.dispose);
    expect([
      for (final x in r.configuration.routes)
        if (x is GoRoute && x.path == '/nehir') x,
    ], isEmpty);
  });
  gercekOzetTestleri();
}

// ---- GERÇEK nehirAlanOzetProvider mantığı: yalnız kaynaklar override ----
final _t0 = DateTime(2026, 11, 11);

List<FinanceTransactionData> _islemler(int n) => [
  for (var i = 0; i < n; i++)
    FinanceTransactionData(
      ownerRef: 'o',
      id: 'tx$i',
      date: '2026-11-11',
      type: 'expense',
      amount: 10,
      category: 'c',
      note: '',
      createdAt: _t0,
      updatedAt: _t0,
    ),
];

List<StudyDailyLogData> _calisma(List<int> dk) => [
  for (var i = 0; i < dk.length; i++)
    StudyDailyLogData(
      id: 'sl$i',
      date: '2026-11-11',
      courseId: 'k',
      minutesStudied: dk[i],
      completed: true,
      createdAt: _t0,
      updatedAt: _t0,
    ),
];

List<Routine> _rutinler(int n) => [
  for (var i = 0; i < n; i++)
    Routine(
      id: 'r$i',
      moduleType: 'life',
      name: 'Rutin $i',
      frequency: 'daily',
      frequencyType: 'daily',
      specificDays: '',
      critical: false,
      streakType: 'none',
      createdAt: _t0,
      updatedAt: _t0,
    ),
];

List<PhysicalAssetData> _varliklar(int n) => [
  for (var i = 0; i < n; i++)
    PhysicalAssetData(
      ownerRef: 'guest',
      id: 'a$i',
      name: 'Varlık $i',
      kind: 'vehicle',
      currency: 'TRY',
      createdAt: _t0,
      updatedAt: _t0,
    ),
];

const _vadeler = [
  AssetDueItem(
    assetId: 'a0',
    assetName: 'Varlık 0',
    reminderKind: 'warranty',
    customTitle: '',
    status: AssetDueStatus.due,
  ),
  AssetDueItem(
    assetId: 'a1',
    assetName: 'Varlık 1',
    reminderKind: 'warranty',
    customTitle: '',
    status: AssetDueStatus.upcoming,
  ),
];

String? _ozetMetni(WidgetTester t, String k) {
  final f = find.byKey(ValueKey('nehir-alan-ozet-$k'));
  return f.evaluate().isEmpty ? null : (t.widget(f) as Text).data;
}

void gercekOzetTestleri() {
  testWidgets('gerçek özet sağlayıcısı: kaynaklardan doğru metinler', (
    t,
  ) async {
    final o = bellekOrtami();
    await pumpNehir(
      t,
      o,
      saglik: SahteSaglikDeposu(
        baslangic: [
          DailyEntry(
            id: 'su1',
            date: DateTime.now(),
            trackerType: TrackerTypes.hydrationMl,
            value: 250,
          ),
        ],
      ),
      ekOverride: [
        todayTransactionsProvider.overrideWith((ref) async => _islemler(2)),
        todayStudyLogsProvider.overrideWith((ref) async => _calisma([10, 15])),
        activeRoutinesProvider.overrideWith((ref) async => _rutinler(3)),
        assetsListProvider.overrideWith((ref) async => _varliklar(2)),
        assetDueItemsProvider.overrideWith((ref) async => _vadeler),
      ],
    );
    await _ac(t);
    expect(_ozetMetni(t, 'finance'), 'Bugün 2 işlem');
    expect(_ozetMetni(t, 'health'), 'Bugün 1 sağlık kaydı');
    expect(_ozetMetni(t, 'education'), '25 dk bugün');
    expect(_ozetMetni(t, 'life'), '3 aktif rutin');
    expect(_ozetMetni(t, 'assets'), '2 varlık · Vadesi gelen: 1');
  });

  testWidgets('bir kaynak hata verince diğer satırlar düşmez', (t) async {
    final o = bellekOrtami();
    await pumpNehir(
      t,
      o,
      ekOverride: [
        todayTransactionsProvider.overrideWith(
          (ref) async => throw StateError('islem'),
        ),
        todayStudyLogsProvider.overrideWith((ref) async => _calisma([25])),
        activeRoutinesProvider.overrideWith((ref) async => _rutinler(3)),
        assetsListProvider.overrideWith((ref) async => _varliklar(2)),
        assetDueItemsProvider.overrideWith(
          (ref) async => throw StateError('vade'),
        ),
      ],
    );
    await _ac(t);
    expect(_ozetMetni(t, 'finance'), isNull);
    expect(_ozetMetni(t, 'education'), '25 dk bugün');
    expect(_ozetMetni(t, 'life'), '3 aktif rutin');
    expect(_ozetMetni(t, 'assets'), '2 varlık');
  });

  testWidgets('katman her açılışta çalışma ve rutin kaynağını tazeler', (
    t,
  ) async {
    final o = bellekOrtami();
    var calismaOkuma = 0;
    var rutinOkuma = 0;
    await pumpNehir(
      t,
      o,
      ekOverride: [
        todayStudyLogsProvider.overrideWith((ref) async {
          calismaOkuma++;
          return _calisma([calismaOkuma]);
        }),
        activeRoutinesProvider.overrideWith((ref) async {
          rutinOkuma++;
          return _rutinler(rutinOkuma);
        }),
      ],
    );
    await _ac(t);
    expect(_ozetMetni(t, 'education'), '$calismaOkuma dk bugün');
    final ilkCalisma = calismaOkuma;
    final ilkRutin = rutinOkuma;
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    await _ac(t);
    expect(calismaOkuma, greaterThan(ilkCalisma));
    expect(rutinOkuma, greaterThan(ilkRutin));
    expect(_ozetMetni(t, 'education'), '$calismaOkuma dk bugün');
  });
}
