import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// 4 mini stat cards in a horizontal row: Energy, Streak, Tasks, Mood.
/// Uses static/mock data for now.
class QuickStatsRow extends StatelessWidget {
  const QuickStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _MiniStatCard(
            label: 'Energy',
            value: '72',
            icon: Icons.bolt_rounded,
            color: GlassTheme.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Streak',
            value: '5d',
            icon: Icons.local_fire_department_rounded,
            color: GlassTheme.secondary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Tasks',
            value: '3/8',
            icon: Icons.check_circle_outline_rounded,
            color: GlassTheme.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniStatCard(
            label: 'Mood',
            value: '7.2',
            icon: Icons.sentiment_satisfied_alt_rounded,
            color: GlassTheme.lifeColor,
          ),
        ),
      ],
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: GlassTheme.headingSmall.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GlassTheme.label,
          ),
        ],
      ),
    );
  }
}
