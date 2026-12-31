/// L2-080 — corrects or deletes ONE saved record that is stored as one value
/// under its id (lab value, medicine, stress result, habit, goal, gratitude line, film or
/// book), from the list that shows it, and takes that change back.
///
/// The value is read again right before the write; the undo puts the earlier
/// value back only while the record still stands as this change left it.
library;

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';

/// Where one record is stored. Made at the tap: it stays with the account
/// whose list was tapped.
class SavedValueSlot {
  SavedValueSlot._(this.id, this._read, this._write, {this._health = false})
    : _scope = ScopeService.currentScope();

  final String id;
  final String _scope;
  final _lifetime = PrivateDataLifetime();

  /// A new value needs the consent (L2-173).
  final bool _health;

  /// The account of the tap is still the one signed in, and its data was not
  /// wiped since.
  bool get _mine =>
      ScopeService.currentScope() == _scope && _lifetime.isCurrent;

  /// The stored value; null when there is none.
  final Future<Object?> Function() _read;

  /// Stores the value; null takes the record away.
  final Future<void> Function(Object? value) _write;

  static Map<String, dynamic> _map(Object? v) =>
      Map<String, dynamic>.from(v! as Map);

  static SavedValueSlot _inView(
    OwnedView<Map> view,
    String id, {
    bool health = false,
  }) => SavedValueSlot._(
    id,
    () async {
      await view.open();
      return view.get(id);
    },
    (v) => BackupLifecycle.run(
      (_) => v == null ? view.delete(id) : view.put(id, _map(v)),
    ),
    health: health,
  );

  /// One row of the list [field] in the record [at] of [view]. Every other
  /// row, also one this version cannot read, stays as it is stored.
  static SavedValueSlot _inList(
    OwnedView<Map> view,
    String at,
    String field,
    String id, {
    bool health = false,
  }) {
    var place = 0;
    List<Object?> rows() => switch (view.get(at)?[field]) {
      final List<Object?> l => l,
      _ => const [],
    };
    int find(List<Object?> l) => l.indexWhere((e) => e is Map && e['id'] == id);
    return SavedValueSlot._(
      id,
      () async {
        await view.open();
        final l = rows();
        final i = find(l);
        if (i < 0) return null;
        place = i;
        return l[i];
      },
      (v) => BackupLifecycle.run((_) async {
        final whole = view.get(at);
        if (whole == null) throw StateError('The list is gone');
        final l = [...rows()];
        final i = find(l);
        if (i >= 0) l.removeAt(i);
        if (v != null) {
          l.insert((i >= 0 ? i : place).clamp(0, l.length), _map(v));
        }
        await view.put(at, {..._map(whole), field: l});
      }),
      health: health,
    );
  }

  factory SavedValueSlot.lab(String id) => _inView(
    BloodworkEntryStore.store.view(ScopeService.currentScope()),
    id,
    health: true,
  );

  factory SavedValueSlot.medicine(String id) => _inList(
    HealthRecordsStore.store.view(ScopeService.currentScope()),
    'health_meds_management',
    'list',
    id,
    health: true,
  );

  /// A result of the stress questionnaire.
  factory SavedValueSlot.pss10(String id) => _inList(
    HealthRecordsStore.store.view(ScopeService.currentScope()),
    'pss10_list',
    'list',
    id,
    health: true,
  );

  factory SavedValueSlot.quarterGoal(String planId, String goalId) => _inList(
    OwnedRecordStores.quarterlyPlans.view(ScopeService.currentScope()),
    planId,
    'goals',
    goalId,
  );

  /// The mark of a habit on one day.
  factory SavedValueSlot.habitDay(String logKey) => _inView(
    OwnedRecordStores.habitLogs.view(ScopeService.currentScope()),
    logKey,
  );

