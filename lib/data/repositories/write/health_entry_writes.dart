/// L2-044 — Today's health day entries (box `health_daily_entries`, key
/// `<scope>::<id>`, what `DailyEntryRepository` reads) behind the write gate
/// (contract `requests/L2-038.md` sections 4 and 5; names in
/// `requests/L2-062.md` section 15).
///
/// - [HealthEntryHiveExecutor]: the gate's data executor for targets
///   `health_daily_entries/<scope>/<id>`; the map is stored as it is (the
///   box holds maps). Other targets go to the next executor of the chain.
/// - [HealthEntryWrites.write]: ONE journaled plan per entry (kind
///   [kHealthEntryKind]), owner from the scope, taken once. Never the old way:
///   without a bound gate it writes nothing and answers `no_gate`.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of one health day entry (Hive; never a `TxFamily` kind).
const kHealthEntryKind = 'health_entry';

/// Error of a write refused because the active scope is not the owner's
/// (same text as `kHealthForeignOwner` of the story port).
const kHealthEntryForeignOwner = 'owner';

/// Error of a write refused because no gate is bound: nothing was written.
const kHealthEntryNoGate = 'no_gate';

/// Meta key of an entry written without a value (the store's value is a
/// number): the stored value is 0 and a reader maps it to none.
const kHealthEntryValueAbsent = 'valueAbsent';

/// L2-094: the confirmed text of a photo, in the `meta` of the entry it was
/// sent with. It goes and comes back with that entry.
const kHealthEntryPhotoText = 'photoText';

/// Type of an entry that holds only such a text: the sending changed the
/// day's totals and made no entry of its own. It carries no number.
const kHealthEntryTextOnly = 'photo_text';

typedef HealthBoxOpener = Future<Box<Map>> Function();
typedef HealthBoxExists = Future<bool> Function(String boxName);

class HealthEntryHiveExecutor implements StoreExecutor {
  HealthEntryHiveExecutor({
    required StoreExecutor others,
    required HealthBoxOpener openBox,
    HealthBoxExists? boxExists,
  }) : _others = others,
       _openBox = openBox,
       _boxExists =
           boxExists ??
           ((n) async => Hive.isBoxOpen(n) || await Hive.boxExists(n));

  final StoreExecutor _others;

  /// The next executor of the gate's chain (read by its composition test).
  StoreExecutor get others => _others;

  final HealthBoxOpener _openBox;
  final HealthBoxExists _boxExists;

  static const box = HealthEntryStore.boxName;

  static String target(String scope, String id) => '$box/$scope/$id';

  /// (scope, id) of a health target; null for any other target. A health
  /// target with an empty part or a '::' throws (two targets must never
  /// meet on one key).
  static (String, String)? route(StoreKind store, String target) {
    if (store != StoreKind.hive) return null;
    final (b, key) = HiveDataExecutor.parseTarget(target);
    if (b != box) return null;
    final i = key.indexOf('/');
    if (i <= 0 || i == key.length - 1) {
      throw FormatException('health target must be box/scope/id: $target');
    }
    final scope = key.substring(0, i);
    final id = key.substring(i + 1);
    if (scope.contains('::') || id.contains('::')) {
      throw FormatException('health target must not hold "::": $target');
    }
    if (HealthEntryStore.key(scope, id).length > 255) {
      throw const FormatException('health key longer than 255');
    }
    return (scope, id);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    final r = route(store, target);
    if (r == null) return _others.read(store, target);
    if (!await _boxExists(box)) return null;
    final raw = (await _openBox()).get(HealthEntryStore.key(r.$1, r.$2));
    return raw == null ? null : _plain(raw);
  }

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) async {
    final r = route(store, target);
    if (r == null) return _others.write(store, target, payload);
    await (await _openBox()).put(
      HealthEntryStore.key(r.$1, r.$2),
      Map<String, dynamic>.from(payload),
    );
    HealthEntryStore.changed();
  }

  @override
  Future<void> delete(StoreKind store, String target) async {
    final r = route(store, target);
    if (r == null) return _others.delete(store, target);
    if (!await _boxExists(box)) return;
    await (await _openBox()).delete(HealthEntryStore.key(r.$1, r.$2));
    HealthEntryStore.changed();
  }

  /// Hive gives nested maps as `Map<dynamic, dynamic>`; the gate compares
  /// and seals plain JSON.
  static Map<String, Object?> _plain(Map raw) => {
    for (final e in raw.entries) '${e.key}': _plainValue(e.value),
  };

  static Object? _plainValue(Object? v) => switch (v) {
    final Map m => _plain(m),
    final List l => [for (final x in l) _plainValue(x)],
    _ => v,
  };

  @override
  Future<void> putJournal(JournalEntry entry) => _others.putJournal(entry);
  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _others.getJournal(journalId);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _others.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _others.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _others.markStepDone(idempotencyKey, stepNo);
}

