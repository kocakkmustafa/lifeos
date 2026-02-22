import 'package:drift/drift.dart';

@DataClassName('AssetGoal')
@TableIndex(name: 'idx_goal_start_date', columns: {#startDate})
@TableIndex(name: 'idx_goal_end_date', columns: {#endDate})
class AssetGoals extends Table {
  TextColumn get id => text()();
  TextColumn get targetAssetType => text()(); // stock/etf/crypto/etc
  TextColumn get targetTicker => text().nullable()();
  RealColumn get monthlyTargetAmount => real()();
  IntColumn get startDate => integer()(); // unix ms
  IntColumn get endDate => integer()(); // unix ms
  IntColumn get createdAt => integer()(); // unix ms

  @override
  Set<Column> get primaryKey => {id};
}
