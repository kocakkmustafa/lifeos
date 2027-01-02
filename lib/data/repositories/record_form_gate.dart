/// L2-230 — under which kind and id the write gate knows a record of the
/// store, so that a settled choice is one journaled write like every other
/// and can be undone.
library;

import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show kLifePlanProgressKind;
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

/// The id by which the screens know [v]: that of its row.
String rowIdOfRecord(RecordVersion v) {
  final table = anyRecordFormNamed(v.form)?.table;
  return (table == null ? null : rowIdOfSource(table, v.sourceRef)) ?? v.id;
}

/// Kind and record id of [v] in the journal; null for a form whose values
/// never wait for a choice, or whose screens do not read the store yet.
({String kind, String recordId})? gateNameOf(RecordVersion v) {
  final id = rowIdOfRecord(v);
  return switch (v.form) {
    'finance_budget' => (kind: FinanceKinds.budget, recordId: id),
    'finance_goal' => (kind: FinanceKinds.goal, recordId: id),
    'finance_holding' => (kind: FinanceKinds.asset, recordId: id),
    'recurring_payment' => (kind: FinanceKinds.subscription, recordId: id),
    'thing' => (kind: Kinds042.asset, recordId: id),
    // The journal keeps a thing with its services as one.
    'thing_service' => switch (v.payload['assetId']) {
      final String thing => (kind: Kinds042.asset, recordId: thing),
      _ => null,
    },
    'goal_progress' => (kind: kLifePlanProgressKind, recordId: id),
    _ => null,
  };
}
