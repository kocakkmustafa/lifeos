/// L2-225 — what a person leaves on a phone somebody else uses too, in places
/// that name another owner or none: sentences they told as a guest before
/// their records moved into the account, undo data of their records, the
/// gratitude lines they wrote and the mentor they chose. What nobody can
/// be told to have written stays.
library;

import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/own_marks.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/capture_sentence_rows.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/domain/capture/surface_key.dart';

class OwnerTraces {
  /// [cellKeys]: the capture keys the brain cells of an owner carry.
  OwnerTraces(this._db, {required this.cellKeys})
    : _sentences = CaptureSentenceRows(_db);
  final AppDatabase _db;
  final Future<Set<String>> Function(String ownerRef) cellKeys;
  final CaptureSentenceRows _sentences;

  /// The ids of the sentences told as a guest whose record moved into the
  /// account [scope] and is no longer with the guest: they are that account's,
  /// though their row keeps its first owner (the id of the record is made of
  /// it). Also those of a record the account deleted since, by proof. A
  /// sentence whose record stands with nobody, or with the guest too, stays
  /// the guest's. Throws when the day records cannot be read.
  Future<Set<String>> claimedSentences(String scope) async {
    if (scope == ScopeService.guestScope) return const {};
    final told = await _sentences.of({FinanceOwnerRefs.guest});
    if (told.isEmpty) return const {};
    const box = HealthEntryStore.boxName;
    final open = Hive.isBoxOpen(box);
    if (!open &&
        (await Hive.boxExists(box) || await Hive.boxExists('${box}__enc'))) {
      throw StateError('Day records are not open');
    }
    Set<String> entries(String scope) => {
      if (open)
        for (final k in OwnedBoxes.keysOf(box))
          if ('$k'.startsWith('$scope::'))
            ?surfaceKeyIn('$k'.substring(scope.length + 2)),
    };
    final owner = FinanceOwnerRefs.forScope(scope);
    final own = {
      ...entries(scope),
      ...await cellKeys(owner),
      for (final id in await _sentences.deletedRecordIds(owner))
        ?surfaceKeyIn(id),
    };
    final guests = {
      ...entries(ScopeService.guestScope),
      ...await cellKeys(FinanceOwnerRefs.guest),
      for (final id in await _sentences.standingMovements(
        FinanceOwnerRefs.guest,
      ))
        ?surfaceKeyIn(id),
    };
    return {
      for (final c in told)
        if (c.sourceRef?.trim() case final ref? when ref.isNotEmpty)
          if (surfaceKey(c.ownerRef, ref) case final key
              when own.contains(key) && !guests.contains(key))
            c.id,
    };
  }

  /// Takes the traces of [scope]. Before its records go: they tell which are
  /// its own. Cut anywhere, a second run finds what is left.
  Future<int> erase(String scope) async {
    final sentences = await claimedSentences(scope);
    await _sentences.remove(sentences);
    // The guest's own rows go with the guest; here, those that name a record
    // which moved into the account, and rows of before the owner was noted.
    await DriftWriteJournalStore(_db).eraseTracesOf({
      FinanceOwnerRefs.guest,
      FinanceOwnerRefs.unclaimed,
    }, (ids) => _onlyOf(scope, ids));
    return sentences.length;
  }

  /// Takes what [scope] put in places that name nobody (`OwnMarks`), with
  /// [purge] of the owner's stores in between: a line that cannot be read must
  /// not hold back the records. The marks then stay for the retry.
  static Future<int> erasePlaces(
    String scope,
    Future<int> Function() purge,
  ) async {
    final marks = await OwnMarks.forErase(scope);
    var lines = 0;
    (Object, StackTrace)? failed;
    try {
      lines = await const GratitudeJournalStore().deleteOwn(scope);
      await MentorPersonaService.forget(scope);
    } catch (e, st) {
      failed = (e, st);
    }
    final removed = await purge();
    if (failed case (final e, final st)) {
      await OwnMarks.note(scope, marks);
      Error.throwWithStackTrace(e, st);
    }
    return lines + removed;
  }

  /// Those of [ids] that name a record of [scope] and of nobody else.
  Future<Set<String>> _onlyOf(String scope, Set<String> ids) async {
    final own = <String>{};
    final others = <String>{};
    for (final name in HiveService.allAccountScopedBoxNames) {
      if (!Hive.isBoxOpen(name)) continue;
      for (final k in OwnedBoxes.keysOf(name)) {
        final at = '$k'.indexOf('::');
        if (at < 0) continue;
        final id = '$k'.substring(at + 2);
        if (ids.contains(id)) {
          ('$k'.substring(0, at) == scope ? own : others).add(id);
        }
      }
    }
    final all = ids.toList();
    for (final table in [
      ...financeRollbackTables,
      ...OwnedRows.roots.keys,
      ...OwnedRows.children.keys,
    ]) {
      final info = _db.allTables.firstWhere((t) => t.actualTableName == table);
      if (!info.$columns.any((c) => c.name == 'id')) continue;
      final mine = financeRollbackTables.contains(table)
          ? "\"owner_ref\" = '${_quoted(FinanceOwnerRefs.forScope(scope))}'"
          : OwnedRows.condition(table, scope);
      for (var i = 0; i < all.length; i += 500) {
        final part = all.skip(i).take(500).toList();
        final rows = await _db
            .customSelect(
              'SELECT CAST("id" AS TEXT) AS i, ($mine) AS m FROM "$table" '
              'WHERE "id" IN (${List.filled(part.length, '?').join(', ')})',
              variables: [for (final id in part) Variable.withString(id)],
            )
            .get();
        for (final r in rows) {
          (r.read<bool>('m') ? own : others).add(r.read<String>('i'));
        }
      }
    }
    return own.difference(others);
  }

  static String _quoted(String s) => s.replaceAll("'", "''");
}
