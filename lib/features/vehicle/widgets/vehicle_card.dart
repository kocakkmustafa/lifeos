import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  static const _accent = GlassTheme.warning;

  const VehicleCard({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    final daysToService =
        vehicle.nextServiceDate?.difference(DateTime.now()).inDays;
    final daysToInsurance =
        vehicle.insuranceExpiry?.difference(DateTime.now()).inDays;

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
                // Header row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.directions_car,
                          color: _accent, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(vehicle.name,
                              style: const TextStyle(
                                  color: GlassTheme.textPrimary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                          const SizedBox(height: 2),
                          Text(
                            '${vehicle.year} ${vehicle.make} ${vehicle.model}',
                            style: const TextStyle(
                                color: GlassTheme.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${vehicle.mileage.toStringAsFixed(0)} km',
                          style: const TextStyle(
                              color: GlassTheme.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(vehicle.fuelType,
                            style: const TextStyle(
                                color: GlassTheme.textTertiary, fontSize: 11)),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Reminder strips
                Row(
                  children: [
                    if (daysToService != null)
                      Expanded(
                        child: _buildReminderChip(
                          icon: Icons.build_outlined,
                          label: 'Service',
                          value: '$daysToService days',
                          urgent: daysToService <= 14,
                        ),
                      ),
                    if (daysToService != null && daysToInsurance != null)
                      const SizedBox(width: 10),
                    if (daysToInsurance != null)
                      Expanded(
                        child: _buildReminderChip(
                          icon: Icons.shield_outlined,
                          label: 'Insurance',
                          value: '$daysToInsurance days',
                          urgent: daysToInsurance <= 30,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 14),

                // Monthly cost
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('This month',
                          style: TextStyle(
                              color: GlassTheme.textSecondary, fontSize: 13)),
                      Text(
                        '\u20BA${vehicle.totalMonthlyExpenses.toStringAsFixed(0)}',
                        style: const TextStyle(
                            color: _accent,
                            fontSize: 15,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReminderChip({
    required IconData icon,
    required String label,
    required String value,
    bool urgent = false,
  }) {
    final color = urgent ? GlassTheme.error : GlassTheme.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: color, fontSize: 10, fontWeight: FontWeight.w600)),
                Text(value,
                    style: TextStyle(
                        color: color.withValues(alpha: 0.8), fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
