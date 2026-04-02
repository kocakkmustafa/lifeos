import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';

final vehicleProvider = StateNotifierProvider<VehicleNotifier, List<Vehicle>>(
  (ref) => VehicleNotifier(),
);

class VehicleNotifier extends StateNotifier<List<Vehicle>> {
  VehicleNotifier() : super(_mockVehicles);

  static final List<Vehicle> _mockVehicles = [
    Vehicle(
      id: '1',
      name: 'Daily Driver',
      make: 'Toyota',
      model: 'Corolla',
      year: 2021,
      mileage: 45200,
      fuelType: 'Gasoline',
      nextServiceDate: DateTime.now().add(const Duration(days: 18)),
      insuranceExpiry: DateTime.now().add(const Duration(days: 94)),
      expenses: [
        VehicleExpense(
          id: 'e1',
          type: 'fuel',
          amount: 420,
          date: DateTime.now().subtract(const Duration(days: 2)),
          note: 'Full tank',
        ),
        VehicleExpense(
          id: 'e2',
          type: 'service',
          amount: 1850,
          date: DateTime.now().subtract(const Duration(days: 15)),
          note: 'Oil change + filter',
        ),
        VehicleExpense(
          id: 'e3',
          type: 'insurance',
          amount: 3200,
          date: DateTime.now().subtract(const Duration(days: 45)),
          note: 'Annual premium',
        ),
        VehicleExpense(
          id: 'e4',
          type: 'fuel',
          amount: 390,
          date: DateTime.now().subtract(const Duration(days: 8)),
        ),
        VehicleExpense(
          id: 'e5',
          type: 'tax',
          amount: 1500,
          date: DateTime.now().subtract(const Duration(days: 60)),
          note: 'Annual vehicle tax',
        ),
      ],
    ),
    Vehicle(
      id: '2',
      name: 'Weekend Car',
      make: 'BMW',
      model: '320i',
      year: 2019,
      mileage: 62800,
      fuelType: 'Gasoline',
      nextServiceDate: DateTime.now().add(const Duration(days: 42)),
      insuranceExpiry: DateTime.now().add(const Duration(days: 210)),
      expenses: [
        VehicleExpense(
          id: 'e6',
          type: 'fuel',
          amount: 580,
          date: DateTime.now().subtract(const Duration(days: 5)),
          note: 'Full tank',
        ),
        VehicleExpense(
          id: 'e7',
          type: 'service',
          amount: 4200,
          date: DateTime.now().subtract(const Duration(days: 30)),
          note: 'Brake pads + inspection',
        ),
      ],
    ),
  ];
}
