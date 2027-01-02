/// The forms of the record store (L2-229): the exact shape of a record.
///
/// The kind does not say it: `intent` holds budgets, saving goals, recurring
/// payments, routines and reminders alike. Every record names its form; a
/// form belongs to one kind and, when its rows lived in a table of the app
/// before, to that table. The names are stored and never change.
///
/// PURE: opens no store.
library;

import 'package:lifeos/domain/registry/kind_registry.dart';

/// Another natural key of a form, tried when [RecordForm.naturalKey] gives
/// none.
final class OtherKey {
  const OtherKey(this.fields, {this.onlyWith});

  final List<String> fields;

  /// Payload field that must be there; its value is no part of the key.
  final String? onlyWith;
}

/// One form.
final class RecordForm {
  const RecordForm(
    this.form,
    this.kind,
    this.kindVersion, {
    this.table,
    this.naturalKey = const [],
    this.otherKeys = const [],
  });

  /// Stored in `records.form`.
  final String form;
  final String kind;
  final int kindVersion;

  /// Table of the app whose rows have this form; null = born in the record
  /// store.
  final String? table;

  /// Fields that together make two records of one owner the same thing on
  /// two phones (`localDay` or a payload field); empty = none, two records
  /// are never matched by their content.
  final List<String> naturalKey;

  /// Keys made of fields that only some records of the form have.
  final List<OtherKey> otherKeys;
}

const String _day = 'localDay';

/// Every form a record can have today.
const List<RecordForm> kRecordForms = [
  RecordForm('task', 'task', 1),
  RecordForm(
    'health_day',
    kKindMeasurement,
    2,
    table: 'health_daily_logs',
    naturalKey: [_day],
  ),
  RecordForm('study_session', kKindEvent, 2, table: 'study_daily_logs'),
  RecordForm('finance_holding', kKindAsset, 2, table: 'assets'),
  RecordForm(
    'finance_entry',
    kKindMovement,
    3,
    table: 'finance_transactions',
    // Fields of movement 3: a row of a bank file, a due payment.
    otherKeys: [
      OtherKey(['source', 'sourceRowKey']),
      OtherKey(['subscriptionId', 'dueDay']),
    ],
  ),
  RecordForm(
    'portfolio_day',
    kKindAsset,
    2,
    table: 'portfolio_snapshots',
    naturalKey: [_day],
  ),
  RecordForm(
    'finance_budget',
    kKindIntent,
    2,
    table: 'finance_budgets',
    naturalKey: ['category', 'currency'],
  ),
  RecordForm('finance_goal', kKindIntent, 2, table: 'finance_goals'),
  RecordForm('recurring_payment', kKindIntent, 2, table: 'subscriptions'),
  RecordForm('thing', kKindAsset, 2, table: 'physical_assets'),
  RecordForm(
    'thing_service',
    kKindEvent,
    2,
    table: 'asset_maintenance_records',
  ),
  RecordForm('thing_reminder', kKindIntent, 2, table: 'asset_reminders'),
  RecordForm('life_goal', kKindIntent, 2, table: 'long_term_goals'),
  RecordForm(
    'goal_progress',
    kKindMeasurement,
    2,
    table: 'goal_progress_logs',
    naturalKey: ['goalId', _day],
  ),
  RecordForm('routine', kKindIntent, 2, table: 'routines'),
  RecordForm(
    'routine_day',
    kKindEvent,
    2,
    table: 'routine_logs',
    naturalKey: ['routineId', _day],
  ),
  RecordForm('programme_run', kKindIntent, 2, table: 'program_enrollments'),
];

/// Forms of the stores that are not moved yet, with the kind version made for
/// them (L2-229 section 5). No record has one before its family moves, so
/// they stand apart from [kRecordForms]: nothing old is named after them.
const List<RecordForm> kPlannedRecordForms = [
  RecordForm('course', kKindIntent, 3),
  RecordForm(
    'study_plan',
    kKindIntent,
    3,
    naturalKey: ['courseId', 'scheduledDay'],
  ),
  RecordForm('study_task', kKindIntent, 3),
  RecordForm('study_tracker', kKindIntent, 3),
  // A plan has a `date`, a template has none and is never matched.
  RecordForm('study_day_plan', kKindIntent, 3, naturalKey: ['date']),
  RecordForm('okr_cycle', kKindIntent, 3),
  RecordForm('okr_goal', kKindIntent, 3),
  RecordForm('okr_result', kKindIntent, 3),
  RecordForm('quarter_plan', kKindIntent, 3),
  RecordForm('habit', kKindIntent, 3),
  RecordForm('habit_day', kKindEvent, 3, naturalKey: ['habitId', _day]),
  RecordForm('pause', kKindEvent, 3, naturalKey: [_day]),
  RecordForm('workout', kKindEvent, 3),
  RecordForm('cardio', kKindEvent, 3),
  RecordForm('meal', kKindEvent, 3),
  RecordForm(
    'medicine_dose',
    kKindEvent,
    3,
    naturalKey: ['medicineId', 'scheduledTime'],
    otherKeys: [
      OtherKey(['name', 'scheduledTime']),
    ],
  ),
  RecordForm(
    'reading',
    kKindMeasurement,
    3,
    naturalKey: ['metricKey', 'timestamp'],
  ),
  RecordForm('body_size', kKindMeasurement, 3),
  RecordForm('blood_test', kKindMeasurement, 3),
  // The mood of a day comes from a source that names the day, so two phones
  // meet by the source; a mood of the list has no key.
  RecordForm('mood', kKindMeasurement, 3),
  RecordForm('questionnaire', kKindMeasurement, 3),
  RecordForm('medicine_plan', kKindIntent, 3),
  RecordForm('health_document', kKindMemory, 2),
  RecordForm('journal_entry', kKindMemory, 2),
  RecordForm('gratitude_line', kKindMemory, 2, naturalKey: [_day, 'line']),
  RecordForm('person', kKindMemory, 2),
  RecordForm('memory_fact', kKindMemory, 2, naturalKey: ['derivedKey']),
  RecordForm('stated_fact', kKindMemory, 2),
  RecordForm('reminder', kKindIntent, 3),
  // Only a score is one per day; a comment is not.
  RecordForm(
    'day_note',
    kKindMeasurement,
    3,
    otherKeys: [
      OtherKey([_day], onlyWith: 'alignmentScore'),
      OtherKey([_day], onlyWith: 'score'),
    ],
  ),
  RecordForm('choice', kKindSetting, 1, naturalKey: ['key']),
];

