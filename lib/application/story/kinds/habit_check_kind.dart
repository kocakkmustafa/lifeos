/// L2-156 — a habit check read from a source (a Loop day): the day log of
/// the routine the person matched the habit to, where the routine screens
/// read it. A done day is a completed log, a skipped day a skipped log. Only
/// a source gives this kind proposals: nothing of a story is read as one.
/// A routine already logged that day is met as a conflict, never logged
/// twice.
library;

import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class HabitCheckProposal extends Proposal {
  const HabitCheckProposal({
    required this.ref,
    required this.routineId,
    required this.habit,
    required this.day,
    required this.skipped,
    this.note = '',
  });

  final SourceRecordRef ref;

  /// The routine the person matched the habit to (never guessed).
  final String routineId;

  /// The habit's name in the source.
  final String habit;
  final String day;
  final bool skipped;
  final String note;

  @override
  String get kindId => HabitCheckKind.kindId;
  @override
  int get partIndex => -1;
  @override
  SourceSpan get span => const SourceSpan(0, 0);
  @override
  SourceRecordRef? get source => ref;

  @override
  List<SourcedField> get fields => [
    // The person's own name of the habit they matched to the routine: the
    // routine's id is never shown (the write takes [routineId]).
    SourcedField(
      key: 'routine',
      spec: const TextSpec(),
      value: habit.trim().isEmpty ? null : habit.trim(),
    ),
    SourcedField(key: 'day', spec: const DaySpec(), value: day),
  ];

  /// A source record is taken as it is: no field is changed here.
  @override
  Proposal withField(String key, Object? value) => this;

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'routine': routineId,
    'day': day,
    'skipped': skipped,
    'source': '${ref.sourceId}/${ref.externalId}',
  };
}

/// A day log saved for one routine.
class SavedCheck {
  const SavedCheck({
    required this.logId,
    required this.routineId,
    required this.day,
    required this.completed,
    required this.skipped,
  });
  final String logId;
  final String routineId;
  final String day;
  final bool completed;
  final bool skipped;
}

class SavedCheckRecord extends ExistingRecord {
  SavedCheckRecord(this.check)
    : super(
        recordId: check.logId,
        kindId: HabitCheckKind.kindId,
        summary: check.completed
            ? 'done'
            : check.skipped
            ? 'skipped'
            : 'open',
      );
  final SavedCheck check;
}

/// The routine day logs behind the gate (L2-042 family).
abstract interface class HabitCheckPort {
  /// ONE journaled write with [c.key] as idempotency key: a create adds the
  /// log [c.recordId] to [routineId] of [c.ownerRef]; an update changes the
  /// log [c.replaces]. Refused with [kHabitForeignOwner] when the active
  /// owner is not [c.ownerRef], [kHabitNoGate] without a gate and
  /// [kHabitNoRoutine] when the routine is not the owner's.
  Future<WriteResult> writeCheck(
    KindWriteContext c, {
    required String routineId,
    required String day,
    required bool skipped,
    String note,
  });

  /// The day logs of [ownerRef]'s routines on [day]; empty for another
  /// owner than the active one.
  Future<List<SavedCheck>> checksOn(String ownerRef, String day);
}

const kHabitForeignOwner = 'owner';
const kHabitNoGate = 'no_gate';
const kHabitNoRoutine = 'no_routine';

abstract final class HabitCheckPorts {
  static HabitCheckPort? current;
}

class HabitCheckWriter implements KindWriter {
  HabitCheckWriter([this._port]);
  final HabitCheckPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? HabitCheckPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! HabitCheckProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final r = await port.writeCheck(
      c,
      routineId: p.routineId,
      day: p.day,
      skipped: p.skipped,
      note: p.note,
    );
    if (r.status == WriteStatus.rejected) {
      if (r.error == kHabitForeignOwner) {
        return const KindWriteResult(StoryWriteStatus.foreignOwner);
      }
      if (r.error == kHabitNoGate) {
        return const KindWriteResult(StoryWriteStatus.noGate);
      }
    }
    return storyResultOf(r, c.recordId);
  }

  @override
  Future<void> settle(String ownerRef, String day) async {}
}

class HabitCheckKind implements StoryKind, KindDuplicates {
  HabitCheckKind({this._port, this.release = KindRelease.off});

  static const kindId = 'habit_check';
  final HabitCheckPort? _port;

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
  late final KindWriter writer = HabitCheckWriter(_port);

  @override
  List<KindTotal> get totals => const [];

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) => const [];

  @override
  ModelRow toModelRow(Proposal p) =>
      ModelRow(day: parseStoryDay((p as HabitCheckProposal).day));

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) => [
    if (p is HabitCheckProposal && parseStoryDay(p.day) == null)
      const FieldProblem('day', 'notADay'),
  ];

  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) => null;

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? HabitCheckPorts.current;
    if (port == null) return const [];
    return [
      for (final c in await port.checksOn(ownerRef, day)) SavedCheckRecord(c),
    ];
  }

  /// A routine keeps one log a day: any log of the matched routine that
  /// day is the same day's check (a conflict; its own written row is known
  /// by the journal).
  @override
  bool same(Proposal p, ExistingRecord e) =>
      p is HabitCheckProposal &&
      e is SavedCheckRecord &&
      e.check.routineId == p.routineId &&
      e.check.day == p.day;

  @override
  bool sameProposal(Proposal a, Proposal b) => false;
}
