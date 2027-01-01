/// L2-081 — the tasks told in the chat, on Today: what is still to do (open
/// tasks due today or earlier, or undated: an open task stays open on the
/// next days) apart from what was done today, and below both, small, what is
/// told for a later day, with its day (L2-237). Read through the bound task
/// port for the signed-in owner only; shown only while the task kind is
/// live and the port is bound (the release switch stays off until then).
library;

import 'dart:async';

import 'package:flutter/foundation.dart' show mergeSort;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart'
    show parseStoryDay;
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

class StoryTasksCard extends StatefulWidget {
  const StoryTasksCard({
    super.key,
    required this.date,
    this.owner,
    this.port,
    this.kinds,
    this.clock = DateTime.now,
  });

  /// The screen's day; the card reads the day of [clock] when it is later
  /// (the app stayed open past midnight).
  final DateTime date;
  final DateTime Function() clock;

  /// Tests give their own; defaults: the active scope's owner, the bound
  /// port, the live kinds.
  final String Function()? owner;
  final TaskStoryPort? port;
  final StoryKinds? kinds;

  @override
  State<StoryTasksCard> createState() => _StoryTasksCardState();
}

typedef _Tasks = ({
  List<TaskRecord> open,
  List<TaskRecord> done,
  List<TaskRecord> later,
});

class _StoryTasksCardState extends State<StoryTasksCard>
    with WidgetsBindingObserver {
  Future<_Tasks>? _tasks;
  Timer? _tick;

  /// Read again while shown: a task told in the chat (opened above Today)
  /// appears on return, and the day turns at midnight.
  static const _every = Duration(seconds: 30);

  static String _day(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tasks = _read();
    _tick = Timer.periodic(_every, (_) => _refresh());
    // A task saved or undone in the chat's strip shows at once.
    storyWrites.addListener(_refresh);
  }

  @override
  void dispose() {
    _tick?.cancel();
    storyWrites.removeListener(_refresh);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  void _refresh() {
    if (!mounted) return;
    final next = _read();
    setState(() {
      _tasks = next;
    });
  }

  @override
  void didUpdateWidget(StoryTasksCard old) {
    super.didUpdateWidget(old);
    if (_day(old.date) != _day(widget.date)) _tasks = _read();
  }

  Future<_Tasks>? _read() {
    final kinds = widget.kinds ?? StoryKinds.live();
    final port = widget.port ?? TaskStoryPorts.current;
    if (port == null || kinds.byId(TaskKind.kindId) == null) return null;
    final owner =
        (widget.owner ??
        () => FinanceOwnerRefs.forScope(ScopeService.currentScope()))();
    final now = widget.clock();
    final day = _day(now.isAfter(widget.date) ? now : widget.date);
    return _both(port, owner, day);
  }

  static Future<_Tasks> _both(
    TaskStoryPort port,
    String owner,
    String day,
  ) async {
    final open = await port.openOn(owner, day);
    final done = await port.doneOn(owner, day);
    final all = await port.openTasks(owner);
    return (open: open, done: done, later: _later(all, open, day));
  }

  /// The open tasks due after [day] that [open] does not hold, the nearest
  /// day first; tasks of one day keep the order in which they were told.
  static List<TaskRecord> _later(
    List<TaskRecord> all,
    List<TaskRecord> open,
    String day,
  ) {
    final shown = {for (final r in open) r.recordId};
    final later = [
      for (final r in all)
        if (r.day.compareTo(day) > 0 && !shown.contains(r.recordId)) r,
    ];
    mergeSort(later, compare: (a, b) => a.day.compareTo(b.day));
    return later;
  }

  /// The day of a later task in the words of the language, with its year
  /// when that is not the year of [today].
  static String _dayText(BuildContext context, String day, DateTime today) {
    final d = parseStoryDay(day);
    if (d == null) return day;
    final locale = Localizations.localeOf(context).toString();
    return (d.year == today.year
            ? DateFormat.MMMEd(locale)
            : DateFormat.yMMMEd(locale))
        .format(d);
  }

  @override
  Widget build(BuildContext context) {
    final f = _tasks;
    if (f == null) return const SizedBox.shrink();
    return FutureBuilder<_Tasks>(
      future: f,
      builder: (context, snap) {
        final t = snap.data;
        if (t == null ||
            (t.open.isEmpty && t.done.isEmpty && t.later.isEmpty)) {
          return const SizedBox.shrink();
        }
        final s = AppLocalizations.of(context)!;
        Widget list(String title, List<TaskRecord> items, bool done) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: LifeType.label(context)),
            const SizedBox(height: 4),
            for (final r in items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(r.title, style: LifeType.body(context)),
                    ),
                  ],
                ),
              ),
          ],
        );
        final today = widget.clock();
        Widget later() => Column(
          key: const Key('story_tasks_later'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.storyTasksLater, style: LifeType.label(context)),
            const SizedBox(height: 4),
            for (final r in t.later)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.event_outlined, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.title, style: LifeType.caption(context)),
                            Text(
                              _dayText(context, r.day, today),
                              style: LifeType.label(context),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: LifeCard(
            key: const Key('story_tasks_card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (t.open.isNotEmpty) list(s.storyTasksOpen, t.open, false),
                if (t.open.isNotEmpty && t.done.isNotEmpty)
                  const SizedBox(height: 12),
                if (t.done.isNotEmpty) list(s.storyTasksDone, t.done, true),
                if (t.later.isNotEmpty &&
                    (t.open.isNotEmpty || t.done.isNotEmpty))
                  const SizedBox(height: 12),
                if (t.later.isNotEmpty) later(),
              ],
            ),
          ),
        );
      },
    );
  }
}
