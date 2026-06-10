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
      topBar: const LifeTopBar(
        leftLabel: 'Sağlık · Biyoloji',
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
          const AiCard(
            roleTag: 'AI KOÇ',
            body:
                '"Tüm vitaller sağlıklı aralıkta. Ferritin düşük — beslenmeye demir kaynağı ekle."',
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthVitalTrendsHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          vitalsAsync.when(
            data: (vitals) => Column(
              children: vitals.map((v) => _vitalRow(context, v)).toList(),
            ),
            loading: () => const Center(
                child: CircularProgressIndicator(color: LifeTokens.accent)),
            error: (e, _) => Text(
                AppLocalizations.of(context)!.healthErrorWithDetail(e.toString()),
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthBloodPanelHeader,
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.healthLastBloodPanel,
                          style: LifeType.body(context)
                              .copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('15 Eki 2025',
                          style: LifeType.caption(context)),
                    ],
                  ),
                ),
                Text(AppLocalizations.of(context)!.healthStatusNormal,
                    style: LifeType.numCaption(context).copyWith(
                        color: LifeTokens.success,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthNutrientPanelHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _nutrientRow(context, 'D Vitamini', '45 ng/mL', true),
                const Divider(color: LifeTokens.line, height: 1),
                _nutrientRow(context, 'B12', '450 pg/mL', true),
                const Divider(color: LifeTokens.line, height: 1),
                _nutrientRow(context, 'Ferritin', '30 ng/mL', false,
                    warning: AppLocalizations.of(context)!.healthStatusLow),
                const Divider(color: LifeTokens.line, height: 1),
                _nutrientRow(context, 'Magnezyum', '2.1 mg/dL', true),
              ],
            ),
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

  Widget _nutrientRow(BuildContext context, String name, String value,
      bool ok,
      {String? warning}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name,
              style: LifeType.body(context)
                  .copyWith(fontWeight: FontWeight.w500)),
          Row(
            children: [
              Text(value,
                  style: LifeType.numCaption(context)
                      .copyWith(fontWeight: FontWeight.w600)),
              if (warning != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: LifeTokens.accent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    warning,
                    style: LifeType.caption(context).copyWith(
                      color: LifeTokens.accent,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              Icon(
                ok ? Icons.check_circle : Icons.warning,
                color: ok ? LifeTokens.success : LifeTokens.accent,
                size: 14,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
