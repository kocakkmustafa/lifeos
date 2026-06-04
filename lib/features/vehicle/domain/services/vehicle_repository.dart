import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';

class VehicleRepository {
  static const String _boxName = 'vehicles_data';

  /// Ensure box is open before access
  static Future<void> _ensureBoxOpen() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<Map>(_boxName);
    }
  }

  /// Get all vehicles from Hive
  static Future<List<Vehicle>> getAllVehicles() async {
    try {
      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      final vehicles = <Vehicle>[];

      for (final key in box.keys) {
        final data = box.get(key);
        if (data is Map) {
          final map = Map<String, dynamic>.from(data);
          vehicles.add(_vehicleFromMap(map));
        }
      }
      return vehicles;
    } catch (e) {
      return [];
    }
  }

  /// Add a new vehicle
  static Future<Vehicle> addVehicle({
    required String name,
    required String make,
    required String model,
    required int year,
    required double mileage,
    required String fuelType,
    DateTime? nextServiceDate,
    DateTime? insuranceExpiry,
  }) async {
    try {
      final vehicle = Vehicle(
        id: const Uuid().v4(),
        name: name,
        make: make,
        model: model,
        year: year,
        mileage: mileage,
        fuelType: fuelType,
        nextServiceDate: nextServiceDate,
        insuranceExpiry: insuranceExpiry,
        expenses: const [],
      );

      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      await box.put(vehicle.id, _vehicleToMap(vehicle));

      return vehicle;
    } catch (e) {
      rethrow;
    }
  }

  /// Update vehicle details (excluding expenses which are handled separately)
  static Future<Vehicle> updateVehicle({
    required String id,
    String? name,
    String? make,
    String? model,
    int? year,
    double? mileage,
    String? fuelType,
    DateTime? nextServiceDate,
    DateTime? insuranceExpiry,
  }) async {
    try {
      final vehicles = await getAllVehicles();
      final vehicleIndex = vehicles.indexWhere((v) => v.id == id);
      if (vehicleIndex == -1) throw Exception('Vehicle not found');

      final oldVehicle = vehicles[vehicleIndex];
      final updatedVehicle = Vehicle(
        id: oldVehicle.id,
        name: name ?? oldVehicle.name,
        make: make ?? oldVehicle.make,
        model: model ?? oldVehicle.model,
        year: year ?? oldVehicle.year,
        mileage: mileage ?? oldVehicle.mileage,
        fuelType: fuelType ?? oldVehicle.fuelType,
        nextServiceDate: nextServiceDate ?? oldVehicle.nextServiceDate,
        insuranceExpiry: insuranceExpiry ?? oldVehicle.insuranceExpiry,
        expenses: oldVehicle.expenses,
      );

      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      await box.put(id, _vehicleToMap(updatedVehicle));

      return updatedVehicle;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a vehicle and all its expenses
  static Future<void> deleteVehicle(String id) async {
    try {
      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      await box.delete(id);
    } catch (e) {
      rethrow;
    }
  }

  /// Add expense to a vehicle
  static Future<VehicleExpense> addExpense(
    String vehicleId, {
    required String type,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      final vehicles = await getAllVehicles();
      final vehicleIndex = vehicles.indexWhere((v) => v.id == vehicleId);
      if (vehicleIndex == -1) throw Exception('Vehicle not found');

      final expense = VehicleExpense(
        id: const Uuid().v4(),
        type: type,
        amount: amount,
        date: date,
        note: note,
      );

      final vehicle = vehicles[vehicleIndex];
      final updatedVehicle = Vehicle(
        id: vehicle.id,
        name: vehicle.name,
        make: vehicle.make,
        model: vehicle.model,
        year: vehicle.year,
        mileage: vehicle.mileage,
        fuelType: vehicle.fuelType,
        nextServiceDate: vehicle.nextServiceDate,
        insuranceExpiry: vehicle.insuranceExpiry,
        expenses: [...vehicle.expenses, expense],
      );

      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      await box.put(vehicleId, _vehicleToMap(updatedVehicle));

      return expense;
    } catch (e) {
      rethrow;
    }
  }

  /// Update an expense
  static Future<VehicleExpense> updateExpense(
    String vehicleId,
    String expenseId, {
    String? type,
    double? amount,
    DateTime? date,
    String? note,
  }) async {
    try {
      final vehicles = await getAllVehicles();
      final vehicleIndex = vehicles.indexWhere((v) => v.id == vehicleId);
      if (vehicleIndex == -1) throw Exception('Vehicle not found');

      final vehicle = vehicles[vehicleIndex];
      final expenseIndex =
          vehicle.expenses.indexWhere((e) => e.id == expenseId);
      if (expenseIndex == -1) throw Exception('Expense not found');

      final oldExpense = vehicle.expenses[expenseIndex];
      final updatedExpense = VehicleExpense(
        id: oldExpense.id,
        type: type ?? oldExpense.type,
        amount: amount ?? oldExpense.amount,
        date: date ?? oldExpense.date,
        note: note ?? oldExpense.note,
      );

      final updatedExpenses = [...vehicle.expenses];
      updatedExpenses[expenseIndex] = updatedExpense;

      final updatedVehicle = Vehicle(
        id: vehicle.id,
        name: vehicle.name,
        make: vehicle.make,
        model: vehicle.model,
        year: vehicle.year,
        mileage: vehicle.mileage,
        fuelType: vehicle.fuelType,
        nextServiceDate: vehicle.nextServiceDate,
        insuranceExpiry: vehicle.insuranceExpiry,
        expenses: updatedExpenses,
      );

      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      await box.put(vehicleId, _vehicleToMap(updatedVehicle));

      return updatedExpense;
    } catch (e) {
      rethrow;
    }
  }

  /// Delete an expense
  static Future<void> deleteExpense(String vehicleId, String expenseId) async {
    try {
      final vehicles = await getAllVehicles();
      final vehicleIndex = vehicles.indexWhere((v) => v.id == vehicleId);
      if (vehicleIndex == -1) throw Exception('Vehicle not found');

      final vehicle = vehicles[vehicleIndex];
      final updatedExpenses =
          vehicle.expenses.where((e) => e.id != expenseId).toList();

      final updatedVehicle = Vehicle(
        id: vehicle.id,
        name: vehicle.name,
        make: vehicle.make,
        model: vehicle.model,
        year: vehicle.year,
        mileage: vehicle.mileage,
        fuelType: vehicle.fuelType,
        nextServiceDate: vehicle.nextServiceDate,
        insuranceExpiry: vehicle.insuranceExpiry,
        expenses: updatedExpenses,
      );

      await _ensureBoxOpen();
      final box = Hive.box<Map>(_boxName);
      await box.put(vehicleId, _vehicleToMap(updatedVehicle));
    } catch (e) {
      rethrow;
    }
  }

  // Helper methods for serialization
  static Vehicle _vehicleFromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as String,
      name: map['name'] as String,
      make: map['make'] as String,
      model: map['model'] as String,
      year: map['year'] as int,
      mileage: (map['mileage'] as num).toDouble(),
      fuelType: map['fuelType'] as String,
      nextServiceDate: map['nextServiceDate'] != null
          ? DateTime.parse(map['nextServiceDate'] as String)
          : null,
      insuranceExpiry: map['insuranceExpiry'] != null
          ? DateTime.parse(map['insuranceExpiry'] as String)
          : null,
      expenses: (map['expenses'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .map((e) => _expenseFromMap(e))
          .toList(),
    );
  }

  static Map<String, dynamic> _vehicleToMap(Vehicle vehicle) {
    return {
      'id': vehicle.id,
      'name': vehicle.name,
      'make': vehicle.make,
      'model': vehicle.model,
      'year': vehicle.year,
      'mileage': vehicle.mileage,
      'fuelType': vehicle.fuelType,
      'nextServiceDate': vehicle.nextServiceDate?.toIso8601String(),
      'insuranceExpiry': vehicle.insuranceExpiry?.toIso8601String(),
      'expenses': vehicle.expenses.map((e) => _expenseToMap(e)).toList(),
    };
  }

  static VehicleExpense _expenseFromMap(Map<String, dynamic> map) {
    return VehicleExpense(
      id: map['id'] as String,
      type: map['type'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
    );
  }

  static Map<String, dynamic> _expenseToMap(VehicleExpense expense) {
    return {
      'id': expense.id,
      'type': expense.type,
      'amount': expense.amount,
      'date': expense.date.toIso8601String(),
      'note': expense.note,
    };
  }
}