/// One gate write of a health day entry.
class HealthEntryWrite {
  const HealthEntryWrite({
    required this.ownerRef,
    required this.idempotencyKey,
    required this.op,
    required this.recordId,
    required this.source,
    required this.occurredAt,
    this.entry,
  });

  /// `'guest'` or `'acct:<scope>'`; the active scope must be its.
  final String ownerRef;
  final String idempotencyKey;

  /// create, update (in place under [recordId]) or delete.
  final WriteOp op;
  final String recordId;
  final WriteSource source;
  final DateTime occurredAt;

  /// The entry as the store holds it (`DailyEntry.toJson()`); its `id` is
  /// set to [recordId]. Null only for delete.
  final Map<String, Object?>? entry;
}

class HealthEntryWrites {
  HealthEntryWrites({
    StoreExecutor? Function()? executor,
    String Function()? scope,
    DateTime Function()? clock,
  }) : _executor = executor ?? (() => TrackerEntryGateWriter.executor),
       _scope = scope ?? ScopeService.currentScope,
       _clock = clock;

  final StoreExecutor? Function() _executor;
  final String Function() _scope;
  final DateTime Function()? _clock;

  static String _scopeOf(String ownerRef) => ownerRef == 'guest'
      ? ScopeService.guestScope
      : ownerRef.startsWith('acct:')
      ? ownerRef.substring('acct:'.length)
      : '';

  /// The entry [id] of [ownerRef] as it is stored now; null when there is
  /// none, no gate, or another account is signed in.
  Future<Map<String, Object?>?> stored(String ownerRef, String id) async {
    final ex = _executor();
    final scope = _scope();
    if (ex == null || _scopeOf(ownerRef) != scope) return null;
    return ex.read(StoreKind.hive, HealthEntryHiveExecutor.target(scope, id));
  }

  /// ONE journaled write of [w] (see the file head). The scope is taken once,
  /// here; the target carries it.
  Future<WriteResult> write(HealthEntryWrite w) async {
    // No gate first: the caller then writes the old way, with its own
    // account checks.
    final ex = _executor();
    if (ex == null || JournaledWriters.current == null) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHealthEntryNoGate,
      );
    }
    final scope = _scope();
    if (ownerRefForScope(scope) != w.ownerRef ||
        _scopeOf(w.ownerRef) != scope) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHealthEntryForeignOwner,
      );
    }
    if (w.op != WriteOp.delete && !await HealthValueConsent.given(scope)) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHealthValueNotAllowed,
      );
    }
    final target = HealthEntryHiveExecutor.target(scope, w.recordId);
    final Map<String, Object?> payload;
    if (w.op == WriteOp.delete) {
      payload = const {};
    } else {
      final e = w.entry;
      if (e == null) {
        return const WriteResult(
          status: WriteStatus.rejected,
          error: 'no_entry',
        );
      }
      final json = <String, Object?>{...e, 'id': w.recordId};
      if (w.op == WriteOp.update) {
        final saved = await ex.read(StoreKind.hive, target);
        if (saved == null) {
          return const WriteResult(
            status: WriteStatus.rejected,
            error: 'not_found',
          );
        }
        json['source'] = saved['source'] ?? json['source'];
        json['createdAt'] = saved['createdAt'] ?? json['createdAt'];
        final oldMeta = saved['meta'];
        final newMeta = e['meta'];
        json['meta'] = {
          if (oldMeta is Map) ...oldMeta,
          if (newMeta is Map) ...newMeta,
        };
      }
      payload = HealthEntryHiveExecutor._plain(json);
    }
    return GateWrites.steps(
      StepsWriteRequest(
        kind: kHealthEntryKind,
        op: w.op,
        recordId: w.recordId,
        ownerRef: w.ownerRef,
        source: w.source,
        occurredAt: w.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: w.idempotencyKey,
        steps: [
          WriteStep(
            stepNo: 0,
            store: StoreKind.hive,
            op: w.op,
            target: target,
            payload: payload,
          ),
        ],
      ),
      ex,
      clock: _clock,
    );
  }
}
