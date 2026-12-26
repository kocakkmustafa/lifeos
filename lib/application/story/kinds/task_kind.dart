/// L2-081 — the task kind: "yarın raporu yaz", "I will call mom on Friday",
/// "bu hafta sunumu bitir" become ONE open task each, with the due day the
/// words give; "raporu bitirdim", "I finished the slides" become a DONE task.
/// Open and done are apart: a plan or an order never gives a done task, a
/// done sentence never gives an open one, a question or a negation gives
/// nothing (the router keeps those parts away from every kind).
///
/// A done sentence whose words name ONE open task of the owner closes that
/// task: the same record becomes done ([KindPrepare] finds it), never a
/// second record beside it. With no such open task (or two that fit), a done
/// task is created on that day, so nothing the person said is lost.
///
/// Days: every day is read from the story's own time ([StoryInput.writtenAt]),
/// never from the time of the choose: a story written at 23:59 and chosen at
/// 00:01 keeps its day. The due day of an open task comes from forward day
/// words (today, tomorrow, a weekday = the next one on or after the story's
/// day, "this week" = the last day, Sunday, of the story's week, with the
/// week kept beside it); an open task without day words is due on the
/// story's day. Any other day the words give (a date, "next month") is
/// asked, never guessed. An open task stays open after its due day: the open
/// count of a later day still holds it (nothing is lost at the change of
/// day).
library;

export 'package:lifeos/application/story/kinds/task_reading.dart';

import 'package:lifeos/application/story/kinds/task_reading.dart';
import 'package:lifeos/application/story/kinds/saved_row_change.dart';
import 'package:lifeos/application/story/story_history.dart' show savedField;
import 'package:lifeos/application/story/story_kind_support.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart'
    show CandidateKind;
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Longest title kept.
const kTaskTitleMax = 120;

/// Error of the port when the active scope is not the write's owner.
const kTaskForeignOwner = 'owner';

// --- proposal ----------------------------------------------------------------

class TaskProposal extends Proposal {
  const TaskProposal({
    required this.partIndex,
    required this.span,
    required this.title,
    required this.state,
    required this.day,
    required this.writtenAt,
    this.week,
    this.closes,
    this.closesTitle,
    this.closeTakenAway = false,
    this.doneVerbs = const [],
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
    this.savedDay,
  });

  /// A saved task as the history corrects it: its fields and the week its
  /// day stands in.
  factory TaskProposal.saved({
    required String title,
    required TaskState state,
    required String day,
    required DateTime now,
    String? week,
  }) => TaskProposal(
    partIndex: 0,
    span: const SourceSpan(0, 0),
    title: savedField('title', TaskKind._titleSpec, title),
    state: savedField('state', TaskKind._stateSpec, state.option),
    day: savedField('day', const DaySpec(), day),
    writtenAt: now,
    week: week,
    savedDay: day,
  );

  @override
  String get kindId => TaskKind.kindId;
  @override
  final int partIndex;
  @override
  final SourceSpan span;

  /// The task as written (value: String).
  final SourcedField title;

  /// Open or done (value: the option key of [TaskState]).
  final SourcedField state;

  /// Due day of an open task, the done day of a done one.
  final SourcedField day;
  final DateTime writtenAt;

  /// 'yyyy-Www' when the words said a week ("this week"); dropped when the
  /// day is changed by hand.
  final String? week;

  /// The owner's open task this done one closes (found by [KindPrepare]),
  /// and its name as the person saved it.
  final String? closes;
  final String? closesTitle;

  /// The person took the shown close away: no later step finds one again.
  final bool closeTakenAway;

  /// The completion words of a done proposal (folded): which open tasks it
  /// may close ([taskDoneFits]) and whether it is saved only as a close
  /// ([taskDoneNeedsClose]).
  final List<String> doneVerbs;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  /// The day the saved task holds: an overdue task keeps it while another
  /// field is corrected.
  final String? savedDay;

  String? get titleValue => title.value as String?;

