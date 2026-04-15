import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/features/vehicle/providers/vehicle_provider.dart';
import 'package:lifeos/features/vehicle/widgets/vehicle_card.dart';
import 'package:lifeos/features/vehicle/widgets/vehicle_expense_card.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';
import 'package:lifeos/features/vehicle/presentation/add_vehicle_dialog.dart';
import 'package:lifeos/features/vehicle/presentation/add_expense_dialog.dart';

class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key});

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen>
    with SingleTickerProviderStateMixin {
  static const _accent = GlassTheme.warning;
  int _selectedVehicleIndex = 0;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehicleProvider);

    if (vehicles.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: MarbleBackground(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accent.withValues(alpha: 0.1),
                      border: Border.all(
                        color: _accent.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Icon(Icons.directions_car_outlined,
                        color: _accent.withValues(alpha: 0.6), size: 40),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Henuz arac eklemediniz',
                    style: GlassTheme.headingSmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Arac bilgilerinizi ekleyerek yakit, bakim ve sigorta masraflarinizi takip edin.',
                    style: GlassTheme.bodyMedium.copyWith(
                      color: GlassTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [GlassTheme.warning, Color(0xFFFFB74D)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => const AddVehicleDialog(),
                          );
                        },
                        icon: const Icon(Icons.add_rounded,
                            color: Colors.white, size: 20),
                        label: Text(
                          'Arac Ekle',
                          style: GlassTheme.headingSmall.copyWith(
                            fontSize: 15,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AddExpenseDialog(
              vehicleId: selected.id,
            ),
          );
        },
        backgroundColor: _accent,
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
      body: MarbleBackground(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                backgroundColor: Colors.transparent,
                floating: true,
                title: const Text('Araclarim', style: GlassTheme.headingMedium),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined,
                        color: GlassTheme.textSecondary),
                    tooltip: 'Ayarlar',
                    onPressed: () {},
                  ),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // AI micro tip
                    const AiMicroTip(
                      message:
                          'Aracinizin bakim tarihi yaklasiyor. Randevu almayi unutmayin!',
                      module: 'life',
                    ),
                    const SizedBox(height: 16),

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
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          ),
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
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? _accent.withValues(alpha: 0.15)
                      : GlassTheme.cardGlass,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? _accent.withValues(alpha: 0.4)
                        : GlassTheme.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_car_rounded,
                      size: 14,
                      color:
                          isSelected ? _accent : GlassTheme.textTertiary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      vehicle.name,
                      style: TextStyle(
                        color:
                            isSelected ? _accent : GlassTheme.textSecondary,
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ],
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

    final total = vehicle.expenses.fold(0.0, (sum, e) => sum + e.amount);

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
                    Text('Gider Dagilimi',
                        style: GlassTheme.headingSmall.copyWith(fontSize: 16)),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '\u20BA${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: _accent,
                            fontSize: 15,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ...typeMap.entries.map((entry) {
                  final pct = total > 0 ? entry.value / total : 0.0;
                  final config = _expenseTypeConfig(entry.key);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: config.color.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: Icon(config.icon,
                                      color: config.color, size: 14),
                                ),
                                const SizedBox(width: 10),
                                Text(config.label,
                                    style: GlassTheme.bodyMedium.copyWith(
                                        color: GlassTheme.textPrimary)),
                              ],
                            ),
                            Text(
                              '\u20BA${entry.value.toStringAsFixed(0)}',
                              style: GlassTheme.bodyMedium.copyWith(
                                  color: GlassTheme.textPrimary,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor: GlassTheme.bgElevated,
                            color: config.color,
                            minHeight: 5,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Son Harcamalar',
                        style:
                            GlassTheme.headingSmall.copyWith(fontSize: 16)),
                    Text(
                      '${expenses.length} kayit',
                      style: GlassTheme.bodySmall,
                    ),
                  ],
                ),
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
            'Yakit', Icons.local_gas_station, GlassTheme.warning);
      case 'service':
        return const _ExpenseTypeConfig(
            'Bakim', Icons.build_outlined, GlassTheme.info);
      case 'insurance':
        return const _ExpenseTypeConfig(
            'Sigorta', Icons.shield_outlined, GlassTheme.success);
      case 'tax':
        return const _ExpenseTypeConfig(
            'Vergi', Icons.receipt_long, GlassTheme.secondary);
      default:
        return const _ExpenseTypeConfig(
            'Diger', Icons.more_horiz, GlassTheme.textSecondary);
    }
  }
}

class _ExpenseTypeConfig {
  final String label;
  final IconData icon;
  final Color color;
  const _ExpenseTypeConfig(this.label, this.icon, this.color);
}
