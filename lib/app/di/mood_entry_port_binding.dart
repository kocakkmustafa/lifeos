/// L2-156 — the day's mood a source record (a Daylio entry) writes: the
/// brain's mood cell `mood:<yyyy-MM-dd>` the mood screen reads, written as
/// ONE journaled brain write under the item's key, so a retry answers
/// duplicate and the next read of the file knows the row (its journal row
/// and the cell's `sourceRef`). Bound by [bindMoodEntryPort] at start; the
/// strip that uses it stays off (`kSourceStrip`).
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

/// The cell's data key naming the source row it was written from.
const kMoodSourceRef = 'sourceRef';

class GateMoodEntryPort implements MoodEntryPort {
  GateMoodEntryPort({BrainStore? Function()? store, DateTime Function()? clock})
    : _store = store ?? (() => BrainStore.bound),
      _clock = clock ?? DateTime.now;

  final BrainStore? Function() _store;
  final DateTime Function() _clock;

  static String _cellId(String day) => 'mood:$day';

  static String _refOf(SourceRecordRef r) => '${r.sourceId}/${r.externalId}';

  static SourceRecordRef? _parseRef(Object? raw) {
    if (raw is! String) return null;
    final cut = raw.indexOf('/');
    if (cut <= 0 || cut == raw.length - 1) return null;
    return SourceRecordRef(
      sourceId: raw.substring(0, cut),
      externalId: raw.substring(cut + 1),
      readAt: DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static const _noGate = WriteResult(
    status: WriteStatus.rejected,
    error: kMeasureNoGate,
  );

  @override
  Future<WriteResult> writeMood(
    KindWriteContext c, {
    required int value,
    required String day,
    required SourceRecordRef source,
    String? note,
  }) async {
    final store = _store();
    if (store == null) return _noGate;
    final session = store.session;
    if (session.ownerRef != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kMeasureForeignOwner,
      );
    }
    final date = DateTime.tryParse(day);
    if (date == null || value < 1 || value > 5) {
      return const WriteResult(status: WriteStatus.rejected, error: 'value');
    }
    final id = _cellId(day);
    final ref = _refOf(source);
    final text = note?.trim() ?? '';
    // Decided on the cell stored at the write, inside the brain's one write
    // at a time; no record lock is held here: the gate takes the record's
    // lock itself (it is not re-entrant).
    Cell? build(Cell? existing) {
      // A create never writes over the day's mood: only the person's
      // "replace" (an update) does. The row's own retry goes on: the gate
      // answers its key as a duplicate.
      if (c.op == WriteOp.create &&
          existing != null &&
          existing.data[kMoodSourceRef] != ref) {
        return null;
      }
      final keptNote = existing?.data['note'];
      return Cell(
        id: id,
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'mood',
        label: 'Ruh hali',
        occurredAt: DateTime(date.year, date.month, date.day),
        recordedAt: _clock(),
        provenance: Provenance.userStated,
        data: <String, Object?>{
          // A replace keeps what the mood screen added (factors, gratitude)
          // and the day's words when the entry has none.
          if (existing != null)
            for (final k in const ['factors', 'gratitude'])
              if (existing.data[k] != null) k: existing.data[k],
          'value': value,
          if (text.isNotEmpty)
            'note': text
          else if (keptNote is String && keptNote.trim().isNotEmpty)
            'note': keptNote,
          'source': source.sourceId,
          kMoodSourceRef: ref,
        },
      );
    }

    try {
      final r = await session.upsertCellKeyed(
        id,
        build,
        idempotencyKey: c.key,
        source: c.source,
      );
      if (r == null) return _noGate;
      if (r.status == WriteStatus.rejected && r.error == kCellKeyedRefused) {
        return const WriteResult(
          status: WriteStatus.rejected,
          error: kMoodDayTaken,
        );
      }
      return r;
    } on StateError catch (e) {
      return WriteResult(status: WriteStatus.failed, error: e.message);
    } on Exception catch (e) {
      // A brain reset or an account switch while it ran, a foreign slot.
      return WriteResult(
        status: WriteStatus.failed,
        error: e.runtimeType.toString(),
      );
    }
  }

  @override
  Future<SavedMood?> moodOn(String ownerRef, String day) async {
    final store = _store();
    if (store == null) return null;
    final session = store.session;
    if (session.ownerRef != ownerRef) return null;
    final cell = await session.repository.cellById(_cellId(day));
    final v = cell?.data['value'];
    if (cell == null || v is! num) return null;
    return SavedMood(
      recordId: cell.id,
      day: day,
      value: v.toInt(),
      source: _parseRef(cell.data[kMoodSourceRef]),
    );
  }
}

/// Binds the port; the measure kind then tells and writes a source's mood.
void bindMoodEntryPort() {
  MoodEntryPorts.current = GateMoodEntryPort();
}
