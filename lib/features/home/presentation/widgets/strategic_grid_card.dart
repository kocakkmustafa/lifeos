import 'package:flutter/material.dart';
import 'glass_container.dart';

class StrategicGridCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String primaryKpi;
  final String kpiLabel;
  final List<Widget> secondaryStats;
  final Widget miniChart;
  final Widget expandedContent;
  final VoidCallback onNavigate;
  final bool isExpanded;
  final VoidCallback onExpand;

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
    required this.isExpanded,
    required this.onExpand,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onExpand,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        // Removed fixed height constraints to allow intrinsic sizing
        child: GlassContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min, // Wrap content height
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
                    isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white30,
                    size: 16,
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

              // Mini Chart / Main Content (Always visible — pinned snapshot)
              miniChart,

              // Secondary Stats (Always visible)
              if (secondaryStats.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: secondaryStats,
                ),
              ],
              
              // Expanded Content
              if (isExpanded) ...[
                const SizedBox(height: 16),
                const Divider(color: Colors.white10),
                // Expanded content is now just part of the column, relying on parent scroll if needed
                expandedContent, 
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onNavigate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: const Text('Go to Dashboard'),
                  ),
                )
              ]
            ],
          ),
        ),
      ),
    );
  }
}
