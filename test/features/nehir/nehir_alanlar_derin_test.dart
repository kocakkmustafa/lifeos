// LIFE-UX-05e — Alanlar derin katmanı: açılır/kapanır, boş veri, her alan için
// satır + özet, Semantics/48dp, bayrak KAPALI iken /nehir yok.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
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
    expect(ozet('education'), contains('25'));
    expect(ozet('assets'), contains('4'));
    expect(ozet('assets'), contains(' · '));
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
}
