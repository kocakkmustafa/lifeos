// YENI-79: two accounts may use the same cell id. Synthetic data only.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

final _day = DateTime.utc(2026, 12, 22);
const _mood = 'mood:2026-12-22';

Cell _cell(String id, int value, {String kind = 'mood'}) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: kind,
  label: kind,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
  data: {'value': value},
);

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));

  for (final persistent in [false, true]) {
    group(persistent ? 'drift' : 'in memory', () {
      late BrainRepository raw;
      late SemanticIndex rawIndex;
      late BrainStore store;
      String? claimant;

      setUp(() {
        claimant = null;
        if (persistent) {
          final db = BrainDatabase(NativeDatabase.memory());
          addTearDown(db.close);
          raw = DriftBrainRepository(db);
          rawIndex = DriftSemanticIndex(db);
        } else {
          raw = InMemoryBrainRepository();
          rawIndex = InMemorySemanticIndex();
        }
        store = BrainStore(
          repository: raw,
          index: rawIndex,
          erase: () async {},
          legacyClaimant: (_) => claimant,
        );
      });

      BrainSession as(String? user) {
        ScopeService.setCurrentUserId(user);
        return store.session;
      }

      Future<void> tryWrite(String? user, Cell cell) async {
        try {
          await as(user).repository.upsertCell(cell);
        } on Exception catch (_) {}
      }

      for (final order in [
        ['a', 'b'],
        ['b', 'a'],
        [null, 'a'],
        ['a', null],
      ]) {
        test('owner check: a later same-id write by ${order.last ?? 'guest'} '
            'leaves the row of ${order.first ?? 'guest'}', () async {
          await as(order.first).repository.upsertCell(_cell(_mood, 1));
          await tryWrite(order.last, _cell(_mood, 2));
          final kept = await as(order.first).repository.cellById(_mood);
          expect(kept?.data['value'], 1);
        });
      }

      test('owner check: an unclaimed legacy row is not overwritten', () async {
        await raw.upsertCell(_cell(_mood, 7));
        await tryWrite('b', _cell(_mood, 2));
        final legacy = (await raw.cellById(_mood))!;
        expect(legacy.data, {'value': 7});
      });
    });
  }
}