  /// "Kilo aldım", "hata yaptım" closing no open task: never saved as a
  /// done task of its own.
  bool get closeOnlyAlone =>
      taskState == TaskState.done &&
      closes == null &&
      taskDoneNeedsClose(doneVerbs);
  TaskState? get taskState => TaskState.ofOption(state.value);
  String? get dayValue => day.value as String?;

  /// The closed task, shown on the strip: its value is the saved task's own
  /// name (the person's record, not words of this story: no span, conversion
  /// confirmed). Clearing it makes the done task one of its own.
  SourcedField? get closesField => closes == null
      ? null
      : SourcedField(
          key: 'closes',
          spec: const TextSpec(maxLength: kTaskTitleMax),
          value: closesTitle ?? '',
          conversion: SourceConversion.confirmed,
        );

  @override
  List<SourcedField> get fields => [title, state, day, ?closesField];

  /// Only a done task takes the record rule's day ("dün raporu bitirdim").
  @override
  CaptureDayPart? get dayPart => raw.isEmpty || taskState != TaskState.done
      ? null
      : (raw: raw, record: true, document: false, ahead: false, sleep: false);

  @override
  Proposal withDay(ResolvedDay day) => taskState != TaskState.done
      ? this
      : _copy(
          day: storyDayField(
            day,
            writtenAt: writtenAt,
            text: storyText,
            near: span.start,
            phrase: dayPhrase,
          ),
        );

  @override
  Proposal withField(String key, Object? value) {
    // A value of the wrong type is never kept: the field is asked again.
    SourcedField fix(SourcedField f, bool ok) => SourcedField(
      key: f.key,
      spec: f.spec,
      value: ok ? value : null,
      conversion: SourceConversion.confirmed,
      checkFields: f.checkFields,
    );
    return switch (key) {
      'title' => _copy(
        title: fix(title, value is String && value.trim().isNotEmpty),
        clearCloses: true,
      ),
      'state' => _copy(
        state: fix(state, TaskState.ofOption(value) != null),
        day: _dayFor(TaskState.ofOption(value)),
        clearCloses: true,
      ),
      // A day set by hand is that day only: the week the words said goes.
      'day' => _copy(day: fix(day, value is String), clearWeek: true),
      // The closed task can only be taken away (a done task of its own);
      // another name never picks another record.
      'closes' =>
        value == closesTitle && value != null
            ? this
            : _copy(clearCloses: true, closeTakenAway: true),
      _ => throw ArgumentError.value(key, 'key'),
    };
  }

  /// A saved task closed before its due day is done today; one opened again
  /// after it is due today. Null: the day stays.
  SourcedField? _dayFor(TaskState? next) {
    final saved = savedDay;
    if (saved == null || next == null || next == taskState) return null;
    final today = storyDay(writtenAt);
    final fits = next == TaskState.done
        ? saved.compareTo(today) <= 0
        : saved.compareTo(today) >= 0;
    return fits || dayValue != saved
        ? null
        : savedField('day', day.spec, today);
  }

  /// The same proposal closing [taskId] (null: closing nothing).
  TaskProposal closing(String? taskId, String? taskTitle) =>
      _copy(closes: taskId, closesTitle: taskTitle, clearCloses: true);

  TaskProposal _copy({
    SourcedField? title,
    SourcedField? state,
    SourcedField? day,
    String? closes,
    String? closesTitle,
    bool clearCloses = false,
    bool? closeTakenAway,
    bool clearWeek = false,
  }) => TaskProposal(
    partIndex: partIndex,
    span: span,
    title: title ?? this.title,
    state: state ?? this.state,
    day: day ?? this.day,
    writtenAt: writtenAt,
    week: clearWeek ? null : week,
    closes: clearCloses ? closes : (closes ?? this.closes),
    closesTitle: clearCloses ? closesTitle : (closesTitle ?? this.closesTitle),
    closeTakenAway: closeTakenAway ?? this.closeTakenAway,
    doneVerbs: doneVerbs,
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
    savedDay: savedDay,
  );

