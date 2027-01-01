/// L2-093 — the words a person typed that live only in the brain database,
/// read for the record search: the day's mood with its note and gratitude
/// line, what they wrote at setup about their health (illnesses, allergies,
/// medicines, supplements), who they are and want to be, and the goals they
/// stated or set, and the day totals of trainings and steps told in the chat.
/// Event cells, which only earlier versions wrote, are found by
/// every word they hold and have no screen to lead to.
///
/// Read through the brain's own session ([BrainStore.session]): the owner
/// rule of the brain is applied there (a cell stamped with another owner is
/// never seen; an unstamped cell of an earlier version only by the owner the
/// device-level claim names, the rule the handover uses for unclaimed values;
/// the per-owner ids are turned back into logical ids). Only the signed-in
/// owner is read. A mood whose erasure began is left out. Only reads:
/// nothing is written, moved, claimed or deleted.
library;

import 'dart:convert';

import 'package:lifeos/core/search/old_row_words.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';

/// Ref prefix of a brain cell's document: `brain:<logical id>`.
const String kBrainRefPrefix = 'brain:';

/// Ref prefix of an event cell of an earlier version.
const String kBrainEventRefPrefix = 'brainevent:';

/// The day totals told in the chat that no other store keeps, with the unit
/// they are kept in.
const Map<String, String> _dayTotalUnits = {'workout': 'min', 'steps': 'steps'};
final Set<String> kBrainDayTotalKinds = _dayTotalUnits.keys.toSet();

/// Entity kinds the person typed about their health at setup.
const Set<String> kBrainHealthKinds = {
  'disease',
  'allergy',
  'medication',
  'supplement',
};

/// Concept kinds that are the person's own sentence about themselves.
const Set<String> kBrainSelfKinds = {'current_self', 'dream_self'};

/// Goal kinds whose title the person typed.
const Set<String> kBrainGoalKinds = {'stated_goal', 'timed_goal'};

/// The domains of a goal that name an area of the search by themselves.
const Set<LifeDomain> _areasOfGoals = {
  LifeDomain.health,
  LifeDomain.finance,
  LifeDomain.education,
};

class BrainSearchSource implements SearchRecordSource {
  BrainSearchSource({
    BrainStore? Function()? store,
    String Function()? scope,
    List<CaptureEraseIntent>? Function(String scope)? erasing,
  }) : _store = store ?? (() => BrainStore.current),
       _scope = scope ?? ScopeService.currentScope,
       _erasing = erasing ?? CaptureEraseIntents.pendingNow;

