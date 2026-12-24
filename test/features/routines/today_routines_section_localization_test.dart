import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/features/routines/widgets/today_routines_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  const frequencies = [
    (raw: 'daily', en: 'Every day', tr: 'Her gün'),
    (raw: 'specific_days', en: 'Specific days', tr: 'Belirli günler'),
    (raw: 'Her gün', en: 'Every day', tr: 'Her gün'),
    (
      raw: 'ayda bir cumartesi',
      en: 'ayda bir cumartesi',
      tr: 'ayda bir cumartesi',
    ),
  ];

  for (final locale in ['en', 'tr']) {
    for (final frequency in frequencies) {
      testWidgets(
        'Today routines $locale renders ${frequency.raw} and preserves name',
        (tester) async {
          final now = DateTime(2026, 9, 8);
          final routine = Routine(
            id: 'routine',
            moduleType: 'health',
            name: 'Her gün · My ${frequency.raw} routine',
            frequency: frequency.raw,
            frequencyType: frequency.raw == 'specific_days'
                ? 'specific'
                : 'daily',
            specificDays: '',
            critical: false,
            streakType: 'strict',
            createdAt: now,
            updatedAt: now,
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                activeRoutinesProvider.overrideWith((_) async => [routine]),
              ],
              child: MaterialApp(
                locale: Locale(locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const Scaffold(body: TodayRoutinesSection()),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final module = locale == 'tr' ? 'Sağlık' : 'Health';
          final expectedFrequency = locale == 'tr'
              ? frequency.tr
              : frequency.en;
          expect(find.text('$module · $expectedFrequency'), findsOneWidget);
          expect(find.text(routine.name), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
