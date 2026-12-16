// LIFE-099c2b5 (K1): su/harcama hücre silmesi, GERÇEK recordEraseLocker /
// KeyedFifoLock ve OTURUM deposu (session.repository) ile. Hücre kilidi
// ('cell:<kimlik>') içinde guard'lı removeCell ('erase:<kimlik>') ayrı anahtar
// alır: kilitlenme olmaz.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';

import '../../support/capture_world.dart';

/// Hücre okuma/silme üretimdeki gibi OTURUM deposundan (aynı bellek deposu
/// üzerinde); yazma ve diğer portlar dünya.
class _SessionWorld extends CaptureWorld {
  _SessionWorld() {
    repo = BrainStore.memory(
      repository: brain,
      index: InMemorySemanticIndex(),
    ).session.repository;
  }
  late final BrainRepository repo;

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
  const limit = Duration(seconds: 5);

  setUp(() {
    ScopeService.setCurrentUserId(null);
    RecordErasureHook.locker = recordEraseLocker;
    RecordErasureHook.handler = (id) async {};
  });

  tearDown(() {
    RecordErasureHook.handler = null;
    RecordErasureHook.locker = null;
    expect(writeGateLock.pendingKeyCount, 0);
  });

  test('su: son giriş silinince gün hücresi hücre kilidi içinden removeCell '
      'ile gider, kilitlenmez', () async {
    final w = _SessionWorld();
    final s = await w.write('250 ml su içtim');
    expect(await w.brain.cellById('water:$captureDayKey'), isNotNull);

    final out = await CaptureRecordEraser(w).erase(s.single).timeout(limit);

    expect(out, CaptureEraseOutcome.erased);
    expect(await w.brain.cellById('water:$captureDayKey'), isNull);
    expect(w.health, isEmpty);
  });

  test('harcama: iki farklı harcamanın eşzamanlı silmesi; son katkı düşünce '
      'hücre removeCell ile gider, kilitlenmez, iki katkı da düşer', () async {
    final w = _SessionWorld();
    final a = await w.write('market 450 ₺ harcadım');
    final b = await w.write('taksi 120 ₺ harcadım');
    var cell = (await w.brain.cellById(captureSpendingId))!;
    expect((cell.data['contributions'] as Map).length, 2);
    // Üretimde harcama hücresi sahip damgalıdır; damgasız eski hücre oturuma
    // görünmez. Test dünyası damgalamadığı için burada damgalanır.
    cell = cell.copyWith(
      data: {
        ...cell.data,
        BrainFinanceOwnership.financeOwnerKey: FinanceOwnerRefs.guest,
      },
    );
    await w.brain.upsertCell(cell);
    final eraser = CaptureRecordEraser(w);

    final outs = await Future.wait([
      eraser.erase(a.single),
      eraser.erase(b.single),
    ]).timeout(limit);

    expect(outs, [CaptureEraseOutcome.erased, CaptureEraseOutcome.erased]);
    expect((await w.brain.cellById(captureSpendingId))?.data, isNull);
    expect(w.finance, isEmpty);
    expect(w.drift, isEmpty);
  });
}
