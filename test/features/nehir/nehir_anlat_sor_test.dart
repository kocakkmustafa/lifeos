// LIFE-UX-04 adım B — kullanıcı yolculukları: Anlat/Sor, onay kartı, Algılandı,
// Alanlar, ayrıntı/düzeltme sınırı, erişilebilirlik. Bellek içi Drift (gerçek
// aday deposu) + kayıtlı sahte ölçüm/finans yüzeyi; ağ yok.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_anlat_sor.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';

import 'nehir_test_harness.dart';

final _s = nehirTr;
final _b = nehirBTr;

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

/// Düşük güvenli (fiş/dekont %50) taslak: kontrol işaretlenmeden Onayla pasif,
/// işaretlenince açılır; sonra onaylanır.
Future<void> _kontrolEdipOnayla(WidgetTester t, int id) async {
  final onayla = find.byKey(ValueKey('nehir-onayla-$id'));
  await t.ensureVisible(onayla);
  await t.pumpAndSettle();
  expect(
    t
        .widget<TextButton>(
          find.descendant(of: onayla, matching: find.byType(TextButton)),
        )
        .onPressed,
    isNull,
    reason: 'düşük güven: kontrol edilmeden onaylanamaz',
  );
  await _dokun(t, find.byKey(ValueKey('nehir-kontrol-$id')));
  await _dokun(t, onayla);
}

Future<List<CaptureCandidate>> _depo(WidgetTester t, NehirOrtam o) async {
  late List<CaptureCandidate> l;
  await t.runAsync(() async {
    l = await o.depo.confirmedFor(currentCaptureOwnerRef());
  });
  return l;
}

Finder _kartta(String baslik, String metin) => find.descendant(
  of: find.ancestor(
    of: find.textContaining(baslik),
    matching: find.byType(NehirSatirKarti),
  ),
  matching: find.text(metin),
);

TextButton _dugme(WidgetTester t, Finder f) => t.widget<TextButton>(
  find.descendant(of: f, matching: find.byType(TextButton)),
);

/// Tarih seçicide [hedef] gününü seçip Tamam der. Hedef önceki aydaysa
/// (ayın 1'inde "dün") önce önceki aya geçilir.
Future<void> _tarihSec(WidgetTester t, DateTime hedef) async {
  if (hedef.month != nehirBugun().month) {
    final tip = MaterialLocalizations.of(
      t.element(find.byType(DatePickerDialog)),
    ).previousMonthTooltip;
    await t.tap(find.byTooltip(tip));
    await t.pumpAndSettle();
  }
  await t.tap(find.text('${hedef.day}').last);
  await t.pump();
  await t.tap(find.text('Tamam'));
  await t.pumpAndSettle();
}

/// Bugünden her zaman FARKLI ve gelecek OLMAYAN gün: dün (ay sınırında
/// DateTime önceki aya taşır).
DateTime _baskaGun() => _gun(-1);

