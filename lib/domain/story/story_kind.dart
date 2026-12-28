/// L2-062 — what a kind gives the story slice: proposals from the words, a
/// neutral row for the model check, a validator, one journaled writer and the
/// totals its writes change on screens. Pure Dart, no I/O inside [propose].
library;

import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A routed part with its place in [StoryInput.text]. [start] is found left
/// to right from the end of the previous part; -1 = not found (its proposals
/// get no span, their fields are asked).
class StoryPart {
  const StoryPart(this.part, this.index, this.start);
  final RoutedPart part;
  final int index;
  final int start;

  String get text => part.text;
  MessageRoute get route => part.route;
  String get language => part.language;

  /// Span of [part.text] in the story; null when [start] is -1.
  SourceSpan? get span =>
      start < 0 ? null : SourceSpan(start, start + part.text.length);
}

/// Places the routed parts in [text], left to right (two equal parts get two
/// starts).
List<StoryPart> storyPartsOf(String text, RoutedMessage routed) {
  final out = <StoryPart>[];
  var from = 0;
  for (final (i, p) in routed.parts.indexed) {
    final at = p.text.isEmpty ? -1 : text.indexOf(p.text, from);
    out.add(StoryPart(p, i, at));
    if (at >= 0) from = at + p.text.length;
  }
  return out;
}

/// Context of one story for every kind.
class StoryContext {
  const StoryContext({
    required this.input,
    required this.routed,
    required this.parts,
    required this.days,
    required this.now,
    required this.dayOf,
  });

  final StoryInput input;
  final RoutedMessage routed;
  final DateTime now;

  /// Same order as routed.parts.
  final List<StoryPart> parts;

  /// `resolveCaptureDays` over the parts, once (a hint). The day a proposal is
  /// saved on is decided per proposal ([Proposal.dayPart], [Proposal.withDay]).
  final List<ResolvedDay> days;

  /// The day reader of this story (its language, date order, month names).
  final CaptureDayReader dayOf;
}

abstract interface class StoryKind {
  /// Unique over all kinds; the registry fails on a double.
  String get id;

  /// 1 for every new kind.
  int get version;

  /// Off in every leaf until its own release step.
  KindRelease get release;

  /// Which parts it reads; {record} by default; never question or negation.
  Set<MessageRoute> get routes;

  /// Kind ids whose proposals it replaces on an overlapping span.
  Set<String> get replaces;

  /// Proposals from one part, rule path. Empty = not this kind.
  List<Proposal> propose(StoryPart part, StoryContext ctx);

  /// The same proposal as a neutral row for checkModelRows (L2-061). The data
  /// keys of the row are the field keys; the day key is 'day'.
  ModelRow toModelRow(Proposal p);

  /// Problems of a (fixed) proposal. Empty = it may be chosen.
  List<FieldProblem> validate(Proposal p, StoryContext ctx);

  /// A model answer row (AI on) as a proposal of this kind; null = not mine.
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  );

  KindWriter get writer;

  /// What its writes change on screens.
  List<KindTotal> get totals;
}

/// ONE journaled write per chosen item, through the gate of L2-038.
/// A kind that needs one async step before its proposal is shown: it reads
/// the owner's own data (a finance rule previews the movements it would
/// touch). [StoryCommit.prepare] calls it after propose and after every fix
/// of the item, before the check, so the preview always matches the shown
/// words. Optional: a kind without it is shown as proposed.
abstract interface class KindPrepare {
  Future<Proposal> prepare(Proposal p, String ownerRef);
}

/// A [KindPrepare] kind whose step must know the record id the item will be
/// written under ([recordId]): what its own earlier write of this item made
/// is not another record (a retry), anything else is.
abstract interface class KindPrepareOwn implements KindPrepare {
  Future<Proposal> prepareOwn(Proposal p, String ownerRef, String recordId);
}

/// A kind whose sentence form is told in full where another kind only picked
/// up a word of it ("always put coffee expenses in the food category" is a
/// rule, "coffee" alone no caffeine). Its reading is shown before a reading
/// it [leads] over the same words that still asks something; the other one
/// stays behind "Other reading". A complete reading keeps its place.
abstract interface class KindLeads {
  bool leads(Proposal own, Proposal other, StoryInput input);
}

/// A kind whose reading of the same words does not remove the proposal it
/// [StoryKind.replaces] but stands before it, complete or not: a charge that
/// comes back every month is a subscription, and the one payment stays one
/// tap away behind "Other reading".
abstract interface class KindKeepsOther {
  bool keepsOther(Proposal own, Proposal other);
}

abstract interface class KindWriter {
  /// One write with [c.key] as idempotency key. Returns the journal id, or a
  /// status. Writes into the scope of [c.ownerRef] and fails when the active
  /// scope differs.
  Future<KindWriteResult> write(Proposal p, KindWriteContext c);

  /// Derived rows of [ownerRef]'s writes on [day] ('yyyy-MM-dd'): missing
  /// ones written, those of undone writes removed; repeatable, no double.
  /// Fails when the active scope is not [ownerRef]'s. A kind without derived
  /// rows does nothing.
  Future<void> settle(String ownerRef, String day);
}

class KindWriteContext {
  const KindWriteContext({
    required this.ownerRef,
    required this.key,
    required this.recordId,
    required this.source,
    required this.occurredAt,
    required this.gate,
    this.op = WriteOp.create,
    this.replaces,
    this.origin = WriteOrigin.confirmed,
    this.correction = false,
  });

  final String ownerRef;

  /// Idempotency key ('story:<inputId>:<itemId>:<attempt>' or
  /// 'src:<ownerRef>:<sourceId>:<externalId>:<attempt>').
  final String key;

  /// '<kindId>:' + key: never random, so a retry finds the same record.
  final String recordId;
  final WriteSource source;
  final DateTime occurredAt;

  /// The writer uses THIS gate, not JournaledWriters.current.
  final JournaledWriter gate;

  /// create, or update for "replace" of a saved record ([replaces]).
  final WriteOp op;

  /// The saved record an update replaces; null for a create.
  final String? replaces;

  /// [WriteOrigin.unconfirmed] for an item saved without asking (L2-055):
  /// the journal row says so, the history shows it.
  final WriteOrigin origin;

  /// L2-080: a change asked in the history. The update rewrites the record
  /// [replaces] with every value of the proposal (its name too), found by its
  /// id and never by its words; false for the strip's "replace" of a twin.
  final bool correction;
}

enum StoryWriteStatus {
  applied,
  duplicate,
  rejected,
  failed,
  noGate,
  foreignOwner,
}

class KindWriteResult {
  const KindWriteResult(
    this.status, {
    this.journalId,
    this.recordId,
    this.error,
    this.keySpent = true,
  });
  final StoryWriteStatus status;
  final String? journalId;
  final String? recordId;
  final String? error;

  /// For a failed write: whether the gate keeps a row under the key (then
  /// the next choose takes a new attempt). False only where the gate rolled
  /// the whole write back and left nothing (the main database gate).
  final bool keySpent;

  @override
  String toString() => 'KindWriteResult(${status.name}, $journalId)';
}
