// LIFE-UI-04: Bugün > Sağlık ön ekranları (Stres, İlaç, Beslenme, Su,
// Antrenman, Kardiyo, Esneme) — yalnız gösterir, "Sohbette ekle" satırı var,
// metin girişi ve kayıt düğmesi yok, yazı >= 12, 320 px / 2x ölçek taşmaz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/presentation/screens/cardio_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/diet_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/hydration_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/meds_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/stress_front_screen.dart';
import 'package:lifeos/features/today/presentation/screens/stretch_program_screen.dart';
import 'package:lifeos/features/today/presentation/screens/workout_program_screen.dart';

import 'ui04_harness.dart';

final _screens = <String, Widget>{
  'stres': const StressFrontScreen(),
  'ilaç': const MedsFrontScreen(),
  'beslenme': const DietFrontScreen(),
  'su': const HydrationFrontScreen(),
  'antrenman': const WorkoutProgramScreen(),
  'kardiyo': const CardioProgramScreen(),
  'esneme': const StretchProgramScreen(),
};

void main() {
  for (final entry in _screens.entries) {
    testWidgets('${entry.key}: sohbet satırı var, form ve kayıt düğmesi yok', (
      tester,
    ) async {
      final repo = MemoryEntries();
      await pumpUi04(tester, entry.value, repo: repo);
      expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
      // Bu ekranların hiçbiri sohbetin yazdığı health_log tablosunu
      // okumaz (köprü UI-08): hepsinde etiket "Sohbette sor"; "Sohbette
      // ekle" yalnız uyku ekranında (sleep_front_test) vardır.
      expect(find.text('Sohbette sor'), findsOneWidget, reason: entry.key);
      expect(find.text('Sohbette ekle'), findsNothing, reason: entry.key);
      expect(find.text('Bu bir tıbbi tavsiye değildir.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byType(Slider), findsNothing);
      expect(repo.records, isEmpty, reason: 'ekran hiçbir şey yazmaz');
      expectMinFont(tester);
      expect(tester.takeException(), isNull);
    });

    for (final lang in ['tr', 'en']) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('${entry.key} $lang 320 px ölçek $scale taşmaz', (
          tester,
        ) async {
          await pumpUi04(
            tester,
            entry.value,
            repo: MemoryEntries(),
            language: lang,
            width: 320,
            scale: scale,
            brightness: scale > 1 ? Brightness.dark : Brightness.light,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('su: toplam ve hedef kayıtlardan okunur', (tester) async {
    final repo = MemoryEntries();
    repo.records.add(
      DailyEntry(
        date: ui04Today,
        trackerType: TrackerTypes.hydrationMl,
        value: 500,
        unit: 'ml',
        createdAt: DateTime(2026, 11, 18, 13, 10),
      ),
    );
    await pumpUi04(tester, const HydrationFrontScreen(), repo: repo);
    expect(find.text('500 ml'), findsWidgets);
    expect(find.text('/ 2.500 ml'), findsOneWidget);
    expect(find.text('13:10'), findsOneWidget);
  });
}
