/// L2-080 — one saved day entry (water, sleep) opened from the list that shows
/// it, and the day a list row or card belongs to, in the words of the language.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/app/di/day_entry_words.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// [title] is the entry as its row shows it. The number is shown and typed in
/// [unit]; one [unit] is [perUnit] of what the entry stores. The sheet
/// shows the sentence the entry was made from, when there is one.
Future<void> openDayEntry(
  BuildContext context,
  WidgetRef ref,
  DailyEntry e, {
  required String title,
  required String unit,
  double perUnit = 1,
}) => openSavedRecord(
  context,
  SavedRecordActions(
    title: title,
    // The sheet opens at once; the words come when they are read.
    said: ref
        .read(dayEntryWordsProvider.future)
        .then<String?>((words) => words[e.id], onError: (Object _) => null),
    value: e.value / perUnit,
    unit: unit,
    correct: (v) =>
        ref.read(savedDayEntryChangeProvider).correct(e, v * perUnit),
    delete: () => ref.read(savedDayEntryChangeProvider).delete(e),
  ),
);

String dayEntryDate(BuildContext context, DateTime day) => DateFormat.yMMMEd(
  Localizations.localeOf(context).toLanguageTag(),
).format(day);
