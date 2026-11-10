// LIFE-UX-04 (b)(c)(d)(e)(g): Gün Nehri ekranı — bellek içi Drift + sahte aday
// deposu; ağ yok.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

import 'nehir_test_harness.dart';

const _tr = NehirStrings.tr;

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

/// Başlığı [baslik] olan satır kartının içinde [metin] var mı.
Finder _kartta(String baslik, String metin) => find.descendant(
  of: find.ancestor(
    of: find.text(baslik),
    matching: find.byType(NehirSatirKarti),
  ),
  matching: find.text(metin),
);

class _Veri {
  _Veri(this.meditasyon, this.su);
  final String meditasyon;
  final String su;
}

/// Meditasyon: bugün tamamlanmamış. Su: bugün ve dün tamamlanmış.
Future<_Veri> _rutinler(WidgetTester t, NehirOrtam o) async {
  late _Veri v;
  await t.runAsync(() async {
    final med = await o.repo.createCustom(
      name: 'Meditasyon',
      moduleType: 'health',
      frequency: 'Her gün',
    );
    final su = await o.repo.createCustom(
      name: 'Su içme',
      moduleType: 'health',
      frequency: 'Her gün',
    );
    await o.repo.markCompleted(su, _gun(0));
    await o.repo.markCompleted(su, _gun(-1));
    v = _Veri(med, su);
  });
  return v;
}

List<CaptureCandidate> _adaylar() => [
  onayliAday(
    CandidateKind.expense,
    'Kahve 45 TL',
    _gun(0),
    amount: 45,
    unit: 'TL',
  ),
  onayliAday(
    CandidateKind.appointment,
    'Diş randevusu',
    _gun(0),
    source: CaptureSource.parsedAi,
  ),
  onayliAday(CandidateKind.appointment, 'Kontrol randevusu', _gun(-1)),
];

