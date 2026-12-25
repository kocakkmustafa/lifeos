/// L2-093 — the money and health entries a person saved, read for the search
/// where the screens read them: the movements of `finance_transactions`
/// (owner column equal to the owner, not deleted) and the day entries of
/// `health_daily_entries` (keys of the signed-in scope only, an entry whose
/// erasure began left out). Each becomes a [RecordRow] of its kind that
/// exists only in memory; the stores are only read: nothing is written,
/// moved, adopted or deleted, and no box is opened that is not open.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Source ref prefix of an old health day entry (never filled into the
/// record table: the box is a protected source of the copy).
const String kOldHealthSourcePrefix = 'hive/health_daily_entries/';

/// Tracker types of the day entries whose metric the record table names
/// otherwise (`TrackerTypes.hydrationMl`, `TrackerTypes.sleepTstMin`; the
/// data layer does not read the feature that holds them, a test keeps them
/// equal). Sleep is kept in minutes and named in hours.
const String kOldWaterType = 'hydration_ml';
const String kOldSleepType = 'sleep_tst_min';

final RegExp _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

class OldEntriesSearchSource implements SearchRecordSource {
  OldEntriesSearchSource(
    this._db, {
    String Function()? scope,
    Box<Map>? Function()? healthBox,
  }) : _scope = scope ?? ScopeService.currentScope,
       _healthBox = healthBox ?? _openHealthBox;

  final AppDatabase _db;
  final String Function() _scope;
  final Box<Map>? Function() _healthBox;

  static Box<Map>? _openHealthBox() => Hive.isBoxOpen(HealthEntryStore.boxName)
      ? Hive.box<Map>(HealthEntryStore.boxName)
      : null;

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    // The health box shows the signed-in scope only: read before the money
    // await, so an account switch cannot fall between check and read.
    final health = _healthOf(owner);
    final money = await _moneyOf(owner);
    return [...money, ...health];
  }

  @override
  Future<String> stampOf(String owner) async {
    final rows = await recordsOf(owner);
    // FNV-1a, 64 bit, over every field a document is built from.
    var hash = 0xcbf29ce484222325;
    void add(String value) {
      for (final unit in value.codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
      hash = (hash ^ 0x1f) * 0x100000001b3;
    }

    for (final r in rows) {
      add(r.id);
      add(r.localDay);
      add(r.payload);
    }
    return 'old|${rows.length}|$hash';
  }

  Future<List<RecordRow>> _moneyOf(String owner) async {
    final erasing = _erasing(owner);
    final rows = await _db
        .customSelect(
          'SELECT id, date, type, amount, category, note, created_at '
          'FROM finance_transactions WHERE owner_ref = ? '
          'AND deleted_at IS NULL ORDER BY id',
          variables: [Variable.withString(owner)],
          readsFrom: {_db.financeTransactions},
        )
        .get();
    final out = <RecordRow>[];
    for (final r in rows) {
      final id = r.read<String>('id');
      if (erasing.contains(id)) continue;
      final date = r.read<String>('date');
      final day = date.length >= 10 ? date.substring(0, 10) : date;
      if (!_day.hasMatch(day)) continue;
      final at = r.read<DateTime>('created_at').millisecondsSinceEpoch;
      out.add(
        _row(
          id: '$kOldMoneyRefPrefix$id',
          owner: owner,
          sourceRef: '$kOldMoneySourcePrefix$id',
          kind: kKindMovement,
          day: day,
          at: at,
          payload: {
            'amount': r.read<double>('amount'),
            'txType': r.read<String>('type'),
            'category': r.read<String>('category'),
            'note': r.read<String>('note'),
          },
        ),
      );
    }
    return out;
  }

  List<RecordRow> _healthOf(String owner) {
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const [];
    final box = _healthBox();
    if (box == null) return const [];
    final out = <RecordRow>[];
    // keysOf leaves out other scopes and entries whose erasure began.
    for (final key in HealthEntryStore.keysOf(box, scope)) {
      final raw = box.get(key);
      if (raw == null) continue;
      final row = _healthRow(owner, Map<String, Object?>.from(raw));
      if (row != null) out.add(row);
    }
    out.sort((a, b) => a.id.compareTo(b.id));
    return out;
  }

  /// A day entry of the person (`DailyEntry`); a day summary of the phone's
  /// health app (no tracker type) is a copy of the phone's data, not an
  /// entry, and is not read.
  RecordRow? _healthRow(String owner, Map<String, Object?> e) {
    final id = e['id'];
    final type = e['trackerType'];
    final value = e['value'];
    final module = e['module'] ?? 'health';
    if (id is! String || id.isEmpty || type is! String || type.isEmpty) {
      return null;
    }
    if (value is! num || !value.isFinite || module != 'health') return null;
    final date = DateTime.tryParse('${e['date']}');
    if (date == null) return null;
    final day =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final created = DateTime.tryParse('${e['createdAt']}') ?? date;
    final unit = e['unit'];
    final payload = switch (type) {
      kOldWaterType => {'metric': 'water_ml', 'unit': 'ml', 'value': value},
      kOldSleepType => {
        'metric': 'sleep_hours',
        'unit': 'h',
        'value': value / 60,
      },
      _ => {
        'metric': type,
        if (unit is String && unit.isNotEmpty) 'unit': unit,
        'value': value,
      },
    };
    return _row(
      id: '$kOldHealthRefPrefix$id',
      owner: owner,
      sourceRef: '$kOldHealthSourcePrefix$id',
      kind: kKindMeasurement,
      day: day,
      at: created.millisecondsSinceEpoch,
      payload: payload,
    );
  }

  /// Ids whose erasure began and did not end, for the signed-in owner.
  Set<String> _erasing(String owner) {
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const {};
    return CaptureEraseIntents.pendingEntryIds(scope);
  }

  static RecordRow _row({
    required String id,
    required String owner,
    required String sourceRef,
    required String kind,
    required String day,
    required int at,
    required Map<String, Object?> payload,
  }) => RecordRow(
    id: id,
    ownerRef: owner,
    sourceRef: sourceRef,
    kind: kind,
    kindVersion: 2,
    occurredAt: at,
    recordedAt: at,
    localDay: day,
    utcOffsetMinutes: 0,
    source: RegistrySource.userStated.name,
    revision: 1,
    deleted: false,
    payload: jsonEncode(payload),
  );
}