  @override
  Map<String, Object?> toJson() => {
    'kind': kindId,
    'part': partIndex,
    'span': [span.start, span.end],
    'title': titleValue,
    'state': taskState?.name,
    'day': dayValue,
    'week': week,
    'closes': closes,
    'closesTitle': closesTitle,
    if (closeTakenAway) 'closeTakenAway': true,
    'doneVerbs': doneVerbs,
  };
}

/// A task already saved, as the store reads it.
class TaskRecord extends ExistingRecord {
  const TaskRecord({
    required super.recordId,
    required this.title,
    required this.done,
    required this.day,
  }) : super(kindId: TaskKind.kindId, summary: title);

  /// The person's own words.
  final String title;
  final bool done;

  /// Done day of a done task, due day of an open one.
  final String day;
}

// --- port, writer, totals ----------------------------------------------------

/// The task store seen from the story: one journaled write through
/// [KindWriteContext.gate] and the reads of the store.
abstract interface class TaskStoryPort {
  /// ONE journaled write with [c.key] into the scope of [c.ownerRef]: a new
  /// task; or, with [closes], that open task of the owner made done on
  /// [day] (the same record); or, for [WriteOp.update] ([c.replaces]), the
  /// saved task rewritten with these words. Rejected with error 'owner'
  /// when the active scope differs.
  Future<WriteResult> write(
    KindWriteContext c, {
    required String title,
    required TaskState state,
    required String day,
    String? week,
    String? closes,
  });

  /// Open tasks of [ownerRef] due on or before [day] (or undated), done
  /// ones closed on [day]; empty for an owner who is not the active one.
  Future<List<TaskRecord>> openOn(String ownerRef, String day);
  Future<List<TaskRecord>> doneOn(String ownerRef, String day);

  /// Every open task of [ownerRef], whatever its day.
  Future<List<TaskRecord>> openTasks(String ownerRef);
}

/// A saved task as the history reads it.
typedef SavedTask = ({String title, bool done, String day, String? week});

/// What a task store offers the history beside its port. A port without it
/// takes no correction and no deletion.
abstract interface class TaskStoryEditor {
  /// The standing task [taskId] of [ownerRef]; null when there is none or
  /// the owner is not the active one.
  Future<SavedTask?> saved(String ownerRef, String taskId);

  /// The task [c.recordId] with these values; what they do not name stays.
  /// Rejected 'exists' when another standing task is the same one.
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String title,
    required TaskState state,
    required String day,
    String? week,
  });

  /// Marks the task [c.recordId] deleted.
  Future<WriteResult> remove(KindWriteContext c);
}

/// The port the app binds when the kind is turned on (release step).
abstract final class TaskStoryPorts {
  static TaskStoryPort? current;
}

