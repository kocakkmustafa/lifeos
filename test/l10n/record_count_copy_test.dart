import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  for (final locale in ['en', 'tr']) {
    for (final count in [0, 1, 2]) {
      test('record count localizes $count $locale', () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final expected = locale == 'tr'
            ? '$count kayıt'
            : (count == 1 ? '1 record' : '$count records');
        expect(l10n.todayHydrationRecordCount(count), expected);
      });

      test('area habit metric localizes $count $locale', () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final expected = locale == 'tr'
            ? '$count alışkanlık'
            : (count == 1 ? '1 habit' : '$count habits');
        expect(l10n.homeMetricHabits(count), expected);
      });

      test('habit count describes habits for $count $locale', () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final expected = locale == 'tr'
            ? '$count aktif alışkanlık · 7 günlük kayıt serisi'
            : (count == 1
                  ? '1 habit active · 7-day logging streak'
                  : '$count habits active · 7-day logging streak');
        expect(l10n.lifeDashboardGoalsStreak(count, 7), expected);
      });
    }
  }
}
