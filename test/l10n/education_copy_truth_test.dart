import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _expected = {
  'en': {
    'educationHubWeeklyPlanningSub': 'Weekly study targets by course',
    'educationHubWeeklyReviewSub':
        'Compare recorded study time with your weekly plan',
    'educationHubHistorySub': 'Recorded study history',
    'educationPomodoroTodaySessions': 'Today’s study records',
  },
  'tr': {
    'educationHubWeeklyPlanningSub': 'Derslere göre haftalık çalışma hedefleri',
    'educationHubWeeklyReviewSub':
        'Kaydedilen çalışma süresini haftalık planınla karşılaştır',
    'educationHubHistorySub': 'Kaydedilen çalışma geçmişi',
    'educationPomodoroTodaySessions': 'Bugünkü çalışma kayıtları',
  },
};

void main() {
  for (final locale in ['en', 'tr']) {
    for (final count in [0, 1, 2]) {
      test(
        'unsaved focus count $count states only the outcome in $locale',
        () async {
          final l10n = await AppLocalizations.delegate.load(Locale(locale));
          final String Function(int) format =
              l10n.educationPomodoroUnsavedBlocks;
          final expected = locale == 'en'
              ? '$count completed focus ${count == 1 ? 'block' : 'blocks'} could not be saved.'
              : '$count tamamlanan odak bloğu kaydedilemedi.';
          expect(format(count), expected);
        },
      );
    }
    test(
      'unsaved warning ARB preserves int metadata and exact outcome in $locale',
      () {
        final arb =
            jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
                as Map<String, dynamic>;
        expect(
          arb['educationPomodoroUnsavedBlocks'],
          locale == 'en'
              ? '{count, plural, one{1 completed focus block could not be saved.} other{{count} completed focus blocks could not be saved.}}'
              : '{count} tamamlanan odak bloğu kaydedilemedi.',
        );
        if (locale == 'en') {
          expect(arb['@educationPomodoroUnsavedBlocks'], {
            'placeholders': {
              'count': {'type': 'int'},
            },
          });
        } else {
          expect(arb.containsKey('@educationPomodoroUnsavedBlocks'), isFalse);
        }
      },
    );
  }
  for (final locale in ['en', 'tr']) {
    test('today total describes all study time in $locale', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(locale));
      final arb =
          jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
              as Map<String, dynamic>;
      final expected = locale == 'en'
          ? 'Study time today'
          : 'Bugünkü çalışma süresi';
      expect(l10n.educationPomodoroTodayTotalFocus, expected);
      expect(arb['educationPomodoroTodayTotalFocus'], expected);
    });

    test('empty today list describes study records in $locale', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(locale));
      final arb =
          jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
              as Map<String, dynamic>;
      final expected = locale == 'en'
          ? 'No study records today.'
          : 'Bugün çalışma kaydı yok.';
      expect(l10n.educationPomodoroSessionsEmpty, expected);
      expect(arb['educationPomodoroSessionsEmpty'], expected);
    });

    for (final key in _expected[locale]!.keys) {
      test('$key describes canonical study data in $locale', () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final arb =
            jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
                as Map<String, dynamic>;
        final actual = {
          'educationHubWeeklyPlanningSub': l10n.educationHubWeeklyPlanningSub,
          'educationHubWeeklyReviewSub': l10n.educationHubWeeklyReviewSub,
          'educationHubHistorySub': l10n.educationHubHistorySub,
          'educationPomodoroTodaySessions': l10n.educationPomodoroTodaySessions,
        };

        expect(actual[key], _expected[locale]![key]);
        expect(arb[key], _expected[locale]![key]);
      });
    }

    test('study copy avoids unsupported promises in $locale', () async {
      final l10n = await AppLocalizations.delegate.load(Locale(locale));
      final copies = [
        l10n.educationHubWeeklyPlanningSub,
        l10n.educationHubWeeklyReviewSub,
        l10n.educationHubHistorySub,
        l10n.educationPomodoroTodaySessions,
      ];
      final forbidden = locale == 'en'
          ? ['12-hour', 'roi', 'sessions', 'completed tasks']
          : ['12 saat', 'roi', 'oturum', 'seans', 'tamamlanmış görev'];
      for (final copy in copies) {
        for (final phrase in forbidden) {
          expect(copy.toLowerCase(), isNot(contains(phrase)));
        }
      }
    });

    test(
      'actual timer state and session counter remain unchanged in $locale',
      () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        expect(
          l10n.educationPomodoroSessionHeadline(2, 17),
          locale == 'en'
              ? 'Session 2 · 17 minutes left.'
              : '2. seans · 17 dakika kaldı.',
        );
        expect(
          [
            l10n.educationPomodoroFocusMode,
            l10n.educationPomodoroShortBreak,
            l10n.educationPomodoroLongBreak,
            l10n.educationPomodoroPause,
            l10n.educationPomodoroResume,
            l10n.educationPomodoroBreak,
            l10n.educationPomodoroReset,
          ],
          locale == 'en'
              ? [
                  'focus mode',
                  'short break',
                  'long break',
                  'Pause',
                  'Resume',
                  'Break',
                  'Reset',
                ]
              : [
                  'odak modu',
                  'kısa mola',
                  'uzun mola',
                  'Duraklat',
                  'Devam',
                  'Mola',
                  'Sıfırla',
                ],
        );
      },
    );
  }
}
