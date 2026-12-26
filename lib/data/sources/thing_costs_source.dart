/// L2-067 — the costs a person told of a thing ("I paid 40 USD to service
/// the fridge", "Linked to: fridge"): the saved movements whose kept origin
/// names the thing, so the thing's own screen lists them. Only reads; the
/// link stays where the story keeps it and the money stays one movement.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// One saved movement of a thing.
class ThingCost {
  const ThingCost({
    required this.id,
    required this.date,
    required this.amount,
    required this.note,
  });

  final String id;

  /// 'yyyy-MM-dd'.
  final String date;

  /// Positive, in the currency the finance store keeps.
  final double amount;

  /// The person's words, as the movement keeps them.
  final String note;
}

class ThingCostsSource {
  ThingCostsSource(this._db, this._index);

  final AppDatabase _db;
  final StoryHistoryIndex? Function() _index;

  /// The currency the finance store of the active owner keeps its movements
  /// in; dollars when none was chosen, as everywhere in the app.
  Future<String> currency() async {
    final owner = FinanceOwnerRefs.forScope(ScopeService.currentScope());
    if (owner.isEmpty) return 'USD';
    final rows =
        await (_db.select(_db.financeProfiles)
              ..where((t) => t.ownerRef.equals(owner))
              ..where((t) => t.deletedAt.isNull())
              ..limit(1))
            .get();
    return rows.isEmpty ? 'USD' : rows.single.currency;
  }

  /// The standing costs of thing [thingId] of the active owner, newest first;
  /// a cost taken back or deleted is not among them.
  Future<List<ThingCost>> of(String thingId) async {
    final owner = FinanceOwnerRefs.forScope(ScopeService.currentScope());
    final index = _index();
    if (owner.isEmpty || index == null) return const [];
    final keys = {
      for (final ref in (await index.entriesOf(owner)).values)
        if (ref.entity case EntityRef(
          kind: EntityKind.thing,
          :final id,
        ) when id == thingId)
          if (ref.recordId case final record?) ?storyKeyOfRecord(record),
    };
    if (keys.isEmpty) return const [];
    final rows =
        await (_db.select(_db.financeTransactions)
              ..where((t) => t.ownerRef.equals(owner))
              ..where((t) => t.deletedAt.isNull())
              ..where((t) => t.id.like('$financeStoryIdPrefix%')))
            .get();
    return [
      for (final r in rows)
        // `stx-<day>:<key>`
        if (financeStoryDayOf(r.id) case final day?)
          if (keys.contains(r.id.substring(financeStoryIdPrefix.length + 11)))
            ThingCost(
              id: r.id,
              date: day,
              amount: r.amount.abs(),
              note: r.note,
            ),
    ]..sort((a, b) => b.date.compareTo(a.date));
  }
}
