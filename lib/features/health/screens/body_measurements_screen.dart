import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/body-measurements` — circumference tracking (waist, hips, chest,
/// arm) recorded from the Health screen's "Add measurement" flow.
///
/// Reads the real [bodyMeasurementsProvider]; shows the honest empty state
/// only when nothing has been logged, and never fabricates a value.
class BodyMeasurementsScreen extends ConsumerWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(bodyMeasurementsProvider);
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.healthBodyTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.healthBodyTrackingTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: LifeTokens.space5),
          async.when(
            loading: () => const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => EmptyState(
              icon: Icons.error_outline,
              message: l10n.healthAnalyticsLoadError,
            ),
            data: (records) {
              if (records.isEmpty) {
                return EmptyState(
                  icon: Icons.monitor_weight_outlined,
                  message: l10n.healthBodyMeasurementsEmpty,
                );
              }
              final sorted = [...records]
                ..sort((a, b) => b.date.compareTo(a.date));
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final r in sorted) _MeasurementRow(record: r)],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// A single dated body-measurement entry: the date + every circumference the
/// user actually recorded on it (nulls are omitted, never shown as zero).
class _MeasurementRow extends StatelessWidget {
  final BodyMeasurementRecord record;
  const _MeasurementRow({required this.record});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final parts = <(String, double)>[
      if (record.waistCm != null) (l10n.healthMeasureWaist, record.waistCm!),
      if (record.hipsCm != null) (l10n.healthMeasureHip, record.hipsCm!),
      if (record.chestCm != null) (l10n.healthMeasureChest, record.chestCm!),
      if (record.leftArmCm != null) (l10n.healthMeasureArm, record.leftArmCm!),
    ];
    // A record with only unmapped fields (not producible by the current
    // logging UI) carries nothing honest to show — skip it rather than
    // render an empty row.
    if (parts.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat.yMMMd().format(record.date),
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 16,
            runSpacing: 4,
            children: [
              for (final p in parts)
                Text(
                  '${p.$1} · ${p.$2.toStringAsFixed(1)}',
                  style: LifeType.body(context),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
