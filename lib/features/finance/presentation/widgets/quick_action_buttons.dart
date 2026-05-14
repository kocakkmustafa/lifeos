import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class QuickActionButtons extends StatelessWidget {
  const QuickActionButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _ActionButton(
          title: 'Portfolio',
          icon: Icons.pie_chart_outline,
          color: const Color(0xFF5A6B8E),
          onTap: () => context.push('/finance/portfolio'),
        ),
        const SizedBox(width: 12),
        _ActionButton(
          title: 'Budget',
          icon: Icons.account_balance_wallet_outlined,
          color: const Color(0xFFC86B3C),
          onTap: () => context.push('/finance/budget'),
        ),
        const SizedBox(width: 12),
        _ActionButton(
          title: 'Goals',
          icon: Icons.flag_outlined,
          color: const Color(0xFF6B8E5A),
          onTap: () => context.push('/finance/goals'),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white
                  .withValues(alpha: 0.05), // Dark mode friendly subtle bg
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    // color: Colors.white, // Assuming dark theme or handled by parent
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
