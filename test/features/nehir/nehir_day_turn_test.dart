// The river stands on the day of the app: who looked at today moves on with
// it, a chosen older day stays, a half-written text keeps the day it was begun.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';

import '../../helpers/day_turn.dart';
import 'nehir_test_harness.dart';

DateTime _gun(int fark) {
  final b = DateTime.now();
  return DateTime(b.year, b.month, b.day + fark);
}

/// Ten minutes before the midnight that begins today.
DateTime _aksam() {
  final d = _gun(-1);
  return DateTime(d.year, d.month, d.day, 23, 50);
}

/// Says on which day it will be saved, when that is not today.
final _kayitGunu = find.byKey(const ValueKey('nehir-onay-kayitgunu-1'));

final _girdi = find.byKey(const ValueKey('nehir-girdi'));

Future<void> _gonder(WidgetTester t) async {
  await t.tap(find.byKey(const ValueKey('nehir-gonder')));
  await settleAsync(t);
}

Future<void> _onayla(WidgetTester t) async {
  final f = find.byKey(const ValueKey('nehir-onayla-1'));
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await settleAsync(t);
}

String? _kartGunu(WidgetTester t) =>
    t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data;

void main() {
  late DayTurn gun;
  late KayitliYuzey yuzey;

  Future<void> ac(WidgetTester t) async {
    gun = DayTurn(_aksam());
    yuzey = KayitliYuzey();
    await pumpNehir(
      t,
      bellekOrtami(),
      gercekDepo: true,
      yuzey: yuzey,
      ekOverride: gun.overrides,
    );
  }

  final donus = <String, void Function()>{
    'midnight while open': () => gun.midnight(_gun(0)),
    'back from the background': () => gun.comeBack(_gun(0)),
    // The app was never told; sending looks at the clock itself.
    'nobody told the app': () => gun.now = _gun(0),
  };
  for (final MapEntry(key: ad, value: don) in donus.entries) {
    testWidgets('$ad: a new record belongs to the new day', (t) async {
      await ac(t);
      don();
      await settleAsync(t);
      await t.enterText(_girdi, '500 ml su içtim');
      await _gonder(t);
      expect(_kartGunu(t), startsWith(nehirTr.dateTitle(_gun(0))));
      expect(_kayitGunu, findsNothing);
      await _onayla(t);
      expect(yuzey.gunler, [_gun(0)]);
    });
  }

  testWidgets('a text begun before midnight keeps its day', (t) async {
    await ac(t);
    await t.enterText(_girdi, '500 ml su');
    gun.midnight(_gun(0));
    await settleAsync(t);
    await t.enterText(_girdi, '500 ml su içtim');
    await _gonder(t);
    expect(_kartGunu(t), nehirTr.dateTitle(_gun(-1)));
    expect(_kayitGunu, findsOneWidget);
    await _onayla(t);
    expect(yuzey.gunler, [_gun(-1)]);
  });

  testWidgets('"yesterday" is read from the day the text was begun', (t) async {
    await ac(t);
    await t.enterText(_girdi, 'dün 50 lira harcadım');
    gun.midnight(_gun(0));
    await settleAsync(t);
    await _gonder(t);
    expect(_kartGunu(t), nehirTr.dateTitle(_gun(-2)));
  });

  testWidgets('a text begun, erased and begun again is of the new day', (
    t,
  ) async {
    await ac(t);
    await t.enterText(_girdi, '500 ml su');
    await t.enterText(_girdi, '');
    gun.midnight(_gun(0));
    await settleAsync(t);
    await t.enterText(_girdi, '500 ml su içtim');
    await _gonder(t);
    expect(_kartGunu(t), startsWith(nehirTr.dateTitle(_gun(0))));
    expect(_kayitGunu, findsNothing);
  });

  testWidgets('a card opened before midnight keeps its day', (t) async {
    await ac(t);
    await t.enterText(_girdi, '500 ml su içtim');
    await _gonder(t);
    gun.midnight(_gun(0));
    await settleAsync(t);
    expect(_kartGunu(t), nehirTr.dateTitle(_gun(-1)));
    expect(_kayitGunu, findsOneWidget);
    await _onayla(t);
    expect(yuzey.gunler, [_gun(-1)]);
  });

  testWidgets('a chosen older day stays over midnight', (t) async {
    await ac(t);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-6));
    await settleAsync(t);
    gun.midnight(_gun(0));
    await settleAsync(t);
    expect(kapsayici(t).read(nehirSeciliGunProvider), _gun(-6));
    await t.enterText(_girdi, '500 ml su içtim');
    await _gonder(t);
    await _onayla(t);
    expect(yuzey.gunler, [_gun(-6)]);
  });
}
