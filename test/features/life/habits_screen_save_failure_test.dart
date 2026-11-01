// v2 P0 (denetim 2026-07-29): habits_screen'de kritik yazma Future'ı await
// edilmeden sheet kapatılıyordu — yazma patlarsa kullanıcı asla öğrenmiyordu.
// Bu test yazma başarısız olduğunda:
//   1) sheet AÇIK kalır (kullanıcı girdisi kaybolmaz),
//   2) hata SnackBar'ı gösterilir,
//   3) hiçbir alışkanlık state'e eklenmez (sessiz veri kaybı yok).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// addHabit her zaman patlar — Hive box yazımının başarısız olduğu senaryoyu
/// simüle eder. ensureBoxOpen/getHabits gerçek Hive'a hiç dokunmaz.
class _ThrowingHabitRepository extends HabitRepository {
  @override
  Future<void> ensureBoxOpen() async {}

  @override
  Future<List<Habit>> getHabits() async => [];

  @override
  Future<Habit> addHabit(Habit habit) async {
    throw Exception('simulated disk write failure');
  }
}

Future<void> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 3200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        habitRepositoryProvider.overrideWithValue(_ThrowingHabitRepository()),
      ],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: HabitsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(HabitsScreen)))!;

void main() {
  testWidgets(
      'yazma başarısız → sheet açık kalır, hata gösterilir, state boş kalır',
      (tester) async {
    await _pump(tester);

    // FloatingActionButton (+) -> ekleme sheet'i açılır.
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Su iç');
    await tester.tap(find.text('Alışkanlık Ekle'));
    await tester.pump(); // async onPressed'i başlat
    await tester.pumpAndSettle();

    // Sheet KAPANMADI.
    expect(find.byType(BottomSheet), findsOneWidget);
    // Hata mesajı gösterildi.
    expect(find.text(_l10n(tester).commonNotSavedSnack), findsOneWidget);
    // Girilen metin sheet'te hâlâ duruyor (kaybolmadı).
    expect(find.text('Su iç'), findsOneWidget);

    // Hiçbir alışkanlık state'e eklenmedi (sessiz veri kaybı yok).
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HabitsScreen)),
    );
    expect(container.read(habitProvider).habits, isEmpty);

    // SnackBar'ın varsayılan gösterim süresini (4sn) test bitmeden boşalt —
    // aksi halde bekleyen zamanlayıcı test sonunda uyarı üretebilir.
    await tester.pump(const Duration(seconds: 5));
  });
}
