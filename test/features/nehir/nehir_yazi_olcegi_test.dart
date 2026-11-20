// LIFE-UX-05f — ana 6 ekran için textScaler 2.0 sınaması (taşma yok).
// Ekranlar: Gün Nehri (gün / hafta / ay), Alanlar katmanı, Değişimler
// (bayrak açık) ve Değişimler (bayrak kapalı = eski içgörü akışı).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/degisim_harness.dart';
import 'nehir_test_harness.dart';

void main() {
  for (final solid in [false, true]) {
    final ek = solid ? ' (cam azaltılmış)' : '';
    testWidgets('Gün Nehri günü, 2.0x: taşma yok$ek', (t) async {
      await pumpNehir(
        t,
        bellekOrtami(),
        metinOlcegi: 2,
        solid: solid,
        boyut: const Size(360, 800),
      );
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('nehir-girdi')), findsOneWidget);
    });

    for (final z in ['hafta', 'ay']) {
      testWidgets('Gün Nehri $z, 2.0x: taşma yok$ek', (t) async {
        await pumpNehir(
          t,
          bellekOrtami(),
          metinOlcegi: 2,
          solid: solid,
          boyut: const Size(360, 800),
        );
        await t.tap(find.byKey(ValueKey('nehir-zoom-$z')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('Alanlar katmanı, 2.0x: taşma yok$ek', (t) async {
      await pumpNehir(
        t,
        bellekOrtami(),
        metinOlcegi: 2,
        solid: solid,
        boyut: const Size(360, 800),
      );
      await t.tap(find.byKey(const ValueKey('nehir-alanlar')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('nehir-alan-finance')), findsOneWidget);
    });

    for (final acik in [true, false]) {
      testWidgets(
        'Değişimler (bayrak ${acik ? 'açık' : 'kapalı'}), 2.0x: taşma yok$ek',
        (t) async {
          telefonYuzeyi(t);
          await t.pumpWidget(
            degisimKabugu(
              repo: await doluBeyin(),
              degisimler: acik,
              simdi: degisimSimdi,
              metinOlcegi: 2,
              camiAzalt: solid,
            ),
          );
          await cozumle(t);
          expect(t.takeException(), isNull);
          expect(find.text('UYKU × RUH HALI'), findsOneWidget);
        },
      );
    }
  }

  // LIFE-QA-05c: kayıt onay şeridi (Anlat/Sor sonrası bekleyen aday) için
  // büyük yazı + koyu tema doğrulaması; ekran kanıtında yalnız çıplak Gün
  // Nehri 2.0x testteydi.
  for (final koyu in [false, true]) {
    final tema = koyu ? 'koyu' : 'açık';
    testWidgets('Onay şeridi, 2.0x, $tema tema: taşma yok, düğmeler var', (
      t,
    ) async {
      await pumpNehir(
        t,
        bellekOrtami(),
        gercekDepo: true,
        metinOlcegi: 2,
        parlaklik: koyu ? Brightness.dark : Brightness.light,
        boyut: const Size(360, 800),
      );
      await t.enterText(
        find.byKey(const ValueKey('nehir-girdi')),
        'bugün markete 450 TL',
      );
      await t.tap(find.byKey(const ValueKey('nehir-gonder')));
      await settleAsync(t);
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);
      for (final k in ['onayla', 'duzelt', 'vazgec']) {
        expect(find.byKey(ValueKey('nehir-$k-1')), findsOneWidget);
      }
    });
  }

  testWidgets('Gün Nehri günü, koyu tema, boş durum: taşma yok', (t) async {
    await pumpNehir(
      t,
      bellekOrtami(),
      parlaklik: Brightness.dark,
      boyut: const Size(360, 800),
    );
    expect(t.takeException(), isNull);
    expect(find.byKey(const ValueKey('nehir-girdi')), findsOneWidget);
  });
}
