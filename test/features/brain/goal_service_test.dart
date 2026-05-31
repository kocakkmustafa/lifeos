import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/goal_service.dart';
import 'package:lifeos/features/brain/domain/task_planner.dart';

void main() {
  late InMemoryBrainRepository repo;
  late GoalService svc;
  setUp(() {
    repo = InMemoryBrainRepository();
    svc = GoalService(repo);
  });

  Future<void> book() => svc.createTimedGoal(
        id: 'g1',
        title: '200 sayfa kitap',
        domain: LifeDomain.education,
        target: 200,
        start: DateTime(2026, 6, 1),
        deadline: DateTime(2026, 6, 11),
        unit: 'sayfa',
      );

  test('createTimedGoal → goal hücresi oluşur', () async {
    await book();
    final goals = await svc.timedGoals();
    expect(goals.length, 1);
    expect(goals.first.family, CellFamily.goal);
    expect(goals.first.data['target'], 200);
    expect(goals.first.data['done'], 0.0);
  });

  test('recordProgress → done güncellenir, plan onu yansıtır', () async {
    await book();
    await svc.recordProgress('g1', 120); // beklenenin önünde (~%55)
    final plan = await svc.planFor('g1', today: DateTime(2026, 6, 6));
    expect(plan, isNotNull);
    expect(plan!.status, TaskStatus.onTrack);
    expect(plan.remaining, 80);
  });

  test('ilerleme yoksa → behind, dinamik günlük çaba', () async {
    await book();
    final plan = await svc.planFor('g1', today: DateTime(2026, 6, 6));
    expect(plan!.status, TaskStatus.behind);
    expect(plan.dailyEffort, closeTo(200 / 6, 0.1)); // kalan200 / (5+1)
  });

  test('olmayan/yanlış-tür hedef → null', () async {
    expect(await svc.planFor('yok', today: DateTime(2026, 6, 6)), isNull);
  });
}
