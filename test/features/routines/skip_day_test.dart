// v2 L2.2 — bilinçli atlama sözleşmesi.
//
// Dürüstlük iddiası: "Serine ve gücüne dokunmaz" copy'si GERÇEK olmalı —
// bu testler skip'in (a) kalıcı yazıldığını, (b) seriyi kırmadığını,
// (c) güç paydasına girmediğini, (d) completion'ın skip'i yendiğini kilitler.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/habit_strength.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';

void main() {
  group('repository persistence', () {
    late AppDatabase db;
    late RoutineRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = RoutineRepository(db);
    });
    tearDown(() async => db.close());

    test('markSkipped persists skipped=true, completed=false', () async {
      final id = await repo.createCustom(
        name: 'Meditasyon',
        moduleType: 'health',
        frequency: 'Her gün',
      );
      await repo.markSkipped(id, DateTime.parse('2026-07-18'));

      final logs = await repo.logsForRoutine(id);
      expect(logs.length, 1);
      expect(logs.single.skipped, isTrue);
      expect(logs.single.completed, isFalse);
    });
  });

  group('compute contract', () {
    const svc = RoutineComputeService();
    final today = DateTime(2026, 7, 18);
    String k(int daysAgo) {
      final d = today.subtract(Duration(days: daysAgo));
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    }

    test('skipped gün STRICT seriyi kırmaz (eksen dışı)', () {
      final streak = svc.getCurrentStreak(
        logs: [
          {'date': k(0), 'completed': true},
          {'date': k(1), 'completed': false, 'skipped': true},
          {'date': k(2), 'completed': true},
          {'date': k(3), 'completed': true},
        ],
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(streak, 3); // dün atlandı → boşluk DEĞİL; 3 tamamlama sürer
    });

    test('skipped gün seriye +1 de yazmaz (işaret değil)', () {
      final streak = svc.getCurrentStreak(
        logs: [
          {'date': k(0), 'completed': false, 'skipped': true},
          {'date': k(1), 'completed': true},
        ],
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(streak, 1);
    });

    test('aynı güne skip + completion → completion kazanır', () {
      final streak = svc.getCurrentStreak(
        logs: [
          {'date': k(0), 'completed': false, 'skipped': true},
          {'date': k(0), 'completed': true},
          {'date': k(1), 'completed': true},
        ],
        streakType: 'strict',
        frequencyType: 'daily',
        specificDaysJson: '[]',
        today: today,
      );
      expect(streak, 2);
    });

    test('skipped gün güç paydasına girmez → güç düşmez', () {
      final done = {for (var i = 0; i < 29; i++) k(i)}..remove(k(1));
      final s = computeHabitStrength(
        completedDayKeys: done,
        skippedDayKeys: {k(1)},
        today: today,
        frequencyType: 'daily',
        specificDaysJson: '[]',
      );
      expect(s, closeTo(100, 0.01)); // dün SKIP: payda dışı, ceza yok
    });
  });
}
