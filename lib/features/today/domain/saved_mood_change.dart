/// L2-080 — corrects or deletes the saved mood of ONE day, and takes that
/// change back. Without any release switch: a person must be able to correct
/// what the released chat and the mood screen saved.
///
/// The day has one mood cell. A correction changes nothing but its value. A
/// delete takes the mood with the words written in it, as the deletion from
/// the search does; a mood it had replaced stands again. The sentence it was
/// told with goes along. The undo gives back the whole cell. A mood told
/// since the list was read is another one and is never touched.
///
/// A mood that came from a file is deleted the same way and never corrected;
/// while its delete stands, the import leaves that day out ([fileMoodGone]).
library;

import 'package:flutter/foundation.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart'
    show MoodEntryPorts, MoodSettler;
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart'
    show CaptureCandidateRow;
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart'
    show kCellHoldsImported;
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/brain/story_day_cells.dart'
    show kStoryEntrySource;
import 'package:lifeos/features/today/domain/capture_sentences.dart';
import 'package:lifeos/features/today/domain/story_words.dart';
import 'package:uuid/uuid.dart';

/// The mood of a day as a list shows it, and whose it is.
typedef ShownMood = ({String owner, Cell cell});

class SavedMoodChange {
  SavedMoodChange(
    this._sentences, {
    required this._storyOffered,
    this._changed,
  });

  final CaptureSentences _sentences;

  /// The story's own history is offered: a mood said there is changed there.
  final bool Function() _storyOffered;

  /// Told after a change stands, so that open screens read again.
  final void Function()? _changed;

  static const _uuid = Uuid();
  static const _no = RecordChangeAnswer.notDone();

  static int? valueOf(Cell c) {
    final v = c.data['value'];
    return v is num && v >= 1 && v <= 5 ? v.toInt() : null;
  }

  static bool _said(Cell c) => c.data['source'] == kStoryEntrySource;

  /// True for a mood that opens here: to be corrected and deleted, or only
  /// deleted when it came [fromFile].
  bool covers(Cell c) =>
      c.kind == 'mood' && valueOf(c) != null && !(_said(c) && _storyOffered());

  /// True for a mood read from a file: its value is what the file says.
  static bool fromFile(Cell c) =>
      c.data[kCellHoldsImported] == true || c.data[kMoodSourceRef] != null;

  /// The mood of [day] (`yyyy-MM-dd`) when it can be changed here, or null.
  Future<ShownMood?> on(String day) async {
    final session = BrainStore.current?.session;
    final cell = await session?.repository.cellById('mood:$day');
    return session == null || cell == null || !covers(cell)
        ? null
        : (owner: session.ownerRef, cell: cell);
  }

  /// What the person said and [mood] was made from; null: not kept.
  Future<String?> wordsOf(ShownMood mood) async {
    if (mood.cell.data[kMoodCaptureKey] case final String key) {
      final rows = await _sentences.of(mood.owner, key);
      final raw = rows.firstOrNull?.rawText.trim() ?? '';
      if (raw.isNotEmpty) return raw;
    }
    final told = (await _storyWords(mood)).values.lastOrNull;
    final story = told?.story.trim() ?? '';
    return story.isEmpty ? null : story;
  }

  Future<RecordChangeAnswer> correct(ShownMood mood, double value) async =>
      value != value.roundToDouble() ||
          value < 1 ||
          value > 5 ||
          !covers(mood.cell)
      ? _no
      : !await HealthValueConsent.given()
      ? const RecordChangeAnswer.refused()
      : _hold(mood, (session) async {
          final w = await session.upsertCellKeyed(
            mood.cell.id,
            (now) => now == null || fromFile(now) || !_same(now, mood.cell)
                ? null
                : now.copyWith(data: {...now.data, 'value': value.toInt()}),
            idempotencyKey: 'list-mood-${_uuid.v4()}',
          );
          final jid = w != null && w.ok ? w.journalId : null;
          if (jid == null) return _no;
          return _done(mood, () => _gateUndo(jid, mood.owner));
        });

  Future<RecordChangeAnswer> delete(ShownMood mood) => _hold(mood, (
    session,
  ) async {
    final now = await session.repository.cellById(mood.cell.id);
    if (now == null || !_same(now, mood.cell)) return _no;
    final key = now.data[kMoodCaptureKey];
    final said = key is String
        ? await _sentences.of(mood.owner, key)
        : const <CaptureCandidateRow>[];
    final story = await _storyWords((owner: mood.owner, cell: now));
    // The words first: cut in between, the mood still stands and can be
    // deleted again; the other way round they would stay for good.
    String? jid;
    try {
      if (key is String) await _sentences.takeKey(mood.owner, key);
      await takeStoryWords(mood.owner, story);
      final w = await session.removeCellKeyed(
        now.id,
        (c) => (allowed: _same(c, mood.cell), before: replacedMood(c)),
        idempotencyKey: fromFile(now)
            ? '${fileMoodGone(mood.cell.id)}${_uuid.v4()}'
            : 'list-mood-${_uuid.v4()}',
      );
      if (w != null && w.ok) jid = w.journalId;
    } finally {
      if (jid == null) {
        await _withWords(mood, key, said, story, () async {});
      }
    }
    final id = jid;
    if (id == null) return _no;
    return _done(
      mood,
      () => _withWords(mood, key, said, story, () => _gateUndo(id, mood.owner)),
    );
  });

