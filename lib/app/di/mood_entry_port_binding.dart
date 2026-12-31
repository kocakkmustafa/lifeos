/// L2-156 — the day's mood a source record (a Daylio entry) or a sentence of
/// the chat writes: the brain's mood cell `mood:<yyyy-MM-dd>` the mood screen
/// reads, written as ONE journaled brain write under the item's key, so a
/// retry answers duplicate and the next read of the file knows the row (its
/// journal row and the cell's `sourceRef`). Bound by [bindMoodEntryPort] at
/// start; the strips that use it stay off (`kSourceStrip`, `kStorySlice`).
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show kStoryEntrySource;

class GateMoodEntryPort implements MoodEntryPort, MoodSettler {
  /// [embedder]: what [brainEmbedderProvider] gives, that is none today.
  GateMoodEntryPort({
    BrainStore? Function()? store,
    DateTime Function()? clock,
    BrainEmbedder embedder = const NoBrainEmbedder(),
  }) : _store = store ?? (() => BrainStore.current),
       _clock = clock ?? DateTime.now,
       _embedder = embedder;

  final BrainStore? Function() _store;
  final DateTime Function() _clock;
  final BrainEmbedder _embedder;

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

  static const _foreign = WriteResult(
    status: WriteStatus.rejected,
    error: kMeasureForeignOwner,
  );

  @override
  Future<WriteResult> writeMood(
    KindWriteContext c, {
    required int value,
    required String day,
    SourceRecordRef? source,
    String? note,
  }) async {
    final store = _store();
    if (store == null) return _noGate;
    final session = store.session;
    if (session.ownerRef != c.ownerRef) return _foreign;
    final date = DateTime.tryParse(day);
    if (date == null || value < 1 || value > 5) {
      return const WriteResult(status: WriteStatus.rejected, error: 'value');
    }
    if (!await HealthValueConsent.given()) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kHealthValueNotAllowed,
      );
    }
    // Decided on the cell stored at the write, inside the brain's one write
    // at a time and inside the lock of the day's record.
    return _answer(
      () => session.upsertCellKeyed(
        _cellId(day),
        (existing) => source == null
            ? _said(c, value, date, day, existing)
            : _ofSource(c, value, date, day, source, note, existing),
        idempotencyKey: c.key,
        source: c.source,
      ),
      refused: c.correction ? kMoodNotSaid : kMoodDayTaken,
    );
  }

  Cell? _ofSource(
    KindWriteContext c,
    int value,
    DateTime date,
    String day,
    SourceRecordRef source,
    String? note,
    Cell? existing,
  ) {
    final ref = _refOf(source);
    final text = note?.trim() ?? '';
    // A create never writes over the day's mood: only the person's
    // "replace" (an update) does. The row's own retry goes on: the gate
    // answers its key as a duplicate.
    if (c.op == WriteOp.create &&
        existing != null &&
        existing.data[kMoodSourceRef] != ref) {
      return null;
    }
    final keptNote = existing?.data['note'];
    return _cell(date, day, {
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
    });
  }

  /// A mood said in the chat. As the quick capture writes it: only the value
  /// is told, so the day's words and factors stay and the mood it replaces is
  /// kept under it. A correction changes nothing but the value.
  Cell? _said(
    KindWriteContext c,
    int value,
    DateTime date,
    String day,
    Cell? existing,
  ) {
    if (c.correction) {
      return existing == null || !_isSaid(existing)
          ? null
          : existing.copyWith(data: {...existing.data, 'value': value});
    }
    if (c.op == WriteOp.create && existing != null) {
      // Its own retry: the gate answers the key as a duplicate.
      return existing.data[kMoodSaidRecord] == c.recordId ? existing : null;
    }
    return _cell(
      date,
      day,
      moodDataReplacing(existing, {
        if (existing != null)
          for (final k in const ['note', 'gratitude', 'factors'])
            if (existing.data[k] != null) k: existing.data[k],
        'value': value,
        'source': kStoryEntrySource,
        if (c.op == WriteOp.create) kMoodSaidRecord: c.recordId,
      }),
    );
  }

  Cell _cell(DateTime date, String day, Map<String, Object?> data) => Cell(
    id: _cellId(day),
    family: CellFamily.measurement,
    domain: LifeDomain.health,
    kind: 'mood',
    label: 'Ruh hali',
    occurredAt: DateTime(date.year, date.month, date.day),
    recordedAt: _clock(),
    provenance: Provenance.userStated,
    data: data,
  );

  static bool _isSaid(Cell cell) => cell.data['source'] == kStoryEntrySource;

  @override
  Future<WriteResult> removeMood(
    KindWriteContext c, {
    required String day,
  }) async {
    final store = _store();
    if (store == null) return _noGate;
    final session = store.session;
    if (session.ownerRef != c.ownerRef) return _foreign;
    return _answer(
      () => session.removeCellKeyed(
        _cellId(day),
        // The mood it took the place of stands again, as when the search or
        // the eraser takes one. Words that came to the day since and are not
        // in that one would go along: refused.
        (cell) {
          final r = undoMood(cell, (m) => identical(m, cell) && _isSaid(m));
          return (allowed: r.state == MoodUndo.done, before: r.cell);
        },
        idempotencyKey: c.key,
        source: c.source,
      ),
      refused: kMoodNotSaid,
    );
  }

  /// The place of the day's mood in the search by meaning is of the words
  /// before a write or an undo: it goes, and what stands now takes it.
  @override
  Future<void> settleMood(String ownerRef, String day) async {
    final session = _store()?.session;
    if (session == null || session.ownerRef != ownerRef) return;
    final id = _cellId(day);
    await session.index.remove(id);
    final cell = await session.repository.cellById(id);
    if (cell == null) return;
    await BrainService(
      repo: session.repository,
      index: session.index,
      embedder: _embedder,
      checkCurrent: session.checkCurrent,
    ).indexAndLink(cell);
  }

  /// Runs one gate write; [refused] is the error of a refusal decided on the
  /// cell stored at the write.
  static Future<WriteResult> _answer(
    Future<WriteResult?> Function() write, {
    required String refused,
  }) async {
    try {
      final r = await write();
      if (r == null) return _noGate;
      if (r.status == WriteStatus.rejected && r.error == kCellKeyedRefused) {
        return WriteResult(status: WriteStatus.rejected, error: refused);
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
      said: _isSaid(cell),
    );
  }
}

/// Binds the port; the measure kind then tells and writes a source's mood and
/// a said one.
void bindMoodEntryPort() {
  MoodEntryPorts.current = GateMoodEntryPort();
}
