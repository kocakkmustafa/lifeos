/// L2-080 — a saved study session opened from the list that shows it, and the
/// sessions behind one row of the history (a day, a week).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/education_invalidate.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// The session [id] on [course]: its [minutes], its deletion. Without a
/// [course] that still stands it can only be deleted.
Future<void> openStudyLog(
  BuildContext context, {
  required String id,
  required int minutes,
  required String? course,
}) {
  final s = LifeStrings.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final change = container.read(savedStudyChangeProvider)(
    changed: () => invalidateEducationProviders(container.invalidate),
  );
  return openSavedRecord(
    context,
    SavedRecordActions(
      title: [?course, s.eduDuration(minutes)].join(' · '),
      value: minutes.toDouble(),
      unit: s.minUnit,
      correct: course == null ? null : (to) => change.correct(id, to),
      delete: () => change.delete(id),
    ),
  );
}

typedef _Session = ({String id, String course, String date, int minutes});

/// One tap opens one list: a second while it is read does nothing.
var _opening = false;

/// The sessions from [start] to [end]: the only one opens, of several one is
/// chosen first.
Future<void> openStudyDays(
  BuildContext context,
  DateTime start,
  DateTime end,
) async {
  if (_opening) return;
  _opening = true;
  final container = ProviderScope.containerOf(context, listen: false);
  final account = ScopeService.generation;
  final List<_Session> logs;
  final Map<String, String> names;
  try {
    logs = [
      for (final l
          in await container
              .read(studyLogServiceProvider)
              .logsBetween(start, end))
        (id: l.id, course: l.courseId, date: l.date, minutes: l.minutesStudied),
    ];
    names = {
      for (final c
          in await container.read(coursesRepositoryProvider).getCourses())
        c.id: c.name,
    };
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(LifeStrings.of(context).eduLoadError)),
      );
    }
    return;
  } finally {
    _opening = false;
  }
  bool stale() => !context.mounted || ScopeService.generation != account;
  if (logs.isEmpty || !context.mounted || stale()) return;
  String name(_Session l) => names[l.course] ?? l.course;
  var log = logs.length == 1 ? logs.single : null;
  if (log == null) {
    final s = LifeStrings.of(context);
    final date = DateFormat.MMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    log = await showModalBottomSheet<_Session>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            for (final l in logs.reversed)
              LifeRow(
                key: ValueKey('study-day-log-${l.id}'),
                title: name(l),
                subtitle: switch (DateTime.tryParse(l.date)) {
                  final DateTime d => date.format(d),
                  null => null,
                },
                value: s.eduDuration(l.minutes),
                onTap: () => Navigator.of(sheet).pop(l),
              ),
          ],
        ),
      ),
    );
  }
  if (log == null || !context.mounted || stale()) return;
  await openStudyLog(
    context,
    id: log.id,
    minutes: log.minutes,
    course: names[log.course],
  );
}
