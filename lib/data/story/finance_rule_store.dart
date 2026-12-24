/// L2-070 — the finance rules box behind the rule kind of the story, and the
/// owner's saved movements its preview reads. The box is the one the rules
/// screen keeps (encrypted, owner-stamped rows); a rule told in chat is one
/// row of it, written inside the gate's transaction by the kind's writer and
/// put back by its family on undo.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show activeFinanceOwner;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

class HiveFinanceRuleStore implements FinanceRuleStore {
  const HiveFinanceRuleStore();

  static Map<String, Object?> _row(Map<dynamic, dynamic> raw) => {
    for (final e in raw.entries) '${e.key}': e.value,
  };

  /// Throws when the box is not open: an undo must never take a closed box
  /// for an absent row.
  @override
  Future<Map<String, Object?>?> get(String id) async {
    final box = HiveService.financeRulesBox();
    if (box == null) throw StateError('finance rules box is not open');
    final raw = box.get(id);
    return raw == null ? null : _row(raw);
  }

  @override
  Future<void> put(String id, Map<String, Object?> row) async {
    final box = HiveService.financeRulesBox();
    if (box == null) throw StateError('finance rules box is not open');
    await box.put(id, Map<dynamic, dynamic>.from(row));
  }

  @override
  Future<void> remove(String id) async {
    final box = HiveService.financeRulesBox();
    if (box == null) throw StateError('finance rules box is not open');
    await box.delete(id);
  }

  /// The rules of the signed-in owner; another owner's row never leaves the
  /// box here.
  @override
  Future<List<Map<String, Object?>>> all() async {
    final owner = activeFinanceOwner();
    return [
      for (final raw in HiveService.financeRulesBox()?.values ?? const <Map>[])
        if (FinanceOwnerEnvelope.owns(raw, owner)) _row(raw),
    ];
  }
}

/// Another owner than the signed-in one.
class RuleRowsForeignOwner implements Exception {
  const RuleRowsForeignOwner();
}

/// The owner's saved movements (not deleted) as the preview reads them.
class DriftRulePreviewRows implements FinanceRulePreviewRows {
  DriftRulePreviewRows(this._db, {String Function()? scope})
    : _scope = scope ?? ScopeService.currentScope;
  final AppDatabase _db;
  final String Function() _scope;

  @override
  Future<List<RulePreviewRow>> of(String ownerRef) async {
    final o = OwnerAtWrite(_scope());
    if (o.ownerRef != ownerRef) throw const RuleRowsForeignOwner();
    final rows =
        await (selectOf(_db, o, _db.financeTransactions)..where(
              (t) => t.deletedAt.isNull() & o.owns(_db.financeTransactions),
            ))
            .get();
    return [for (final r in rows) RulePreviewRow(r.id, r.note, r.category)];
  }
}
