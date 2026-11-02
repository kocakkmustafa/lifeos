// FK4 — "Geçen yıl bugün": yalnız o günün kendi kayıtları, kaynağı tarih.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/on_this_day.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/on_this_day_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

void main() {
  test('bir yıl önceki gün; 29 Şubat → 28 Şubat', () {
    expect(oneYearBefore(DateTime(2026, 11, 2, 9)), DateTime(2025, 11, 2));
    expect(oneYearBefore(DateTime(2028, 2, 29)), DateTime(2027, 2, 28));
    expect(oneYearBefore(DateTime(2027, 3, 1)), DateTime(2026, 3, 1));
  });

  test('o günün metrikleri ve kısaltılmış notları', () {
    final long = 'çok ' * 60;
    final r = onThisDay(
      today: DateTime(2026, 11, 2),
      byKindDay: {
        'sleep': {'2025-11-02': 7, '2025-11-03': 6},
        'mood': {'2025-11-02': 4},
        'steps': {'2025-11-01': 9000},
      },
      journal: [
        (date: DateTime(2025, 11, 2, 21), content: 'Denizde yürüdük.'),
        (date: DateTime(2025, 11, 2, 22), content: long),
        (date: DateTime(2025, 11, 2, 23), content: 'üçüncü not'),
        (date: DateTime(2025, 11, 1), content: 'başka gün'),
      ],
    )!;
    expect(r.date, DateTime(2025, 11, 2));
    expect(r.metrics, {'mood': 4.0, 'sleep': 7.0});
    expect(r.notes, hasLength(kOnThisDayMaxNotes));
    expect(r.notes.first, 'Denizde yürüdük.');
    expect(r.notes[1].length, lessThanOrEqualTo(kOnThisDayNoteLength + 1));
    expect(r.notes[1], endsWith('…'));
  });

  test('o gün kayıt yoksa yüzey yok', () {
    expect(
      onThisDay(
        today: DateTime(2026, 11, 2),
        byKindDay: {
          'sleep': {'2026-11-01': 7},
        },
        journal: [(date: DateTime(2025, 11, 2), content: '   ')],
      ),
      isNull,
    );
  });

  testWidgets('kart: tarih, metrikler, not ve kaynak', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: OnThisDayCard(
            memory: OnThisDay(
              date: DateTime(2025, 11, 2),
              metrics: const {'sleep': 7},
              notes: const ['Denizde yürüdük.'],
            ),
            view: BrainInsightsView.empty,
          ),
        ),
      ),
    );
    expect(find.textContaining('GEÇEN YIL BUGÜN'), findsOneWidget);
    expect(find.textContaining('2025'), findsOneWidget);
    expect(find.textContaining('Uyku: 7'), findsOneWidget);
    expect(find.text('“Denizde yürüdük.”'), findsOneWidget);
    expect(find.text('Kaynak: o günkü onaylı kayıtların.'), findsOneWidget);
  });
}
