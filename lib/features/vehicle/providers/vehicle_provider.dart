import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';
import 'package:lifeos/features/vehicle/domain/services/vehicle_repository.dart';

final vehicleProvider = StateNotifierProvider<VehicleNotifier, List<Vehicle>>(
  (ref) => VehicleNotifier(),
);

class VehicleNotifier extends StateNotifier<List<Vehicle>> {
  VehicleNotifier() : super(const []) {
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    try {
      final vehicles = await VehicleRepository.getAllVehicles();
      state = vehicles;
    } catch (e) {
      state = const [];
    }
  }

  Future<void> addVehicle({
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
      final vehicle = await VehicleRepository.addVehicle(
        name: name,
        make: make,
        model: model,
        year: year,
        mileage: mileage,
        fuelType: fuelType,
        nextServiceDate: nextServiceDate,
        insuranceExpiry: insuranceExpiry,
      );
      state = [...state, vehicle];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateVehicle({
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
      final updated = await VehicleRepository.updateVehicle(
        id: id,
        name: name,
        make: make,
        model: model,
        year: year,
        mileage: mileage,
        fuelType: fuelType,
        nextServiceDate: nextServiceDate,
        insuranceExpiry: insuranceExpiry,
      );
      final index = state.indexWhere((v) => v.id == id);
      if (index != -1) {
        final updated_list = [...state];
        updated_list[index] = updated;
        state = updated_list;
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteVehicle(String id) async {
    try {
      await VehicleRepository.deleteVehicle(id);
      state = state.where((v) => v.id != id).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addExpense(
    String vehicleId, {
    required String type,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      await VehicleRepository.addExpense(
        vehicleId,
        type: type,
        amount: amount,
        date: date,
        note: note,
      );
      await _loadVehicles();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateExpense(
    String vehicleId,
    String expenseId, {
    String? type,
    double? amount,
    DateTime? date,
    String? note,
  }) async {
    try {
      await VehicleRepository.updateExpense(
        vehicleId,
        expenseId,
        type: type,
        amount: amount,
        date: date,
        note: note,
      );
      await _loadVehicles();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteExpense(String vehicleId, String expenseId) async {
    try {
      await VehicleRepository.deleteExpense(vehicleId, expenseId);
      await _loadVehicles();
    } catch (e) {
      rethrow;
    }
  }
}
