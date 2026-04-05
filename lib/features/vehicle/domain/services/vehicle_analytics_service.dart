import 'package:lifeos/features/vehicle/models/vehicle_model.dart';

class MonthlyCost {
  final int month; // 0 = Jan, 11 = Dec
  final int year;
  final double totalCost;

  const MonthlyCost({
    required this.month,
    required this.year,
    required this.totalCost,
  });

  String get monthName {
    const names = [
      'Ocak',
      'Subat',
      'Mart',
      'Nisan',
      'Mayis',
      'Haziran',
      'Temmuz',
      'Agustos',
      'Eylul',
      'Ekim',
      'Kasim',
      'Aralik'
    ];
    return names[month];
  }
}

class CategoryBreakdown {
  final String category;
  final double totalAmount;
  final int count;
  final double percentage;

  const CategoryBreakdown({
    required this.category,
    required this.totalAmount,
    required this.count,
    required this.percentage,
  });
}

class VehicleAnalyticsService {
  /// Get last 6 months of cost trends
  static List<MonthlyCost> getLastSixMonthsTrend(Vehicle vehicle) {
    final now = DateTime.now();
    final sixMonthsAgo = DateTime(now.year, now.month - 6, now.day);

    final monthlyCosts = <DateTime, double>{};

    // Initialize all months with 0
    for (int i = 0; i < 6; i++) {
      final date = DateTime(now.year, now.month - (5 - i), 1);
      monthlyCosts[date] = 0.0;
    }

    // Add expenses to their respective months
    for (final expense in vehicle.expenses) {
      if (expense.date.isAfter(sixMonthsAgo)) {
        final monthKey = DateTime(expense.date.year, expense.date.month, 1);
        monthlyCosts[monthKey] = (monthlyCosts[monthKey] ?? 0) + expense.amount;
      }
    }

    // Convert to list and sort
    return monthlyCosts.entries
        .map((e) => MonthlyCost(
          month: e.key.month - 1,
          year: e.key.year,
          totalCost: e.value,
        ))
        .toList()
      ..sort((a, b) => a.month.compareTo(b.month));
  }

  /// Calculate cost per kilometer
  static double getCostPerKilometer(Vehicle vehicle) {
    final totalExpenses =
        vehicle.expenses.fold(0.0, (sum, e) => sum + e.amount);
    final mileage = vehicle.mileage;

    if (mileage <= 0) return 0.0;
    return totalExpenses / mileage;
  }

  /// Get expense breakdown by category
  static List<CategoryBreakdown> getExpenseCategoryBreakdown(
      Vehicle vehicle) {
    final categoryMap = <String, double>{};
    final countMap = <String, int>{};

    for (final expense in vehicle.expenses) {
      categoryMap[expense.type] = (categoryMap[expense.type] ?? 0) + expense.amount;
      countMap[expense.type] = (countMap[expense.type] ?? 0) + 1;
    }

    final totalAmount =
        vehicle.expenses.fold(0.0, (sum, e) => sum + e.amount);

    return categoryMap.entries
        .map((e) => CategoryBreakdown(
          category: e.key,
          totalAmount: e.value,
          count: countMap[e.key] ?? 0,
          percentage: totalAmount > 0 ? (e.value / totalAmount) * 100 : 0,
        ))
        .toList()
      ..sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
  }

  /// Get average monthly cost
  static double getAverageMonthlyCost(Vehicle vehicle) {
    if (vehicle.expenses.isEmpty) return 0.0;

    final costs = getLastSixMonthsTrend(vehicle);
    final totalCost = costs.fold(0.0, (sum, c) => sum + c.totalCost);
    return totalCost / costs.length;
  }

  /// Check if service is due soon (within 30 days)
  static bool isServiceDueSoon(Vehicle vehicle) {
    if (vehicle.nextServiceDate == null) return false;
    final daysUntilService =
        vehicle.nextServiceDate!.difference(DateTime.now()).inDays;
    return daysUntilService > 0 && daysUntilService <= 30;
  }

  /// Get days until service
  static int? getDaysUntilService(Vehicle vehicle) {
    if (vehicle.nextServiceDate == null) return null;
    return vehicle.nextServiceDate!.difference(DateTime.now()).inDays;
  }

  /// Check if insurance is expiring soon (within 30 days)
  static bool isInsuranceExpiringSOon(Vehicle vehicle) {
    if (vehicle.insuranceExpiry == null) return false;
    final daysUntilExpiry =
        vehicle.insuranceExpiry!.difference(DateTime.now()).inDays;
    return daysUntilExpiry > 0 && daysUntilExpiry <= 30;
  }

  /// Get days until insurance expires
  static int? getDaysUntilInsuranceExpiry(Vehicle vehicle) {
    if (vehicle.insuranceExpiry == null) return null;
    return vehicle.insuranceExpiry!.difference(DateTime.now()).inDays;
  }

  /// Calculate fuel efficiency (expenses per month)
  static double getFuelEfficiencyPerMonth(Vehicle vehicle) {
    final fuelExpenses = vehicle.expenses
        .where((e) => e.type == 'fuel')
        .fold(0.0, (sum, e) => sum + e.amount);

    if (fuelExpenses <= 0) return 0.0;

    // Count months with fuel expenses
    final monthsWithFuel = <DateTime>{};
    for (final expense in vehicle.expenses.where((e) => e.type == 'fuel')) {
      monthsWithFuel.add(DateTime(expense.date.year, expense.date.month));
    }

    if (monthsWithFuel.isEmpty) return 0.0;
    return fuelExpenses / monthsWithFuel.length;
  }

  /// Get total expenses
  static double getTotalExpenses(Vehicle vehicle) {
    return vehicle.expenses.fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Get this month's expenses
  static double getThisMonthExpenses(Vehicle vehicle) {
    final now = DateTime.now();
    return vehicle.expenses
        .where(
            (e) => e.date.month == now.month && e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Get last month's expenses
  static double getLastMonthExpenses(Vehicle vehicle) {
    final now = DateTime.now();
    final lastMonth = now.month == 1
        ? DateTime(now.year - 1, 12)
        : DateTime(now.year, now.month - 1);
    return vehicle.expenses
        .where((e) =>
            e.date.month == lastMonth.month &&
            e.date.year == lastMonth.year)
        .fold(0.0, (sum, e) => sum + e.amount);
  }
}