  /// A habit with the days it was done: both go, both come back.
  factory SavedValueSlot.habit(String id) {
    final scope = ScopeService.currentScope();
    final habits = OwnedRecordStores.habits.view(scope);
    final days = OwnedRecordStores.habitLogs.view(scope);
    Map<String, Map> marks() => {
      for (final MapEntry(:key, :value) in days.records.entries)
        if (key.startsWith('${id}_')) key: value,
    };
    return SavedValueSlot._(
      id,
      () async {
        await habits.open();
        await days.open();
        final habit = habits.get(id);
        return habit == null ? null : {'habit': habit, 'days': marks()};
      },
      (v) => BackupLifecycle.run((_) async {
        final value = v == null ? null : _map(v);
        final wanted = {...?(value?['days'] as Map<String, Map>?)};
        if (value == null) {
          await habits.delete(id);
        } else {
          await habits.put(id, _map(value['habit']));
        }
        // Only with the habit itself: a day marked meanwhile stays.
        if (value == null) {
          for (final key in marks().keys) {
            await days.delete(key);
          }
        }
        for (final MapEntry(:key, :value) in wanted.entries) {
          if (!ScopeKeyMove.deepEq(days.get(key), value)) {
            await days.put(key, value);
          }
        }
      }),
    );
  }

  /// The line [line] (0 to 2) of [day]; an empty line is none.
  factory SavedValueSlot.gratitude(String day, int line) {
    const store = GratitudeJournalStore();
    return SavedValueSlot._(
      'gratitude:$day',
      () async {
        final text = (await store.readDay(day))[line];
        return text.trim().isEmpty ? null : text;
      },
      (v) async {
        final lines = [...await store.readDay(day)];
        lines[line] = v as String? ?? '';
        await store.writeDay(day, lines);
      },
    );
  }

  /// A film, book, game or hobby.
  factory SavedValueSlot.lifestyle(String id) {
    final scope = HiveService.currentScope();
    return SavedValueSlot._(
      id,
      () async => HiveService.readTrackerRecordInScope('lifestyle', scope, id),
      (v) => v == null
          ? LifestyleGateWriter.erase(id)
          : LifestyleGateWriter.write(id, _map(v)),
    );
  }

  /// Writes what [edit] makes of the stored value: null takes the record
  /// away. A record that is gone is given as null and is not made again.
  Future<RecordChangeAnswer> _change(
    Object? Function(Object before) edit,
    void Function() changed,
  ) => RecordErasureHook.guard([id], () async {
    const no = RecordChangeAnswer.notDone();
    if (!_mine) return no;
    final before = await _read();
    if (before == null) return no;
    final after = edit(before);
    if (ScopeKeyMove.deepEq(before, after)) return no;
    if (!await _put(after, orElse: before)) return no;
    changed();
    return RecordChangeAnswer(
      RecordChange.done,
      undo: () => RecordErasureHook.guard([id], () async {
        if (!_mine) return RecordChange.notDone;
        final now = await _read();
        if (!ScopeKeyMove.deepEq(now, after)) return RecordChange.changedSince;
        final back = await HealthValueConsent.kept(
          () => _put(before, orElse: now),
        );
        if (!back) return RecordChange.notDone;
        changed();
        return RecordChange.done;
      }),
    );
  });

  /// False when nothing was changed: a write that broke off is taken back.
  Future<bool> _put(Object? value, {required Object? orElse}) async {
    // Asked again: the read before this waited.
    if (!_mine) return false;
    try {
      await _write(value);
      return true;
    } catch (e) {
      debugPrint('SavedValueSlot: not written: ${e.runtimeType}');
      if (ScopeKeyMove.deepEq(await _read(), value)) return true;
      if (_mine) await HealthValueConsent.kept(() => _write(orElse));
      return false;
    }
  }

  /// [changed] is told after the change and after its undo.
  Future<RecordChangeAnswer> delete({required void Function() changed}) =>
      _change((_) => null, changed);

  /// Sets [fields] of the stored record; every other field stays.
  Future<RecordChangeAnswer> correct(
    Map<String, Object?> fields, {
    required void Function() changed,
  }) async => _health && !await HealthValueConsent.given(_scope)
      ? const RecordChangeAnswer.refused()
      : _change((v) => {..._map(v), ...fields}, changed);

  /// Sets the name of a habit; its days stay.
  Future<RecordChangeAnswer> renameHabit(
    String name, {
    required void Function() changed,
  }) => _change((v) {
    final whole = _map(v);
    return {
      ...whole,
      'habit': {..._map(whole['habit']), 'name': name},
    };
  }, changed);

  /// Sets the text of a line.
  Future<RecordChangeAnswer> correctText(
    String text, {
    required void Function() changed,
  }) => _change((_) => text.trim(), changed);
}
