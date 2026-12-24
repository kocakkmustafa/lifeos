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

/// Open (still to do) or done.
enum TaskState {
  open('storyTaskStateOpen'),
  done('storyTaskStateDone');

  const TaskState(this.option);

  /// The option key of the strip's choice.
  final String option;

  static TaskState? ofOption(Object? v) {
    for (final s in values) {
      if (s.option == v) return s;
    }
    return null;
  }
}

/// Longest title kept.
const kTaskTitleMax = 120;

/// Error of the port when the active scope is not the write's owner.
const kTaskForeignOwner = 'owner';

// --- words -----------------------------------------------------------------

/// Lower case with the same length as [s] (Turkish I and İ kept one letter),
/// so a place in it is a place in [s].
String _lower(String s) {
  final b = StringBuffer();
  for (final r in s.runes) {
    final c = String.fromCharCode(r);
    final l = switch (c) {
      'I' => 'ı',
      'İ' => 'i',
      _ => c.toLowerCase(),
    };
    b.write(l.length == c.length ? l : c);
  }
  return b.toString();
}

/// Folded for comparing names: lower case, no marks, single spaces.
String taskNameKey(String s) {
  const from = 'ıişğüöçâîûéèêáàíóúñäß';
  const to = 'iisguocaiueeeaaiounas';
  final b = StringBuffer();
  for (final r in _lower(s.trim()).runes) {
    final c = String.fromCharCode(r);
    final i = from.indexOf(c);
    b.write(i >= 0 ? to[i] : c);
  }
  return b
      .toString()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();
}

const _stop = {
  'the', 'a', 'an', 'my', 'to', 'with', 'of', 'for', 'and', 'task', //
  'bir', 've', 'ile', 'icin', 'gorev', 'gorevi', 'gorevini', //
  'den', 'der', 'die', 'das', 'el', 'la', 'los', 'las',
};

/// The words of a title that name the thing (no articles, no "task").
Set<String> taskWords(String title) => {
  for (final w in taskNameKey(title).split(' '))
    if (w.length >= 2 && !_stop.contains(w)) w,
};

/// Do the words of a done sentence name this open task? Every word of
/// [done] meets a word of [open] where one begins the other (a case ending:
/// "raporu" and "rapor"), at least three letters long.
bool taskWordsMeet(Set<String> done, Set<String> open) =>
    done.isNotEmpty &&
    done.every(
      (d) => open.any(
        (o) =>
            (o.startsWith(d) || d.startsWith(o)) &&
            (o.length < d.length ? o.length : d.length) >= 3,
      ),
    );

const _l = r'(?<![\p{L}\p{N}])';
const _r = r'(?![\p{L}\p{N}])';

RegExp _re(String body) => RegExp('$_l(?:$body)$_r', unicode: true);

/// Words that say a task is done, in the past.
final _doneWords = _re(
  'bitirdim|bitirdik|tamamladım|tamamladık|hallettim|hallettik|yaptım|'
  'yaptık|bitti|tamamlandı|halledildi|yapıldı|bitirildi|'
  'finished|completed|done|did|ticked off|checked off|crossed off|'
  'erledigt|abgeschlossen|terminé|completé|hice|hecho|terminado',
);

/// A leading mark of a task list ("görev:", "todo -").
final _marker = RegExp(
  r'^\s*(?:görev|yapılacaklar|yapılacak|todo|to-do|to do|task|aufgabe|tarea)'
  r'\s*[:\-–]\s*',
  unicode: true,
);

/// Leading words of a plan that are not the task ("I need to", "plan:").
final _leadIn = RegExp(
  r'^\s*(?:(?:plan(?: for)?|planı)\s*[:\-–]?\s*)?'
  // "I" is lowered to the Turkish dotless letter: both are read.
  r"(?:(?:[iı]\s+)?(?:need to|have to|must|will|'ll|am going to|"
  r"'m going to|want to|plan to|should)\s+|[iı]\s+|remind me to\s+|"
  r"(?:[iı]'ve|[iı] have)\s+|just\s+|finally\s+|ich muss\s+|"
  r'tengo que\s+)*',
  unicode: true,
);

/// Words of an English past ("called", "went") that say a thing happened.
final _pastEn = _re(
  r'[a-z]{3,}ed|did|went|made|wrote|paid|bought|sent|took|got|ate|drank|'
  r'slept|ran|met|saw|gave|spent|was|were|had',
);

/// A Turkish verb in the past ("koştum", "gittik", "aradı").
final _pastTr = _re(r'\p{L}+[dt][ıiuü](?:m|k|n|nız|niz|nuz|nüz)?');

