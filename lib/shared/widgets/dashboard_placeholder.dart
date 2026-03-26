import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/widgets/glass_card.dart';

/// Placeholder types for dashboard empty/disabled states.
enum PlaceholderType {
  /// Module is explicitly disabled by user.
  moduleDisabled,

  /// Module is enabled but has no log entries yet.
  noLogsYet,

  /// Entries exist but no weekly/monthly summaries generated yet.
  logsNoSummariesYet,

  /// Data query failed or returned corrupt data.
  dataCorrupted,
}

/// Standardized placeholder widget for dashboard screens.
///
/// Provides consistent empty-state UX across all module dashboards.
/// CTAs route to Today (for entry) or Settings (for setup) — never
/// to an inline form.
class DashboardPlaceholder extends StatelessWidget {
  final PlaceholderType type;
  final String moduleName;
  final VoidCallback? onAction;

  const DashboardPlaceholder({
    super.key,
    required this.type,
    required this.moduleName,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final config = _configFor(type, moduleName);

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                config.icon,
                size: 48,
                color: config.iconColor,
              ),
              const SizedBox(height: 16),
              Text(
                config.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                config.subtitle,
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              if (config.ctaLabel != null) ...[
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onAction ?? () => _defaultAction(context, type),
                  icon: Icon(config.ctaIcon, size: 18),
                  label: Text(config.ctaLabel!),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _defaultAction(BuildContext context, PlaceholderType type) {
    switch (type) {
      case PlaceholderType.moduleDisabled:
        context.push('/settings');
      case PlaceholderType.noLogsYet:
        context.go('/today');
      case PlaceholderType.logsNoSummariesYet:
      case PlaceholderType.dataCorrupted:
        break; // No default navigation
    }
  }

  static _PlaceholderConfig _configFor(PlaceholderType type, String module) {
    switch (type) {
      case PlaceholderType.moduleDisabled:
        return _PlaceholderConfig(
          icon: Icons.toggle_off_outlined,
          iconColor: Colors.white38,
          title: '$module is Disabled',
          subtitle: 'Enable this module in Setup to start tracking.',
          ctaLabel: 'Open Setup',
          ctaIcon: Icons.tune_rounded,
        );
      case PlaceholderType.noLogsYet:
        return _PlaceholderConfig(
          icon: Icons.note_add_outlined,
          iconColor: Colors.deepPurple.shade200,
          title: 'No $module Data Yet',
          subtitle: 'Start tracking in Today to see your analytics here.',
          ctaLabel: 'Go to Today',
          ctaIcon: Icons.today_rounded,
        );
      case PlaceholderType.logsNoSummariesYet:
        return _PlaceholderConfig(
          icon: Icons.hourglass_empty_rounded,
          iconColor: Colors.amber.shade300,
          title: 'Building Your Insights',
          subtitle:
              'Summaries will appear after a few days of tracking. Keep logging!',
          ctaLabel: null,
          ctaIcon: null,
        );
      case PlaceholderType.dataCorrupted:
        return _PlaceholderConfig(
          icon: Icons.error_outline_rounded,
          iconColor: Colors.redAccent,
          title: 'Something Went Wrong',
          subtitle: 'Unable to load $module data. Please try again later.',
          ctaLabel: null,
          ctaIcon: null,
        );
    }
  }
}

class _PlaceholderConfig {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? ctaLabel;
  final IconData? ctaIcon;

  const _PlaceholderConfig({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.ctaLabel,
    this.ctaIcon,
  });
}
