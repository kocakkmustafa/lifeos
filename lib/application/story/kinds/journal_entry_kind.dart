/// L2-156 — a journal entry read from a source (a Day One entry): one
/// entry of the journal list the journal screen reads, with its own text
/// and day. Only a source gives this kind proposals. An entry of that day
/// with the same words is met as a conflict, never written twice.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class JournalEntryProposal extends Proposal {
  const JournalEntryProposal({
    required this.ref,
    required this.day,
    required this.text,
    this.time,
    this.tags = const [],
  });

  final SourceRecordRef ref;
  final String day;
  final String text;

  /// 'HH:mm' at the entry's place; null for an entry of the whole day.
  final String? time;
  final List<String> tags;

  @override
  String get kindId => JournalEntryKind.kindId;
  @override
  int get partIndex => -1;
  @override
  SourceSpan get span => const SourceSpan(0, 0);
  @override
  SourceRecordRef? get source => ref;

  @override
  List<SourcedField> get fields => [
    SourcedField(
      key: 'text',
      spec: const TextSpec(maxLength: 1 << 20),
      value: text,
    ),
    SourcedField(key: 'day', spec: const DaySpec(), value: day),
  ];

  /// A source record is taken as it is: no field is changed here.
  @override
  Proposal withField(String key, Object? value) => this;

  /// No words of the entry: only what it is.
  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'day': day,
    'time': time,
    'length': text.length,
    'source': '${ref.sourceId}/${ref.externalId}',
  };
}

/// One saved journal entry of a day.
class SavedJournalEntry {
  const SavedJournalEntry({
    required this.id,
    required this.day,
    required this.text,
  });
  final String id;
  final String day;
  final String text;
}

class SavedJournalRecord extends ExistingRecord {
  SavedJournalRecord(this.entry)
    : super(
        recordId: entry.id,
        kindId: JournalEntryKind.kindId,
        summary: '${entry.text.length} chars',
      );
  final SavedJournalEntry entry;
}

/// The journal list behind the gate (L2-041 `journal` record).
abstract interface class JournalEntryPort {
  /// ONE journaled write with [c.key] as idempotency key: adds the entry
  /// [c.recordId] to [c.ownerRef]'s journal. Refused with
  /// [kJournalForeignOwner] when the active owner is another, with
  /// [kJournalNoGate] without a gate.
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required String day,
    required String text,
    String? time,
    List<String> tags,
  });

  /// The entries of [ownerRef]'s journal on [day]; empty for another owner
  /// than the active one.
  Future<List<SavedJournalEntry>> entriesOn(String ownerRef, String day);
}

const kJournalForeignOwner = 'owner';
const kJournalNoGate = 'no_gate';

abstract final class JournalEntryPorts {
  static JournalEntryPort? current;
}

class JournalEntryWriter implements KindWriter {
  JournalEntryWriter([this._port]);
  final JournalEntryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? JournalEntryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! JournalEntryProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    // A replace adds nothing new: the person keeps both or none.
    if (c.op != WriteOp.create) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'op');
    }
    final r = await port.writeEntry(
      c,
      day: p.day,
      text: p.text,
      time: p.time,
      tags: p.tags,
    );
    if (r.status == WriteStatus.rejected) {
      if (r.error == kJournalForeignOwner) {
        return const KindWriteResult(StoryWriteStatus.foreignOwner);
      }
      if (r.error == kJournalNoGate) {
        return const KindWriteResult(StoryWriteStatus.noGate);
      }
    }
    return storyResultOf(r, c.recordId);
  }

  @override
  Future<void> settle(String ownerRef, String day) async {}
}

class JournalEntryKind implements StoryKind, KindDuplicates {
  JournalEntryKind({this._port, this.release = KindRelease.off});

  static const kindId = 'journal_entry';
  final JournalEntryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// Never proposed from a story.
  @override
  Set<MessageRoute> get routes => const {};
  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = JournalEntryWriter(_port);

  @override
  List<KindTotal> get totals => const [];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) => const [];

  @override
  ModelRow toModelRow(Proposal p) =>
      ModelRow(day: parseStoryDay((p as JournalEntryProposal).day));

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) => [
    if (p is JournalEntryProposal && parseStoryDay(p.day) == null)
      const FieldProblem('day', 'notADay'),
    if (p is JournalEntryProposal && p.text.trim().isEmpty)
      const FieldProblem('text', 'asked'),
  ];

  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? JournalEntryPorts.current;
    if (port == null) return const [];
    return [
      for (final e in await port.entriesOn(ownerRef, day))
        SavedJournalRecord(e),
    ];
  }

  /// The same words on the same day (spaces at the ends aside) are the same
  /// entry; a day may hold many entries.
  @override
  bool same(Proposal p, ExistingRecord e) =>
      p is JournalEntryProposal &&
      e is SavedJournalRecord &&
      e.entry.day == p.day &&
      e.entry.text.trim() == p.text.trim();

  @override
  bool sameProposal(Proposal a, Proposal b) => false;
}
