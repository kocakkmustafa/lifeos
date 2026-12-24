// DEFTER L-031(b)(d) sözleşmesi: dil, VERİ katmanına sızmaz.
//
// İki ayrı sızıntı vardı:
//   • rutin `frequency` alanı TÜRKÇE ön-dolu ('Her gün') yazılıyordu → kullanıcı
//     hangi dilde olursa olsun DB'ye Türkçe düşüyor, listede ham basılıyordu;
//   • rutin analitiği hafta günü ETİKETİNİ hesap katmanında üretiyordu
//     (`['Pzt','Sal',…]`) ve UI onu ham gösteriyordu.
//
// Kural: kanonik anahtar/indeks saklanır, etiket çeviriden gelir, kullanıcının
// kendi serbest metni korunur.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  late AppLocalizations tr;
  late AppLocalizations en;

  setUpAll(() async {
    tr = await AppLocalizations.delegate.load(const Locale('tr'));
    en = await AppLocalizations.delegate.load(const Locale('en'));
  });

  group('frequency (L-031b)', () {
    test('kanonik anahtar her dilde doğru etikete çevrilir', () {
      expect(
        RoutineFrequency.label(tr, RoutineFrequency.daily),
        tr.routinesFreqDailySegment,
      );
      expect(
        RoutineFrequency.label(en, RoutineFrequency.daily),
        en.routinesFreqDailySegment,
      );
      expect(
        RoutineFrequency.label(en, RoutineFrequency.daily),
        isNot(RoutineFrequency.label(tr, RoutineFrequency.daily)),
        reason: 'iki dil aynı metni vermemeli — çeviri gerçekten çalışmalı',
      );
    });

    test('ESKİ Türkçe satırlar da lokalize görünür (geriye dönük)', () {
      // Mevcut kullanıcıların DB'sinde 'Her gün' yazıyor; veri düzeltilmez,
      // okuma tarafında normalize edilir.
      expect(
        RoutineFrequency.label(en, 'Her gün'),
        en.routinesFreqDailySegment,
      );
      expect(
        RoutineFrequency.label(en, 'HER GÜN'),
        en.routinesFreqDailySegment,
      );
      expect(
        RoutineFrequency.label(tr, 'specific_days'),
        tr.routinesFreqSpecificDaysSegment,
      );
    });

    test('kullanıcının kendi metni KORUNUR (uydurma çeviri yok)', () {
      expect(
        RoutineFrequency.label(tr, 'ayda bir cumartesi'),
        'ayda bir cumartesi',
      );
      expect(RoutineFrequency.label(tr, '  '), '');
      expect(RoutineFrequency.label(tr, null), '');
    });

    test('yazılacak kanonik değer frequencyType ile tutarlı', () {
      expect(RoutineFrequency.canonicalFor('daily'), RoutineFrequency.daily);
      expect(
        RoutineFrequency.canonicalFor('specific'),
        RoutineFrequency.specificDays,
      );
    });
  });

  group('hafta günleri (L-031d)', () {
    test('1..7 → Pzt..Paz, dile göre değişir', () {
      expect(WeekdayLabels.short(tr, 1), tr.todayWeekdayShortMon);
      expect(WeekdayLabels.short(tr, 7), tr.todayWeekdayShortSun);
      expect(WeekdayLabels.short(en, 1), en.todayWeekdayShortMon);
      expect(WeekdayLabels.short(en, 1), isNot(WeekdayLabels.short(tr, 1)));
    });

    test('all() 7 etiket verir ve DateTime.weekday ile hizalıdır', () {
      final labels = WeekdayLabels.all(tr);
      expect(labels.length, 7);
      // 2026-05-25 Pazartesi
      final monday = DateTime(2026, 5, 25);
      expect(monday.weekday, 1);
      expect(labels[monday.weekday - 1], tr.todayWeekdayShortMon);
    });
  });
}