  /// [undo] with the words back in place; they go again when the mood does
  /// not stand afterwards.
  Future<T> _withWords<T>(
    ShownMood mood,
    Object? key,
    List<CaptureCandidateRow> said,
    StoryWords story,
    Future<T> Function() undo,
  ) {
    Future<bool> stands() async {
      final now = await BrainStore.current?.session.repository.cellById(
        mood.cell.id,
      );
      for (Cell? c = now; c != null; c = replacedMood(c)) {
        if (_told(c) == _told(mood.cell)) return true;
      }
      return false;
    }

    return bringStoryWordsBack(
      mood.owner,
      story,
      () => key is String
          ? _sentences.bringBack(
              said,
              undo,
              owner: mood.owner,
              entryId: key,
              stands: stands,
            )
          : undo(),
      stands: stands,
    );
  }

  /// The story entries of [mood]: under the id it was said as; one that took
  /// the place of another mood has the day's id instead, which an earlier one
  /// said for that day may share: then only the last entry is its own.
  static Future<StoryWords> _storyWords(ShownMood mood) async {
    final c = mood.cell;
    if (!_said(c)) return const {};
    final own = c.data[kMoodSaidRecord];
    final words = await storyWordsOf(mood.owner, {own is String ? own : c.id});
    final before = replacedMood(c);
    return own is String ||
            words.length < 2 ||
            before == null ||
            !_said(before) ||
            before.data[kMoodSaidRecord] != null
        ? words
        : {words.keys.last: words.values.last};
  }

  static bool _same(Cell a, Cell b) =>
      _told(a) == _told(b) && a.data['value'] == b.data['value'];

  /// The store reads times as UTC, a replaced mood carries local ones.
  static int _told(Cell c) => c.recordedAt.millisecondsSinceEpoch;

  /// [body] for the account whose list was shown, with the day's record held.
  Future<RecordChangeAnswer> _hold(
    ShownMood mood,
    Future<RecordChangeAnswer> Function(BrainSession session) body,
  ) => !covers(mood.cell)
      ? Future.value(_no)
      : AccountSwitchBarrier.hold(
          () => RecordErasureHook.guard([mood.cell.id], () async {
            final session = BrainStore.current?.session;
            return session == null ||
                    JournaledWriters.current == null ||
                    !_current(session, mood.owner)
                ? _no
                : body(session);
          }),
        );

  static bool _current(BrainSession session, String owner) =>
      session.ownerRef == owner &&
      ownerRefForScope(ScopeService.currentScope()) == owner;

  Future<RecordChangeAnswer> _done(
    ShownMood mood,
    Future<UndoResult> Function() undo,
  ) async {
    await _settle(mood);
    return RecordChangeAnswer(
      RecordChange.done,
      undo: () => AccountSwitchBarrier.hold(
        () => RecordErasureHook.guard([mood.cell.id], () async {
          final session = BrainStore.current?.session;
          if (session == null || !_current(session, mood.owner)) {
            return RecordChange.notDone;
          }
          switch ((await undo()).status) {
            case UndoStatus.undone:
            case UndoStatus.duplicate:
              await _settle(mood);
              return RecordChange.done;
            case UndoStatus.interfered:
              return RecordChange.changedSince;
            case UndoStatus.foreignOwner:
            case UndoStatus.expired:
            case UndoStatus.unknown:
            case UndoStatus.failed:
              return RecordChange.notDone;
          }
        }),
      ),
    );
  }

  static Future<UndoResult> _gateUndo(String journalId, String owner) async =>
      await JournaledWriters.current?.undo(journalId, ownerRef: owner) ??
      const UndoResult(UndoStatus.failed);

  /// The mood stands as it is now: its place in the search by meaning and the
  /// open screens follow. A failure does not make the change undone.
  Future<void> _settle(ShownMood mood) async {
    try {
      final Object? port = MoodEntryPorts.current;
      if (port is MoodSettler) {
        await port.settleMood(mood.owner, mood.cell.id.substring(5));
      }
    } on Object catch (e) {
      debugPrint('saved_mood_change: search later: ${e.runtimeType}');
    }
    _changed?.call();
  }
}
