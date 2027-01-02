/// L2-230: the open choices of an owner for the screens and the totals, and
/// the one tap that settles one. Off ([RecordSyncSwitch]) nothing is opened
/// or asked and there is none.
library;

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_records_provider.dart';
import 'package:lifeos/core/sync/record_arrivals.dart';
import 'package:lifeos/core/sync/record_sync_session.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/record_form_gate.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The records of one owner with a choice that waits, by the form and the id
/// their screens know.
final class OpenChoices {
  const OpenChoices(this._all);
  static const none = OpenChoices({});

  final Map<(String form, String rowId), RecordVersion> _all;

  bool get isEmpty => _all.isEmpty;

  List<RecordChoice> of(String form, String rowId) =>
      switch (_all[(form, rowId)]) {
        null => const [],
        final v => choicesOf(v),
      };

  /// Rows of [form] no total may count: there was no common value. Every
  /// other row already holds the last common one.
  Set<String> leftOut(String form) => {
    for (final e in _all.entries)
      if (e.key.$1 == form && versionForTotals(e.value) == null) e.key.$2,
  };

  /// Without a common value: what the row holds is one side's alone.
  bool withoutCommon(String form, String rowId) =>
      switch (_all[(form, rowId)]) {
        null => false,
        final v => versionForTotals(v) == null,
      };

  /// What a total of [form] has to say; with [only] of those rows alone.
  ChoiceTotals totalsOf(String form, {Set<String>? only}) => choiceTotals([
    for (final e in _all.entries)
      if (e.key.$1 == form && (only == null || only.contains(e.key.$2)))
        e.value,
  ]);
}

class RecordChoiceService {
  RecordChoiceService(this._db, {int Function()? nowMs})
    : _nowMs = nowMs ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch);

  final AppDatabase _db;
  final int Function() _nowMs;

  /// A step over the lines of [owner]; null before its first sync run.
  Future<RecordSyncSession?> _session(String owner) async {
    final store = RecordSyncStore(_db, owner);
    final place = await store.place();
    return place == null
        ? null
        : RecordSyncSession(
            store,
            deviceId: place.deviceId,
            forms: RecordSyncSwitch.formsWithChoices,
            nowMs: _nowMs(),
          );
  }

  Future<OpenChoices> of(String owner) async {
    if (!RecordSyncSwitch.isOn) return OpenChoices.none;
    return _db.transaction(() async {
      final s = await _session(owner);
      if (s == null) return OpenChoices.none;
      final all = <(String, String), RecordVersion>{};
      for (final id in await s.store.openIds()) {
        // With what was written here since: an edit has settled it.
        final slot = await s.of(id);
        if (slot.local case final RecordVersion v
            when !slot.resting && v.open.isNotEmpty) {
          all[(v.form, rowIdOfRecord(v))] = v;
        }
      }
      return OpenChoices(all);
    });
  }

  /// The person took value [index] of [shown]: one journaled write. False when
  /// the record was deleted or its choice is another one by now; then nothing
  /// was written.
  Future<bool> pick(RecordChoice shown, int index) async {
    if (!RecordSyncSwitch.isOn) return false;
    final owner = OwnerAtWrite.now();
    final gate = await _db.transaction(() async {
      final slot = await (await _session(owner.ownerRef))?.of(shown.recordId);
      final v = slot?.local;
      return v is RecordVersion ? gateNameOf(v) : null;
    });
    if (gate == null) return false;
    try {
      await ownedGateWrite<void>(
        _db,
        kind: gate.kind,
        op: WriteOp.update,
        recordId: gate.recordId,
        owner: owner,
        body: () async {
          final s = await _session(owner.ownerRef);
          if (s == null || !await s.choose(shown, index)) {
            throw const _Gone();
          }
          await s.finish();
        },
      );
    } on _Gone {
      return false;
    }
    recordArrivals.value++;
    return true;
  }
}

final class _Gone implements Exception {
  const _Gone();
}

final recordChoiceServiceProvider = Provider<RecordChoiceService>(
  (ref) => RecordChoiceService(ref.watch(appDatabaseProvider)),
);

/// The open choices of the person using the app, read again when a record
/// changes.
final openChoicesProvider = StreamProvider.autoDispose<OpenChoices>((
  ref,
) async* {
  ref.watch(ownedRecordsProvider);
  if (!RecordSyncSwitch.isOn) {
    yield OpenChoices.none;
    return;
  }
  final db = ref.watch(appDatabaseProvider);
  final owner = FinanceOwnerRefs.forScope(ScopeService.currentScope());
  final choices = ref.watch(recordChoiceServiceProvider);
  yield await choices.of(owner);
  await for (final _ in db.tableUpdates(
    TableUpdateQuery.onAllTables([db.records, db.recordSync]),
  )) {
    yield await choices.of(owner);
  }
});

/// Rows of [form] a total leaves out ([OpenChoices.leftOut]), for a provider.
Future<Set<String>> leftOutOf(Ref ref, String form) async =>
    RecordSyncSwitch.isOn
    ? (await ref.watch(openChoicesProvider.future)).leftOut(form)
    : const {};
