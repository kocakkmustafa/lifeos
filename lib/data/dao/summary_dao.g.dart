// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summary_dao.dart';

// ignore_for_file: type=lint
mixin _$SummaryDaoMixin on DatabaseAccessor<AppDatabase> {
  $WeeklySummariesTable get weeklySummaries => attachedDatabase.weeklySummaries;
  $MonthlySummariesTable get monthlySummaries =>
      attachedDatabase.monthlySummaries;
  SummaryDaoManager get managers => SummaryDaoManager(this);
}

class SummaryDaoManager {
  final _$SummaryDaoMixin _db;
  SummaryDaoManager(this._db);
  $$WeeklySummariesTableTableManager get weeklySummaries =>
      $$WeeklySummariesTableTableManager(
        _db.attachedDatabase,
        _db.weeklySummaries,
      );
  $$MonthlySummariesTableTableManager get monthlySummaries =>
      $$MonthlySummariesTableTableManager(
        _db.attachedDatabase,
        _db.monthlySummaries,
      );
}