// --- forward days ----------------------------------------------------------

const _weekdays = <String, int>{
  'pazartesi': 1, 'salı': 2, 'çarşamba': 3, 'perşembe': 4, 'cuma': 5, //
  'cumartesi': 6, 'pazar': 7,
  'monday': 1, 'tuesday': 2, 'wednesday': 3, 'thursday': 4, 'friday': 5,
  'saturday': 6, 'sunday': 7,
  'montag': 1, 'dienstag': 2, 'mittwoch': 3, 'donnerstag': 4, 'freitag': 5,
  'samstag': 6, 'sonntag': 7,
  'lunes': 1, 'martes': 2, 'miércoles': 3, 'jueves': 4, 'viernes': 5,
  'sábado': 6, 'domingo': 7,
};

final _dayAfter = _re(
  r'öbür gün|yarından sonra|the day after tomorrow|day after tomorrow|'
  r'übermorgen|pasado mañana',
);
final _today = _re(r"bugün(?:e|den|ün)?|today|tonight|bu akşam|heute|hoy");
final _tomorrow = _re(
  r'yarın(?:a|dan|ki)?|tomorrow|(?<!am |guten |heute )morgen|'
  r'(?<!la |esta |por la )mañana',
);
final _thisWeek = _re(r'bu hafta(?:ya)?|this week|diese woche|esta semana');
final _nextWeek = _re(
  r'haftaya|gelecek hafta|önümüzdeki hafta|next week|nächste woche|'
  r'la próxima semana|la semana que viene',
);
final _weekday = _re(
  // Turkish names take a case ending, except "pazar" (also "market").
  '(?:next |on |am |el |by )?(?:'
  '(?:pazartesi|salı|çarşamba|perşembe|cumartesi|cuma)'
  "(?:'?(?:ya|ye|a|e|dan|den))?(?: günü)?(?: kadar)?|pazar(?: günü)?|"
  'monday|tuesday|wednesday|thursday|friday|saturday|sunday|'
  'montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonntag|'
  'lunes|martes|miércoles|jueves|viernes|sábado|domingo)',
);

/// "by Friday", "until"... after a weekday a Turkish "kadar" and the
/// English "by" mean the same due day.
int? _weekdayOf(String match) {
  for (final w in match.split(RegExp(r"[\s']+"))) {
    for (final e in _weekdays.entries) {
      if (w == e.key) return e.value;
    }
    // Case endings: the longest name the word begins with.
    String? best;
    for (final n in _weekdays.keys) {
      if (w.startsWith(n) && (best == null || n.length > best.length)) {
        best = n;
      }
    }
    if (best != null && best != 'pazar') return _weekdays[best];
  }
  return null;
}

DateTime _sundayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day + (7 - d.weekday));

/// ISO week 'yyyy-Www' of [d].
String taskWeekOf(DateTime d) {
  final thursday = DateTime(d.year, d.month, d.day + (4 - d.weekday));
  final first = DateTime(thursday.year, 1, 1);
  final n = (thursday.difference(first).inDays ~/ 7) + 1;
  return '${thursday.year}-W${n.toString().padLeft(2, '0')}';
}

/// A week the words name.
enum TaskWeek { current, next }

/// The last week named in [low], or null.
TaskWeek? taskWeekIn(String low) {
  TaskWeek? out;
  var at = -1;
  for (final m in _thisWeek.allMatches(low)) {
    if (m.start > at) (at, out) = (m.start, TaskWeek.current);
  }
  for (final m in _nextWeek.allMatches(low)) {
    if (m.start > at) (at, out) = (m.start, TaskWeek.next);
  }
  return out;
}

/// The forward day [low] (lower case of a part) names, from [today] (the
/// story's local day). [spans]: where the day words stand. [ask]: day words
/// that do not give one day (two different days).
class TaskDayReading {
  const TaskDayReading({
    this.date,
    this.week,
    this.spans = const [],
    this.ask = false,
  });
  final DateTime? date;
  final String? week;
  final List<(int, int)> spans;
  final bool ask;
  bool get said => spans.isNotEmpty;
}

