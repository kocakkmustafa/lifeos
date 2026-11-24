// LIFE-UX-05a2: saat üreticisi (sağlık günlüğü kayıt anı), salt-okunur gün
// özeti (seçili gün ≠ bugün dahil), Hızlı kayıt'ta su +250/+500.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart'
    show todayDateProvider;
import 'package:lifeos/l10n/app_localizations.dart';

import 'nehir_test_harness.dart';

final _c = NehirC(lookupAppLocalizations(const Locale('tr')));

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

class _SahteGunluk extends JournalProvider {
  _SahteGunluk();
}

DailyEntry _su(
  DateTime gun,
  double ml, {
  String source = 'manual',
  int saat = 0,
}) => DailyEntry(
  date: gun,
  trackerType: TrackerTypes.hydrationMl,
  value: ml,
  unit: 'ml',
  source: source,
  createdAt: DateTime(gun.year, gun.month, gun.day, saat, 0),
);

final _ek = [
  journalProvider.overrideWith((ref) => _SahteGunluk()),
  aiAvailableProvider.overrideWith((ref) async => false),
];

void main() {
  group('saat üreticisi (saf)', () {
    List<NehirSatir> uret(List<DailyEntry> k) =>
        nehirSaatliSatirlar(k, suBasligi: (ml) => 'Su $ml');

    test('elle giriş + createdAt günü == date: saatli, Gerçekleşen', () {
      final r = uret([
        _su(_gun(0), 250, saat: 9),
        DailyEntry(date: _gun(0), trackerType: TrackerTypes.dietKcal, value: 3),
      ]);
      expect(r.length, 1, reason: 'yalnız su satırı üretilir');
      expect(r.single.saatDk, 9 * 60);
      expect(r.single.durum, NehirDurum.gerceklesen);
    });

    test('geriye dönük giriş (date=dün, createdAt=bugün 14:05): saatsiz', () {
      final e = DailyEntry(
        date: _gun(-1),
        trackerType: TrackerTypes.hydrationMl,
        value: 300,
        source: 'manual',
        createdAt: DateTime(_gun(0).year, _gun(0).month, _gun(0).day, 14, 5),
      );
      final r = uret([e]).single;
      expect(r.saatDk, isNull, reason: 'saat uydurulmaz (§6)');
      expect(r.durum, NehirDurum.gerceklesen);
    });

    test('cihaz kaynaklı: saatsiz, Cihazdan etiketi korunur', () {
      final r = uret([_su(_gun(0), 500, source: 'device', saat: 14)]).single;
      expect(r.saatDk, isNull, reason: 'createdAt senkron anıdır');
      expect(r.durum, NehirDurum.cihazdan);
    });

    test('ai_estimated: Gerçekleşen DEĞİL, saatsiz', () {
      final r = uret([
        _su(_gun(0), 200, source: 'ai_estimated', saat: 10),
      ]).single;
      expect(r.durum, isNot(NehirDurum.gerceklesen));
      expect(r.durum, NehirDurum.algilandi);
      expect(r.saatDk, isNull);
    });
  });

  group('ekranda saatli satır', () {
    testWidgets('bugünkü su kaydı Geçmiş grubunda saatiyle görünür', (t) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        saglik: SahteSaglikDeposu(baslangic: [_su(_gun(0), 250)]),
        ekOverride: _ek,
      );
      expect(find.byKey(const ValueKey('nehir-eksen-gecmis')), findsOneWidget);
      expect(find.text('00:00'), findsOneWidget);
      expect(find.text(_c.summaryWater(250)), findsWidgets);
    });

    testWidgets('dünün nehrinde geriye dönük girilmiş su saatsiz (Gün içi)', (
      t,
    ) async {
      final o = bellekOrtami();
      final bugun = _gun(0);
      final geri = DailyEntry(
        date: _gun(-1),
        trackerType: TrackerTypes.hydrationMl,
        value: 300,
        source: 'manual',
        createdAt: DateTime(bugun.year, bugun.month, bugun.day, 14, 5),
      );
      await pumpNehir(
        t,
        o,
        saglik: SahteSaglikDeposu(baslangic: [geri]),
        ekOverride: _ek,
      );
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
      await t.pumpAndSettle();
      expect(find.text('14:05'), findsNothing);
      expect(find.byKey(const ValueKey('nehir-eksen-gecmis')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-eksen-gunici')), findsOneWidget);
    });

    testWidgets('sağlık kutusu kapalıysa çökmez, saatli satır yok', (t) async {
      final o = bellekOrtami();
      await pumpNehir(
        t,
        o,
        saglik: SahteSaglikDeposu(hazir: false),
        ekOverride: _ek,
      );
      expect(find.byKey(const ValueKey('nehir-eksen-gecmis')), findsNothing);
      expect(find.byKey(const ValueKey('nehir-ozet')), findsOneWidget);
    });
  });

  group('gün özeti (salt-okunur)', () {
    testWidgets('dünkü özet DÜNÜN sayılarını verir; bugünün verisi karışmaz', (
      t,
    ) async {
      final o = bellekOrtami();
      await t.runAsync(() async {
        final id = await o.repo.createCustom(
          name: 'Su içme',
          moduleType: 'health',
          frequency: 'Her gün',
        );
        await o.repo.markCompleted(id, _gun(-1));
      });
      final saglik = SahteSaglikDeposu(
        baslangic: [_su(_gun(-1), 750), _su(_gun(0), 250)],
      );
      await pumpNehir(
        t,
        o,
        saglik: saglik,
        adaylar: [
          onayliAday(CandidateKind.appointment, 'Kontrol', _gun(-1)),
          onayliAday(CandidateKind.appointment, 'Bugünkü', _gun(0)),
        ],
        ekOverride: _ek,
      );
      final k = kapsayici(t);
      final bugunKapsayici = k.read(todayDateProvider);
      k.read(nehirSeciliGunProvider.notifier).sec(_gun(-1));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const ValueKey('nehir-ozet')));
      expect(find.text(_c.summaryRoutines(1, 1)), findsOneWidget);
      expect(find.text(_c.summaryRecords(1)), findsOneWidget);
      expect(find.text(_c.summaryWater(750)), findsWidgets);
      expect(find.text(_c.summaryWater(250)), findsNothing);
      // Yazma yok: sağlık günlüğü aynı, todayDateProvider değişmedi.
      expect(saglik.kayitlar.length, 2);
      expect(k.read(todayDateProvider), bugunKapsayici);
    });

    testWidgets('boş gün: "kayıt yok" özeti, sahte sayı yok', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, ekOverride: _ek);
      kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(3));
      await t.pumpAndSettle();
      await t.ensureVisible(find.byKey(const ValueKey('nehir-ozet')));
      expect(find.text(_c.summaryNone), findsOneWidget);
    });
  });

  group('Hızlı kayıt: su +250/+500 (LIFE-UX-05c2: taslak hattı)', () {
    Future<void> hizliAc(WidgetTester t) async {
      await t.tap(find.byKey(const ValueKey('nehir-hizli')));
      await t.pumpAndSettle();
    }

    testWidgets('bugün: çip DOĞRUDAN YAZMAZ; taslak açar, onayla yazar', (
      t,
    ) async {
      final o = bellekOrtami();
      final saglik = SahteSaglikDeposu();
      final y = KayitliYuzey();
      await pumpNehir(
        t,
        o,
        saglik: saglik,
        yuzey: y,
        gercekDepo: true,
        ekOverride: _ek,
      );
      await hizliAc(t);
      await t.tap(find.byKey(const ValueKey('nehir-su-250')));
      await t.pumpAndSettle();
      // Sayfa kapandı; hiçbir şey yazılmadı; taslak şeritte.
      expect(find.byKey(const ValueKey('nehir-su-250')), findsNothing);
      expect(saglik.kayitlar, isEmpty);
      expect(y.cagrilar, isEmpty);
      expect(find.byKey(const ValueKey('nehir-serit-baslik')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);
      expect(await o.depo.confirmedFor('guest'), isEmpty);

      // Tek dokunuşla onay (güven 1.0): yazım mevcut onay yolundan, bugüne.
      final onayla = find.byKey(const ValueKey('nehir-onayla-1'));
      await t.ensureVisible(onayla);
      await t.pumpAndSettle();
      await t.tap(onayla);
      await t.pumpAndSettle();
      expect(y.cagrilar, [TrackerTypes.hydrationMl]);
      expect(y.tutarlar, [250.0]);
      expect(DateUtils.isSameDay(y.gunler.single, DateTime.now()), isTrue);
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsNothing);
    });

    testWidgets('iki dokunuş = iki ayrı taslak; ikisi de yazmaz', (t) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, yuzey: y, gercekDepo: true, ekOverride: _ek);
      for (final ml in ['250', '500']) {
        await hizliAc(t);
        await t.tap(find.byKey(ValueKey('nehir-su-$ml')));
        await t.pumpAndSettle();
      }
      expect(y.cagrilar, isEmpty);
      expect(find.byKey(const ValueKey('nehir-onay-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('nehir-onay-2')), findsOneWidget);
    });

    testWidgets('su taslağı yeni oturumda kalır, kayıt değildir (ADR-D02)', (
      t,
    ) async {
      final o = bellekOrtami();
      final y = KayitliYuzey();
      await pumpNehir(t, o, yuzey: y, gercekDepo: true, ekOverride: _ek);
      await hizliAc(t);
      await t.tap(find.byKey(const ValueKey('nehir-su-500')));
      await t.pumpAndSettle();

      await pumpNehir(t, o, yuzey: y, gercekDepo: true, ekOverride: _ek);
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('nehir-serit-baslik')), findsOneWidget);
      expect(y.cagrilar, isEmpty);
      expect(await o.depo.confirmedFor('guest'), isEmpty);
    });

    for (final fark in [-1, 2]) {
      testWidgets(
        'seçili gün bugün değil ($fark): su pasif, yazma yok, neden yazılı',
        (t) async {
          final o = bellekOrtami();
          final saglik = SahteSaglikDeposu();
          await pumpNehir(t, o, saglik: saglik, ekOverride: _ek);
          kapsayici(t).read(nehirSeciliGunProvider.notifier).sec(_gun(fark));
          await t.pumpAndSettle();
          await t.tap(find.byKey(const ValueKey('nehir-hizli')));
          await t.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('nehir-su-bugun-notu')),
            findsOneWidget,
          );
          await t.tap(find.byKey(const ValueKey('nehir-su-250')));
          await t.pump();
          expect(saglik.kayitlar, isEmpty);
          // Taslak da açılmaz (pasif çip).
          expect(
            find.byKey(const ValueKey('nehir-serit-baslik')),
            findsNothing,
          );
        },
      );
    }
  });
}
