import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/health/widgets/health_log_sheets.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health/fitness` — antrenman + vücut kompozisyonu.
///
/// v2 L-043 — VÜCUT KOMPOZİSYONU split-brain'i KAPANDI. Bu ekran `bodyComp`
/// anahtarını okuyordu; o anahtara yazan kod yoktu. Kullanıcı ölçümünü
/// GERÇEKTEN kaydediyordu (`saveBiometric('weight'|'body_fat')` +
/// `saveBodyMeasurement`) ve `/health/body-measurements`'ta görüyordu —
/// burada ise "Henüz vücut verisi yok" KALICI yazıyordu. O yarı kapandı.
///
/// v2 L-051 — ANTRENMAN BÖLÜMÜ DE KAPANDI. `saveWorkout`/`saveCardioSession`
/// bu turdan önce **0 çağıranlıydı**: ekran okuyordu, hiçbir şey yazmıyordu.
/// Üst bardaki iki aksiyon artık aynı depoya (`workouts_list`/`cardio_list`)
/// yazıyor — okuyan ile yazan aynı anahtarda buluştu.
/// Not: `training_management_repository` (`health_training_programs`) AYRI
/// bir kavramdır — o PROGRAM/plan saklar, bu ise tamamlanmış SEANS.
class FitnessDetailScreen extends ConsumerWidget {
  const FitnessDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final trainingAsync = ref.watch(trainingEntriesProvider);
    final bodyAsync = ref.watch(bodyCompositionSnapshotProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.healthTrainingTopBarLabel,
        sync: SyncStatus.synced,
        trailing: [
          Tooltip(
            message: l10n.healthLogCardioTitle,
            child: InkWell(
              onTap: () => showCardioLogSheet(context, ref),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.directions_run,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ),
          Tooltip(
            message: l10n.healthLogWorkoutTitle,
            child: InkWell(
              onTap: () => showWorkoutLogSheet(context, ref),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.add,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.healthFitnessBodyHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.healthTrainingFormTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.healthTrainingProgramHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          trainingAsync.when(
            data: (entries) => entries.isEmpty
                ? EmptyState(
                    icon: Icons.fitness_center_outlined,
                    message: l10n.healthNoTrainingYet,
                    cta: l10n.healthLogWorkoutTitle,
                    onCta: () => showWorkoutLogSheet(context, ref),
                  )
                : _TrainingList(entries: entries),
            loading: () => LinearProgressIndicator(
              color: LifePalette.of(context).accent,
              minHeight: 2,
            ),
            error: (e, _) => Text(
              l10n.healthFitnessLoadError,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            l10n.healthBodyCompositionHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          bodyAsync.when(
            data: (snapshot) => snapshot.hasData
                ? _BodyComposition(snapshot: snapshot)
                : EmptyState(
                    icon: Icons.monitor_weight_outlined,
                    message: l10n.healthNoBodyDataYet,
                    // Ölçüm ekranı GERÇEK yazma yolu — boş durum oraya
                    // götürür (eskiden ölü uçtu).
                    cta: l10n.healthBodyCompAllMeasurements,
                    onCta: () => context.push('/health/body-measurements'),
                  ),
            loading: () => LinearProgressIndicator(
              color: LifePalette.of(context).accent,
              minHeight: 2,
            ),
            error: (e, _) => Text(
              l10n.healthFitnessLoadError,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingList extends StatelessWidget {
  const _TrainingList({required this.entries});
  final List<TrainingEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final totalMinutes = entries.fold<int>(
      0,
      (sum, e) => sum + e.durationMinutes,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.healthTrainingSessionsCount(entries.length, totalMinutes),
          style: LifeType.caption(context),
        ),
        const SizedBox(height: 10),
        for (final entry in entries.take(10))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    entry.isCardio
                        ? Icons.directions_run
                        : Icons.fitness_center,
                    size: 18,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          // Kullanıcı ad vermediyse tür etiketi UI'dan gelir —
                          // veri katmanında dile gömülü metin YOK.
                          entry.title.isNotEmpty
                              ? entry.title
                              : (entry.isCardio
                                    ? l10n.healthTrainingTypeCardio
                                    : l10n.healthTrainingTypeStrength),
                          style: LifeType.body(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormat.MMMd(locale).format(entry.date),
                          style: LifeType.caption(context),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    l10n.unitMinutesShort('${entry.durationMinutes}'),
                    style: LifeType.numCaption(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkPrimary),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BodyComposition extends StatelessWidget {
  const _BodyComposition({required this.snapshot});
  final BodyCompositionSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final decimal = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 1;

    // Yalnız GERÇEKTEN kaydı olan istatistik çizilir — eksik olan için
    // "-" basmak yerine sütun hiç açılmaz.
    final m = snapshot.measurement;
    final stats = <(String, String)>[
      if (snapshot.weightKg != null)
        (l10n.healthStatWeight, '${decimal.format(snapshot.weightKg)} kg'),
      if (snapshot.bodyFatPct != null)
        (l10n.healthStatFat, '${decimal.format(snapshot.bodyFatPct)}%'),
      if (m?.waistCm != null)
        (l10n.healthMeasureWaist, '${decimal.format(m!.waistCm)} cm'),
      if (m?.hipsCm != null)
        (l10n.healthMeasureHip, '${decimal.format(m!.hipsCm)} cm'),
      if (m?.chestCm != null)
        (l10n.healthMeasureChest, '${decimal.format(m!.chestCm)} cm'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (final stat in stats) _stat(context, stat.$1, stat.$2),
            ],
          ),
        ),
        if (snapshot.measurement != null) ...[
          const SizedBox(height: 8),
          Text(
            l10n.healthBodyCompLatest(
              DateFormat.yMMMd(locale).format(snapshot.measurement!.date),
            ),
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ],
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push('/health/body-measurements'),
            child: Text(
              l10n.healthBodyCompAllMeasurements,
              style: LifeType.caption(
                context,
              ).copyWith(color: LifePalette.of(context).accent),
            ),
          ),
        ),
      ],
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
