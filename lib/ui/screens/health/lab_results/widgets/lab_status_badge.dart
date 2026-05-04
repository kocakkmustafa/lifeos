import 'package:flutter/material.dart';

import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';

/// Map a [LabStatus] to a color using LifeOS semantic tokens.
Color labStatusColor(LabStatus status, LifeOsTheme t) {
  switch (status) {
    case LabStatus.criticalLow:
    case LabStatus.criticalHigh:
      return AppColors.danger;
    case LabStatus.low:
    case LabStatus.high:
      return AppColors.warning;
    case LabStatus.borderlineLow:
    case LabStatus.borderlineHigh:
      return AppColors.warning.withValues(alpha: 0.7);
    case LabStatus.normal:
      return t.inkSecondary;
    case LabStatus.optimal:
      return AppColors.success;
  }
}

String labStatusLabelTr(LabStatus status) {
  switch (status) {
    case LabStatus.criticalLow:
      return 'Kritik düşük';
    case LabStatus.low:
      return 'Düşük';
    case LabStatus.borderlineLow:
      return 'Sınırda düşük';
    case LabStatus.normal:
      return 'Normal';
    case LabStatus.optimal:
      return 'Optimal';
    case LabStatus.borderlineHigh:
      return 'Sınırda yüksek';
    case LabStatus.high:
      return 'Yüksek';
    case LabStatus.criticalHigh:
      return 'Kritik yüksek';
  }
}

/// Parse a stored status name back to a [LabStatus] enum, null on no match.
LabStatus? parseLabStatus(String? name) {
  if (name == null) return null;
  for (final s in LabStatus.values) {
    if (s.name == name) return s;
  }
  return null;
}

class LabStatusBadge extends StatelessWidget {
  final LabStatus status;
  final bool dense;
  const LabStatusBadge({super.key, required this.status, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final color = labStatusColor(status, t);
    final pad = dense
        ? const EdgeInsets.symmetric(horizontal: 6, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: 3);
    return Container(
      padding: pad,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.5),
      ),
      child: Text(
        labStatusLabelTr(status),
        style: AppTypography.label(color: color),
      ),
    );
  }
}
