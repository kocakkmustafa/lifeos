import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/task_planner.dart';

/// Hedef yönetimi — hedefler beyinde `goal` ailesi hücrelerdir; ilerleme +
/// dinamik plan TaskPlanner ile hesaplanır.
///
/// Şu an TIMED (son-tarihli, ölçülebilir) hedefleri kapsar — kullanıcının
/// "ileri-tarihli görev + günlük süre + ilerleme yoksa yeniden planla"
/// vizyonu. Habit (additive_ramp) ve ABSTRACT ("yalan bırakma" → AI çıkarımı)
/// türleri aynı hücre modeline eklenir (genişletme noktaları aşağıda).
class GoalService {
  GoalService(this._repo);
  final BrainRepository _repo;

  /// Son-tarihli ölçülebilir hedef oluştur (ör. "200 sayfa kitap, 30 günde").
  Future<void> createTimedGoal({
    required String id,
    required String title,
    required LifeDomain domain,
    required double target,
    required DateTime start,
    required DateTime deadline,
    String unit = '',
  }) async {
    await _repo.upsertCell(
      Cell(
        id: id,
        family: CellFamily.goal,
        domain: domain,
        kind: 'timed_goal',
        label: title,
        occurredAt: start,
        recordedAt: start,
        provenance: Provenance.userStated,
        data: {
          'type': 'timed',
          'target': target,
          'done': 0.0,
          'unit': unit,
          'startMs': start.millisecondsSinceEpoch,
          'deadlineMs': deadline.millisecondsSinceEpoch,
        },
      ),
    );
  }

  /// Hedefe ilerleme kaydet (kümülatif yapılan miktar). Hedef yoksa no-op.
  Future<void> recordProgress(String goalId, double doneEffort) async {
    final c = await _repo.cellById(goalId);
    if (c == null) return;
    final data = Map<String, Object?>.from(c.data)..['done'] = doneEffort;
    await _repo.upsertCell(c.copyWith(data: data));
  }

  /// Hedef için GÜNCEL dinamik plan (her gün yeniden çağrılır → ilerleme yoksa
  /// günlük çaba kendiliğinden artar). Hedef yok / timed değilse null.
  Future<TaskPlan?> planFor(String goalId, {required DateTime today}) async {
    final c = await _repo.cellById(goalId);
    if (c == null || c.data['type'] != 'timed') return null;
    final target = (c.data['target'] as num).toDouble();
    final done = (c.data['done'] as num?)?.toDouble() ?? 0;
    final start = DateTime.fromMillisecondsSinceEpoch(c.data['startMs'] as int);
    final deadline = DateTime.fromMillisecondsSinceEpoch(
      c.data['deadlineMs'] as int,
    );
    return planTask(
      totalEffort: target,
      doneEffort: done,
      start: start,
      today: today,
      deadline: deadline,
    );
  }

  /// Tüm aktif timed hedefler.
  Future<List<Cell>> timedGoals({LifeDomain? domain}) => _repo.queryCells(
    family: CellFamily.goal,
    kind: 'timed_goal',
    domain: domain,
  );
}
