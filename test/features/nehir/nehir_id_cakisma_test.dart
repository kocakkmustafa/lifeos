// LIFE-QA-flake-nehir-anlat-sor: özdeş adaylar (aynı tür+parmak izi+µs) için
// satır kimliği benzersiz ve deterministik olmalı ("Duplicate keys" olmaz).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_eksen.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'nehir_test_harness.dart';

final _gun = DateTime(2026, 11, 9);

CaptureCandidate _fis([double tutar = 120]) =>
    onayliAday(CandidateKind.receipt, 'Fiş', _gun, amount: tutar, unit: 'TL');

NehirIndeks _indeks(List<CaptureCandidate> a) => NehirIndeks(adaylar: a);

List<String> _idler(NehirIndeks i) => [
  for (final s in i.satirlar(_gun, _gun))
    if (s.aday != null) s.id,
];

void main() {
  test('aynı µs özdeş iki/üç aday: id\'ler farklı', () {
    expect(_idler(_indeks([_fis(), _fis()])).toSet(), hasLength(2));
    expect(_idler(_indeks([_fis(), _fis(), _fis()])).toSet(), hasLength(3));
  });

  test('aynı girdi her zaman aynı id\'leri üretir', () {
    final a = _idler(_indeks([_fis(), _fis(), _fis()]));
    final b = _idler(_indeks([_fis(), _fis(), _fis()]));
    expect(b, a);
  });

  test('farklı adayın id\'si özdeşlerin sayısından etkilenmez', () {
    final diger = _fis(55);
    String idOf(NehirIndeks i) =>
        i.satirlar(_gun, _gun).firstWhere((s) => s.aday?.amount == 55).id;
    final tek = idOf(_indeks([diger]));
    expect(idOf(_indeks([_fis(), diger])), tek);
    expect(idOf(_indeks([_fis(), _fis(), diger, _fis()])), tek);
    expect(idOf(_indeks([diger, _fis(), _fis()])), tek);
  });

  test('ilk özdeşin id\'si eski biçimi korur, indeks/sayaç eki yok', () {
    final c = _fis();
    final ids = _idler(_indeks([c, _fis()]));
    expect(ids.first, nehirAdayKimligi(c, 0));
    expect(ids.first, isNot(contains('#')));
  });

  test('# ve : içeren ham metinli özdeş adaylar: id\'ler farklı', () {
    CaptureCandidate ozdes() =>
        onayliAday(CandidateKind.expense, 'a#1:b#0', _gun, amount: 5);
    final ids = _idler(_indeks([ozdes(), ozdes(), ozdes()]));
    expect(ids.toSet(), hasLength(3));
  });

  testWidgets('NehirEksen iki özdeş adayla Duplicate keys atmaz', (t) async {
    final m = NehirOkumaModeli.olustur(
      indeks: _indeks([_fis(), _fis()]),
      gun: _gun,
      simdi: _gun,
    );
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: NehirEksen(
              model: m,
              strings: NehirStrings.tr,
              gunSonu: const SizedBox.shrink(),
              satirKarti: (r) => Text('SATIR:${r.id}', key: ValueKey(r.id)),
            ),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    // Duplicate keys denetimi yeniden build'de (updateChildren) çalışır.
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: NehirEksen(
              model: m,
              strings: NehirStrings.tr,
              gunSonu: const Text('YENIDEN'),
              satirKarti: (r) => Text('SATIR:${r.id}', key: ValueKey(r.id)),
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(t.takeException(), isNull);
    expect(find.textContaining('SATIR:aday:receipt'), findsNWidgets(2));
  });
}
