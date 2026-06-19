import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';

Widget _harness(Override override) => ProviderScope(
      overrides: [override],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: MoodCheckInCard(),
          ),
        ),
      ),
    );

void main() {
  testWidgets('bugün girilmemiş → giriş formu (ruh hali + enerji + Kaydet)',
      (tester) async {
    await tester.pumpWidget(
      _harness(moodTodayProvider.overrideWith((ref) async => null)),
    );
    await tester.pump();

    expect(find.text('BUGÜN NASILSIN?'), findsOneWidget);
    expect(find.text('Ruh hali'), findsOneWidget);
    expect(find.text('Enerji'), findsOneWidget);
    expect(find.widgetWithText(LifeButton, 'Kaydet'), findsOneWidget);
  });

  testWidgets('bugün girilmiş → özet (BUGÜN + okunur etiket + düzenle)',
      (tester) async {
    await tester.pumpWidget(
      _harness(moodTodayProvider.overrideWith(
        (ref) async => MoodEntry(
          mood: 4,
          energy: 3,
          factors: const ['uyku'],
          date: DateTime(2026, 6, 1),
        ),
      )),
    );
    await tester.pump();

    expect(find.text('BUGÜN'), findsOneWidget);
    expect(find.text('Ruh halin'), findsOneWidget);
    expect(find.text('Enerji'), findsOneWidget);
    expect(find.textContaining('iyi'), findsWidgets); // mood 4 → "iyi"
    expect(find.text('düzenle'), findsOneWidget);
  });
}
