// LIFE-099c2b5: ruh hâli silmesi, GERÇEK recordEraseLocker/KeyedFifoLock ve
// OTURUM deposu (session.repository, #568 guard'lı removeCell) ile. Kilit
// gövdesinde guard'lı removeCell aynı anahtarı yeniden isteyip kilitlenirdi.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';

import '../../support/capture_world.dart';

/// Beyin hücresi işlemleri üretimdeki gibi OTURUM deposundan; gerisi dünya.
class _SessionWorld extends CaptureWorld {
  _SessionWorld(this.repo);
  final BrainRepository repo;

  @override
  Future<Cell?> brainCell(String id) => repo.cellById(id);
  @override
  Future<void> removeBrainCell(String id) => repo.removeCell(id);
  @override
  Future<void> removeBrainCellLocked(String id) {
    final r = repo;
    if (r case final BrainLockedRemoval l) return l.removeCellLocked(id);
    return r.removeCell(id);
  }
}

void main() {
  final erased = <String>[];

  setUp(() {
    ScopeService.setCurrentUserId(null);
    erased.clear();
    RecordErasureHook.locker = recordEraseLocker;
    RecordErasureHook.handler = (id) async => erased.add(id);
  });

  tearDown(() {
    RecordErasureHook.handler = null;
    RecordErasureHook.locker = null;
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test('ruh hâli silme: gerçek kilit + oturum deposu kilitlenmez, hücre ve '
      'indeks gider, erased bir kez', () async {
    final raw = CaptureWorld();
    final index = InMemorySemanticIndex();
    final store = BrainStore.memory(repository: raw.brain, index: index);
    final w = _SessionWorld(store.session.repository);
    final s = await raw.write('ruh halim 4');
    final id = 'mood:$captureDayKey';
    final cell = (await raw.brain.cellById(id))!;
    expect(cell.data['source'], 'quick_capture');
    await index.put(cell.id, [1.0, 0.0]);
    expect(await index.size(), 1);
    erased.clear();

    final out = await CaptureRecordEraser(
      w,
    ).erase(s.single).timeout(const Duration(seconds: 5));

    expect(out, CaptureEraseOutcome.erased);
    expect(await raw.brain.cellById(id), isNull);
    expect(await index.size(), 0);
    expect(erased.where((e) => e == id), [id]);
  });
}
