import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/vehicle/models/vehicle_model.dart';

class VehicleExpenseCard extends StatelessWidget {
  final VehicleExpense expense;

  const VehicleExpenseCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final typeData = _typeConfig(expense.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: GlassTheme.cardGlass,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: GlassTheme.cardBorder, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: typeData.color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(typeData.icon, color: typeData.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  typeData.label,
                  style: const TextStyle(
                    color: GlassTheme.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (expense.note != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    expense.note!,
                    style: const TextStyle(
                        color: GlassTheme.textTertiary, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\u20BA${expense.amount.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: GlassTheme.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatDate(expense.date),
                style: const TextStyle(
                    color: GlassTheme.textTertiary, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return '$diff days ago';
    return '${date.day}/${date.month}/${date.year}';
  }

  static _ExpenseTypeConfig _typeConfig(String type) {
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
