import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/features/vehicle/providers/vehicle_provider.dart';
import 'package:lifeos/features/vehicle/widgets/vehicle_card.dart';
import 'package:lifeos/features/vehicle/widgets/vehicle_expense_card.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';

class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key});

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen> {
  static const _accent = GlassTheme.warning;
  int _selectedVehicleIndex = 0;

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehicleProvider);

    if (vehicles.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: MarbleBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.directions_car_outlined,
                    color: _accent.withValues(alpha: 0.4), size: 56),
                const SizedBox(height: 16),
                const Text('No vehicles yet',
                    style: TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text('Add your first vehicle to start tracking',
                    style: TextStyle(
                        color: GlassTheme.textSecondary, fontSize: 14)),
              ],
            ),
          ),
        ),
      );
    }

    final selected = vehicles[_selectedVehicleIndex];
    final recentExpenses = List<VehicleExpense>.from(selected.expenses)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: MarbleBackground(
        child: CustomScrollView(
          slivers: [
            // App Bar
            SliverAppBar(
              backgroundColor: Colors.transparent,
              floating: true,
              title: const Text('Vehicles',
                  style: TextStyle(
                      color: GlassTheme.textPrimary,
                      fontWeight: FontWeight.bold)),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add, color: GlassTheme.textSecondary),
                  tooltip: 'Add Vehicle',
                  onPressed: () {},
                ),
              ],
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Vehicle selector tabs
                  if (vehicles.length > 1) ...[
                    _buildVehicleTabs(vehicles),
                    const SizedBox(height: 16),
                  ],

                  // Vehicle card
                  VehicleCard(vehicle: selected),
                  const SizedBox(height: 24),

                  // Expense breakdown
                  _buildExpenseBreakdown(selected),
                  const SizedBox(height: 24),

                  // Recent expenses
                  _buildRecentExpenses(recentExpenses),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVehicleTabs(List<Vehicle> vehicles) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(vehicles.length, (index) {
          final isSelected = index == _selectedVehicleIndex;
          final vehicle = vehicles[index];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedVehicleIndex = index),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? _accent.withValues(alpha: 0.15)
                      : GlassTheme.cardGlass,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? _accent.withValues(alpha: 0.4)
                        : GlassTheme.cardBorder,
                  ),
                ),
                child: Text(
                  vehicle.name,
                  style: TextStyle(
                    color: isSelected ? _accent : GlassTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildExpenseBreakdown(Vehicle vehicle) {
    final typeMap = <String, double>{};
    for (final e in vehicle.expenses) {
      typeMap[e.type] = (typeMap[e.type] ?? 0) + e.amount;
    }

    final total =
        vehicle.expenses.fold(0.0, (sum, e) => sum + e.amount);

    return Container(
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Expense Breakdown',
                        style: TextStyle(
                            color: GlassTheme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                    Text(
                      '\u20BA${total.toStringAsFixed(0)}',
                      style: const TextStyle(
                          color: _accent,
                          fontSize: 16,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ...typeMap.entries.map((entry) {
                  final pct = total > 0 ? entry.value / total : 0.0;
                  final config = _expenseTypeConfig(entry.key);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(config.icon,
                                    color: config.color, size: 14),
                                const SizedBox(width: 8),
                                Text(config.label,
                                    style: const TextStyle(
                                        color: GlassTheme.textSecondary,
                                        fontSize: 13)),
                              ],
                            ),
                            Text(
                              '\u20BA${entry.value.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  color: GlassTheme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor: GlassTheme.bgElevated,
                            color: config.color,
                            minHeight: 4,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentExpenses(List<VehicleExpense> expenses) {
    if (expenses.isEmpty) return const SizedBox.shrink();

    return Container(
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recent Expenses',
                    style: TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                ...expenses
                    .take(5)
                    .map((e) => VehicleExpenseCard(expense: e)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static _ExpenseTypeConfig _expenseTypeConfig(String type) {
    switch (type) {
      case 'fuel':
        return const _ExpenseTypeConfig(
            'Fuel', Icons.local_gas_station, GlassTheme.warning);
      case 'service':
        return const _ExpenseTypeConfig(
            'Service', Icons.build_outlined, GlassTheme.info);
      case 'insurance':
        return const _ExpenseTypeConfig(
            'Insurance', Icons.shield_outlined, GlassTheme.success);
      case 'tax':
        return const _ExpenseTypeConfig(
            'Tax', Icons.receipt_long, GlassTheme.secondary);
      default:
        return const _ExpenseTypeConfig(
            'Other', Icons.more_horiz, GlassTheme.textSecondary);
    }
  }
}

class _ExpenseTypeConfig {
  final String label;
  final IconData icon;
  final Color color;
  const _ExpenseTypeConfig(this.label, this.icon, this.color);
}
