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
    test(
      'su kaydı kayıt anıyla saatli satır; cihaz → Cihazdan, elle → Gerçekleşen',
      () {
        final satirlar = nehirSaatliSatirlar([
          _su(_gun(0), 250, saat: 9),
          _su(_gun(0), 500, source: 'device', saat: 14),
          DailyEntry(
            date: _gun(0),
            trackerType: TrackerTypes.dietKcal,
            value: 300,
          ),
        ], suBasligi: (ml) => 'Su $ml');
        expect(satirlar.length, 2, reason: 'yalnız su satırı üretilir');
        expect(satirlar[0].saatDk, 9 * 60);
        expect(satirlar[0].durum, NehirDurum.gerceklesen);
        expect(satirlar[1].saatDk, 14 * 60);
        expect(satirlar[1].durum, NehirDurum.cihazdan);
        expect(satirlar[1].baslik, 'Su 500');
      },
    );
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

  group('Hızlı kayıt: su +250/+500', () {
    testWidgets('bugün: +250 ve +500 bugüne yazar', (t) async {
      final o = bellekOrtami();
      final saglik = SahteSaglikDeposu();
      await pumpNehir(t, o, saglik: saglik, ekOverride: _ek);
      await t.tap(find.byKey(const ValueKey('nehir-hizli')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('nehir-su-250')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('nehir-su-500')));
      await t.pump();
      expect(saglik.kayitlar.map((e) => e.value), [250, 500]);
      expect(
        saglik.kayitlar.every(
          (e) =>
              e.trackerType == TrackerTypes.hydrationMl &&
              DateUtils.isSameDay(e.date, DateTime.now()),
        ),
        isTrue,
      );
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
        },
      );
    }
  });
}