  final BrainStore? Function() _store;
  final String Function() _scope;
  final List<CaptureEraseIntent>? Function(String scope) _erasing;

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const [];
    final store = _store();
    if (store == null) return const [];
    // Read before any await: the session and the erase intents of this
    // scope, so an account switch cannot fall between them.
    final session = store.session;
    if (session.ownerRef != owner) return const [];
    final erasing = _erasing(scope);
    // Unreadable erasures: nothing whose erasure may have begun is shown.
    if (erasing == null) return const [];
    final repo = session.repository;
    final cells = [
      ...await repo.queryCells(family: CellFamily.measurement, kind: 'mood'),
      for (final kind in kBrainDayTotalKinds)
        ...await repo.queryCells(family: CellFamily.measurement, kind: kind),
      ...await repo.queryCells(family: CellFamily.entity),
      ...await repo.queryCells(family: CellFamily.concept),
      ...await repo.queryCells(family: CellFamily.goal),
      ...await repo.queryCells(family: CellFamily.event),
    ];
    session.checkCurrent();
    final out = <RecordRow>[];
    final seen = <String>{};
    for (final cell in cells) {
      final row = _rowOf(cell, owner, erasing);
      if (row == null) continue;
      // The same words typed twice at setup (the first questions and the
      // identity questions both keep them) are found once.
      final key = cell.family == CellFamily.entity
          ? '${cell.kind}|${searchFold(cell.label.trim())}'
          : row.id;
      if (seen.add(key)) out.add(row);
    }
    return out;
  }

  RecordRow? _rowOf(Cell cell, String owner, List<CaptureEraseIntent> erasing) {
    final label = cell.label.trim();
    final String kind;
    final Map<String, Object?> payload;
    switch (cell.family) {
      case CellFamily.measurement when cell.kind == 'mood':
        final day = _localDay(cell.occurredAt);
        final rev = cell.recordedAt.millisecondsSinceEpoch;
        if (erasing.any(
          (x) =>
              x.kind == 'mood' &&
              x.day == day &&
              (x.cellRev == null || x.cellRev == rev),
        )) {
          return null;
        }
        final value = cell.data['value'];
        kind = kKindMeasurement;
        payload = {
          'metric': 'mood',
          if (value is num && value.isFinite) 'value': value,
          if (_text(cell.data['note']) case final String n) 'note': n,
          if (_text(cell.data['gratitude']) case final String g) 'text': g,
        };
      case CellFamily.measurement
          when kBrainDayTotalKinds.contains(cell.kind) &&
              cell.data['source'] == 'quick_capture':
        // The share of the day's entries is found on the entries themselves.
        final value = cell.data['value'];
        if (value is! num || !value.isFinite) return null;
        final told = value - storyShareOf(cell);
        if (told <= 1e-6) return null;
        kind = kKindMeasurement;
        payload = {
          'metric': cell.kind,
          'unit': _dayTotalUnits[cell.kind],
          'value': told == told.roundToDouble() ? told.round() : told,
        };
      case CellFamily.entity
          when kBrainHealthKinds.contains(cell.kind) &&
              cell.domain == LifeDomain.health &&
              label.isNotEmpty:
        kind = kKindMeasurement;
        payload = {'name': label};
      case CellFamily.concept
          when kBrainSelfKinds.contains(cell.kind) && label.isNotEmpty:
        kind = kKindMemory;
        payload = {'text': label};
      case CellFamily.goal
          when kBrainGoalKinds.contains(cell.kind) && label.isNotEmpty:
        kind = kKindIntent;
        // Under `name`, never `title`: the title of an education record is
        // its course, found with the sensitive areas off; a typed goal is
        // free words and needs every area.
        payload = {
          'name': label,
          if (_areasOfGoals.contains(cell.domain))
            'moduleType': cell.domain.name,
        };
      case CellFamily.event:
        final words = {
          if (label.isNotEmpty) label,
          ...archiveWords({...cell.data}..remove(BrainCellOwnership.ownerKey)),
        };
        if (words.isEmpty) return null;
        kind = kKindMemory;
        payload = {'text': words.join('\n')};
      default:
        return null;
    }
    final at = cell.occurredAt.millisecondsSinceEpoch;
    return RecordRow(
      id: cell.family == CellFamily.event
          ? '$kBrainEventRefPrefix${cell.id}'
          : '$kBrainRefPrefix${cell.id}',
      ownerRef: owner,
      sourceRef: 'brain/${cell.id}',
      kind: kind,
      kindVersion: kind == kKindMemory ? 1 : 2,
      occurredAt: at,
      recordedAt: cell.recordedAt.millisecondsSinceEpoch,
      localDay: _localDay(cell.occurredAt),
      utcOffsetMinutes: 0,
      source: RegistrySource.userStated.name,
      revision: 1,
      deleted: false,
      payload: jsonEncode(payload),
    );
  }

  /// The rows themselves, hashed: the brain holds few typed cells, and a
  /// changed note moves it.
  @override
  Future<String> stampOf(String owner) async {
    final rows = await recordsOf(owner);
    var hash = 0xcbf29ce484222325;
    for (final r in rows) {
      for (final unit in '${r.id}\u0000${r.payload}\u0000'.codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
    }
    return 'brain|${rows.length}|$hash';
  }
}

String? _text(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;

String _localDay(DateTime at) {
  final d = at.toLocal();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