class TaskWriter implements KindWriter {
  TaskWriter([this._port]);
  final TaskStoryPort? _port;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    final port = _port ?? TaskStoryPorts.current;
    if (port == null) return const KindWriteResult(StoryWriteStatus.noGate);
    if (p is! TaskProposal) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'kind');
    }
    final Object asked = port;
    final editor = asked is TaskStoryEditor ? asked : null;
    if (c.op == WriteOp.delete || c.correction) {
      if (editor == null || !namesStandingRow(c)) {
        return const KindWriteResult(StoryWriteStatus.rejected, error: 'op');
      }
      if (c.op == WriteOp.delete) return _answer(await editor.remove(c), c);
    }
    final title = p.titleValue?.trim(), state = p.taskState;
    final day = p.dayValue;
    if (title == null ||
        title.isEmpty ||
        title.length > kTaskTitleMax ||
        state == null ||
        day == null ||
        parseStoryDay(day) == null ||
        p.closeOnlyAlone) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
    }
    if (c.correction) {
      return _answer(
        await editor!.amend(
          c,
          title: title,
          state: state,
          day: day,
          week: state == TaskState.open ? p.week : null,
        ),
        c,
      );
    }
    final r = await port.write(
      c,
      title: title,
      state: state,
      day: day,
      week: state == TaskState.open ? p.week : null,
      closes: state == TaskState.done ? p.closes : null,
    );
    if (r.status == WriteStatus.rejected && r.error == kTaskForeignOwner) {
      return const KindWriteResult(StoryWriteStatus.foreignOwner);
    }
    // The main database gate rolls a failed write back whole and keeps no
    // journal row: the same key may be tried again.
    final out = storyResultOf(r, c.recordId, failedLeavesNoRow: true);
    // A close answered as a duplicate (the task was done meanwhile) names
    // the closed task.
    if (out.status == StoryWriteStatus.duplicate && p.closes != null) {
      return KindWriteResult(
        StoryWriteStatus.duplicate,
        journalId: out.journalId,
        recordId: p.closes,
      );
    }
    return out;
  }

  static KindWriteResult _answer(WriteResult r, KindWriteContext c) =>
      savedRowResult(r, c, foreignOwner: kTaskForeignOwner);

  /// A task has no derived rows.
  @override
  Future<void> settle(String ownerRef, String day) async {}
}

/// Open tasks of a day as the store counts them ({'count': n}): due that
/// day or earlier and not done.
class TaskOpenTotal implements KindTotal {
  TaskOpenTotal([this._port]);
  final TaskStoryPort? _port;

  @override
  String get key => 'task.open';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? TaskStoryPorts.current;
    if (port == null) return const {};
    final n = (await port.openOn(q.ownerRef, q.day)).length;
    return n == 0 ? const {} : {'count': n};
  }
}

/// Tasks done on a day ({'count': n}).
class TaskDoneTotal implements KindTotal {
  TaskDoneTotal([this._port]);
  final TaskStoryPort? _port;

  @override
  String get key => 'task.done';

  @override
  Future<Map<String, num>> read(TotalQuery q) async {
    final port = _port ?? TaskStoryPorts.current;
    if (port == null) return const {};
    final n = (await port.doneOn(q.ownerRef, q.day)).length;
    return n == 0 ? const {} : {'count': n};
  }
}

// --- the kind ------------------------------------------------------------------

class TaskKind implements StoryKind, KindDuplicates, KindPrepare {
  TaskKind({TaskStoryPort? port, this.release = KindRelease.off})
    // The parameter is public, the field is private.
    // ignore: prefer_initializing_formals
    : _port = port;

  static const kindId = 'task';
  final TaskStoryPort? _port;

  @override
  String get id => kindId;
  @override
  int get version => 1;
  @override
  final KindRelease release;

  /// Plans ("yarın raporu yazacağım") and records (an order with a day or a
  /// list mark, a done sentence).
  @override
  Set<MessageRoute> get routes => const {
    MessageRoute.plan,
    MessageRoute.record,
  };

  @override
  Set<String> get replaces => const {};

  @override
  late final KindWriter writer = TaskWriter(_port);

  @override
  late final List<KindTotal> totals = [
    TaskOpenTotal(_port),
    TaskDoneTotal(_port),
  ];

  static const _stateSpec = ChoiceSpec([
    'storyTaskStateOpen',
    'storyTaskStateDone',
  ]);
  static const _titleSpec = TextSpec(maxLength: kTaskTitleMax);
  static const _askedTitle = SourcedField(
    key: 'title',
    spec: _titleSpec,
    checkFields: {SourceField.type},
  );
  static const _askedDay = SourcedField(
    key: 'day',
    spec: DaySpec(),
    checkFields: {SourceField.day},
  );

  static const _money = {
    CandidateKind.expense,
    CandidateKind.income,
    CandidateKind.bill,
    CandidateKind.receipt,
  };

  /// Candidates that are no record of another kind.
  static const _notARecord = {CandidateKind.appointment, CandidateKind.unknown};