void main() {
  group('(a) kayıt yolculuğu: yaz → onay kartı → onay → depoya yazıldı', () {
    testWidgets('ekranda TEK metin alanı ve TEK kayıt yolu (eski çubuk yok)', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      // Anlat/Sor + Gün sonu günlük alanı (eski çubuk yok).
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byKey(const ValueKey('nehir-girdi')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-anlat-alan')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-serit-baslik')), findsNothing);
      await _yaz(t, 'bugün markete 450 TL');
      expect(find.byType(TextField), findsNWidgets(2));
      expect(await _depo(t, o), isEmpty, reason: 'onaysız yazım yok');
    });

    testWidgets('"bugün markete 450 TL": kart alanları, onay, yüzey ve satır', (
      t,
    ) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await _yaz(t, 'bugün markete 450 TL');

      expect(find.text(_b.pendingTitle(1)), findsOneWidget);
      expect(find.text(_b.kindLabel(CandidateKind.expense)), findsOneWidget);
      expect(find.textContaining('450'), findsWidgets);
      expect(
        t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
        contains(_s.dateTitle(_gun(0))),
      );
      expect(find.text(_b.detectedBadge), findsOneWidget);
      // Onaysız kalıcı yazım YOK.
      expect(await _depo(t, o), isEmpty);
      expect(y.cagrilar, isEmpty);

      await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));

      final kayitlar = await _depo(t, o);
      expect(kayitlar, hasLength(1));
      expect(kayitlar.single.kind, CandidateKind.expense);
      expect(kayitlar.single.amount, 450);
      expect(kayitlar.single.dateKey, gunAnahtari(_gun(0)));
      expect(kayitlar.single.canPersist, isTrue);
      expect(y.cagrilar, ['expense']);
      expect(y.tutarlar.single, 450);
      expect(y.gunler.single, _gun(0));
      // Şerit kalktı, satır nehirde Gerçekleşen.
      expect(find.byKey(const ValueKey('nehir-serit-baslik')), findsNothing);
      expect(_kartta('markete', 'Gerçekleşen'), findsOneWidget);
    });

    testWidgets(
      '"yarın 14:00 toplantı": tarih AÇIK, onayla → yarının satırı Planlanan',
      (t) async {
        final o = bellekOrtami();
        final y = KayitliYuzey();
        await pumpNehir(t, o, gercekDepo: true, yuzey: y);
        await _yaz(t, 'yarın 14:00 toplantı');

        // Soru yanıtı açılmadı; kart açıldı.
        expect(find.byKey(const ValueKey('nehir-yanit')), findsNothing);
        expect(
          find.text(_b.kindLabel(CandidateKind.appointment)),
          findsOneWidget,
        );
        expect(
          t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
          _s.dateTitle(_gun(1)),
        );
        expect(find.text(_b.timeNote), findsOneWidget);

        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));

        final kayitlar = await _depo(t, o);
        expect(kayitlar.single.kind, CandidateKind.appointment);
        expect(kayitlar.single.dateKey, gunAnahtari(_gun(1)));
        expect(y.cagrilar, isEmpty, reason: 'belge türü ölçüm yüzeyine gitmez');

        // Bugünde görünmez; yarında Planlanan.
        expect(find.textContaining('toplantı'), findsNothing);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(1));
        await t.pumpAndSettle();
        expect(_kartta('toplantı', 'Planlanan'), findsOneWidget);
      },
    );

    testWidgets('Vazgeç: kart kalkar, depoya ve yüzeye HİÇ yazılmaz', (
      t,
    ) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await _yaz(t, 'bugün markete 450 TL');
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);

      await _dokun(t, find.byKey(const ValueKey('nehir-vazgec-1')));

      expect(find.byKey(const ValueKey('nehir-onay-1')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-serit-baslik')), findsNothing);
      expect(await _depo(t, o), isEmpty);
      expect(y.cagrilar, isEmpty);
      expect(find.byType(NehirSatirKarti), findsNothing);
    });

    testWidgets(
      'Düzelt: tutar ve tarih düzeltilir; yazım düzeltilmiş değerle',
      (t) async {
        final o = bellekOrtami();
        final y = KayitliYuzey();
        await pumpNehir(t, o, gercekDepo: true, yuzey: y);
        await _yaz(t, 'bugün markete 450 TL');
        final hedef = _baskaGun();

        await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-1')));
        await t.enterText(
          find.byKey(const ValueKey('nehir-duzelt-tutar')),
          '500',
        );
        await t.tap(find.byKey(const ValueKey('nehir-duzelt-tarih')));
        await t.pumpAndSettle();
        await _tarihSec(t, hedef);
        await t.tap(find.byKey(const ValueKey('nehir-duzelt-kaydet')));
        await t.pumpAndSettle();

        expect(
          t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
          _s.dateTitle(hedef),
        );
        expect(find.textContaining('500'), findsWidgets);
        expect(await _depo(t, o), isEmpty, reason: 'düzeltme yazım değildir');

        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        final k = (await _depo(t, o)).single;
        expect(k.amount, 500);
        expect(k.dateKey, gunAnahtari(hedef));
        expect(
          k.provenance.editHistory.map((e) => e.field),
          containsAll(['amount', 'date']),
          reason: 'düzeltme izi (EditRecord) saklanır',
        );
        expect(y.tutarlar.single, 500);
        expect(y.gunler.single, hedef);
      },
    );

    testWidgets(
      'belge tarihi yoksa sorulur: Onayla pasif, tarih seçilince açılır',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o, gercekDepo: true);
        await _yaz(t, 'internet faturası 312 TL');

        expect(find.text(_b.dateMissing), findsOneWidget);
        expect(
          _dugme(t, find.byKey(const ValueKey('nehir-onayla-1'))).onPressed,
          isNull,
        );
        expect(await _depo(t, o), isEmpty);

        final hedef = _baskaGun();
        await _dokun(t, find.byKey(const ValueKey('nehir-duzelt-1')));
        await t.tap(find.byKey(const ValueKey('nehir-duzelt-tarih')));
        await t.pumpAndSettle();
        await _tarihSec(t, hedef);
        await t.tap(find.byKey(const ValueKey('nehir-duzelt-kaydet')));
        await t.pumpAndSettle();

        // Düşük güvenli ise önce "kontrol ettim" gerekir.
        final kontrol = find.byKey(const ValueKey('nehir-kontrol-1'));
        if (kontrol.evaluate().isNotEmpty) {
          expect(
            _dugme(t, find.byKey(const ValueKey('nehir-onayla-1'))).onPressed,
            isNotNull,
            reason: 'tarih düzeltmesi açık beyandır (editHistory dolu)',
          );
        }
        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        final k = (await _depo(t, o)).single;
        expect(k.kind, CandidateKind.bill);
        expect(k.dateKey, gunAnahtari(hedef));
      },
    );
  });

  group('(b) soru: yalnız hafızadan, kayıt AÇILMAZ', () {
    testWidgets('fatura sorusu: kaynaklı yanıt; yeni kayıt ve taslak yok', (
      t,
    ) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await t.runAsync(() async {
        await o.depo.write(
          onayliAday(
            CandidateKind.bill,
            'internet faturası',
            _gun(3),
            amount: 312,
            unit: 'tl',
            source: CaptureSource.photoOcr,
          ),
          ownerRef: currentCaptureOwnerRef(),
        );
      });

      await _yaz(t, 'önümüzdeki 14 günde faturalarım?');

      expect(find.byKey(const ValueKey('nehir-yanit')), findsOneWidget);
      expect(find.textContaining('1 fatura kaydı'), findsOneWidget);
      expect(
        find.textContaining('internet faturası · ${_s.dateTitle(_gun(3))}'),
        findsOneWidget,
      );
      expect(find.textContaining('Kaynak: ${_s.sourcePhoto}'), findsWidgets);
      expect(find.text(_b.noWriteNote), findsOneWidget);
      // Kayıt oluşturma akışı açılmadı, hiçbir şey yazılmadı.
      expect(find.byKey(const ValueKey('nehir-serit-baslik')), findsNothing);
      expect(kapsayici(t).read(nehirBekleyenProvider), isEmpty);
      expect(await _depo(t, o), hasLength(1));
      expect(y.cagrilar, isEmpty);
    });

    testWidgets('kayıt yokken dürüst "bilmiyorum"', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'garantisi yaklaşan cihazım var mı');
      expect(find.textContaining('bilmiyorum'), findsOneWidget);
      expect(await _depo(t, o), isEmpty);
    });

    testWidgets(
      'desteklenmeyen (harcama) soru: yerel hafıza sınırı, yazma yok',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o, gercekDepo: true);
        await _yaz(t, 'bu ay ne kadar harcadım?');
        expect(
          find.textContaining('Buna henüz kayıtlarından cevap veremiyorum'),
          findsOneWidget,
        );
        expect(await _depo(t, o), isEmpty);
        expect(kapsayici(t).read(nehirBekleyenProvider), isEmpty);
      },
    );

    testWidgets('kapsam dışı soru: dürüst mesaj, bulut yok, yazma yok', (
      t,
    ) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await _yaz(t, 'hava nasıl olacak?');
      expect(
        t.widget<Text>(find.byKey(const ValueKey('nehir-yanit-mesaj'))).data,
        _b.outOfScope,
      );
      expect(_b.outOfScope, contains('yerel kayıtlarından yanıtlayamıyorum'));
      expect(kapsayici(t).read(nehirBekleyenProvider), isEmpty);
      expect(await _depo(t, o), isEmpty);
      expect(y.cagrilar, isEmpty);
    });

    testWidgets('anlaşılmayan metin: kart/kayıt yok, yönlendirici mesaj', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'asdfgh');
      expect(find.text(_b.notUnderstood), findsOneWidget);
      expect(kapsayici(t).read(nehirBekleyenProvider), isEmpty);
      expect(await _depo(t, o), isEmpty);
    });
  });

  group('(c) seçili gün ≠ bugün: kart tarihi ve yazım günü', () {
    testWidgets(
      'ölçüm/finans SEÇİLİ güne yazılır (bugüne değil); todayDateProvider değişmez',
      (t) async {
        final o = bellekOrtami();
        final y = KayitliYuzey();
        await pumpNehir(t, o, gercekDepo: true, yuzey: y);
        final c = kapsayici(t);
        final todayOnce = c.read(todayDateProvider);
        var todayDegisim = 0;
        c.listen(todayDateProvider, (_, _) => todayDegisim++);
        c.read(nehirSeciliGunProvider.notifier).sec(_gun(-3));
        await t.pumpAndSettle();

        await _yaz(t, 'bugün markete 450 TL');

        // Kart tarihi AÇIK; tek "kaydedilecek" notu (çift not yok); bugüne yazma yok.
        expect(
          t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
          contains(_s.dateTitle(_gun(-3))),
        );
        expect(
          t
              .widget<Text>(
                find.byKey(const ValueKey('nehir-onay-kayitgunu-1')),
              )
              .data,
          _b.willBeSavedOn(_s.dateTitle(_gun(-3))),
        );
        expect(
          find.byKey(const ValueKey('nehir-onay-gunnotu-1')),
          findsNothing,
        );

        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));

        expect(y.gunler, [_gun(-3)]);
        expect(y.gunler, isNot(contains(_gun(0))));
        final k = (await _depo(t, o)).single;
        expect(k.dateKey, gunAnahtari(_gun(-3)));
        // Satır seçili (geçmiş) günde; bugünde yok.
        expect(_kartta('markete', 'Gerçekleşen'), findsOneWidget);
        c.read(nehirSeciliGunProvider.notifier).sec(_gun(0));
        await t.pumpAndSettle();
        expect(find.textContaining('markete'), findsNothing);
        expect(c.read(todayDateProvider), todayOnce);
        expect(todayDegisim, 0);
      },
    );

    testWidgets(
      'açık tarihli belge seçili günle ezilmez; tek kayıt-günü notu çıkar',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o, gercekDepo: true);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-3));
        await t.pumpAndSettle();

        await _yaz(t, 'yarın 14:00 toplantı');
        expect(
          t.widget<Text>(find.byKey(const ValueKey('nehir-onay-tarih-1'))).data,
          _s.dateTitle(_gun(1)),
        );
        expect(
          t
              .widget<Text>(
                find.byKey(const ValueKey('nehir-onay-kayitgunu-1')),
              )
              .data,
          _b.willBeSavedOn(_s.dateTitle(_gun(1))),
        );
        expect(
          find.byKey(const ValueKey('nehir-onay-gunnotu-1')),
          findsNothing,
        );
        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        expect((await _depo(t, o)).single.dateKey, gunAnahtari(_gun(1)));
      },
    );

    testWidgets('bugün seçiliyken gün notu çıkmaz', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'bugün markete 450 TL');
      expect(find.byKey(const ValueKey('nehir-onay-gunnotu-1')), findsNothing);
      // PO 2026-11-09: bugün seçiliyken "gününe kaydedilecek" uyarısı da yok.
      expect(
        find.byKey(const ValueKey('nehir-onay-kayitgunu-1')),
        findsNothing,
      );
      expect(find.textContaining('gününe kaydedilecek'), findsNothing);
    });

    testWidgets(
      'geçmiş gün seçili: "<tarih> gününe kaydedilecek" uyarısı görünür, '
      'kayıt seçili güne yazılır (gerçek depo)',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o, gercekDepo: true);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-3));
        await t.pumpAndSettle();

        await _yaz(t, 'markete 450 TL');

        expect(
          t
              .widget<Text>(
                find.byKey(const ValueKey('nehir-onay-kayitgunu-1')),
              )
              .data,
          _b.willBeSavedOn(_s.dateTitle(_gun(-3))),
        );
        expect(
          find.byKey(const ValueKey('nehir-onay-gelecek-1')),
          findsNothing,
        );
        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        final k = (await _depo(t, o)).single;
        expect(k.kind, CandidateKind.expense);
        expect(k.dateKey, gunAnahtari(_gun(-3)));
      },
    );

    testWidgets(
      'gelecek gün seçili: gerçekleşen kayıt yazılmaz; onay pasif ve nedenli',
      (t) async {
        final o = bellekOrtami();
        final y = KayitliYuzey();
        await pumpNehir(t, o, gercekDepo: true, yuzey: y);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(3));
        await t.pumpAndSettle();

        await _yaz(t, 'markete 450 TL');

        expect(
          t
              .widget<Text>(find.byKey(const ValueKey('nehir-onay-gelecek-1')))
              .data,
          _b.futureMeasureNote,
        );
        // Çelişen kombinasyon yok: yasak gelecek günde "kaydedilecek" notları yok.
        expect(
          find.byKey(const ValueKey('nehir-onay-kayitgunu-1')),
          findsNothing,
        );
        expect(
          find.byKey(const ValueKey('nehir-onay-gunnotu-1')),
          findsNothing,
        );
        final onayla = find.byKey(const ValueKey('nehir-onayla-1'));
        await t.ensureVisible(onayla);
        await t.pumpAndSettle();
        expect(_dugme(t, onayla).onPressed, isNull);
        await t.tap(onayla, warnIfMissed: false);
        await settleAsync(t);

        expect(await _depo(t, o), isEmpty);
        expect(y.cagrilar, isEmpty);
        // Taslak duruyor (yazılmadı, kaybolmadı).
        expect(kapsayici(t).read(nehirBekleyenProvider), hasLength(1));
      },
    );

    testWidgets(
      'gelecek gün seçili + "bugün market fişi 450 TL": hedef bugünse bugüne yazılır',
      (t) async {
        final o = bellekOrtami();
        final y = KayitliYuzey();
        await pumpNehir(t, o, gercekDepo: true, yuzey: y);
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(3));
        await t.pumpAndSettle();

        await _yaz(t, 'bugün market fişi 450 TL');

        expect(
          find.byKey(const ValueKey('nehir-onay-gelecek-1')),
          findsNothing,
        );
        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        final k = (await _depo(t, o)).single;
        expect(k.dateKey, gunAnahtari(_gun(0)));
        expect(y.gunler, isNot(contains(_gun(3))));
      },
    );

    // L2-053: "yarın ..." bir plandır; yönlendirici onu karttan önce durdurur
    // (eskiden pasif onaylı kart çıkıyordu). Gelecek gün kartı yukarıda.
    testWidgets(
      'bugün seçili + "yarın market fişi 450 TL": plan → kart yok, depo değişmez',
      (t) async {
        final o = bellekOrtami();
        final y = KayitliYuzey();
        await pumpNehir(t, o, gercekDepo: true, yuzey: y);

        await _yaz(t, 'yarın market fişi 450 TL');

        expect(find.byKey(const ValueKey('nehir-onayla-1')), findsNothing);
        expect(find.text(_b.planNotSaved), findsOneWidget);
        expect(await _depo(t, o), isEmpty);
        expect(y.cagrilar, isEmpty);
      },
    );

    testWidgets('gelecek güne PLAN yazılabilir: randevu onaylı, uyarı çıkmaz', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await _yaz(t, 'yarın 14:00 toplantı');
      expect(find.byKey(const ValueKey('nehir-onay-gelecek-1')), findsNothing);
      await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
      expect((await _depo(t, o)).single.dateKey, gunAnahtari(_gun(1)));
    });
  });

  group('(d) Algılandı → Onaylı geçişi', () {
    testWidgets(
      'onay öncesi Algılandı (kesik çizgi+ikon+etiket), onay sonrası Onaylı satır',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o, gercekDepo: true);
        await _yaz(t, 'market fişi 120 TL');

        final kart = find.byKey(const ValueKey('nehir-onay-1'));
        expect(kart, findsOneWidget);
        expect(
          find.descendant(of: kart, matching: find.text(_b.detectedBadge)),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: kart,
            matching: find.byIcon(Icons.front_hand_outlined),
          ),
          findsOneWidget,
        );
        expect(
          t
              .widgetList<CustomPaint>(
                find.descendant(of: kart, matching: find.byType(CustomPaint)),
              )
              .any((p) => p.foregroundPainter != null),
          isTrue,
          reason: 'kesik kenar boyacısı',
        );
        expect(find.text(_b.detectedNotDone), findsOneWidget);
        // Henüz satır/kayıt değil.
        expect(find.byType(NehirSatirKarti), findsNothing);
        expect(await _depo(t, o), isEmpty);

        await _kontrolEdipOnayla(t, 1);

        expect(find.byKey(const ValueKey('nehir-onay-1')), findsNothing);
        expect(await _depo(t, o), hasLength(1));
        expect(_kartta('fiş', 'Onaylı'), findsOneWidget);
        expect(find.text(_b.detectedBadge), findsNothing);
      },
    );

    testWidgets(
      'vazgeçilen taslak kalıcı olarak kaybolur; bekleyen taslak yeni oturumda kalır, kayıt değildir (LIFE-UX-05d)',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o, gercekDepo: true);
        await _yaz(t, 'market fişi 120 TL');
        await _yaz(t, 'bugün markete 450 TL');
        expect(find.text(_b.pendingTitle(2)), findsOneWidget);
        expect(find.text(_b.pendingNote), findsOneWidget);

        await _dokun(t, find.byKey(const ValueKey('nehir-vazgec-1')));
        expect(find.text(_b.pendingTitle(1)), findsOneWidget);
        expect(find.byKey(const ValueKey('nehir-onay-1')), findsNothing);
        expect(find.byKey(const ValueKey('nehir-onay-2')), findsOneWidget);
        expect(await _depo(t, o), isEmpty);

        // Yeni oturum (yeni ProviderScope): vazgeçilen yok; bekleyen taslak
        // kalır (ADR-D02) ama kayıt değildir: onaylı depo hâlâ boş.
        await pumpNehir(t, o, gercekDepo: true);
        await t.pumpAndSettle();
        expect(find.text(_b.pendingTitle(1)), findsOneWidget);
        expect(find.textContaining('450'), findsWidgets);
        expect(find.textContaining('120'), findsNothing);
        expect(await _depo(t, o), isEmpty);
      },
    );

    testWidgets('olası ikiz: yazılmaz, "Yine de ekle" ile yazılır', (t) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, gercekDepo: true, yuzey: y);
      await _yaz(t, 'market fişi 120 TL');
      await _kontrolEdipOnayla(t, 1);
      expect(await _depo(t, o), hasLength(1));
      await t.pump(
        const Duration(seconds: 6),
      ); // snackbar gönder düğmesini örtmesin
      await t.pumpAndSettle();

      await _yaz(t, 'market fişi 120 TL');
      await _kontrolEdipOnayla(t, 2);
      expect(find.byKey(const ValueKey('nehir-ikiz-2')), findsOneWidget);
      expect(await _depo(t, o), hasLength(1), reason: 'ikiz yazılmadı');

      await _dokun(t, find.byKey(const ValueKey('nehir-ikiz-ekle-2')));
      expect(await _depo(t, o), hasLength(2));
      expect(find.byKey(const ValueKey('nehir-onay-2')), findsNothing);
    });
  });

  group('(e) Alanlar derin katman', () {
    testWidgets('5 alan + Keşfet mevcut rotalara gider; geri nehre döner', (
      t,
    ) async {
      final o = bellekOrtami();
      final router = await pumpNehir(t, o);
      const hedefler = <String, String>{
        'finance': '/finance',
        'health': '/health',
        'education': '/education',
        'life': '/life-dashboard',
        'assets': '/assets',
        'discover': '/home',
      };
      await t.tap(find.byKey(const ValueKey('nehir-alanlar')));
      await t.pumpAndSettle();
      for (final k in hedefler.keys) {
        expect(
          find.byKey(ValueKey('nehir-alan-$k')),
          findsOneWidget,
          reason: k,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nehir-alan-finance')),
          matching: find.text(_b.areaFinance),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nehir-alan-education')),
          matching: find.text(_b.areaEducation),
        ),
        findsOneWidget,
      );
      await t.tapAt(const Offset(10, 10)); // sheet'i kapat
      await t.pumpAndSettle();

      for (final e in hedefler.entries) {
        await t.tap(find.byKey(const ValueKey('nehir-alanlar')));
        await t.pumpAndSettle();
        await t.tap(find.byKey(ValueKey('nehir-alan-${e.key}')));
        await t.pumpAndSettle();
        expect(find.text('HEDEF:${e.value}'), findsOneWidget, reason: e.key);
        router.pop();
        await t.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('nehir-girdi')),
          findsOneWidget,
          reason: '${e.key}: geri → nehir',
        );
      }
    });
  });

  group('(f) kayıt ayrıntısı ve düzeltme sınırı', () {
    testWidgets(
      'onaylı satıra dokununca kaynak, ham metin, güven görünür; Düzelt pasif ve nedenli',
      (t) async {
        final o = bellekOrtami();
        final dun = _gun(-1);
        await pumpNehir(
          t,
          o,
          adaylar: [
            onayliAday(
              CandidateKind.appointment,
              'Kontrol randevusu',
              dun,
              source: CaptureSource.parsedAi,
            ),
          ],
        );
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(dun);
        await t.pumpAndSettle();
        expect(_kartta('Kontrol randevusu', 'Onaylı'), findsOneWidget);

        await _dokun(t, find.text('Kontrol randevusu'));

        final sayfa = find.byKey(const ValueKey('nehir-ayrinti'));
        expect(sayfa, findsOneWidget);
        String yazi(String key) =>
            t.widget<Text>(find.byKey(ValueKey(key))).textSpan!.toPlainText();
        expect(yazi('nehir-ayrinti-kaynak'), contains(_s.sourceAi));
        expect(yazi('nehir-ayrinti-ham'), contains('Kontrol randevusu'));
        expect(
          find.descendant(
            of: sayfa,
            matching: find.textContaining(_s.dateTitle(dun)),
          ),
          findsWidgets,
        );
        expect(find.textContaining('%100'), findsOneWidget);
        // LIFE-UX-05c: onaylı BELGE kaydında Düzelt açık (yazım yolu var).
        expect(
          t
              .widget<TextButton>(
                find.byKey(const ValueKey('nehir-ayrinti-duzelt')),
              )
              .onPressed,
          isNotNull,
        );
        expect(find.byKey(const ValueKey('nehir-ayrinti-sinir')), findsNothing);
      },
    );

    testWidgets('onaylı finans kaydında Düzelt pasif ve nedeni yazılı', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        adaylar: [
          onayliAday(
            CandidateKind.expense,
            'market harcaması',
            _gun(0),
            amount: 450,
          ),
        ],
      );
      await _dokun(t, find.text('market harcaması'));
      expect(
        t
            .widget<TextButton>(
              find.byKey(const ValueKey('nehir-ayrinti-duzelt')),
            )
            .onPressed,
        isNull,
      );
      expect(
        t.widget<Text>(find.byKey(const ValueKey('nehir-ayrinti-sinir'))).data,
        contains('başka ekranlara da yazıldığı'),
      );
    });

    testWidgets('rutin satırı ayrıntı açmaz (yalnız aday satırları)', (
      t,
    ) async {
      final o = bellekOrtami();
      await t.runAsync(
        () => o.repo.createCustom(
          name: 'Meditasyon',
          moduleType: 'health',
          frequency: 'Her gün',
        ),
      );
      await pumpNehir(t, o);
      await t.tap(find.text('Meditasyon'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('nehir-ayrinti')), findsNothing);
    });
  });

  group(
    '(g) erişilebilirlik: Camı azalt, yüksek kontrast, metin ölçeği 1.5',
    () {
      Future<void> kalabalik(WidgetTester t, {required bool solid}) async {
        t.view.physicalSize = const Size(360, 740);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final o = bellekOrtami();
        await t.runAsync(
          () => o.repo.createCustom(
            name: 'Meditasyon',
            moduleType: 'health',
            frequency: 'Her gün',
          ),
        );
        await pumpNehir(
          t,
          o,
          gercekDepo: true,
          solid: solid,
          yuksekKontrast: solid,
          metinOlcegi: 1.5,
          boyut: const Size(360, 740),
        );
        await _yaz(t, 'yarın 14:00 toplantı');
        await _yaz(t, 'önümüzdeki 14 günde faturalarım?');
      }

      for (final solid in [false, true]) {
        testWidgets('metin ölçeği 1.5, 360 dp: taşma yok '
            '(${solid ? 'düz yüzey + yüksek kontrast' : 'cam'})', (t) async {
          await kalabalik(t, solid: solid);
          expect(t.takeException(), isNull, reason: 'RenderFlex taşması yok');
          expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);
          expect(find.byKey(const ValueKey('nehir-yanit')), findsOneWidget);
          for (final k in ['onayla', 'duzelt', 'vazgec']) {
            final f = find.byKey(ValueKey('nehir-$k-1'));
            await t.ensureVisible(f);
            await t.pumpAndSettle();
            expect(t.getSize(f).height, greaterThanOrEqualTo(44), reason: k);
            expect(t.takeException(), isNull);
          }
          // Blur bütçesi ≤3; düz yüzeyde hepsi kapalı.
          final filtreler = t
              .widgetList<BackdropFilter>(find.byType(BackdropFilter))
              .toList();
          expect(filtreler.length, lessThanOrEqualTo(3));
          expect(filtreler.every((f) => f.enabled), isNot(solid));
          // At large text the header scrolls away with the list (L2-194);
          // drag back to the top before the zoom buttons are measured.
          final ic = find.byType(NestedScrollView);
          if (ic.evaluate().isNotEmpty) {
            await t.drag(ic, const Offset(0, 3000));
            await t.pumpAndSettle();
          }
          for (final z in NehirZoom.values) {
            expect(
              t.getSize(find.byKey(ValueKey('nehir-zoom-${z.name}'))).height,
              greaterThanOrEqualTo(44),
            );
          }
        });
      }

      testWidgets('düz yüzeyde Algılandı kartı opak + kesik kenar + etiket', (
        t,
      ) async {
        await kalabalik(t, solid: true);
        final kart = find.byKey(const ValueKey('nehir-onay-1'));
        expect(
          find.descendant(of: kart, matching: find.text(_b.detectedBadge)),
          findsOneWidget,
        );
        final kutu = t.widget<DecoratedBox>(
          find.descendant(of: kart, matching: find.byType(DecoratedBox)).first,
        );
        expect((kutu.decoration as BoxDecoration).color!.a, 1);
        expect(
          t
              .widgetList<CustomPaint>(
                find.descendant(of: kart, matching: find.byType(CustomPaint)),
              )
              .any((p) => p.foregroundPainter != null),
          isTrue,
        );
      });
    },
  );

  group('Bulgu: para birimi uyuşmazlığı kartı (profil USD, metin TL)', () {
    Future<NehirOrtam> hazirla(WidgetTester t, double olcek) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        gercekDepo: true,
        paraBirimi: 'USD',
        metinOlcegi: olcek,
        boyut: const Size(360, 740),
      );
      await _yaz(t, 'bugün market fişi 450 tl');
      return o;
    }

    testWidgets(
      'tutar "450 TL" biçimli; hata iki birimi açık yazar, yazım yok',
      (t) async {
        final o = await hazirla(t, 1);
        expect(find.text('450 TL'), findsOneWidget);
        await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
        await settleAsync(t);
        expect(
          find.text(_b.currencyMismatchDetail('TRY', 'USD')),
          findsOneWidget,
        );
        expect(await _depo(t, o), isEmpty, reason: 'koruma gevşemedi');
      },
    );

    testWidgets('profil TRY + "50 dolar market": mesaj USD/TRY, yazım yok', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        gercekDepo: true,
        paraBirimi: 'TRY',
        boyut: const Size(360, 740),
      );
      await _yaz(t, 'bugün market fişi 50 dolar');
      await _dokun(t, find.byKey(const ValueKey('nehir-onayla-1')));
      await settleAsync(t);
      expect(
        find.text(_b.currencyMismatchDetail('USD', 'TRY')),
        findsOneWidget,
      );
      expect(await _depo(t, o), isEmpty);
    });

    for (final olcek in [1.0, 1.5]) {
      testWidgets('hata satırı sonrası kart kesilmez, düğmeler görünür '
          '(ölçek $olcek)', (t) async {
        await hazirla(t, olcek);
        final kontrol = find.byKey(const ValueKey('nehir-kontrol-1'));
        if (kontrol.evaluate().isNotEmpty) {
          await t.ensureVisible(kontrol);
          await t.pumpAndSettle();
          await t.tap(kontrol);
          await t.pump();
        }
        final onayla = find.byKey(const ValueKey('nehir-onayla-1'));
        await t.ensureVisible(onayla);
        await t.pumpAndSettle();
        await t.tap(onayla);
        await settleAsync(t);
        expect(
          find.byKey(const ValueKey('nehir-onay-mesaj-1')),
          findsOneWidget,
        );
        // Elle kaydırmadan: Onayla/Düzelt/Vazgeç üst katman görünür alanında.
        final katman = t.getRect(
          find.descendant(
            of: find.byType(NehirUstKatman),
            matching: find.byType(SingleChildScrollView),
          ),
        );
        for (final k in ['onayla', 'duzelt', 'vazgec']) {
          final f = find.byKey(ValueKey('nehir-$k-1'));
          expect(
            t.getRect(f).bottom,
            lessThanOrEqualTo(katman.bottom + .5),
            reason: '$k kesik kaldı',
          );
          await t.ensureVisible(f);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: 'taşma yok');
        }
      });
    }
  });
}
