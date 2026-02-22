import 'package:drift/drift.dart';

@DataClassName('BudgetEntry')
@TableIndex(name: 'idx_budget_type', columns: {#type})
@TableIndex(name: 'idx_budget_category', columns: {#category})
@TableIndex(name: 'idx_budget_date', columns: {#date})
class BudgetEntries extends Table {
  TextColumn get id => text()();
  TextColumn get type => text()(); // income/expense
  TextColumn get category => text()();
  RealColumn get amount => real()();
  IntColumn get recurring => integer()(); // 0/1
  IntColumn get date => integer()(); // unix ms
  IntColumn get createdAt => integer()(); // unix ms

  @override
  Set<Column> get primaryKey => {id};
}
