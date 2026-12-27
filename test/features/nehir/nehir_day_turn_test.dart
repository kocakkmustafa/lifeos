// The river stands on the day of the app: who looked at today moves on with
// it, a chosen older day stays, a half-written text keeps the day it was begun.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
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

class _SahteGunluk extends JournalProvider {
  _SahteGunluk(this.yazilan);
  final List<JournalEntry> yazilan;

  @override
  Future<bool> addEntry(JournalEntry entry) async {
    yazilan.add(entry);
    return true;
  }
}

void main() {
  late DayTurn gun;
  late KayitliYuzey yuzey;

  final gunluk = <JournalEntry>[];

  Future<void> ac(WidgetTester t) async {
    gunluk.clear();
    gun = DayTurn(_aksam());
    yuzey = KayitliYuzey();
    await pumpNehir(
      t,
      bellekOrtami(),
      gercekDepo: true,
      yuzey: yuzey,
      ekOverride: [
        ...gun.overrides,
        journalProvider.overrideWith((ref) => _SahteGunluk(gunluk)),
        aiAvailableProvider.overrideWith((ref) async => false),
      ],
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

  // A day somebody chose is a date, not a distance from today.
  for (final once in [true, false]) {
    testWidgets('tomorrow, chosen ${once ? 'before' : 'after'} the text was '
        'begun, stays that date', (t) async {
      await ac(t);
      void sec() =>
          kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(0));
      if (once) sec();
      await settleAsync(t);
      await t.enterText(_girdi, '500 ml su içtim');
      if (!once) sec();
      await settleAsync(t);
      gun.midnight(_gun(0));
      await settleAsync(t);
      await _gonder(t);
      expect(_kartGunu(t), startsWith(nehirTr.dateTitle(_gun(0))));
      await _onayla(t);
      expect(yuzey.gunler, [_gun(0)]);
    });
  }

  testWidgets('tomorrow, chosen, stays that date over a second midnight', (
    t,
  ) async {
    await ac(t);
    // Two evenings ago, so that the second midnight begins today.
    gun.now = DateTime(_gun(-2).year, _gun(-2).month, _gun(-2).day, 23, 50);
    gun.comeBack(gun.now);
    await settleAsync(t);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
    await t.enterText(_girdi, '500 ml su içtim');
    for (final d in [-1, 0]) {
      gun.midnight(_gun(d));
      await settleAsync(t);
    }
    await _gonder(t);
    expect(_kartGunu(t), nehirTr.dateTitle(_gun(-1)));
  });

  testWidgets('today, tapped after midnight, is that date', (t) async {
    await ac(t);
    await t.enterText(_girdi, '500 ml su içtim');
    gun.midnight(_gun(0));
    await settleAsync(t);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(0));
    await _gonder(t);
    expect(_kartGunu(t), startsWith(nehirTr.dateTitle(_gun(0))));
  });

  testWidgets('today, chosen before midnight, is the day the text was begun', (
    t,
  ) async {
    await ac(t);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
    await t.enterText(_girdi, '500 ml su içtim');
    gun.midnight(_gun(0));
    await settleAsync(t);
    await _gonder(t);
    expect(_kartGunu(t), nehirTr.dateTitle(_gun(-1)));
  });

  testWidgets('an older day chosen after midnight: "yesterday" is still read '
      'from the day the text was begun', (t) async {
    await ac(t);
    await t.enterText(_girdi, 'dün 50 lira harcadım');
    gun.midnight(_gun(0));
    await settleAsync(t);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
    await settleAsync(t);
    await _gonder(t);
    expect(_kartGunu(t), nehirTr.dateTitle(_gun(-2)));
  });

  group('the journal box at the end of the day:', () {
    final kutu = find.byKey(const ValueKey('nehir-gunluk-girdi'));
    final gunSatiri = find.byKey(const ValueKey('nehir-gunluk-gun'));

    Future<void> kaydet(WidgetTester t) async {
      final f = find.byKey(const ValueKey('nehir-gunluk-kaydet'));
      await t.ensureVisible(f);
      await t.tap(f);
      await settleAsync(t);
    }

    testWidgets('begun before midnight: kept, says its day, saved there', (
      t,
    ) async {
      await ac(t);
      await t.ensureVisible(kutu);
      await t.enterText(kutu, 'half');
      expect(gunSatiri, findsNothing);
      gun.midnight(_gun(0));
      await settleAsync(t);
      expect(t.widget<TextField>(kutu).controller!.text, 'half');
      expect(gunSatiri, findsOneWidget);
      await kaydet(t);
      expect(gunluk.single.date, _aksam());
      // The next text is of the new day.
      await t.ensureVisible(kutu);
      await t.enterText(kutu, 'new');
      await settleAsync(t);
      expect(gunSatiri, findsNothing);
      await kaydet(t);
      expect(DateUtils.isSameDay(gunluk.last.date, _gun(0)), isTrue);
    });
  });
}
