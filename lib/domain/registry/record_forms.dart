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

/// One form.
final class RecordForm {
  const RecordForm(
    this.form,
    this.kind,
    this.kindVersion, {
    this.table,
    this.naturalKey = const [],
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
  RecordForm('finance_entry', kKindMovement, 2, table: 'finance_transactions'),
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

/// The natural key of a record of [form], or null when the form has none or
/// a part of it is missing. The parts are taken as stored, each with its
/// length, so `a|b` + `c` and `a` + `b|c` stay two keys.
String? naturalKeyOf(
  RecordForm form, {
  required String localDay,
  required Map<String, Object?> payload,
}) {
  if (form.naturalKey.isEmpty) return null;
  final out = StringBuffer();
  for (final field in form.naturalKey) {
    final v = field == _day ? localDay : payload[field];
    if (v is! String || v.isEmpty) return null;
    out.write('${v.length}:$v;');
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
