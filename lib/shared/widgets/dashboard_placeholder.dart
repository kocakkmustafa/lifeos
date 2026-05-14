import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/design/tokens.dart';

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

/// Standardized placeholder widget — Claude Design V2.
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
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: LifeTokens.bgInset,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LifeTokens.line),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                config.icon,
                size: 40,
                color: config.iconColor,
              ),
              const SizedBox(height: 14),
              Text(
                config.title,
                style: LifeType.h2(context).copyWith(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                config.subtitle,
                style: LifeType.body(context).copyWith(
                  color: LifeTokens.inkTertiary,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              if (config.ctaLabel != null) ...[
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: onAction ?? () => _defaultAction(context, type),
                  icon: Icon(config.ctaIcon, size: 16),
                  label: Text(config.ctaLabel!),
                  style: FilledButton.styleFrom(
                    backgroundColor: LifeTokens.accent,
                    foregroundColor: LifeTokens.bgPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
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
        break;
    }
  }

  static _PlaceholderConfig _configFor(PlaceholderType type, String module) {
    switch (type) {
      case PlaceholderType.moduleDisabled:
        return _PlaceholderConfig(
          icon: Icons.toggle_off_outlined,
          iconColor: LifeTokens.inkTertiary,
          title: '$module devre dışı',
          subtitle: 'Takip için Ayarlar > Profil\'den modülü aktifleştir.',
          ctaLabel: 'Ayarlara git',
          ctaIcon: Icons.tune_rounded,
        );
      case PlaceholderType.noLogsYet:
        return _PlaceholderConfig(
          icon: Icons.note_add_outlined,
          iconColor: LifeTokens.accent,
          title: 'Henüz $module verisi yok',
          subtitle: 'Bugün ekranında log atınca analitik burada görünür.',
          ctaLabel: 'Bugün\'e git',
          ctaIcon: Icons.today_rounded,
        );
      case PlaceholderType.logsNoSummariesYet:
        return const _PlaceholderConfig(
          icon: Icons.hourglass_empty_rounded,
          iconColor: LifeTokens.warning,
          title: 'İçgörüler hazırlanıyor',
          subtitle:
              'Birkaç günlük takipten sonra özetler burada belirir. Loglamaya devam!',
          ctaLabel: null,
          ctaIcon: null,
        );
      case PlaceholderType.dataCorrupted:
        return _PlaceholderConfig(
          icon: Icons.error_outline_rounded,
          iconColor: LifeTokens.danger,
          title: 'Bir şeyler ters gitti',
          subtitle: '$module verisi yüklenemedi. Lütfen sonra tekrar dene.',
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