TaskDayReading readTaskDay(String low, DateTime today, {TaskWeek? carried}) {
  final spans = <(int, int)>[];
  final days = <DateTime>{};
  String? week;
  final taken = <(int, int)>[];
  bool free(Match m) => !taken.any((t) => m.start < t.$2 && t.$1 < m.end);
  void take(Match m) {
    taken.add((m.start, m.end));
    spans.add((m.start, m.end));
  }

  DateTime plus(int n) => DateTime(today.year, today.month, today.day + n);
  for (final m in _dayAfter.allMatches(low)) {
    if (!free(m)) continue;
    take(m);
    days.add(plus(2));
  }
  for (final m in _today.allMatches(low)) {
    if (!free(m)) continue;
    take(m);
    days.add(plus(0));
  }
  for (final m in _tomorrow.allMatches(low)) {
    if (!free(m)) continue;
    take(m);
    days.add(plus(1));
  }
  var nextWeek = false, thisWeek = false;
  for (final m in _nextWeek.allMatches(low)) {
    if (!free(m)) continue;
    take(m);
    nextWeek = true;
  }
  for (final m in _thisWeek.allMatches(low)) {
    if (!free(m)) continue;
    take(m);
    thisWeek = true;
  }
  final weekdays = <int>{};
  var nextNamed = false;
  for (final m in _weekday.allMatches(low)) {
    if (!free(m)) continue;
    final wd = _weekdayOf(m.group(0)!);
    if (wd == null) continue;
    take(m);
    weekdays.add(wd);
    if (m.group(0)!.startsWith('next ')) nextNamed = true;
  }
  if (thisWeek && nextWeek) return TaskDayReading(spans: spans, ask: true);
  // "Next week: gym on Monday, dentist on Wednesday": a weekday of a later
  // part keeps the week an earlier part of the story named.
  if (!thisWeek && !nextWeek && !nextNamed) {
    nextWeek = carried == TaskWeek.next;
    thisWeek = carried == TaskWeek.current;
  }
  final monday = plus(1 - today.weekday);
  if (weekdays.isNotEmpty) {
    for (final wd in weekdays) {
      if (nextWeek || nextNamed) {
        days.add(DateTime(monday.year, monday.month, monday.day + 7 + wd - 1));
      } else if (thisWeek) {
        days.add(DateTime(monday.year, monday.month, monday.day + wd - 1));
      } else {
        days.add(plus((wd - today.weekday) % 7));
      }
    }
  } else if (thisWeek || nextWeek) {
    final d = thisWeek ? today : plus(7);
    days.add(_sundayOf(d));
    week = taskWeekOf(d);
  }
  if (days.length > 1) return TaskDayReading(spans: spans, ask: true);
  return TaskDayReading(
    date: days.isEmpty ? null : days.first,
    week: week,
    spans: spans,
  );
}

// --- reading one part ------------------------------------------------------

/// What the rule path reads in one part.
class TaskReading {
  const TaskReading({
    required this.state,
    required this.stateSpan,
    this.title,
    this.titleSpan,
    this.day = const TaskDayReading(),
  });
  final TaskState state;

  /// The words that say open or done (the verb, the mark, the day words, or
  /// the whole part for a plan).
  final (int, int) stateSpan;
  final String? title;
  final (int, int)? titleSpan;

  /// Forward day words (open tasks only).
  final TaskDayReading day;
}

/// Reads [text] (one part) routed as [route], written on [today]. Null: no
/// task in these words. [pastPhrase]: day words of the record rule ("dün")
/// to leave out of a done title.
TaskReading? readTask(
  String text,
  MessageRoute route,
  DateTime today, {
  String pastPhrase = '',
  TaskWeek? carriedWeek,
}) {
  if (route != MessageRoute.plan && route != MessageRoute.record) return null;
  final low = _lower(text);
  final cut = <(int, int)>[];
  final marker = _marker.firstMatch(low);
  if (marker != null) cut.add((marker.start, marker.end));
  final day = readTaskDay(low, today, carried: carriedWeek);
  final doneAt = route == MessageRoute.record
      ? _doneWords.firstMatch(low)
      : null;
  TaskState state;
  (int, int) stateSpan;
  if (doneAt != null) {
    state = TaskState.done;
    stateSpan = (doneAt.start, doneAt.end);
    cut.add(stateSpan);
    // Day words of the record rule and today's words are not the title.
    for (final s in day.spans) {
      cut.add(s);
    }
    for (final w in pastPhrase.split(' ')) {
      if (w.isEmpty) continue;
      final lw = _lower(w);
      for (var at = low.indexOf(lw); at >= 0; at = low.indexOf(lw, at + 1)) {
        cut.add((at, at + lw.length));
      }
    }
  } else {
    if (route == MessageRoute.record) {
      // An order in the record route is a task only with a list mark or
      // forward day words, and never when a verb tells a past event.
      if (marker == null && !day.said) return null;
      if (_pastTr.hasMatch(_without(low, day.spans)) ||
          _pastEn.hasMatch(_without(low, day.spans))) {
        return null;
      }
    }
    state = TaskState.open;
    for (final s in day.spans) {
      cut.add(s);
    }
    stateSpan = marker != null
        ? (marker.start, marker.end)
        : day.said
        ? day.spans.first
        : (0, text.length);
  }
  final t = _titleOf(text, low, cut);
  return TaskReading(
    state: state,
    stateSpan: stateSpan,
    title: t?.$1,
    titleSpan: t == null ? null : (t.$2, t.$3),
    day: state == TaskState.open ? day : const TaskDayReading(),
  );
}

