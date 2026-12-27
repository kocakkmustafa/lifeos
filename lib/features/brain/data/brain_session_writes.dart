/// L2-044 — a brain session's cell, relation and vector writes through the
/// write gate (one journaled plan per record, owner = the session's, record =
/// the LOGICAL id, the one erasure empties). When the gate is not bound to
/// the brain database of [repo] (tests, early start, the in-memory store),
/// the old way writes.
library;

import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

/// A keyed deletion found no cell to delete.
const kCellKeyedGone = 'gone';

abstract final class BrainSessionWrites {
  /// Writes [stored] (physical id, stamped) as record [logicalId] of
  /// [ownerRef].
  static Future<void> cell(
    BrainRepository repo, {
    required String logicalId,
    required String ownerRef,
    required Cell stored,
  }) async {
    if (repo is DriftBrainRepository && BrainGateWrites.ready(repo.database)) {
      await BrainGateWrites.upsert(
        repo.database,
        kind: BrainKinds.cell,
        recordId: logicalId,
        ownerRef: ownerRef,
        rows: [
          BrainRowWrite(
            'cells',
            stored.id,
            DriftBrainRepository.cellRow(stored),
          ),
        ],
      );
      return;
    }
    await repo.upsertCell(stored);
  }

  /// L2-156 — like [cell] under [idempotencyKey], through the gate only:
  /// null (nothing written) when the gate is not bound to [repo]'s database.
  static Future<WriteResult?> cellKeyed(
    BrainRepository repo, {
    required String logicalId,
    required String ownerRef,
    required Cell stored,
    required String idempotencyKey,
    WriteSource source = WriteSource.ui,
  }) async {
    if (repo is! DriftBrainRepository ||
        !BrainGateWrites.ready(repo.database)) {
      return null;
    }
    return BrainGateWrites.upsert(
      repo.database,
      kind: BrainKinds.cell,
      recordId: logicalId,
      ownerRef: ownerRef,
      source: source,
      idempotencyKey: idempotencyKey,
      rows: [
        BrainRowWrite('cells', stored.id, DriftBrainRepository.cellRow(stored)),
      ],
    );
  }

  /// L2-156 — deletes the forms [ids] of cell [logicalId] through the gate
  /// only, undoable: null (nothing deleted) when the gate is not bound to
  /// [repo]'s database; `rejected` with [kCellKeyedGone] when none is stored.
  static Future<WriteResult?> deleteCellKeyed(
    BrainRepository repo, {
    required String logicalId,
    required String ownerRef,
    required List<String> ids,
    required String idempotencyKey,
    WriteSource source = WriteSource.ui,
  }) async {
    if (repo is! DriftBrainRepository ||
        !BrainGateWrites.ready(repo.database)) {
      return null;
    }
    final edges = <String>{
      for (final id in ids)
        for (final e in await repo.edgesOf(id)) e.id,
    };
    return await BrainGateWrites.deleteCells(
          repo.database,
          kind: BrainKinds.cell,
          recordId: logicalId,
          ownerRef: ownerRef,
          ids: ids,
          edgeIds: edges.toList(),
          idempotencyKey: idempotencyKey,
          source: source,
        ) ??
        const WriteResult(status: WriteStatus.rejected, error: kCellKeyedGone);
  }

  /// Writes [stored] (physical ids) as record [logicalId] of [ownerRef].
  static Future<void> edge(
    BrainRepository repo, {
    required String logicalId,
    required String ownerRef,
    required Edge stored,
  }) async {
    if (repo is DriftBrainRepository && BrainGateWrites.ready(repo.database)) {
      await BrainGateWrites.upsert(
        repo.database,
        kind: BrainKinds.edge,
        recordId: logicalId,
        ownerRef: ownerRef,
        rows: [
          BrainRowWrite(
            'edges',
            stored.id,
            DriftBrainRepository.edgeRow(stored),
          ),
        ],
      );
      return;
    }
    await repo.upsertEdge(stored);
  }

  /// Writes the vector of the cell [physicalId] as part of record
  /// [logicalId] (the cell's) of [ownerRef].
  static Future<void> vector(
    SemanticIndex index, {
    required String logicalId,
    required String ownerRef,
    required String physicalId,
    required List<double> vector,
  }) async {
    if (index is DriftSemanticIndex && BrainGateWrites.ready(index.database)) {
      await BrainGateWrites.upsert(
        index.database,
        kind: BrainKinds.vector,
        recordId: logicalId,
        ownerRef: ownerRef,
        rows: [
          BrainRowWrite(
            'vectors',
            physicalId,
            DriftSemanticIndex.vectorRow(physicalId, vector),
          ),
        ],
      );
      return;
    }
    await index.put(physicalId, vector);
  }
}
