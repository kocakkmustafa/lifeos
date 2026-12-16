import 'package:drift/drift.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_legacy_claim.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// YENI-78: ids of the brain cells the CURRENT account may see (same rule as
/// a session, legacy claimant included), for the data export. The owner is
/// captured before the first await.
Future<Set<String>?> visibleBrainCellIds(GeneratedDatabase db) async {
  if (db is! BrainDatabase) return const <String>{};
  final owner = FinanceOwnerRefs.forScope(ScopeService.currentScope());
  final claimant = BrainLegacyClaim.resolve(owner);
  final cells = await DriftBrainRepository(db).queryCells();
  return {
    for (final c in cells)
      if (BrainCellOwnership.visibleTo(c, owner, claimant)) c.id,
  };
}
