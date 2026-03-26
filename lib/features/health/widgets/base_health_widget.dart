import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

class BaseHealthWidget extends ConsumerWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Widget collapsedContent;
  final VoidCallback onTap;
  final Widget? trailing;
  final double elevation;

  const BaseHealthWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.collapsedContent,
    required this.onTap,
    this.trailing,
    this.elevation = 2.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassCard(
        onTap: onTap,
        borderRadius: 20.0,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: color, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.5,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  if (trailing != null) trailing!,
                  if (trailing == null)
                    const Icon(Icons.chevron_right, color: Colors.white54),
                ],
              ),
              const SizedBox(height: 16),
              // Content
              collapsedContent,
            ],
          ),
        ),
      ),
    );
  }
}
