import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/biology` — Claude Design V2.
///
/// Hero: serif başlık + italic AI line. 4 bölüm: vital trendler, kan
/// paneli özeti, besin paneli, sağlık kayıtları.
class BiologyDetailScreen extends ConsumerWidget {
  const BiologyDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final vitalsAsync = ref.watch(vitalsProvider(date));

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthBiologyTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthBiologyVitalsHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.healthVitalTrendsTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 16),
          Text(AppLocalizations.of(context)!.healthVitalTrendsHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          vitalsAsync.when(
            data: (vitals) => vitals.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_border,
                    message:
                        AppLocalizations.of(context)!.healthNoVitalsYet,
                  )
                : Column(
                    children:
                        vitals.map((v) => _vitalRow(context, v)).toList(),
                  ),
            loading: () => const Center(
                child: CircularProgressIndicator(color: LifeTokens.accent)),
            error: (e, _) {
              debugPrint('biology vitals load failed: $e');
              return Text(AppLocalizations.of(context)!.genericError,
                  style: LifeType.body(context)
                      .copyWith(color: LifeTokens.danger));
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthBloodPanelHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          EmptyState(
            icon: Icons.bloodtype_outlined,
            message: AppLocalizations.of(context)!.healthNoBloodPanelYet,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthNutrientPanelHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          EmptyState(
            icon: Icons.science_outlined,
            message: AppLocalizations.of(context)!.healthNoNutrientPanelYet,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthRecordsHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.description_outlined,
                    color: LifeTokens.inkTertiary, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.healthAllergies,
                          style: LifeType.body(context)
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text(AppLocalizations.of(context)!.healthNotRecorded,
                          style: LifeType.caption(context)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vitalRow(BuildContext context, VitalMeasurementModel v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(_label(context, v.type),
                  style: LifeType.body(context)
                      .copyWith(fontWeight: FontWeight.w600)),
            ),
            Text('${v.value}',
                style: LifeType.numCaption(context)
                    .copyWith(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(width: 4),
            Text(v.unit, style: LifeType.caption(context)),
          ],
        ),
      ),
    );
  }

  String _label(BuildContext context, HealthMetricType type) {
    switch (type) {
      case HealthMetricType.heartRate:
        return AppLocalizations.of(context)!.healthVitalHeartRate;
      case HealthMetricType.bloodOxygen:
        return AppLocalizations.of(context)!.healthVitalBloodOxygen;
      case HealthMetricType.bodyTemp:
        return AppLocalizations.of(context)!.healthVitalBodyTemp;
      case HealthMetricType.bloodGlucose:
        return AppLocalizations.of(context)!.healthVitalBloodGlucose;
      default:
        return type.name;
    }
  }

}