  /// The last week an earlier part of the story named.
  static TaskWeek? _weekBefore(StoryContext ctx, int index) {
    TaskWeek? out;
    for (final p in ctx.parts) {
      if (p.index >= index) break;
      out = taskWeekIn(taskLower(p.text, tr: p.language == 'tr')) ?? out;
    }
    return out;
  }

  /// The rule reading of one part with every filter, the same for the rule
  /// path and the model path: the person's own to-do or completion
  /// ([readTask]) and no other kind's record in the words (money with an
  /// amount; for a done task anything another kind records: a run, water).
  TaskReading? _read(StoryPart part, StoryContext ctx) {
    if (part.start < 0 || !routes.contains(part.route)) return null;
    if (_underCondition(part, ctx)) return null;
    final input = ctx.input;
    final w = input.writtenAt;
    final r = readTask(
      part.text,
      part.route,
      DateTime(w.year, w.month, w.day),
      language: part.language,
      dayPhrase: ctx.dayOf(part.text).phrase,
      carriedWeek: _weekBefore(ctx, part.index),
    );
    if (r == null) return null;
    final others = parseCaptureCandidates(
      part.text,
      now: w,
      dayFirst: input.dayFirst,
      languageCode: part.language,
    );
    if (others.any((c) => _money.contains(c.kind) && c.amount != null)) {
      return null;
    }
    if (r.state == TaskState.done &&
        others.any((c) => !_notARecord.contains(c.kind))) {
      return null;
    }
    return r;
  }

  static final _sentenceEnd = RegExp(r'[.!?;\n]');