void main() {
  group('(b) gün görünümü', () {
    testWidgets(
      'bugünün rutinleri ve onaylı adayları, durum + kaynak etiketiyle',
      (t) async {
        final o = bellekOrtami();
        await _rutinler(t, o);
        await pumpNehir(t, o, adaylar: _adaylar());

        expect(find.text(_tr.dateTitle(_gun(0))), findsOneWidget);
        expect(find.text(_tr.groupUntimed), findsOneWidget);
        // Rutinler
        expect(_kartta('Meditasyon', 'Planlanan'), findsOneWidget);
        expect(_kartta('Su içme', 'Gerçekleşen'), findsOneWidget);
        // Adaylar (§6): ölçüm/finans Gerçekleşen; bugünkü randevu Planlanan
        expect(_kartta('Kahve 45 TL', 'Gerçekleşen'), findsOneWidget);
        expect(_kartta('Diş randevusu', 'Planlanan'), findsOneWidget);
        // Kaynak etiketi görünür
        expect(
          find.descendant(
            of: find.ancestor(
              of: find.text('Diş randevusu'),
              matching: find.byType(NehirSatirKarti),
            ),
            matching: find.textContaining('Metinden ayrıştırıldı'),
          ),
          findsOneWidget,
        );
        // Başka günün adayı bugün görünmez; uydurma satır yok
        expect(find.text('Kontrol randevusu'), findsNothing);
        expect(find.byType(NehirSatirKarti), findsNWidgets(4));
        expect(find.byKey(const ValueKey('nehir-bos-gun')), findsNothing);
      },
    );

    testWidgets(
      'dünün günü: dünkü tamamlama Gerçekleşen, dünkü randevu Onaylı',
      (t) async {
        final o = bellekOrtami();
        await _rutinler(t, o);
        await pumpNehir(t, o, adaylar: _adaylar());
        kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
        await t.pumpAndSettle();

        expect(_kartta('Su içme', 'Gerçekleşen'), findsOneWidget);
        expect(_kartta('Meditasyon', 'Planlanan'), findsOneWidget);
        expect(_kartta('Kontrol randevusu', 'Onaylı'), findsOneWidget);
        expect(_kartta('Kontrol randevusu', 'Gerçekleşen'), findsNothing);
        expect(find.text('Kahve 45 TL'), findsNothing);
        expect(find.byKey(const ValueKey('nehir-gun-bilgi')), findsOneWidget);
        expect(find.text(_tr.pastInfo), findsOneWidget);
      },
    );

    testWidgets('veri yok: boş durum metni, satır uydurulmaz', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      expect(find.byKey(const ValueKey('nehir-bos-gun')), findsOneWidget);
      expect(find.text('Bugün için plan yok.'), findsOneWidget);
      expect(find.byType(NehirSatirKarti), findsNothing);
    });

    testWidgets(
      'alt çubuk: Bugün seçili, Keşfet/İçgörü/Ben mevcut rotalara gider',
      (t) async {
        final o = bellekOrtami();
        await pumpNehir(t, o);
        final h = t.ensureSemantics();
        for (final ad in [
          _tr.tabToday,
          _tr.tabDiscover,
          _tr.tabInsights,
          _tr.tabMe,
        ]) {
          expect(find.bySemanticsLabel(ad), findsWidgets, reason: ad);
        }
        h.dispose();
        for (final e in {
          'home': 'HEDEF:/home',
          'insights': 'ICGORU-HEDEF',
          'me': 'BEN-HEDEF',
        }.entries) {
          await pumpNehir(t, o);
          await t.tap(find.byKey(ValueKey('nehir-sekme-${e.key}')));
          await t.pumpAndSettle();
          expect(find.text(e.value), findsOneWidget, reason: e.key);
        }
      },
    );
  });

  group('(c) zoom: gün → hafta → ay → güne iner', () {
    testWidgets('segment, sayılar, güne dokununca gün görünümü', (t) async {
      final o = bellekOrtami();
      await _rutinler(t, o);
      final h = t.ensureSemantics();
      await pumpNehir(t, o, adaylar: _adaylar());
      final c = kapsayici(t);
      expect(c.read(nehirZoomProvider), NehirZoom.gun);

      // Hedef boyut ≥ 44 ve Semantics etiketi
      for (final z in NehirZoom.values) {
        expect(
          t.getSize(find.byKey(ValueKey('nehir-zoom-${z.name}'))).height,
          greaterThanOrEqualTo(44),
        );
      }
      expect(find.bySemanticsLabel('Hafta'), findsOneWidget);

      // Hafta: 7 hücre; bugün = su(1) + 2 aday = 3
      await t.tap(find.byKey(const ValueKey('nehir-zoom-hafta')));
      await t.pumpAndSettle();
      expect(c.read(nehirZoomProvider), NehirZoom.hafta);
      final bas = nehirHaftaBasi(_gun(0));
      for (var i = 0; i < 7; i++) {
        final g = DateTime(bas.year, bas.month, bas.day + i);
        expect(
          find.byKey(ValueKey('nehir-hucre-${gunAnahtari(g)}')),
          findsOneWidget,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(ValueKey('nehir-hucre-${gunAnahtari(_gun(0))}')),
          matching: find.text('● 3'),
        ),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('${_tr.dateTitle(_gun(0))}, 3 kayıt')),
        findsOneWidget,
      );

      // Ay: başlık + gün sayısı kadar hücre
      await t.tap(find.byKey(const ValueKey('nehir-zoom-ay')));
      await t.pumpAndSettle();
      expect(c.read(nehirZoomProvider), NehirZoom.ay);
      expect(find.text(_tr.monthTitle(_gun(0))), findsOneWidget);
      final b = _gun(0);
      final ayGun = DateTime(b.year, b.month + 1, 0).day;
      final ayOnek =
          'nehir-hucre-${b.year}-${b.month.toString().padLeft(2, '0')}';
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith(ayOnek),
        ),
        findsNWidgets(ayGun),
      );

      // Ay'dan bir güne dokun → gün görünümüne iner, o gün seçilir
      final hedef = DateTime(b.year, b.month, b.day == 15 ? 14 : 15);
      final hucre = find.byKey(ValueKey('nehir-hucre-${gunAnahtari(hedef)}'));
      await t.ensureVisible(hucre);
      await t.tap(hucre);
      await t.pumpAndSettle();
      expect(c.read(nehirZoomProvider), NehirZoom.gun);
      expect(c.read(nehirSeciliGunProvider), hedef);
      expect(find.text(_tr.dateTitle(hedef)), findsOneWidget);
      h.dispose();
    });

    testWidgets('hafta görünümünde boş hafta metni', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      await t.tap(find.byKey(const ValueKey('nehir-zoom-hafta')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('nehir-bos-hafta')), findsOneWidget);
    });
  });

  group('(d) tarih atlama', () {
    testWidgets('seçici seçili günü değiştirir; todayDateProvider DEĞİŞMEZ', (
      t,
    ) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      final todayOnce = c.read(todayDateProvider);
      var todayDegisim = 0;
      c.listen(todayDateProvider, (_, _) => todayDegisim++);
      final b = _gun(0);
      final hedefGun = b.day == 15 ? 14 : 15;
      final hedef = DateTime(b.year, b.month, hedefGun);

      await t.tap(find.byKey(const ValueKey('nehir-tarih-ikon')));
      await t.pumpAndSettle();
      await t.tap(find.text('$hedefGun').last);
      await t.pump();
      await t.tap(find.text('Tamam'));
      await t.pumpAndSettle();

      expect(c.read(nehirSeciliGunProvider), hedef);
      expect(find.text(_tr.dateTitle(hedef)), findsOneWidget);
      expect(c.read(todayDateProvider), todayOnce);
      expect(todayDegisim, 0);
    });

    testWidgets('Bugün düğmesi bugüne döner', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o);
      final c = kapsayici(t);
      c.read(nehirSeciliGunProvider.notifier).sec(_gun(30));
      await t.pumpAndSettle();
      expect(find.text(_tr.futureInfo), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('nehir-bugun')));
      await t.pumpAndSettle();
      expect(c.read(nehirSeciliGunProvider), _gun(0));
      expect(find.text(_tr.futureInfo), findsNothing);
    });
  });

  group('(e) rutin Tamamla/Atla', () {
    testWidgets('geçmiş/gelecek günde PASİF ve hiçbir yazma olmaz', (t) async {
      final o = bellekOrtami();
      final v = await _rutinler(t, o);
      await pumpNehir(t, o);
      final c = kapsayici(t);

      for (final fark in [-1, 3]) {
        c.read(nehirSeciliGunProvider.notifier).sec(_gun(fark));
        await t.pumpAndSettle();
        final tamamla = find.byKey(ValueKey('nehir-tamamla-${v.meditasyon}'));
        final atla = find.byKey(ValueKey('nehir-atla-${v.meditasyon}'));
        expect(tamamla, findsOneWidget);
        expect(
          t
              .widget<TextButton>(
                find.descendant(of: tamamla, matching: find.byType(TextButton)),
              )
              .onPressed,
          isNull,
        );
        expect(
          t
              .widget<TextButton>(
                find.descendant(of: atla, matching: find.byType(TextButton)),
              )
              .onPressed,
          isNull,
        );
        await t.tap(tamamla, warnIfMissed: false);
        await t.tap(atla, warnIfMissed: false);
        await settleAsync(t);
      }

      late int logSayisi;
      await t.runAsync(() async {
        logSayisi = (await o.repo.logsForRoutine(v.meditasyon)).length;
      });
      expect(logSayisi, 0, reason: 'seçili gün ≠ bugün iken yazma olmamalı');
    });

    testWidgets('bugün: Tamamla yazar, satır Gerçekleşen olur', (t) async {
      final o = bellekOrtami();
      final v = await _rutinler(t, o);
      await pumpNehir(t, o);
      expect(_kartta('Meditasyon', 'Planlanan'), findsOneWidget);

      final tamamla = find.byKey(ValueKey('nehir-tamamla-${v.meditasyon}'));
      expect(
        t
            .widget<TextButton>(
              find.descendant(of: tamamla, matching: find.byType(TextButton)),
            )
            .onPressed,
        isNotNull,
      );
      await t.tap(tamamla);
      await settleAsync(t);

      late List<dynamic> loglar;
      await t.runAsync(() async {
        loglar = await o.repo.logsForRoutine(v.meditasyon);
      });
      expect(loglar.length, 1);
      expect(loglar.single.completed, isTrue);
      expect(loglar.single.date, gunAnahtari(_gun(0)));
      expect(_kartta('Meditasyon', 'Gerçekleşen'), findsOneWidget);
      expect(_kartta('Meditasyon', 'Planlanan'), findsNothing);
      expect(tamamla, findsNothing);
    });

    testWidgets('bugün: Atla kaydeder, satır Atlandı olur (Planlanan değil)', (
      t,
    ) async {
      final o = bellekOrtami();
      final v = await _rutinler(t, o);
      await pumpNehir(t, o);
      await t.tap(find.byKey(ValueKey('nehir-atla-${v.meditasyon}')));
      await settleAsync(t);
      late List<dynamic> loglar;
      await t.runAsync(() async {
        loglar = await o.repo.logsForRoutine(v.meditasyon);
      });
      expect(loglar.single.skipped, isTrue);
      expect(loglar.single.completed, isFalse);
      expect(_kartta('Meditasyon', 'Atlandı'), findsOneWidget);
    });
  });

  group('(g) Camı azalt', () {
    testWidgets(
      'kapalıyken LifeGlass bulanıklaştırır (üst katman + Anlat/Sor + alt çubuk)',
      (t) async {
        final o = bellekOrtami();
        await _rutinler(t, o);
        await pumpNehir(t, o, adaylar: _adaylar());
        final filtreler = t.widgetList<BackdropFilter>(
          find.byType(BackdropFilter),
        );
        expect(filtreler.length, 3);
        expect(filtreler.every((f) => f.enabled), isTrue);
      },
    );

    testWidgets('açıkken blur kapalı, düz yüzey; bilgi kaybı yok', (t) async {
      final o = bellekOrtami();
      await _rutinler(t, o);
      await pumpNehir(t, o, adaylar: _adaylar(), solid: true);
      final filtreler = t.widgetList<BackdropFilter>(
        find.byType(BackdropFilter),
      );
      expect(filtreler.length, 3, reason: 'alt ağaç yapısı korunur');
      expect(filtreler.every((f) => !f.enabled), isTrue);
      // Düz kipte durum etiketi hâlâ metin
      expect(_kartta('Su içme', 'Gerçekleşen'), findsOneWidget);
      expect(_kartta('Diş randevusu', 'Planlanan'), findsOneWidget);
    });
  });
}
