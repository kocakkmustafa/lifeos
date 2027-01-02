/// L2-225 — what a person leaves on a phone somebody else uses too, in places
/// that name another owner or none: sentences they told as a guest before
/// their records moved into the account, undo data of their records, the
/// gratitude lines they wrote and the mentor they chose. What nobody can
/// be told to have written stays.
library;

import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/services/moved_records.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/own_marks.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/capture_sentence_rows.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/domain/capture/surface_key.dart';

class OwnerTraces {
  /// [cellKeys]: the capture keys the brain cells of an owner carry.
  ///
  /// [brainHeldBy]: which brain ids are a record of an owner now.
  OwnerTraces(
    this._db, {
    required this.cellKeys,
    required BrainHeldBy brainHeldBy,
  }) : _sentences = CaptureSentenceRows(_db),
       _moved = MovedRecords(_db, brainHeldBy, _boxKeys);
  final AppDatabase _db;
  final MovedRecords _moved;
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

  /// Bound by the composition root: takes the copies of the old store that
  /// were made of the records of an account while they were the guest's or
  /// nobody's (L2-045). Null: there is no copy.
  static Future<void> Function(
    String scope,
    List<JournalTrace> guestRows,
    Future<Set<String>> Function(List<JournalTrace> rows) movedRows,
  )?
  earlierCopies;

  /// Bound like [earlierCopies], asked before the first deletion of an erase
  /// of everything [scope] has: notes which copies that name no owner are of
  /// something already missing. Call the answer when the erase has ended, also
  /// when it failed: every other one whose record is gone by then goes too.
  /// With `whole` (nobody else ever used the phone) the missing ones as well.
  static Future<Future<void> Function({required bool whole})> Function(
    String scope,
  )?
  copiesOfErase;

  /// Takes the traces of [scope]. Before its records go: they tell which are
  /// its own. Cut anywhere, a second run finds what is left.
  Future<int> erase(String scope) async {
    final sentences = await claimedSentences(scope);
    await RecordErasureHook.erasing(
      sentences,
      ownerRef: FinanceOwnerRefs.guest,
    );
    await _sentences.remove(sentences);
    for (final id in sentences) {
      await RecordErasureHook.forgotten(id, ownerRef: FinanceOwnerRefs.guest);
    }
    final journal = DriftWriteJournalStore(_db);
    if (earlierCopies case final take? when scope != ScopeService.guestScope) {
      var guests = const <JournalTrace>[];
      await journal.eraseTracesOf({FinanceOwnerRefs.guest}, (rows) async {
        guests = rows;
        return const {}; // only read here
      });
      await take(scope, guests, (rows) => _moved.rowsOf(scope, rows));
    }
    // The guest's own rows go with the guest; here, those that name a record
    // which moved into the account, and rows of before the owner was noted.
    await journal.eraseTracesOf({
      FinanceOwnerRefs.guest,
      FinanceOwnerRefs.unclaimed,
    }, (rows) => _moved.rowsOf(scope, rows));
    return sentences.length;
  }

  /// Right after the guest's records became the first account's: empties the
  /// undo data the guest left of them. Nobody could use it any more (an undo
  /// asks for the owner of the write). Safe to repeat; it runs again at the
  /// next start when it was cut.
  Future<void> settleMoved() async {
    final meta = HiveService.readAppMeta();
    final scope = meta == null ? null : GuestDataClaim.ownerOf(meta);
    if (scope == null || scope == ScopeService.guestScope) return;
    await DriftWriteJournalStore(_db).eraseTracesOf(
      {FinanceOwnerRefs.guest},
      (rows) => _moved.rowsOf(scope, rows),
      finishedOnly: true,
    );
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

  /// Every key of the open boxes with keys by scope.
  static Iterable<({String box, String key})> _boxKeys() sync* {
    for (final name in HiveService.allAccountScopedBoxNames) {
      if (!Hive.isBoxOpen(name)) continue;
      for (final k in OwnedBoxes.keysOf(name)) {
        yield (box: name, key: '$k');
      }
    }
  }
}
