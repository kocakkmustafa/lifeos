/// L2-132: one run of the sync of records (contract L2-127 part 2, section 5).
///
/// First what was erased for good, then everything the server has that is new,
/// then what was written here, then the same things under two ids, and last
/// what the server lacks. Each step is a transaction of its own, so a run may
/// end anywhere: the next one goes on from what is written down.
library;

import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import 'package:lifeos/core/storage/erased_record_copies.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_read_place.dart' show kReadAllEvery;
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/record_sync_server.dart';
import 'package:lifeos/core/sync/record_sync_session.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/core/sync/sync_send_queue.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/record_sync_store.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart'
    show idsErasedWith;
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// How the records of an account stand after a run.
final class RecordSyncResult {
  const RecordSyncResult({this.errorCode, this.waitsForUpdate = false});

  /// A fixed code when something waits because of a fault.
  final String? errorCode;

  /// The server holds records of a newer app.
  final bool waitsForUpdate;
}

final class RecordSyncEngine {
  RecordSyncEngine({
    required this.store,
    required this.phone,
    required this.forms,
    required this.server,
    required this.key,
    required this.keyVersion,
    required this.local,
    required this.manual,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  final RecordSyncStore store;

  /// The id of this installation.
  final String phone;
  final Set<String> forms;
  final RecordSyncServer server;
  final SecretKey key;
  final int keyVersion;

  /// Runs one local step inside the run; it throws when the run is over.
  final Future<T> Function<T>(Future<T> Function() step) local;
  final bool manual;
  final int Function() _nowMs;

  static const _batch = 100;

  /// A conflict is weighed again at once this often; then the next run does.
  static const _rounds = 4;

  /// Rows that could not be read and hold the place where it is.
  bool _unreadable = false;

  /// Rows of a newer app that were passed over since everything was read.
  int _newer = 0;

  /// Rows the screens show were written by this run.
  bool rowsChanged = false;

  Future<T> _step<T>(Future<T> Function(RecordSyncSession s) action) =>
      local(() async {
        var erased = false, changed = false;
        final result = await store.db.transaction(() async {
          final place = await store.openPlace(phone);
          final s = RecordSyncSession(
            store,
            deviceId: place.deviceId,
            forms: forms,
            nowMs: _nowMs(),
          );
          final result = await action(s);
          await s.finish();
          erased = s.erasedSomething;
          changed = s.rowsChanged;
          return result;
        });
        if (changed) rowsChanged = true;
        if (erased) await ErasedRecordCopies.purge();
        return result;
      });

  /// What this app can read, and the forms that take part: when it grows, rows
  /// that were passed over have to be read.
  String get _able => jsonEncode([
    [...forms]..sort(),
    for (final f in kRecordSyncForms)
      if (forms.contains(f.form)) '${f.form}:${f.formats}',
    SyncRecordFormat.recordFormat,
  ]);

  Future<RecordSyncResult> run() async {
    final place = await local(
      () => store.db.transaction(() => store.openPlace(phone)),
    );
    await _eraseHere();
    await _eraseThere();
    final goesOn = place.forms == _able && place.readUpTo > 0;
    _newer = goesOn ? place.newer : 0;
    await _pull(goesOn ? place.readUpTo : 0);
    final now = _nowMs();
    final everything =
        manual ||
        place.allReadAt == 0 ||
        now < place.allReadAt ||
        now - place.allReadAt >= kReadAllEvery.inMilliseconds;
    if (everything) await _compareAll(place);
    await _captureAll();
    for (var round = 0; round < _rounds; round++) {
      await _meetAll();
      if (!await _sendAll(firstRound: round == 0)) break;
    }
    await _meetAll();
    await local(
      () => store.setPlace(
        ranAt: now,
        allReadAt: everything ? now : null,
        newer: _newer,
      ),
    );
    final waiting = await store.waiting(forms);
    final queue = SyncSendQueue({
      for (final reason in waiting.keys)
        reason: SyncSendWait(
          kind: 'record',
          at: 0,
          reason:
              SyncSendReason.values.asNameMap()[reason] ??
              SyncSendReason.refused,
        ),
    });
    return RecordSyncResult(
      errorCode:
          queue.errorCode ??
          (_unreadable ? SyncSendReason.unreadable.errorCode : null),
      waitsForUpdate: _newer > 0 || queue.has(SyncSendReason.newerFormat),
    );
  }

  /// Erases the record [id] for good, with all that became part of it: here at
  /// once, on the server and on the other phones with the next runs. Answers
  /// with the ids.
  Future<Set<String>> erase(String id) async {
    final ids = await local(
      () async => idsErasedWith(id, await store.mergedInto()),
    );
    // First the marks: what comes back meanwhile is refused.
    await local(
      () => HiveService.writePermanentErasures({
        for (final id in ids) id: 'record',
      }),
    );
    await _step((s) async {
      for (final id in ids) {
        await s.eraseForGood(id);
      }
    });
    return ids;
  }

  // -------------------------------------------------------------------------

  /// The marks of the account were read before this run (they stand with those
  /// of the trackers); what they name goes here too.
  Future<void> _eraseHere() async {
    final ids = [
      for (final m in HiveService.readTombstones())
        if (m['permanent'] == true && m['entityType'] == 'record')
          if (m['id'] case final String id) id,
    ];
    for (var i = 0; i < ids.length; i += _batch) {
      await _step((s) async {
        for (final id in ids.skip(i).take(_batch)) {
          await s.of(id);
        }
      });
    }
  }

  Future<void> _eraseThere() async {
    while (true) {
      final ids = await store.toErase(limit: _batch);
      if (ids.isEmpty) return;
      // False: something of it is still there, for instance a row that came
      // meanwhile. It is asked again with the next run.
      if (!await server.erase(ids)) return;
      await _step((s) async {
        for (final id in ids) {
          await s.erasedThere(id);
        }
      });
    }
  }

  Future<void> _pull(int from) async {
    var after = from;
    // The place never passes a row that may be readable later.
    var held = false;
    while (true) {
      final rows = await server.page(after);
      if (rows.isEmpty) break;
      final unread = await _take(rows);
      after = rows.last['change_seq'] as int;
      final first = [
        for (final r in rows)
          if (unread.contains(r['id'])) r['change_seq'] as int,
      ].firstOrNull;
      if (!held) {
        held = first != null;
        await local(
          () => store.setPlace(
            readUpTo: first == null ? after : first - 1,
            newer: _newer,
            forms: _able,
          ),
        );
      }
    }
    await local(() => store.setPlace(forms: _able, newer: _newer));
  }

  /// Opens those of [rows] this phone does not have and weighs them; answers
  /// with the ids that could not be read now.
  Future<Set<String>> _take(List<SealedRow> rows) async {
    final known = await store.versionsOf([for (final r in rows) '${r['id']}']);
    final opened = <RemoteRecord>[
      for (final r in rows)
        if (known[r['id']] != RecordSyncServer.versionOf(r) &&
            !HiveService.isPermanentlyErased('${r['id']}'))
          await server.open(r),
    ];
    if (opened.isEmpty) return const {};
    final back = await _step((s) => s.isSetBack(opened));
    if (back) await local(store.newName);
    await _step((s) async {
      for (final r in opened) {
        await s.weigh(r);
      }
    });
    final unread = <String>{};
    for (final r in opened) {
      if (r.refusal == SyncRefusal.updateApp) _newer++;
      if (r.refusal == SyncRefusal.tryAgain) unread.add(r.id);
    }
    if (unread.isNotEmpty) _unreadable = true;
    return unread;
  }

  /// Holds every version of the server against the ones this phone knows. It
  /// finds what the place does not tell: a row the server lost, or one numbered
  /// below the place.
  Future<void> _compareAll(RecordSyncPlace place) async {
    final there = await server.versions();
    final here = await store.knownThere();
    final other = [
      for (final e in there.entries)
        if (here[e.key] != e.value) e.key,
    ];
    _newer = 0;
    for (var i = 0; i < other.length; i += _batch) {
      await _take(await server.byIds(other.skip(i).take(_batch).toList()));
    }
    final gone = [
      for (final id in here.keys)
        if (!there.containsKey(id)) id,
    ];
    final away = isOfflineBeyondTombstoneRetention(
      lastSyncEpochMs: place.ranAt,
      nowEpochMs: _nowMs(),
    );
    for (var i = 0; i < gone.length; i += _batch) {
      await _step((s) async {
        for (final id in gone.skip(i).take(_batch)) {
          await s.isGoneThere(id, hold: away);
        }
      });
    }
  }

  Future<void> _captureAll() => _each(
    (after) => store.unseen(forms, after: after, limit: _batch),
    (s, id) => s.of(id),
  );

  /// Until nothing is left to meet; two rules that answer each other for ever
  /// would end here and go on with the next run.
  Future<void> _meetAll() async {
    for (var round = 0; round < 2 * _rounds; round++) {
      final some = await _each(
        (after) => store.toMeet(after: after, limit: _batch),
        (s, id) => s.meet(id),
      );
      if (!some) return;
    }
  }

  Future<bool> _each(
    Future<List<String>> Function(String after) ids,
    Future<void> Function(RecordSyncSession s, String id) action,
  ) async {
    var after = '', some = false;
    while (true) {
      final next = await ids(after);
      if (next.isEmpty) return some;
      some = true;
      after = next.last;
      await _step((s) async {
        for (final id in next) {
          await action(s, id);
        }
      });
    }
  }

  /// Sends what waits; true when a row was another one than expected and its
  /// record has to be looked at once more.
  Future<bool> _sendAll({required bool firstRound}) async {
    var after = '';
    final moved = <String>[];
    while (true) {
      final ids = await store.toSend(
        forms,
        after: after,
        limit: EncryptedSyncRepository.maxBulkRows,
        now: manual && firstRound ? null : _nowMs(),
      );
      if (ids.isEmpty) break;
      after = ids.last;
      final going = await _step(
        (s) async => [for (final id in ids) ?await s.toSend(id)],
      );
      moved
        ..addAll(
          await _insert([
            for (final w in going)
              if (w.over == null) w,
          ]),
        )
        ..addAll([
          for (final w in going)
            if (w.over != null)
              if (await _replace(w)) w.state.id,
        ]);
    }
    for (var i = 0; i < moved.length; i += _batch) {
      final ids = moved.skip(i).take(_batch).toList();
      final rows = await server.byIds(ids);
      await _take(rows);
      final there = {for (final r in rows) r['id']};
      await _step((s) async {
        for (final id in ids) {
          if (!there.contains(id)) await s.isGoneThere(id, hold: false);
        }
      });
    }
    return moved.isNotEmpty;
  }

  /// Ids the server has a row for already.
  Future<List<String>> _insert(List<RecordToSend> all) async {
    if (all.isEmpty) return const [];
    final Map<String, int?> stored;
    try {
      stored = await server.insert(all, key: key, keyVersion: keyVersion);
    } on Object catch (error) {
      final reason = _reasonOf(error);
      if (reason == null) rethrow;
      // One refused row refuses all of them: each alone says which.
      if (all.length == 1) {
        await _step((s) => s.waits(all.single.state.id, reason));
        return const [];
      }
      return [
        for (final w in all) ...await _insert([w]),
      ];
    }
    await _step((s) async {
      for (final w in all) {
        if (stored.containsKey(w.state.id)) {
          await s.stored(w, (revision: 1, change: stored[w.state.id]));
        }
      }
    });
    return [
      for (final w in all)
        if (!stored.containsKey(w.state.id)) w.state.id,
    ];
  }

  /// Whether the row was another one than expected.
  Future<bool> _replace(RecordToSend w) async {
    final ServerVersion? stored;
    try {
      stored = await server.replace(w, key: key, keyVersion: keyVersion);
    } on Object catch (error) {
      final reason = _reasonOf(error);
      if (reason == null) rethrow;
      await _step((s) => s.waits(w.state.id, reason));
      return false;
    }
    if (stored == null) return true;
    await _step((s) => s.stored(w, stored!));
    return false;
  }

  /// Only what the server said about one record lets the others go on.
  static SyncSendReason? _reasonOf(Object error) =>
      error is PostgrestException ? sendReasonOf(error) : null;
}
