// YENI-78: account deletion runs the REAL brain purge (no seam replaced).
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

final _day = DateTime(2026, 12, 1);

Cell _cell(String id, {String kind = 'habit'}) => Cell(
  id: id,
  family: CellFamily.event,
  domain: kind == 'spending' ? LifeDomain.finance : LifeDomain.life,
  kind: kind,
  label: id,
  occurredAt: _day,
  recordedAt: _day,
  provenance: Provenance.userStated,
);

void main() {
  late InMemoryBrainRepository repo;
  late InMemorySemanticIndex index;
  late ProviderContainer container;
  late Provider<AccountDeletionService> service;

  Future<void> seed(BrainStore store) async {
    await repo.upsertCell(_cell('habit:legacy'));
    for (final u in ['a', 'b']) {
      ScopeService.setCurrentUserId(u);
      final s = store.session;
      await s.repository.upsertCell(_cell('habit:$u'));
      await s.repository.upsertCell(_cell('spending:$u', kind: 'spending'));
      await s.repository.upsertEdge(
        Edge(
          id: 'e-$u',
          fromCellId: 'habit:$u',
          toCellId: 'spending:$u',
          type: EdgeType.temporal,
          provenance: Provenance.deterministic,
        ),
      );
      await s.index.put('habit:$u', [1, 0]);
    }
    ScopeService.setCurrentUserId(null);
  }

  Future<void> setUpWith(String? Function(String) claimant) async {
    repo = InMemoryBrainRepository();
    index = InMemorySemanticIndex();
    final store = BrainStore.memory(
      repository: repo,
      index: index,
      legacyClaimant: claimant,
    );
    await seed(store);
    service = Provider((ref) => AccountDeletionService(ref));
    container = ProviderContainer(
      overrides: [
        brainStoreProvider.overrideWithValue(store),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          ref.onDispose(db.close);
          return db;
        }),
      ],
    );
    addTearDown(container.dispose);
  }

  late Directory tmp;
  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('yeni78_deletion');
    await HiveService.initForTesting(tmp.path);
  });
  tearDownAll(() async {
    await Hive.close();
    await tmp.delete(recursive: true);
  });
  tearDown(() => ScopeService.setCurrentUserId(null));

  test(
    'deleting A removes all A cells, edges, vectors; B and hidden legacy stay',
    () async {
      await setUpWith((_) => null);
      await container.read(service).purgeOwnerRecordsForTest('acct:a');
      expect(await repo.cellById('habit:a'), isNull);
      expect(await repo.cellById('spending:a'), isNull);
      expect(await repo.edgesOf('habit:a'), isEmpty);
      expect(await index.size(), 1);
      expect(await repo.cellById('habit:b'), isNotNull);
      expect(await repo.cellById('habit:legacy'), isNotNull);
    },
  );

  test(
    'deleting the claimant also removes the legacy cells it claimed',
    () async {
      await setUpWith((_) => 'acct:a');
      await container.read(service).purgeOwnerRecordsForTest('acct:a');
      expect(await repo.cellById('habit:legacy'), isNull);
      expect(await repo.cellById('habit:b'), isNotNull);
    },
  );
}
