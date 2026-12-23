/// L2-062 — from a story to strip items. No I/O, no write.
library;

import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// One alternative of an item, with the input it came from (an item can
/// hold proposals of two inputs: photo and text of one meal).
class StripAlternative {
  const StripAlternative(this.proposal, this.input);
  final Proposal proposal;
  final StoryInput input;
}

enum StripItemState { open, saved, dropped, undone, refused, failed }

/// Why an item was not written, in words the strip shows.
enum StripNote {
  none,
  duplicate,
  foreignOwner,
  noGate,
  interfered,
  expired,
  rejected,
  failed,
  notUnderstood,
}

class StripItem {
  const StripItem({
    required this.itemId,
    required this.alternatives,
    this.shown = 0,
    required this.verdict,
    this.problems = const [],
    this.state = StripItemState.open,
    this.journalId,
    this.attempt = 1,
    this.origin = StoryOrigin.typed,
    this.source,
    this.duplicate = DuplicateVerdict.none,
    this.existing,
    this.conflict = ConflictChoice.keepExisting,
    this.note = StripNote.none,
  }) : assert(alternatives.length > 0);

  /// '<inputId>:<partIndex>:<span.start>' of the group's first proposal;
  /// '<inputId>:-1:<row index>' for a model row no readable part holds;
  /// 'src:<sourceId>:<externalId>' for a source item. Fixed when made; a
  /// switch of alternative keeps it.
  final String itemId;
  final List<StripAlternative> alternatives;
  final int shown;

  /// checkModelRows over the shown proposal (row 0).
  final SourceVerdict verdict;

  /// validate of the shown proposal.
  final List<FieldProblem> problems;
  final StripItemState state;

  /// Set when saved.
  final String? journalId;

  /// 1, +1 after each undo; part of the write key.
  final int attempt;
  final StoryOrigin origin;

  /// requests/L2-151.md; null for a story item.
  final SourceRecordRef? source;

  /// none for a story item without a saved twin.
  final DuplicateVerdict duplicate;

  /// The saved record this item meets ([duplicate] likely).
  final ExistingRecord? existing;
  final ConflictChoice conflict;

  /// The last answer of a write or undo, shown in words.
  final StripNote note;

  StripAlternative get current => alternatives[shown];
  Proposal get proposal => current.proposal;
  StoryInput get input => current.input;

  bool get canChoose =>
      state == StripItemState.open &&
      verdict.canSave(0) &&
      problems.isEmpty &&
      origin != StoryOrigin.example &&
      !(duplicate == DuplicateVerdict.likely &&
          conflict == ConflictChoice.keepExisting);

  StripItem copyWith({
    List<StripAlternative>? alternatives,
    int? shown,
    SourceVerdict? verdict,
    List<FieldProblem>? problems,
    StripItemState? state,
    String? journalId,
    bool clearJournalId = false,
    int? attempt,
    DuplicateVerdict? duplicate,
    ExistingRecord? existing,
    ConflictChoice? conflict,
    StripNote? note,
  }) => StripItem(
    itemId: itemId,
    alternatives: alternatives ?? this.alternatives,
    shown: shown ?? this.shown,
    verdict: verdict ?? this.verdict,
    problems: problems ?? this.problems,
    state: state ?? this.state,
    journalId: clearJournalId ? null : (journalId ?? this.journalId),
    attempt: attempt ?? this.attempt,
    origin: origin,
    source: source,
    duplicate: duplicate ?? this.duplicate,
    existing: existing ?? this.existing,
    conflict: conflict ?? this.conflict,
    note: note ?? this.note,
  );
}

/// From a story to strip items, in the order of the words. [modelRows]: the
/// model answer when AI is on.
List<StripItem> proposeStory(
  StoryInput input,
  List<StoryKind> kinds, {
  required DateTime now,
  List<Map<String, Object?>>? modelRows,
}) => throw UnimplementedError('L2-062: body in the next commit');

/// The model check of one proposal, rule path and model path alike; fields
/// the person fixed count as confirmed.
SourceVerdict checkProposal(
  Proposal p,
  StoryKind kind,
  StoryInput input, {
  required DateTime now,
}) => throw UnimplementedError('L2-062: body in the next commit');
