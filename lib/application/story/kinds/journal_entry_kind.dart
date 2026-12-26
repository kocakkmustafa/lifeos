/// L2-156 — a journal entry read from a source (a Day One entry): one
/// entry of the journal list the journal screen reads, with its own text
/// and day. Only a source gives this kind proposals. An entry of that day
/// with the same words is met as a conflict, never written twice.
library;

import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/story_history.dart' show savedField;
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
  }) : saved = false;

  /// A saved entry as the history corrects it: its words and its day.
  JournalEntryProposal.saved({
    required String recordId,
    required this.day,
    required this.text,
    this.time,
  }) : saved = true,
       tags = const [],
       ref = SourceRecordRef(
         sourceId: '',
         externalId: recordId,
         readAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
       );

  final bool saved;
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
  SourceRecordRef? get source => saved ? null : ref;

  static const _textSpec = TextSpec(maxLength: 1 << 20);

  @override
  List<SourcedField> get fields => saved
      ? [
          savedField('text', _textSpec, text),
          savedField('day', const DaySpec(), day),
        ]
      : _read;

  List<SourcedField> get _read => [
    SourcedField(key: 'text', spec: _textSpec, value: text),
    SourcedField(key: 'day', spec: const DaySpec(), value: day),
  ];

  /// A source record is taken as it is; the words and the day of a saved
  /// one are corrected in the history.
  @override
  Proposal withField(String key, Object? value) =>
      !saved || value is! String || (key != 'text' && key != 'day')
      ? this
      : JournalEntryProposal.saved(
          recordId: ref.externalId,
          day: key == 'day' ? value : day,
          text: key == 'text' ? value : text,
          time: time,
        );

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

/// What a journal store offers the history beside its port. A port without
/// it takes no correction and no deletion.
abstract interface class JournalEntryEditor {
  /// The entry [entryId] of [ownerRef]'s journal, or null.
  Future<JournalEntryProposal?> saved(String ownerRef, String entryId);

  /// The entry [c.recordId] with [text] on [day]; its time of day, title,
  /// mood and tags stay, and so does every other entry.
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String day,
    required String text,
  });

  /// Takes the entry [c.recordId] out of the journal.
  Future<WriteResult> remove(KindWriteContext c);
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
    if (c.op == WriteOp.delete || c.correction) {
      return _change(port, p, c);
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

  /// A correction or a deletion of the entry [c] names.
  Future<KindWriteResult> _change(
    Object port,
    JournalEntryProposal p,
    KindWriteContext c,
  ) async {
    if (port is! JournalEntryEditor || !namesStandingRow(c)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'op');
    }
    if (c.op != WriteOp.delete &&
        (p.text.trim().isEmpty || parseStoryDay(p.day) == null)) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    final r = c.op == WriteOp.delete
        ? await port.remove(c)
        : await port.amend(c, day: p.day, text: p.text);
    return r.status == WriteStatus.rejected && r.error == kJournalNoGate
        ? const KindWriteResult(StoryWriteStatus.noGate)
        : savedRowResult(r, c, foreignOwner: kJournalForeignOwner);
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
