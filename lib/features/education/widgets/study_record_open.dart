/// L2-080 — a saved study session opened from the list that shows it, and the
/// sessions behind one row of the history (a day, a week).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/domain/saved_study_change.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/education_invalidate.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// The session [log] on [course]: its minutes, its deletion.
Future<void> openStudyLog(
  BuildContext context,
  StudyDailyLogData log,
  String course,
) {
  final s = LifeStrings.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  final change = SavedStudyChange(
    container.read(appDatabaseProvider),
    changed: () => invalidateEducationProviders(container.invalidate),
  );
  return openSavedRecord(
    context,
    SavedRecordActions(
      title: '$course · ${s.eduDuration(log.minutesStudied)}',
      value: log.minutesStudied.toDouble(),
      unit: s.minUnit,
      correct: (minutes) => change.correct(log.id, minutes),
      delete: () => change.delete(log.id),
    ),
  );
}

/// The sessions from [start] to [end]: the only one opens, of several one is
/// chosen first.
Future<void> openStudyDays(
  BuildContext context,
  DateTime start,
  DateTime end,
) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final List<StudyDailyLogData> logs;
  final Map<String, String> names;
  try {
    logs = await container
        .read(studyLogServiceProvider)
        .logsBetween(start, end);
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
  }
  if (logs.isEmpty || !context.mounted) return;
  String name(StudyDailyLogData l) => names[l.courseId] ?? l.courseId;
  var log = logs.length == 1 ? logs.single : null;
  if (log == null) {
    final s = LifeStrings.of(context);
    final date = DateFormat.MMMEd(
      Localizations.localeOf(context).toLanguageTag(),
    );
    log = await showModalBottomSheet<StudyDailyLogData>(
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
                value: s.eduDuration(l.minutesStudied),
                onTap: () => Navigator.of(sheet).pop(l),
              ),
          ],
        ),
      ),
    );
  }
  if (log == null || !context.mounted) return;
  await openStudyLog(context, log, name(log));
}
