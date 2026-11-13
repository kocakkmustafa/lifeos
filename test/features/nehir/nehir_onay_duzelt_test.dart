// LIFE-UX-05c — onay şeridi (aç/kapa, erişilebilirlik) ve ONAYLI belge
// kaydının sonradan düzeltilmesi (eski değer izde kalır). Tarihler bugünden
// türetilir; bellek içi Drift (gerçek aday deposu); ağ yok.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';

import 'nehir_test_harness.dart';

const _b = NehirB(true);

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

Future<void> _yaz(WidgetTester t, String metin) async {
  await t.enterText(find.byKey(const ValueKey('nehir-girdi')), metin);
  await t.tap(find.byKey(const ValueKey('nehir-gonder')));
  await settleAsync(t);
}

Future<void> _dokun(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await settleAsync(t);
}

Future<List<CaptureCandidate>> _depo(WidgetTester t, NehirOrtam o) async {
  late List<CaptureCandidate> l;
  await t.runAsync(() async {
    l = await o.depo.confirmedFor(currentCaptureOwnerRef());
  });
  return l;
}

Future<void> _yazDepoya(
  WidgetTester t,
  NehirOrtam o,
  CaptureCandidate c, {
  String? owner,
}) async {
  await t.runAsync(
    () => o.depo.write(c, ownerRef: owner ?? currentCaptureOwnerRef()),
  );
}

CaptureCandidate _fatura({double? amount = 312, int gunFarki = 5}) =>
    onayliAday(
      CandidateKind.bill,
      'internet faturası',
      _gun(gunFarki),
      amount: amount,
    );

CaptureCandidate _fis({double amount = 120, int gunFarki = -1}) => onayliAday(
  CandidateKind.receipt,
  'market fişi',
  _gun(gunFarki),
  amount: amount,
);

Future<void> _tarihSec(WidgetTester t, DateTime hedef) async {
  final picker = find.byType(DatePickerDialog);
  final goruntulenen = t
      .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
      .initialDate!;
  if (goruntulenen.month != hedef.month) {
    final loc = MaterialLocalizations.of(t.element(picker));
    await t.tap(
      find.byTooltip(
        goruntulenen.isAfter(hedef)
            ? loc.previousMonthTooltip
            : loc.nextMonthTooltip,
      ),
    );
    await t.pumpAndSettle();
  }
  await t.tap(find.text('${hedef.day}').last);
  await t.pump();
  await t.tap(find.text('Tamam'));
  await t.pumpAndSettle();
}

