import 'package:drift/drift.dart';

@DataClassName('Debt')
class Debts extends Table {
  TextColumn get id => text()();
  TextColumn get debtType => text()();
  RealColumn get principal => real()();
  RealColumn get interestRate => real()();
  RealColumn get remainingBalance => real()();
  RealColumn get minimumPayment => real()();
  IntColumn get createdAt => integer()(); // unix ms

  @override
  Set<Column> get primaryKey => {id};
}