String _without(String low, List<(int, int)> spans) {
  final b = low.split('');
  for (final (a, e) in spans) {
    for (var i = a; i < e; i++) {
      b[i] = ' ';
    }
  }
  return b.join();
}

final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);
final _trailing = RegExp(r'[\s,.;:!\-–]+$');
final _leadPunct = RegExp(r'^[\s,.;:!\-–]+');
final _tailWords = RegExp(
  r'(?:\s+(?:please|lütfen|bitti|da|de|on|by|until|kadar|günü|with|am|el))+$',
  unicode: true,
);

/// The title: the words left when the cut spans are out, from the first to
/// the last one left, as written. Null when no letter is left.
(String, int, int)? _titleOf(String text, String low, List<(int, int)> cut) {
  final masked = _without(low, cut);
  var a = 0, e = masked.length;
  // Leading lead-in words and punctuation, then trailing ones.
  for (var guard = 0; guard < 4; guard++) {
    final rest = masked.substring(a, e);
    final p = _leadPunct.firstMatch(rest);
    if (p != null && p.end > 0) a += p.end;
    final lead = _leadIn.firstMatch(masked.substring(a, e));
    if (lead != null && lead.end > 0) a += lead.end;
  }
  for (var guard = 0; guard < 4; guard++) {
    final rest = masked.substring(a, e);
    final t = _trailing.firstMatch(rest);
    if (t != null && t.start < rest.length) e = a + t.start;
    final w = _tailWords.firstMatch(masked.substring(a, e));
    if (w != null && w.start < e - a) e = a + w.start;
  }
  if (a >= e) return null;
  final title = text.substring(a, e);
  if (!_letter.hasMatch(title)) return null;
  return (title, a, e);
}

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
    this.raw = '',
    this.dayPhrase,
    this.storyText = '',
  });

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

  /// 'yyyy-Www' when the words said a week ("this week").
  final String? week;

  /// The owner's open task this done one closes (found by [KindPrepare]).
  final String? closes;
  final String? closesTitle;
  final String raw;
  final String? dayPhrase;
  final String storyText;

  String? get titleValue => title.value as String?;
  TaskState? get taskState => TaskState.ofOption(state.value);
  String? get dayValue => day.value as String?;

  @override
  List<SourcedField> get fields => [title, state, day];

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
        clearCloses: true,
      ),
      'day' => _copy(day: fix(day, value is String)),
      _ => throw ArgumentError.value(key, 'key'),
    };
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
  }) => TaskProposal(
    partIndex: partIndex,
    span: span,
    title: title ?? this.title,
    state: state ?? this.state,
    day: day ?? this.day,
    writtenAt: writtenAt,
    week: week,
    closes: clearCloses ? closes : (closes ?? this.closes),
    closesTitle: clearCloses ? closesTitle : (closesTitle ?? this.closesTitle),
    raw: raw,
    dayPhrase: dayPhrase,
    storyText: storyText,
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
    final title = p.titleValue?.trim(), state = p.taskState;
    final day = p.dayValue;
    if (title == null ||
        title.isEmpty ||
        title.length > kTaskTitleMax ||
        state == null ||
        day == null ||
        parseStoryDay(day) == null) {
      return const KindWriteResult(StoryWriteStatus.rejected, error: 'asked');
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
    return storyResultOf(r, c.recordId, failedLeavesNoRow: true);
  }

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
    : _port = port; // ignore: prefer_initializing_formals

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
      out = taskWeekIn(_lower(p.text)) ?? out;
    }
    return out;
  }

  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) {
    if (part.start < 0) return const [];
    final input = ctx.input;
    final w = input.writtenAt;
    final today = DateTime(w.year, w.month, w.day);
    final phrase = ctx.dayOf(part.text).phrase;
    final r = readTask(
      part.text,
      part.route,
      today,
      pastPhrase: phrase,
      carriedWeek: _weekBefore(ctx, part.index),
    );
    if (r == null || r.title == null) return const [];
    // Another kind's record in these words (money, water, a workout done):
    // not a task. A plan keeps everything but money, which the finance
    // kinds read.
    final others = parseCaptureCandidates(
      part.text,
      now: w,
      dayFirst: input.dayFirst,
      languageCode: part.language,
    );
    if (others.any((c) => _money.contains(c.kind) && c.amount != null)) {
      return const [];
    }
    if (r.state == TaskState.done &&
        others.any((c) => !_notARecord.contains(c.kind))) {
      return const [];
    }
    return [_proposal(part, ctx, r)];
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
      // month"): asked, never guessed.
      day = _askedDay;
    } else {
      day = SourcedField(
        key: 'day',
        spec: const DaySpec(),
        value: storyDay(r.day.date ?? w),
        span: r.day.said ? at(r.day.spans.first) : null,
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
        span: at(r.titleSpan!),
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
      week: done ? null : r.day.week,
      raw: done ? part.text : '',
      dayPhrase: done ? ctx.dayOf(part.text).phrase : null,
      storyText: input.text,
    );
  }

  @override
  ModelRow toModelRow(Proposal p) {
    final t = p as TaskProposal;
    final title = t.titleValue;
    return ModelRow(
      names: {'title': ?title},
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
      if (day != null && state == TaskState.open && day.isBefore(today))
        const FieldProblem('day', 'past'),
    ];
  }

  /// Model rows of the AI path (`task`: data `title`, `state` open|done).
  /// The row counts only where the part's own words read as a task of the
  /// same state; a title the words do not hold is asked; the day is the
  /// rule path's.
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
    if (part.start < 0) return null;
    final r = _read(part, ctx);
    if (r == null) return null;
    final state = switch (data['state']) {
      'open' => TaskState.open,
      'done' => TaskState.done,
      _ => null,
    };
    // A state the words contradict ("done" for a plan) is not this kind.
    if (state != r.state) return null;
    final base = _proposal(
      part,
      ctx,
      TaskReading(
        state: r.state,
        stateSpan: r.stateSpan,
        title: r.title ?? '',
        titleSpan: r.titleSpan ?? (0, 0),
        day: r.day,
      ),
    );
    final name = data['title'];
    SourcedField title = _askedTitle;
    if (name is String && name.trim().isNotEmpty) {
      final low = _lower(part.text), n = _lower(name.trim());
      final at = low.indexOf(n);
      if (at >= 0) {
        title = SourcedField(
          key: 'title',
          spec: _titleSpec,
          value: part.text.substring(at, at + n.length),
          span: SourceSpan(part.start + at, part.start + at + n.length),
          checkFields: const {SourceField.type},
        );
      }
    }
    return TaskProposal(
      partIndex: partIndex,
      span: base.span,
      title: title,
      state: base.state,
      day: base.day,
      writtenAt: base.writtenAt,
      week: base.week,
      raw: base.raw,
      dayPhrase: base.dayPhrase,
      storyText: base.storyText,
    );
  }

  TaskReading? _read(StoryPart part, StoryContext ctx) {
    if (!routes.contains(part.route)) return null;
    final w = ctx.input.writtenAt;
    return readTask(
      part.text,
      part.route,
      DateTime(w.year, w.month, w.day),
      pastPhrase: ctx.dayOf(part.text).phrase,
      carriedWeek: _weekBefore(ctx, part.index),
    );
  }

  int _partOfTitle(Object? title, StoryContext ctx) {
    final readable = [
      for (final p in ctx.parts)
        if (p.start >= 0 && _read(p, ctx) != null) p,
    ];
    if (title is String && title.trim().isNotEmpty) {
      final t = _lower(title.trim());
      for (final p in readable) {
        if (_lower(p.text).contains(t)) return p.index;
      }
    }
    return readable.length == 1 ? readable.single.index : -1;
  }

  // --- the open task a done one closes ---

  /// A done task whose words name exactly ONE open task of [ownerRef]
  /// closes it; none or two: it closes nothing (a done task of its own).
  @override
  Future<Proposal> prepare(Proposal p, String ownerRef) async {
    if (p is! TaskProposal) return p;
    final port = _port ?? TaskStoryPorts.current;
    final title = p.titleValue;
    if (port == null || p.taskState != TaskState.done || title == null) {
      return p.closing(null, null);
    }
    final words = taskWords(title);
    final fits = [
      for (final t in await port.openTasks(ownerRef))
        if (taskWordsMeet(words, taskWords(t.title))) t,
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
