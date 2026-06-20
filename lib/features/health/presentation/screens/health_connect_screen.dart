import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Health Connect / HealthKit permissions and sync management screen.
///
/// Shows toggle list for each supported metric, connection status,
/// last sync time, and sync controls.
class HealthConnectScreen extends ConsumerStatefulWidget {
  const HealthConnectScreen({super.key});

  @override
  ConsumerState<HealthConnectScreen> createState() =>
      _HealthConnectScreenState();
}

class _HealthConnectScreenState extends ConsumerState<HealthConnectScreen> {
  // Permission toggles (in production, these come from HealthPermissionManager)
  final Map<String, bool> _permissions = {
    'Steps': false,
    'Workouts': false,
    'Active Minutes': false,
    'Sleep Duration': false,
    'Sleep Stages': false,
    'Resting Heart Rate': false,
    'HRV (RMSSD)': false,
    'SpO2': false,
    'Blood Pressure': false,
  };

  bool _syncing = false;
  DateTime? _lastSync;

  /// Conflict-resolution preference. false = prefer automatic (default),
  /// true = prefer manual entries.
  bool _preferManual = false;

  @override
  Widget build(BuildContext context) {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final platformName = isIOS ? 'Apple HealthKit' : 'Health Connect';
    final platformIcon = isIOS ? Icons.apple : Icons.health_and_safety;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F6),
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.healthConnectScreenTitle,
            style: const TextStyle(color: Color(0xFF1F1E1B), fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFFFAF9F6), scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1F1E1B), size: 18),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Platform header
            GlassHealthCard(
              child: Column(
                children: [
                  Icon(platformIcon, color: const Color(0xFF6B8E5A), size: 40),
                  const SizedBox(height: 8),
                  Text(
                    platformName,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isIOS
                        ? AppLocalizations.of(context)!
                            .healthConnectAppleHealthDescription
                        : AppLocalizations.of(context)!
                            .healthConnectHealthConnectDescription,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  if (_lastSync != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)!
                          .healthConnectLastSync(_formatTime(_lastSync!)),
                      style: TextStyle(
                          color: const Color(0xFF6B8E5A).withValues(alpha: 0.7),
                          fontSize: 11),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Metric permissions
            Text(
              AppLocalizations.of(context)!.healthConnectDataPermissions,
              style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                  fontSize: 14,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ..._permissions.entries.map((entry) {
              return GlassHealthCard(
                margin: const EdgeInsets.only(bottom: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      _metricIcon(entry.key),
                      color: entry.value ? const Color(0xFF6B8E5A) : Colors.white30,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _metricLabel(context, entry.key),
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13),
                      ),
                    ),
                    Switch(
                      value: entry.value,
                      activeTrackColor:
                          const Color(0xFF6B8E5A).withValues(alpha: 0.4),
                      thumbColor: WidgetStateProperty.resolveWith(
                        (states) => states.contains(WidgetState.selected)
                            ? const Color(0xFF6B8E5A)
                            : const Color(0xFF8A887F),
                      ),
                      inactiveTrackColor: const Color(0xFFE2DFD7),
                      onChanged: (v) async {
                        setState(() => _permissions[entry.key] = v);
                        if (v) {
                          final messenger = ScaffoldMessenger.of(context);
                          final metricKey = entry.key;
                          // Capture the localized message before the async gap.
                          final deniedMsg = AppLocalizations.of(context)!
                              .healthConnectPermissionDenied(
                                  _metricLabel(context, metricKey));
                          // Request platform health permission via permission_handler
                          final status = await _requestHealthPermission(metricKey);
                          if (!status && mounted) {
                            setState(() => _permissions[metricKey] = false);
                            messenger.showSnackBar(
                              SnackBar(content: Text(deniedMsg)),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // Sync controls
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _syncing ? null : _triggerSync,
                icon: _syncing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Color(0xFF6B8E5A)))
                    : const Icon(Icons.sync, size: 18),
                label: Text(_syncing
                    ? AppLocalizations.of(context)!.healthConnectSyncing
                    : AppLocalizations.of(context)!.healthConnectSyncNow),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B8E5A).withValues(alpha: 0.2),
                  foregroundColor: const Color(0xFF6B8E5A),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Conflict resolution setting
            GlassHealthCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCardHeader(
                    title: AppLocalizations.of(context)!
                        .healthConnectConflictResolutionTitle,
                    icon: Icons.compare_arrows,
                    accentColor: const Color(0xFFB88A3E),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!
                        .healthConnectConflictResolutionDescription,
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 11),
                  ),
                  const SizedBox(height: 8),
                  _ConflictOption(
                    label: AppLocalizations.of(context)!
                        .healthConnectPreferAutomaticLabel,
                    description: AppLocalizations.of(context)!
                        .healthConnectPreferAutomaticDescription,
                    selected: !_preferManual,
                    onTap: () => setState(() => _preferManual = false),
                  ),
                  const SizedBox(height: 6),
                  _ConflictOption(
                    label: AppLocalizations.of(context)!
                        .healthConnectPreferManualLabel,
                    description: AppLocalizations.of(context)!
                        .healthConnectPreferManualDescription,
                    selected: _preferManual,
                    onTap: () => setState(() => _preferManual = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Privacy note
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline,
                      color: Colors.white.withValues(alpha: 0.3), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppLocalizations.of(context)!.healthConnectPrivacyNote,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.3),
                          fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _triggerSync() async {
    setState(() => _syncing = true);
    try {
      // Trigger sync via HealthSyncScheduler
      // In production, this would be injected via Riverpod
      await Future.delayed(const Duration(seconds: 2));
    } finally {
      if (mounted) {
        setState(() {
          _syncing = false;
          _lastSync = DateTime.now();
        });
      }
    }
  }

  Future<bool> _requestHealthPermission(String metric) async {
    // Map metric names to platform permission requests
    // In production, this delegates to HealthPermissionManager
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      // Permission request would go through HealthPermissionManager here
      // For now, return true to indicate permission granted on this platform
      return true;
    } catch (_) {
      return false;
    }
  }

  String _metricLabel(BuildContext context, String metric) {
    final l10n = AppLocalizations.of(context)!;
    switch (metric) {
      case 'Steps':
        return l10n.healthConnectMetricSteps;
      case 'Workouts':
        return l10n.healthConnectMetricWorkouts;
      case 'Active Minutes':
        return l10n.healthConnectMetricActiveMinutes;
      case 'Sleep Duration':
        return l10n.healthConnectMetricSleepDuration;
      case 'Sleep Stages':
        return l10n.healthConnectMetricSleepStages;
      case 'Resting Heart Rate':
        return l10n.healthConnectMetricRestingHeartRate;
      case 'HRV (RMSSD)':
        return l10n.healthConnectMetricHrv;
      case 'SpO2':
        return l10n.healthConnectMetricSpo2;
      case 'Blood Pressure':
        return l10n.healthConnectMetricBloodPressure;
      default:
        return metric;
    }
  }

  IconData _metricIcon(String metric) {
    switch (metric) {
      case 'Steps':
        return Icons.directions_walk;
      case 'Workouts':
        return Icons.fitness_center;
      case 'Active Minutes':
        return Icons.timer;
      case 'Sleep Duration':
      case 'Sleep Stages':
        return Icons.bedtime;
      case 'Resting Heart Rate':
        return Icons.favorite;
      case 'HRV (RMSSD)':
        return Icons.monitor_heart;
      case 'SpO2':
        return Icons.air;
      case 'Blood Pressure':
        return Icons.bloodtype;
      default:
        return Icons.sensors;
    }
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${dt.day}/${dt.month}/${dt.year} $h:$m';
  }
}

class _ConflictOption extends StatelessWidget {
  final String label;
  final String description;
  final bool selected;
  final VoidCallback onTap;

  const _ConflictOption({
    required this.label,
    required this.description,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFB88A3E).withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? const Color(0xFFB88A3E).withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.05),
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? const Color(0xFFB88A3E) : Colors.white30,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  Text(description,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 10)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
