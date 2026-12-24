// v2 L8.3 — Today > çapraz-özet kartı sözleşmesi: üç sayı da 0 ise kart hiç
// görünmez (dırdır/boş kart yok); kısmî durumda yalnız >0 olan parçalar
// listelenir.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Hive'a hiç dokunmadan gerçek `getWorkouts` sözleşmesini sabit bir listeye
/// bağlayan test çifti.
class _FakeHealthRepo extends HealthRepositoryV2Impl {
  _FakeHealthRepo(this._workouts);
  final List<WorkoutRecord> _workouts;

  @override
  Future<List<WorkoutRecord>> getWorkouts(DateTime from, DateTime to) async =>
      _workouts;
}

void main() {
  final testDate = DateTime(2026, 1, 15);

  late AppDatabase db;
  late RoutineRepository routineRepo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    routineRepo = RoutineRepository(db);
  });
  tearDown(() async => db.close());

  Future<void> pumpCard(
    WidgetTester tester, {
    required EducationSummary education,
    required List<WorkoutRecord> workouts,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          todayDateProvider.overrideWith((ref) => testDate),
          educationSummaryProvider(testDate).overrideWithValue(education),
          routineRepositoryProvider.overrideWithValue(routineRepo),
          healthRepoV2Provider.overrideWithValue(_FakeHealthRepo(workouts)),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DaySummaryCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('üç sayı da 0 ise kart hiç görünmez', (tester) async {
    await pumpCard(
      tester,
      education: const EducationSummary(),
      workouts: const [],
    );

    expect(find.textContaining('Bugün'), findsNothing);
  });

  testWidgets('kısmî durumda yalnız >0 olan parçalar listelenir', (
    tester,
  ) async {
    final routineId = await routineRepo.createCustom(
      name: 'Test rutini',
      moduleType: 'education',
      frequency: 'Her gün',
    );
    await routineRepo.markCompleted(routineId, testDate);

    await pumpCard(
      tester,
      education: const EducationSummary(completedTasks: 2, totalTasks: 5),
      workouts: const [],
    );

    // Ders + rutin dolu (>0) → görünür; antrenman 0 → satırda yok.
    expect(find.textContaining('2 ders'), findsOneWidget);
    expect(find.textContaining('1 rutin'), findsOneWidget);
    expect(find.textContaining('antrenman'), findsNothing);
  });

  test('countCompletedOn aynı rutine iki markCompleted çağrısında DISTINCT '
      'sayar (1, satır sayısı 2 değil)', () async {
    final routineId = await routineRepo.createCustom(
      name: 'Çift dokunuş rutini',
      moduleType: 'education',
      frequency: 'Her gün',
    );

    // markCompleted idempotent DEĞİL — her çağrı yeni uuid'li log satırı
    // yazar. Aynı rutine aynı gün iki kez dokunmak "2 rutin" göstermemeli.
    await routineRepo.markCompleted(routineId, testDate);
    await routineRepo.markCompleted(routineId, testDate);

    final count = await routineRepo.countCompletedOn(testDate);

    expect(count, 1);
  });

  testWidgets('tamamlama sonrası invalidate → kart güncel sayıyı gösterir', (
    tester,
  ) async {
    final container = ProviderContainer(
      overrides: [
        todayDateProvider.overrideWith((ref) => testDate),
        educationSummaryProvider(
          testDate,
        ).overrideWithValue(const EducationSummary()),
        routineRepositoryProvider.overrideWithValue(routineRepo),
        healthRepoV2Provider.overrideWithValue(_FakeHealthRepo(const [])),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DaySummaryCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Başlangıçta 0 rutin (DB boş) → kart hiç görünmez.
    expect(find.textContaining('Bugün'), findsNothing);

    // Gerçek yazım yolu: rutin tamamlanır, ardından uygulama kodundaki
    // (today_routines_section.dart / routines_list_screen.dart) gibi
    // provider invalidate edilir — kart donmamalı, yeni sayıyı göstermeli.
    final routineId = await routineRepo.createCustom(
      name: 'Test rutini',
      moduleType: 'education',
      frequency: 'Her gün',
    );
    await routineRepo.markCompleted(routineId, testDate);
    container.invalidate(daySummaryRoutinesProvider(testDate));
    await tester.pumpAndSettle();

    expect(find.textContaining('1 rutin'), findsOneWidget);
  });
}
