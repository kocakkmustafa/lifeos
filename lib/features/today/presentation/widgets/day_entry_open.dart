/// L2-080 — one saved day entry (water, sleep) opened from the list that shows
/// it, and the day a list row or card belongs to, in the words of the language.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// [title] is the entry as its row shows it. The number is shown and typed in
/// [unit]; one [unit] is [perUnit] of what the entry stores. [said] is the
/// sentence it was made from (`dayEntryWordsProvider`).
Future<void> openDayEntry(
  BuildContext context,
  WidgetRef ref,
  DailyEntry e, {
  required String title,
  required String unit,
  double perUnit = 1,
  String? said,
}) => openSavedRecord(
  context,
  SavedRecordActions(
    title: title,
    said: said,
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
