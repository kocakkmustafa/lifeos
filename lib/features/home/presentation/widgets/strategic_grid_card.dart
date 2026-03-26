import 'package:flutter/material.dart';
import 'package:lifeos/features/home/presentation/widgets/glass_container.dart';

class StrategicGridCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String primaryKpi;
  final String kpiLabel;
  final List<Widget> secondaryStats;
  final Widget miniChart;
  final Widget expandedContent;
  final VoidCallback onNavigate;

  const StrategicGridCard({
    super.key,
    required this.title,
    required this.icon,
    required this.primaryKpi,
    required this.kpiLabel,
    required this.secondaryStats,
    required this.miniChart,
    required this.expandedContent,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onNavigate,
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(icon, color: Colors.white70, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      title.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withValues(alpha: 0.25),
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // KPI Section (only show if provided)
            if (primaryKpi.isNotEmpty) ...[
              Text(
                primaryKpi,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  height: 1.0,
                ),
              ),
              Text(
                kpiLabel,
                style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Mini Chart / Main Content
            miniChart,

            // Secondary Stats
            if (secondaryStats.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: secondaryStats,
              ),
            ],

            // Expanded Content (always visible)
            const SizedBox(height: 16),
            const Divider(color: Colors.white10),
            expandedContent,
          ],
        ),
      ),
    );
  }
}
