class Vehicle {
  final String id;
  final String name;
  final String make;
  final String model;
  final int year;
  final double mileage;
  final String fuelType;
  final DateTime? nextServiceDate;
  final DateTime? insuranceExpiry;
  final List<VehicleExpense> expenses;

  const Vehicle({
    required this.id,
    required this.name,
    required this.make,
    required this.model,
    required this.year,
    required this.mileage,
    required this.fuelType,
    this.nextServiceDate,
    this.insuranceExpiry,
    this.expenses = const [],
  });

  double get totalMonthlyExpenses {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}

class VehicleExpense {
  final String id;
  final String type; // fuel, service, insurance, tax, other
  final double amount;
  final DateTime date;
  final String? note;

  const VehicleExpense({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    this.note,
  });
}
