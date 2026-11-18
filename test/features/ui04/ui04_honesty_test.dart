// LIFE-UI-04: dürüstlük — sohbet yalnız su/uyku/kalori-makro/kardiyo,
// eğitim, finans, hizalama ve Nehir yakalamayı yazar. Yazılamayan türlerde
// ekran "Sohbette ekle/kur/değiştir" vaat etmez ("Sohbette sor"); sohbetin
// yazdığı uyku bayat kalmaz.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/models/health/health_daily_log.dart';
import 'package:lifeos/domain/repositories/read/health_read_repository.dart';
import 'package:lifeos/features/health/presentation/screens/recovery_detail_screen.dart';
import 'package:lifeos/features/health/screens/fitness_detail_screen.dart';
import 'package:lifeos/features/health/screens/medication_detail_screen.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/presentation/screens/meds_front_screen.dart';
import 'package:lifeos/shared/design/life_kit.dart';

import 'ui04_harness.dart';

class _FakeHealthRead implements HealthReadRepository {
  _FakeHealthRead(this.logs);
  List<HealthDailyLog> logs;

  @override
  Future<List<HealthDailyLog>> getHealthDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async => logs;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

HealthDailyLog _log(String date, double hours) => HealthDailyLog(
  id: date,
  date: date,
  caloriesConsumed: 0,
  protein: 0,
  carbs: 0,
  fats: 0,
  waterMl: 0,
  sleepHours: hours,
  workoutCompleted: false,
  cardioMinutes: 0,
  stretchCompleted: false,
  createdAt: DateTime(2026, 11, 18),
  updatedAt: DateTime(2026, 11, 18),
);

void main() {
  test(
    'aiSleepMinutesProvider: yazımdan sonra invalidate yeni değeri okur',
    () async {
      final fake = _FakeHealthRead([_log('2026-11-17', 7)]);
      final c = ProviderContainer(
        overrides: [healthReadRepositoryProvider.overrideWithValue(fake)],
      );
      addTearDown(c.dispose);
      final sub = c.listen(aiSleepMinutesProvider, (_, _) {});
      addTearDown(sub.close);
      expect(
        (await c.read(aiSleepMinutesProvider.future))[DateTime(2026, 11, 17)],
        420,
      );
      // Sohbet yeni uyku yazdı.
      fake.logs = [_log('2026-11-17', 8), _log('2026-11-18', 6)];
      c.invalidate(aiSleepMinutesProvider);
      final after = await c.read(aiSleepMinutesProvider.future);
      expect(after[DateTime(2026, 11, 17)], 480);
      expect(after[DateTime(2026, 11, 18)], 360);
    },
  );

  test('aiSleepMinutesProvider: okuma hatasında boş harita', () async {
    final c = ProviderContainer(
      overrides: [
        healthReadRepositoryProvider.overrideWithValue(_ThrowingHealthRead()),
      ],
    );
    addTearDown(c.dispose);
    expect(await c.read(aiSleepMinutesProvider.future), isEmpty);
  });

  // Yazılamayan türler (vücut kompozisyonu, HRV/nabız, ilaç) "Sohbette sor".
  final screens = <String, Widget>{
    'antrenman/vücut': const FitnessDetailScreen(),
    'toparlanma': const RecoveryDetailScreen(),
    'ilaç ayrıntı': const MedicationDetailScreen(),
    'ilaç ön': const MedsFrontScreen(),
  };
  for (final e in screens.entries) {
    testWidgets('${e.key}: sohbet etiketi "Sohbette sor", ekle/değiştir yok', (
      t,
    ) async {
      await pumpUi04(t, e.value, repo: MemoryEntries());
      final link = find.byKey(const ValueKey('life-chat-link'));
      await t.scrollUntilVisible(
        link,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Sohbette sor'), findsOneWidget);
      expect(find.text('Sohbette ekle'), findsNothing);
      expect(find.text('Sohbette değiştir'), findsNothing);
      expect(find.byType(LifeChatLink), findsOneWidget);
    });
  }
}

class _ThrowingHealthRead extends _FakeHealthRead {
  _ThrowingHealthRead() : super(const []);
  @override
  Future<List<HealthDailyLog>> getHealthDailyLogsPaginated({
    required int limit,
    String? lastDate,
  }) async => throw StateError('db yok');
}
