import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/models/health_models.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/workout` — Claude Design V2.
///
/// Hero: serif başlık + italic AI line. 3 bölüm: Haftalık ilerleme
/// placeholder, antrenman programı kartı, vücut kompozisyonu metrikleri.
class FitnessDetailScreen extends ConsumerWidget {
  const FitnessDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(selectedDateProvider);
    final fitnessAsync = ref.watch(fitnessProgressProvider(date));
    final bodyCompAsync = ref.watch(bodyCompositionProvider(date));

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.healthTrainingTopBarLabel,
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.healthFitnessBodyHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          Text(AppLocalizations.of(context)!.healthTrainingFormTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: LifeTokens.accent, width: 2),
              ),
            ),
            child: Text(
              '"Bu hafta 4/5 antrenman tamamlandı — baseline yükseliyor."',
              style: LifeType.body(context).copyWith(
                fontStyle: FontStyle.italic,
                color: LifeTokens.inkTertiary,
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthWeeklyProgressHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: LifeTokens.bgInset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: LifeTokens.line),
            ),
            alignment: Alignment.center,
            child: Text(AppLocalizations.of(context)!.healthSparklineSoon,
                style: LifeType.caption(context)),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthTrainingProgramHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          fitnessAsync.when(
            data: (data) => _trainingRow(context, data),
            loading: () => const LinearProgressIndicator(
                color: LifeTokens.accent, minHeight: 2),
            error: (e, _) => Text('Hata: $e',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(AppLocalizations.of(context)!.healthBodyCompositionHeader,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          bodyCompAsync.when(
            data: (data) => data == null
                ? Text(AppLocalizations.of(context)!.healthNoDataYet,
                    style: LifeType.body(context)
                        .copyWith(color: LifeTokens.inkTertiary))
                : _bodyCompRow(context, data),
            loading: () => const LinearProgressIndicator(
                color: LifeTokens.accent, minHeight: 2),
            error: (e, _) => Text('Hata: $e',
                style: LifeType.body(context)
                    .copyWith(color: LifeTokens.danger)),
          ),
        ],
      ),
    );
  }

  Widget _trainingRow(BuildContext context, FitnessProgressModel data) {
    return Container(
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
                Text(data.workoutPlanName ?? AppLocalizations.of(context)!.healthNoPlan,
                    style: LifeType.body(context)
                        .copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(AppLocalizations.of(context)!.healthActiveMinutes(data.activeMinutes),
                    style: LifeType.caption(context)),
              ],
            ),
          ),
          Icon(
            data.workoutCompleted
                ? Icons.check_circle
                : Icons.circle_outlined,
            color: data.workoutCompleted
                ? LifeTokens.success
                : LifeTokens.inkTertiary,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _bodyCompRow(BuildContext context, BodyCompositionModel data) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat(context, AppLocalizations.of(context)!.healthStatWeight,
              '${data.weight} kg'),
          _stat(context, AppLocalizations.of(context)!.healthStatFat,
              '${data.bodyFatPercentage ?? '-'}%'),
          _stat(context, AppLocalizations.of(context)!.healthStatMuscle,
              '${data.muscleMassPercentage ?? '-'}%'),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: LifeType.numLarge(context).copyWith(fontSize: 22)),
        const SizedBox(height: 4),
        Text(label, style: LifeType.caption(context)),
      ],
    );
  }
}