  /// A part next to a condition of the same sentence ("If it rains
  /// tomorrow, | call mom"; "Call mom, | if it rains") is no order of the
  /// person's own.
  static bool _underCondition(StoryPart part, StoryContext ctx) {
    final text = ctx.input.text;
    for (final other in ctx.parts) {
      if ((other.index - part.index).abs() != 1 || other.start < 0) continue;
      final (a, b) = other.index < part.index ? (other, part) : (part, other);
      // The words between the two parts, with the end of the first.
      final gapFrom = a.start + a.text.trimRight().length - 1;
      if (gapFrom < a.start || gapFrom > b.start) continue;
      if (_sentenceEnd.hasMatch(text.substring(gapFrom, b.start))) continue;
      if (taskCondition(other.text, other.language)) return true;
    }
    return false;
  }

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    final r = _read(part, ctx);
    return r == null ? const [] : [_proposal(part, ctx, r)];
  }

  TaskProposal _proposal(StoryPart part, StoryContext ctx, TaskReading r) {
    final input = ctx.input;
    final o = part.start;
    SourceSpan at((int, int) s) => SourceSpan(o + s.$1, o + s.$2);
    final done = r.state == TaskState.done;
    final w = input.writtenAt;
    SourcedField day;
    if (done) {
      day = storyDayField(
        (date: null, ask: false, named: false),
        writtenAt: w,
        text: input.text,
        near: o,
      );
    } else if (r.day.ask || (!r.day.said && ctx.dayOf(part.text).mentioned)) {
      // Two days, or a day the forward words do not read ("3 Ocak", "next
      // month"), also beside a weekday: asked, never guessed.
      day = _askedDay;
    } else {
      final span = r.day.span;
      day = SourcedField(
        key: 'day',
        spec: const DaySpec(),
        value: storyDay(r.day.date ?? w),
        span: span == null ? null : at(span),
        conversion: SourceConversion.dayWords,
        checkFields: const {SourceField.day},
      );
    }
    return TaskProposal(
      partIndex: part.index,
      span: part.span!,
      title: SourcedField(
        key: 'title',
        spec: _titleSpec,
        value: r.title,
        span: at(r.titleSpan),
        checkFields: const {SourceField.type},
      ),
      state: SourcedField(
        key: 'state',
        spec: _stateSpec,
        value: r.state.option,
        span: at(r.stateSpan),
      ),
      day: day,
      writtenAt: w,
      week: done || r.day.ask ? null : r.day.week,
      doneVerbs: r.doneVerbs,
      raw: done ? part.text : '',
      dayPhrase: done ? ctx.dayOf(part.text).phrase : null,
      storyText: input.text,
    );
  }

  /// The title's words each must be written in the story (a title may leave
  /// day words out: "raporu yarın yaz" is "raporu yaz").
  @override
  ModelRow toModelRow(Proposal p) {
    final t = p as TaskProposal;
    final title = t.titleValue;
    // One name when the title stands in the story as it is; else each of
    // its words (a title that left day words out between them).
    final whole =
        title != null &&
        taskLower(t.storyText, tr: true).contains(taskLower(title, tr: true));
    final words = title == null
        ? const <String>[]
        : whole
        ? [title]
        : title.trim().split(RegExp(r'\s+'));
    return ModelRow(
      names: {
        for (final (i, w) in words.indexed)
          if (w.isNotEmpty) i == 0 ? 'title' : 'title.$i': w,
      },
      missing: {if (title == null) 'title': SourceField.type},
      day: parseStoryDay(t.dayValue),
      dayKey: 'day',
      // The due day of an open task comes from forward day words the
      // record day check does not read; its own words are its span.
      checkDay: t.taskState == TaskState.done,
    );
  }

  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) {
    final t = p as TaskProposal;
    final title = t.titleValue?.trim();
    final day = parseStoryDay(t.dayValue);
    // The story's own day, not the clock now: a story of 23:59 chosen after
    // midnight keeps its "today".
    final w = ctx.input.writtenAt;
    final today = DateTime(w.year, w.month, w.day);
    final state = t.taskState;
    return [
      if (title == null || title.isEmpty) const FieldProblem('title', 'asked'),
      if (title != null && title.length > kTaskTitleMax)
        const FieldProblem('title', 'tooLong'),
      if (state == null) const FieldProblem('state', 'asked'),
      if (t.dayValue == null) const FieldProblem('day', 'asked'),
      if (t.dayValue != null && day == null)
        const FieldProblem('day', 'notADay'),
      if (day != null && state == TaskState.done && day.isAfter(today))
        const FieldProblem('day', 'future'),
      if (day != null &&
          state == TaskState.open &&
          day.isBefore(today) &&
          t.dayValue != t.savedDay)
        const FieldProblem('day', 'past'),
      if (day != null && t.week != null && taskWeekOf(day) != t.week)
        const FieldProblem('day', 'week'),
      if (t.closeOnlyAlone) const FieldProblem('state', 'closeOnly'),
    ];
  }

  static bool _holds(String text, String name, bool tr) => RegExp(
    '(?<![\\p{L}\\p{N}])${RegExp.escape(taskLower(name.trim(), tr: tr))}'
    '(?![\\p{L}\\p{N}])',
    unicode: true,
  ).hasMatch(taskLower(text, tr: tr));

  /// Model rows of the AI path (`task`: data `title`, `state` open|done).
  /// The row counts only where the part's own words read as a task of the
  /// same state, with the same filters as the rule path; a title the words
  /// do not hold as whole words is asked; the day is the rule path's.
  @override
  Proposal? fromModel(
    Map<String, Object?> row,
    int partIndex,
    StoryContext ctx,
  ) {
    if (row['type'] != 'task') return null;
    final data = row['data'];
    if (data is! Map) return null;
    // A task row has no number to place it by: the part is the one whose
    // words hold its title, or the only part that reads as a task.
    if (partIndex < 0) partIndex = _partOfTitle(data['title'], ctx);
    if (partIndex < 0 || partIndex >= ctx.parts.length) return null;
    final part = ctx.parts[partIndex];
    final r = _read(part, ctx);
    if (r == null) return null;
    final state = switch (data['state']) {
      'open' => TaskState.open,
      'done' => TaskState.done,
      _ => null,
    };
    // A state the words contradict ("done" for a plan) is not this kind.
    if (state != r.state) return null;
    final base = _proposal(part, ctx, r);
    final name = data['title'];
    SourcedField title = _askedTitle;
    final tr = part.language == 'tr';
    if (name is String &&
        name.trim().isNotEmpty &&
        _holds(part.text, name, tr)) {
      final n = taskLower(name.trim(), tr: tr);
      final at = RegExp(
        '(?<![\\p{L}\\p{N}])${RegExp.escape(n)}(?![\\p{L}\\p{N}])',
        unicode: true,
      ).firstMatch(taskLower(part.text, tr: tr))!.start;
      title = SourcedField(
        key: 'title',
        spec: _titleSpec,
        value: part.text.substring(at, at + n.length),
        span: SourceSpan(part.start + at, part.start + at + n.length),
        checkFields: const {SourceField.type},
      );
    }
    return TaskProposal(
      partIndex: partIndex,
      span: base.span,
      title: title,
      state: base.state,
      day: base.day,
      writtenAt: base.writtenAt,
      week: base.week,
      doneVerbs: base.doneVerbs,
      raw: base.raw,
      dayPhrase: base.dayPhrase,
      storyText: base.storyText,
    );
  }

  int _partOfTitle(Object? title, StoryContext ctx) {
    final readable = [
      for (final p in ctx.parts)
        if (_read(p, ctx) != null) p,
    ];
    if (title is String && title.trim().isNotEmpty) {
      for (final p in readable) {
        if (_holds(p.text, title, p.language == 'tr')) return p.index;
      }
    }
    return readable.length == 1 ? readable.single.index : -1;
  }

  // --- the open task a done one closes ---

  /// A done task whose words name exactly ONE open task of [ownerRef], with
  /// a generic completion or the task's own verb ([taskDoneFits]), closes
  /// it; none or two: it closes nothing (a done task of its own).
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    if (p is! TaskProposal) return p;
    // What the person saw is what is written: a close once found stays until
    // the words or the state change (the writer answers for a task done or
    // gone meanwhile), and one taken away is not found again. The step runs
    // a second time at choose.
    if (p.closeTakenAway || p.closes != null) return p;
    final port = _port ?? TaskStoryPorts.current;
    final title = p.titleValue;
    if (port == null || p.taskState != TaskState.done || title == null) {
      return p.closing(null, null);
    }
    final words = taskWords(title);
    final fits = [
      for (final t in await port.openTasks(ownerRef))
        if (taskWordsMeet(words, taskWords(t.title)) &&
            taskDoneFits(p.doneVerbs, t.title))
          t,
    ];
    return fits.length == 1
        ? p.closing(fits.single.recordId, fits.single.title)
        : p.closing(null, null);
  }

  // --- the same task from another path ---

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async {
    final port = _port ?? TaskStoryPorts.current;
    if (port == null) return const [];
    return [
      for (final t in [
        ...await port.openOn(ownerRef, day),
        ...await port.doneOn(ownerRef, day),
      ])
        if (t.day == day) t,
    ];
  }

  /// A saved task of the same name and state on that day (told twice) is
  /// the same task. A done one that closes an open task is not a repeat.
  @override
  bool same(Proposal p, ExistingRecord e) {
    if (p is! TaskProposal || e is! TaskRecord || p.closes != null) {
      return false;
    }
    final title = p.titleValue, state = p.taskState;
    return title != null &&
        state != null &&
        (state == TaskState.done) == e.done &&
        p.dayValue == e.day &&
        taskNameKey(title) == taskNameKey(e.title);
  }

  @override
  bool sameProposal(Proposal a, Proposal b) {
    if (a is! TaskProposal || b is! TaskProposal) return false;
    final ta = a.titleValue, tb = b.titleValue;
    return ta != null &&
        tb != null &&
        a.taskState != null &&
        a.taskState == b.taskState &&
        a.dayValue != null &&
        a.dayValue == b.dayValue &&
        taskNameKey(ta) == taskNameKey(tb);
  }
}
