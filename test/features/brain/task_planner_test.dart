import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/domain/task_planner.dart';

void main() {
  final start = DateTime(2026, 6, 1);
  final deadline = DateTime(2026, 6, 11);

  test('tamamlandı', () {
    final p = planTask(
        totalEffort: 100,
        doneEffort: 100,
        start: start,
        today: DateTime(2026, 6, 6),
        deadline: deadline);
    expect(p.status, TaskStatus.done);
    expect(p.dailyEffort, 0);
  });

  test('yolunda (beklenenin önünde)', () {
    final p = planTask(
        totalEffort: 100,
        doneEffort: 60, // beklenen ~%55
        start: start,
        today: DateTime(2026, 6, 6),
        deadline: deadline);
    expect(p.status, TaskStatus.onTrack);
    expect(p.daysLeft, 5);
    expect(p.dailyEffort, closeTo(40 / 6, 0.01)); // kalan40 / (5+1)
  });

  test('geride (tempo güncellenir)', () {
    final p = planTask(
        totalEffort: 100,
        doneEffort: 0,
        start: start,
        today: DateTime(2026, 6, 6),
        deadline: deadline);
    expect(p.status, TaskStatus.behind);
    expect(p.dailyEffort, closeTo(100 / 6, 0.01));
  });

  test('DİNAMİK: ilerleme yoksa günler geçtikçe günlük çaba ARTAR', () {
    TaskPlan at(DateTime d) => planTask(
        totalEffort: 100,
        doneEffort: 20, // ilerleme yok (sabit)
        start: start,
        today: d,
        deadline: deadline);
    final june6 = at(DateTime(2026, 6, 6)); // 80/6 ≈ 13.3
    final june9 = at(DateTime(2026, 6, 9)); // 80/3 ≈ 26.7
    expect(june9.dailyEffort, greaterThan(june6.dailyEffort));
  });

  test('son gün/sıkışık → atRisk', () {
    final p = planTask(
        totalEffort: 100,
        doneEffort: 50,
        start: start,
        today: DateTime(2026, 6, 10), // daysLeft=1
        deadline: deadline);
    expect(p.status, TaskStatus.atRisk);
  });

  test('süre doldu → overdue, hepsi bugün', () {
    final p = planTask(
        totalEffort: 100,
        doneEffort: 50,
        start: start,
        today: DateTime(2026, 6, 12), // deadline geçti
        deadline: deadline);
    expect(p.status, TaskStatus.overdue);
    expect(p.dailyEffort, 50);
  });

  test('minDailyEffort tabanı uygulanır', () {
    final p = planTask(
        totalEffort: 10,
        doneEffort: 0,
        start: start,
        today: DateTime(2026, 6, 1),
        deadline: DateTime(2026, 7, 1), // çok gün → düşük gerek
        minDailyEffort: 5);
    expect(p.dailyEffort, 5); // taban
  });
}