/// The form of the rows of [table], or null.
RecordForm? recordFormOfTable(String table) {
  for (final f in kRecordForms) {
    if (f.table == table) return f;
  }
  return null;
}

/// The form named [form], or null.
RecordForm? recordFormNamed(String form) {
  for (final f in kRecordForms) {
    if (f.form == form) return f;
  }
  return null;
}

/// The form named [form], also one whose stores are not moved yet, or null.
RecordForm? anyRecordFormNamed(String form) {
  final now = recordFormNamed(form);
  if (now != null) return now;
  for (final f in kPlannedRecordForms) {
    if (f.form == form) return f;
  }
  return null;
}

/// The natural key of a record of [form], or null when the form has none or
/// a part of it is missing. The parts are taken as stored, each with its
/// length, so `a|b` + `c` and `a` + `b|c` stay two keys. A key of
/// [RecordForm.otherKeys] starts with its number, so two of them never meet.
///
/// Rust twin: `rust/crate/src/registry/forms.rs`.
String? naturalKeyOf(
  RecordForm form, {
  required String localDay,
  required Map<String, Object?> payload,
}) {
  final first = _keyOf(form.naturalKey, localDay, payload);
  if (first != null) return first;
  for (final (i, other) in form.otherKeys.indexed) {
    if (other.onlyWith != null && payload[other.onlyWith] == null) continue;
    final key = _keyOf(other.fields, localDay, payload);
    if (key != null) return '${i + 1}|$key';
  }
  return null;
}

String? _keyOf(
  List<String> fields,
  String localDay,
  Map<String, Object?> payload,
) {
  if (fields.isEmpty) return null;
  final out = StringBuffer();
  for (final field in fields) {
    final v = field == _day ? localDay : payload[field];
    final text = v is int ? '$v' : v;
    if (text is! String || text.isEmpty) return null;
    out.write('${text.length}:$text;');
  }
  return out.toString();
}

/// A group of forms whose screens change to the record store together: they
/// share their screens and writers, so one step moves all of them or none.
enum SingleStoreFamily {
  /// Budgets and saving goals.
  moneyPlans({'finance_budgets', 'finance_goals'}),

  /// Subscriptions, bills, rents and a recurring income.
  recurringPayments({'subscriptions'}),

  /// What a person holds: a fund, a metal, an account and the like.
  holdings({'assets'}),

  /// Income, expenses, savings and investments. An entry stood in the table
  /// and in the box of the day's list under one id (`kLegacyBoxOfTable`); it
  /// is one record. Money without a named owner was never shown to anybody.
  moneyEntries({'finance_transactions'}),

  /// The things of a person with their services and reminders. The rows of
  /// the last two belong to the owner of their thing.
  things({
    'physical_assets',
    'asset_maintenance_records',
    'asset_reminders',
  }, showsUnnamed: true),

  /// Long-term goals with the steps towards them (a step belongs to the
  /// owner of its goal) and the runs of programs.
  lifePlans({
    'long_term_goals',
    'goal_progress_logs',
    'program_enrollments',
  }, showsUnnamed: true);

  const SingleStoreFamily(this.tables, {this.showsUnnamed = false});

  /// Tables whose rows the family's screens show.
  final Set<String> tables;

  /// The family's screens also show rows without a named owner: those of a
  /// guest before the phone has an account, which the first account takes.
  /// While one exists nobody is handed over, and what such a guest wrote as
  /// records goes to that account like the rows do.
  final bool showsUnnamed;

  /// The family of the rows of [table]; null = its screens still read the
  /// table.
  static SingleStoreFamily? ofTable(String table) {
    for (final f in values) {
      if (f.tables.contains(table)) return f;
    }
    return null;
  }

  Set<String> get forms => {for (final t in tables) recordFormOfTable(t)!.form};
}
