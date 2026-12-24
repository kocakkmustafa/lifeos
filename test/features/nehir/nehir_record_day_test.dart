// L2-036-R1 — Nehir kaydı söylenen güne yazılır; çözülemeyen gün sorulur,
// sessizce seçili güne ya da bugüne yazılmaz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

import 'nehir_test_harness.dart';

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

Future<void> _yaz(WidgetTester t, String metin) async {
  await t.enterText(find.byKey(const ValueKey('nehir-girdi')), metin);
  await t.tap(find.byKey(const ValueKey('nehir-gonder')));
  await settleAsync(t);
}

Future<void> _dokun(WidgetTester t, String anahtar) async {
  final f = find.byKey(ValueKey(anahtar));
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await settleAsync(t);
}

bool _acik(WidgetTester t, String anahtar) =>
    t
        .widget<TextButton>(
          find.descendant(
            of: find.byKey(ValueKey(anahtar)),
            matching: find.byType(TextButton),
          ),
        )
        .onPressed !=
    null;

Future<List<CaptureCandidate>> _depo(WidgetTester t, NehirOrtam o) async =>
    (await t.runAsync(() => o.depo.confirmedFor(currentCaptureOwnerRef())))!;

void main() {
  for (final (metin, fark) in [
    ('dün 50 lira harcadım', -1),
    ('dün, 50 lira harcadım', -1),
    ('3 gün önce, 450 TL harcadım', -3),
  ]) {
    testWidgets('seçili gün bugün, "$metin": söylenen güne', (t) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await _yaz(t, metin);
      expect(
        t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
        nehirTr.dateTitle(_gun(fark)),
      );
      await _dokun(t, 'nehir-onayla-1');
      expect(y.gunler, [_gun(fark)]);
      expect((await _depo(t, o)).single.date, _gun(fark));
    });
  }

  // Geçmiş zamanla söylenen hafta günü son geçen o gündür; kart günü
  // kaydetmeden ÖNCE gösterir ve onaysız hiçbir şey yazılmaz.
  const gunAdi = [
    'pazartesi',
    'salı',
    'çarşamba',
    'perşembe',
    'cuma',
    'cumartesi',
    'pazar günü',
  ];
  for (final (onek, fark) in [('geçen ', -2), ('', -3), ('geçen ', -7)]) {
    testWidgets('"$onek<gün> 50 lira harcadım": kart ${-fark} gün önceyi '
        'gösterir', (t) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await _yaz(t, '$onek${gunAdi[_gun(fark).weekday - 1]} 50 lira harcadım');
      expect(
        t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
        nehirTr.dateTitle(_gun(fark)),
      );
      expect(y.gunler, isEmpty, reason: 'onaysız yazım yok');
      expect(await _depo(t, o), isEmpty);
      await _dokun(t, 'nehir-onayla-1');
      expect(y.gunler, [_gun(fark)]);
      expect((await _depo(t, o)).single.date, _gun(fark));
    });
  }

  testWidgets('seçili gün başka, metin üçüncü bir gün söylüyor: sorulur', (
    t,
  ) async {
    final o = bellekOrtami();
    final y = KayitliYuzey();
    await pumpNehir(t, o, gercekDepo: true, yuzey: y);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-6));
    await settleAsync(t);
    await _yaz(t, 'dün 50 lira harcadım');
    expect(find.text(nehirBTr.dateMissing), findsOneWidget);
    expect(_acik(t, 'nehir-onayla-1'), isFalse);
    expect(y.gunler, isEmpty);
  });

  testWidgets('metin seçili günü söylüyor: sorulmaz', (t) async {
    final o = bellekOrtami();
    final y = KayitliYuzey();
    await pumpNehir(t, o, gercekDepo: true, yuzey: y);
    kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-3));
    await settleAsync(t);
    await _yaz(t, '3 gün önce 50 lira harcadım');
    await _dokun(t, 'nehir-onayla-1');
    expect(y.gunler, [_gun(-3)]);
  });

  for (final metin in ['markete 50 TL harcadım', 'bugün 50 TL harcadım']) {
    testWidgets('"$metin": seçili gün (değişmedi)', (t) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-6));
      await settleAsync(t);
      await _yaz(t, metin);
      await _dokun(t, 'nehir-onayla-1');
      expect(y.gunler, [_gun(-6)]);
    });
  }

  testWidgets('çözülemeyen gün: sorulur, seçilmeden yazılmaz', (t) async {
    final o = bellekOrtami();
    final y = KayitliYuzey();
    await pumpNehir(t, o, gercekDepo: true, yuzey: y);
    await _yaz(t, 'geçen hafta 50 lira harcadım');
    expect(find.text(nehirBTr.dateMissing), findsOneWidget);
    expect(find.text(nehirBTr.dateAskHint), findsOneWidget);
    expect(_acik(t, 'nehir-onayla-1'), isFalse);

    // Soru kalıcı taslakta da durur (uygulama kapanıp açılınca kaybolmaz).
    kapsayici(t).invalidate(nehirBekleyenProvider);
    await settleAsync(t);
    final id = kapsayici(t).read(nehirBekleyenProvider).single.id;
    expect(_acik(t, 'nehir-onayla-$id'), isFalse);

    kapsayici(
      t,
    ).read(nehirBekleyenProvider.notifier).duzelt(id, tarih: _gun(-7));
    await settleAsync(t);
    await _dokun(t, 'nehir-onayla-$id');
    expect(y.gunler, [_gun(-7)]);
    final kayit = (await _depo(t, o)).single;
    expect(kayit.date, _gun(-7));
    expect([for (final e in kayit.provenance.editHistory) e.field], ['date']);
  });

  testWidgets('iki kayıt kendi gününde kalır; günsüz olan sorulur', (t) async {
    final o = bellekOrtami();
    final y = KayitliYuzey();
    await pumpNehir(t, o, gercekDepo: true, yuzey: y);
    await _yaz(t, 'dün 500 ml su içtim ve 50 lira harcadım');
    expect(_acik(t, 'nehir-onayla-1'), isTrue);
    expect(_acik(t, 'nehir-onayla-2'), isFalse);
    await _dokun(t, 'nehir-onayla-1');
    expect(y.gunler, [_gun(-1)]);
  });
}