void main() {
  group('domain: CaptureCandidate.amended', () {
    test('onay korunur, eski değer izde, ham metin/tür/kaynak değişmez', () {
      final c = _fatura();
      final yeni = c.amended(
        amount: 350,
        date: _gun(7),
        at: DateTime(2026, 11, 11, 10),
      );
      expect(yeni.status, CandidateStatus.confirmed);
      expect(yeni.provenance.userConfirmed, isTrue);
      expect(yeni.provenance.confirmedAt, c.provenance.confirmedAt);
      expect(yeni.canPersist, isTrue);
      expect(yeni.raw, c.raw);
      expect(yeni.kind, c.kind);
      expect(yeni.provenance.source, c.provenance.source);
      expect(yeni.amount, 350);
      expect(yeni.dateKey, gunAnahtari(_gun(7)));
      final iz = yeni.provenance.editHistory;
      expect(iz.map((e) => e.field), ['amount', 'date']);
      expect(iz[0].from, '312.0');
      expect(iz[0].to, '350.0');
      expect(iz[1].from, gunAnahtari(_gun(5)));
      expect(iz[1].to, gunAnahtari(_gun(7)));
      // Eski aday nesnesi değişmez (geri alınabilir).
      expect(c.amount, 312);
      expect(c.provenance.editHistory, isEmpty);
    });

    test('değişmeyen değer iz üretmez', () {
      final c = _fatura();
      final yeni = c.amended(amount: 312, date: _gun(5), at: DateTime.now());
      expect(yeni.provenance.editHistory, isEmpty);
    });

    test('fiş gelecek tarihe taşınamaz; randevu/fatura gelecek tarihe izinli; '
        'fiş geçmiş tarihe izinli', () {
      final simdi = DateTime.now();
      expect(
        () => _fis().amended(date: _gun(2), at: simdi),
        throwsA(isA<FutureRecordDate>()),
      );
      final gecmis = _fis().amended(date: _gun(-4), at: simdi);
      expect(gecmis.dateKey, gunAnahtari(_gun(-4)));
      final randevu = onayliAday(
        CandidateKind.appointment,
        'kontrol',
        _gun(1),
      ).amended(date: _gun(30), at: simdi);
      expect(randevu.dateKey, gunAnahtari(_gun(30)));
      expect(
        _fatura().amended(date: _gun(40), at: simdi).dateKey,
        gunAnahtari(_gun(40)),
      );
    });

    test('geçersiz tutar (0, negatif, NaN, sonsuz) reddedilir', () {
      for (final v in [0.0, -1.0, double.nan, double.infinity]) {
        expect(
          () => _fatura().amended(amount: v, at: DateTime.now()),
          throwsArgumentError,
          reason: '$v',
        );
      }
    });

    test('onaysız (bekleyen) aday sonradan düzeltilmez', () {
      final bekleyen = CaptureCandidate(
        kind: CandidateKind.bill,
        raw: 'x',
        amount: 10,
        date: _gun(1),
        provenance: SourceProvenance(
          source: CaptureSource.userManual,
          createdAt: DateTime.now(),
          confidence: 1,
        ),
      );
      expect(
        () => bekleyen.amended(amount: 20, at: DateTime.now()),
        throwsStateError,
      );
    });
  });

  group('Drift deposu: amend (şema değişmez)', () {
    testWidgets('belge: yerinde güncellenir, tek satır kalır, iz yazılır', (
      t,
    ) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fatura());
      final onceki = (await _depo(t, o)).single;
      final yeni = onceki.amended(amount: 400, at: DateTime.now());
      late CandidateAmendOutcome sonuc;
      await t.runAsync(() async {
        sonuc = await o.depo.amend(
          onceki,
          yeni,
          ownerRef: currentCaptureOwnerRef(),
        );
      });
      expect(sonuc, CandidateAmendOutcome.amended);
      final l = await _depo(t, o);
      expect(l, hasLength(1));
      expect(l.single.amount, 400);
      expect(l.single.provenance.editHistory.single.from, '312.0');
      expect(l.single.provenance.confirmedAt, onceki.provenance.confirmedAt);
      // Parmak izi yenilendi: aynı yeni değerle ikinci düzeltme yine bulur.
      final yeni2 = l.single.amended(date: _gun(9), at: DateTime.now());
      await t.runAsync(() async {
        sonuc = await o.depo.amend(
          l.single,
          yeni2,
          ownerRef: currentCaptureOwnerRef(),
        );
      });
      expect(sonuc, CandidateAmendOutcome.amended);
      final son = (await _depo(t, o)).single;
      expect(son.provenance.editHistory.map((e) => e.field), [
        'amount',
        'date',
      ]);
    });

    testWidgets('ölçüm/finans türü düzeltilemez (mevcut yüzeylere de yazılı)', (
      t,
    ) async {
      final o = bellekOrtami();
      final harcama = onayliAday(
        CandidateKind.expense,
        'market',
        _gun(0),
        amount: 450,
      );
      await _yazDepoya(t, o, harcama);
      final onceki = (await _depo(t, o)).single;
      late CandidateAmendOutcome sonuc;
      await t.runAsync(() async {
        sonuc = await o.depo.amend(
          onceki,
          onceki.amended(amount: 1, at: DateTime.now()),
          ownerRef: currentCaptureOwnerRef(),
        );
      });
      expect(sonuc, CandidateAmendOutcome.notAmendable);
      expect((await _depo(t, o)).single.amount, 450);
    });

    testWidgets('başka sahibin satırı ya da silinmiş satır: notFound', (
      t,
    ) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fatura(), owner: 'acct:baska');
      final c = _fatura();
      late CandidateAmendOutcome sonuc;
      await t.runAsync(() async {
        sonuc = await o.depo.amend(
          c,
          c.amended(amount: 1, at: DateTime.now()),
          ownerRef: currentCaptureOwnerRef(),
        );
      });
      expect(sonuc, CandidateAmendOutcome.notFound);
      // Başka sahibin kaydı dokunulmadı.
      late List<CaptureCandidate> baska;
      await t.runAsync(() async {
        baska = await o.depo.confirmedFor('acct:baska');
      });
      expect(baska.single.amount, 312);
    });
  });

  group('Drift deposu: amend doğrulaması (after\'a güvenme)', () {
    Future<CandidateAmendOutcome> dene(
      WidgetTester t,
      NehirOrtam o,
      CaptureCandidate onceki,
      CaptureCandidate sonra,
    ) async {
      late CandidateAmendOutcome r;
      await t.runAsync(() async {
        r = await o.depo.amend(
          onceki,
          sonra,
          ownerRef: currentCaptureOwnerRef(),
        );
      });
      return r;
    }

    CaptureCandidate kopya(
      CaptureCandidate c, {
      double? amount,
      DateTime? date,
      List<EditRecord>? iz,
    }) => CaptureCandidate(
      kind: c.kind,
      raw: c.raw,
      amount: amount ?? c.amount,
      unit: c.unit,
      date: date ?? c.date,
      status: c.status,
      provenance: c.provenance.copyWith(editHistory: iz),
    );

    testWidgets('fiş gelecek tarihe: futureNotAllowed, kayıt değişmez', (
      t,
    ) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fis());
      final onceki = (await _depo(t, o)).single;
      expect(
        await dene(t, o, onceki, kopya(onceki, date: _gun(3))),
        CandidateAmendOutcome.futureNotAllowed,
      );
      expect((await _depo(t, o)).single.dateKey, gunAnahtari(_gun(-1)));
    });

    testWidgets('fiş geçmiş tarihe: amended; randevu gelecek tarihe: amended', (
      t,
    ) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fis());
      await _yazDepoya(
        t,
        o,
        onayliAday(CandidateKind.appointment, 'kontrol', _gun(2)),
      );
      final l = await _depo(t, o);
      final fis = l.firstWhere((c) => c.kind == CandidateKind.receipt);
      final randevu = l.firstWhere((c) => c.kind == CandidateKind.appointment);
      expect(
        await dene(t, o, fis, fis.amended(date: _gun(-6), at: DateTime.now())),
        CandidateAmendOutcome.amended,
      );
      expect(
        await dene(
          t,
          o,
          randevu,
          randevu.amended(date: _gun(20), at: DateTime.now()),
        ),
        CandidateAmendOutcome.amended,
      );
    });

    testWidgets('geçersiz tutar ve kırpılmış iz: invalidValue', (t) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fatura());
      final onceki = (await _depo(t, o)).single;
      for (final v in [-5.0, 0.0, double.nan]) {
        expect(
          await dene(t, o, onceki, kopya(onceki, amount: v)),
          CandidateAmendOutcome.invalidValue,
          reason: '$v',
        );
      }
      // Zaten izi olan kayıtta, izi silerek "düzeltme" yapılamaz.
      final izli = onceki.amended(amount: 400, at: DateTime.now());
      await dene(t, o, onceki, izli);
      final guncel = (await _depo(t, o)).single;
      expect(
        await dene(t, o, guncel, kopya(guncel, amount: 500, iz: const [])),
        CandidateAmendOutcome.invalidValue,
      );
      expect((await _depo(t, o)).single.amount, 400);
    });
  });

  group('ayrıntı → Düzelt (onaylı belge)', () {
    testWidgets(
      'UI: fatura tarihi düzeltilir, Bugün öncelik kartları tazelenir',
      (t) async {
        final o = bellekOrtami();
        await _yazDepoya(t, o, _fatura());
        await pumpNehir(t, o, gercekDepo: true);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(5));
        await t.pumpAndSettle();
        final c = kapsayici(t);
        var tazelenme = 0;
        final abone = c.listen(
          todayPriorityCardsProvider,
          (_, _) => tazelenme++,
          fireImmediately: false,
        );
        addTearDown(abone.close);
        await _dokun(t, find.textContaining('internet faturası'));
        await _dokun(t, find.byKey(const ValueKey('nehir-ayrinti-duzelt')));
        final yeni = _gun(5).month == nehirBugun().month ? _gun(6) : _gun(4);
        await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-tarih')));
        await _tarihSec(t, yeni);
        await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-kaydet')));
        final k = (await _depo(t, o)).single;
        expect(k.dateKey, gunAnahtari(yeni));
        expect(k.provenance.editHistory.single.field, 'date');
        expect(k.provenance.editHistory.single.from, gunAnahtari(_gun(5)));
        expect(tazelenme, greaterThan(0), reason: 'öncelik kartları yenilendi');
      },
    );

    testWidgets('UI: fiş tarih seçicisi bugünde biter; tutar düzeltilir', (
      t,
    ) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fis());
      await pumpNehir(t, o, gercekDepo: true);
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
      await t.pumpAndSettle();
      await _dokun(t, find.textContaining('market fişi'));
      await _dokun(t, find.byKey(const ValueKey('nehir-ayrinti-duzelt')));
      await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-tarih')));
      expect(
        t.widget<CalendarDatePicker>(find.byType(CalendarDatePicker)).lastDate,
        nehirBugun(),
      );
      await t.tap(find.text('İptal'));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('nehir-duzelt-tutar')),
        '150',
      );
      await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-kaydet')));
      final k = (await _depo(t, o)).single;
      expect(k.amount, 150);
      expect(k.kind, CandidateKind.receipt);
    });

    testWidgets('UI: randevu tarih seçicisi gelecek günlere açık', (t) async {
      final o = bellekOrtami();
      await _yazDepoya(
        t,
        o,
        onayliAday(CandidateKind.appointment, 'kontrol randevusu', _gun(2)),
      );
      await pumpNehir(t, o, gercekDepo: true);
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(2));
      await t.pumpAndSettle();
      await _dokun(t, find.textContaining('kontrol randevusu'));
      await _dokun(t, find.byKey(const ValueKey('nehir-ayrinti-duzelt')));
      await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-tarih')));
      expect(
        t
            .widget<CalendarDatePicker>(find.byType(CalendarDatePicker))
            .lastDate
            .isAfter(nehirBugun()),
        isTrue,
      );
    });

    testWidgets(
      'tutarı düzelt: Onaylı kalır, eski değer geçmişte, satır durur',
      (t) async {
        final o = bellekOrtami();
        await _yazDepoya(t, o, _fatura());
        await pumpNehir(t, o, gercekDepo: true);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(5));
        await t.pumpAndSettle();
        await _dokun(t, find.textContaining('internet faturası'));

        await _dokun(t, find.byKey(const ValueKey('nehir-ayrinti-duzelt')));
        expect(find.byKey(const ValueKey('nehir-duzelt-not')), findsOneWidget);
        await t.enterText(
          find.byKey(const ValueKey('nehir-duzelt-tutar')),
          '350',
        );
        await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-kaydet')));

        final k = (await _depo(t, o)).single;
        expect(k.amount, 350);
        expect(k.status, CandidateStatus.confirmed);
        expect(k.provenance.editHistory.single.from, '312.0');
        expect(k.provenance.editHistory.single.to, '350.0');
        expect(find.byKey(const ValueKey('nehir-ayrinti')), findsNothing);
        expect(
          find.text('Düzeltme kaydedildi; eski değer geçmişte.'),
          findsOneWidget,
        );
        // Satır hâlâ nehirde ve Onaylı.
        expect(find.textContaining('internet faturası'), findsWidgets);
        // Yeniden açılınca düzeltme geçmişi görünür.
        await _dokun(t, find.textContaining('internet faturası').first);
        expect(find.textContaining('amount: 312.0 → 350.0'), findsOneWidget);
      },
    );

    testWidgets('geçersiz tutar kaydedilmez; vazgeç hiçbir şey değiştirmez', (
      t,
    ) async {
      final o = bellekOrtami();
      await _yazDepoya(t, o, _fatura());
      await pumpNehir(t, o, gercekDepo: true);
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(5));
      await t.pumpAndSettle();
      await _dokun(t, find.textContaining('internet faturası'));
      await _dokun(t, find.byKey(const ValueKey('nehir-ayrinti-duzelt')));
      await t.enterText(find.byKey(const ValueKey('nehir-duzelt-tutar')), '-5');
      await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-kaydet')));
      expect(find.text(_b.invalidAmount), findsOneWidget);
      await _dokun(t, find.text(_b.discard));
      final k = (await _depo(t, o)).single;
      expect(k.amount, 312);
      expect(k.provenance.editHistory, isEmpty);
    });

    testWidgets(
      'depo düzeltmeyi desteklemiyorsa: hata mesajı, kayıt değişmez',
      (t) async {
        final o = bellekOrtami();
        final c = _fatura();
        await pumpNehir(t, o, adaylar: [c]);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(5));
        await t.pumpAndSettle();
        await _dokun(t, find.textContaining('internet faturası'));
        await _dokun(t, find.byKey(const ValueKey('nehir-ayrinti-duzelt')));
        await t.enterText(
          find.byKey(const ValueKey('nehir-duzelt-tutar')),
          '999',
        );
        await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-kaydet')));
        expect(
          find.text('Düzeltme kaydedilemedi; kayıt değişmedi.'),
          findsOneWidget,
        );
        expect(c.amount, 312);
      },
    );
  });

  group('onay şeridi: aç/kapa, erişilebilirlik, ölçek', () {
    testWidgets('Semantics tap ile kapanır/açılır; taslak kaybolmaz', (
      t,
    ) async {
      final h = t.ensureSemantics();
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'bugün market fişi 450');
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);

      final baslik = find.semantics.byLabel(_b.pendingTitle(1));
      expect(baslik, findsOneWidget);
      t.semantics.tap(baslik);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsNothing);
      expect(
        find.byKey(const ValueKey('nehir-serit-baslik')),
        findsOneWidget,
        reason: 'başlık ve sayı kapalıyken de görünür: bekleyen gizlenmez',
      );
      expect(kapsayici(t).read(nehirBekleyenProvider), hasLength(1));

      t.semantics.tap(find.semantics.byLabel(_b.pendingTitle(1)));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);
      h.dispose();
    });

    testWidgets('başlık tek eylem, ≥48dp ve etiket durumu tekrarlamaz', (
      t,
    ) async {
      final h = t.ensureSemantics();
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'bugün market fişi 450');
      final f = find.byKey(const ValueKey('nehir-serit-ac'));
      expect(t.getSize(f).height, greaterThanOrEqualTo(48));
      expect(t.getSize(f).width, greaterThanOrEqualTo(48));
      final d = find.semantics.byLabel(_b.pendingTitle(1)).evaluate().single;
      expect(d.label, _b.pendingTitle(1));
      expect(d.label.toLowerCase(), isNot(contains('açık')));
      expect(find.semantics.byLabel(_b.pendingTitle(1)), findsOneWidget);
      h.dispose();
    });

    testWidgets('onay kartı düğmeleri ≥48dp (Onayla, Düzelt, Vazgeç)', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'bugün market fişi 450');
      for (final k in ['onayla', 'duzelt', 'vazgec']) {
        final f = find.byKey(ValueKey('nehir-$k-1'));
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        expect(t.getSize(f).height, greaterThanOrEqualTo(48), reason: k);
        expect(t.getSize(f).width, greaterThanOrEqualTo(48), reason: k);
      }
    });

    testWidgets(
      'metin ölçeği 2.0, dar ekran: taşma yok, şerit ve onay çalışır',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(
          t,
          o,
          gercekDepo: true,
          metinOlcegi: 2,
          boyut: const Size(360, 740),
        );
        await _yaz(t, 'bugün market fişi 450');
        expect(t.takeException(), isNull);
        await _dokun(t, find.byKey(const ValueKey('nehir-serit-ac')));
        expect(t.takeException(), isNull);
        await _dokun(t, find.byKey(const ValueKey('nehir-serit-ac')));
        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        expect(t.takeException(), isNull);
        expect(await _depo(t, o), hasLength(1));
      },
    );

    testWidgets('yazım sürerken şerit kapatılır: istisna yok, kayıt yazılır', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'bugün market fişi 450');
      final onayla = find.byKey(const ValueKey('nehir-onayla-1'));
      await t.ensureVisible(onayla);
      await t.pumpAndSettle();
      await t.tap(onayla);
      // Yazım await'teyken kartı kaldıran şerit kapanır.
      await t.tap(find.byKey(const ValueKey('nehir-serit-ac')));
      await settleAsync(t);
      expect(t.takeException(), isNull);
      expect(await _depo(t, o), hasLength(1));
    });

    testWidgets('onayla ve reddet şeritten: onay yazar, vazgeç yazmaz', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'bugün market fişi 450');
      await _yaz(t, 'bugün kafe fişi 120');
      expect(find.text(_b.pendingTitle(2)), findsOneWidget);
      await _dokun(t, find.byKey(const ValueKey('nehir-vazgec-1')));
      expect(find.text(_b.pendingTitle(1)), findsOneWidget);
      expect(await _depo(t, o), isEmpty);
      await _dokun(t, find.byKey(const ValueKey('nehir-onayla-2')));
      expect(await _depo(t, o), hasLength(1));
      expect(find.byType(NehirSatirKarti), findsWidgets);
      expect(find.byKey(const ValueKey('nehir-serit-ac')), findsNothing);
    });
  });
}
