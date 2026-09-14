import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class MedsFrontScreen extends ConsumerWidget {
  const MedsFrontScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(todayDateProvider);
    final plan = ref.watch(medPlanProvider);
    final entries = ref.watch(healthEntriesProvider(date));

    // Build taken map: itemId -> list of takenTimes
    final takenMap = <String, List<String>>{};
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.medTaken ||
          e.trackerType == TrackerTypes.suppTaken) {
        final itemId = e.meta?['itemId'] as String? ?? '';
        final time = e.meta?['scheduleTime'] as String? ?? '';
        takenMap.putIfAbsent(itemId, () => []).add(time);
      }
    }

    int totalTaken = 0;
    for (final e in entries) {
      if (e.trackerType == TrackerTypes.medTaken ||
          e.trackerType == TrackerTypes.suppTaken) {
        totalTaken++;
      }
    }

    final missing = <_MissingDose>[];
    for (final item in plan.items) {
      final taken = takenMap[item.id] ?? [];
      for (final schedTime in item.scheduleTimes) {
        if (!taken.contains(schedTime)) {
          missing.add(_MissingDose(item: item, scheduleTime: schedTime));
        }
      }
    }

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayMedsTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Overview
          GlassSection(
            child: Row(
              children: [
                Icon(
                  Icons.medication,
                  color: LifePalette.of(context).accent,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.todayMedsTakenCount(
                          totalTaken,
                          plan.totalScheduledDoses,
                        ),
                        style: LifeType.numInline(
                          context,
                        ).copyWith(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      if (missing.isNotEmpty)
                        Text(
                          AppLocalizations.of(
                            context,
                          )!.todayMedsRemainingCount(missing.length),
                          style: LifeType.caption(context).copyWith(
                            color: LifePalette.of(context).warning,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                _ring(context, totalTaken, plan.totalScheduledDoses),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Medications section
          if (plan.medications.isNotEmpty) ...[
            _groupHeader(
              context,
              AppLocalizations.of(context)!.todayMedsGroupMeds,
              Icons.local_pharmacy,
            ),
            ...plan.medications.map(
              (med) => _MedItemCard(
                item: med,
                takenTimes: takenMap[med.id] ?? [],
                date: date,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Supplements section
          if (plan.supplements.isNotEmpty) ...[
            _groupHeader(
              context,
              AppLocalizations.of(context)!.todayMedsGroupSupplements,
              Icons.eco,
            ),
            ...plan.supplements.map(
              (supp) => _MedItemCard(
                item: supp,
                takenTimes: takenMap[supp.id] ?? [],
                date: date,
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Missing section
          if (missing.isNotEmpty) ...[
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        color: LifePalette.of(context).warning,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppLocalizations.of(
                          context,
                        )!.todayMedsMissingHeader(missing.length),
                        style: LifeType.sectionLabel(
                          context,
                        ).copyWith(color: LifePalette.of(context).warning),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...missing.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: LifePalette.of(context).warning,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${m.item.name}  @${m.scheduleTime}',
                              style: LifeType.body(
                                context,
                              ).copyWith(fontSize: 13),
                            ),
                          ),
                          if (m.item.dosage != null)
                            Text(
                              m.item.dosage!,
                              style: LifeType.numCaption(
                                context,
                              ).copyWith(fontSize: 11),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _groupHeader(BuildContext context, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: LifePalette.of(context).inkTertiary, size: 16),
          const SizedBox(width: 8),
          Text(title, style: LifeType.sectionLabel(context)),
        ],
      ),
    );
  }

  Widget _ring(BuildContext context, int done, int total) {
    final progress = total > 0 ? done / total : 0.0;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: LifePalette.of(context).line,
            color: LifePalette.of(context).success,
            strokeWidth: 4,
          ),
          Text(
            '${(progress * 100).toInt()}%',
            style: LifeType.numCaption(
              context,
            ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _MedItemCard extends ConsumerWidget {
  final MedPlanItem item;
  final List<String> takenTimes;
  final DateTime date;

  const _MedItemCard({
    required this.item,
    required this.takenTimes,
    required this.date,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassSection(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: item.category == 'med'
                        ? LifePalette.of(context).danger.withValues(alpha: 0.10)
                        : LifePalette.of(
                            context,
                          ).success.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.category == 'med' ? Icons.local_pharmacy : Icons.eco,
                    color: item.category == 'med'
                        ? LifePalette.of(context).danger
                        : LifePalette.of(context).success,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (item.dosage != null)
                        Text(
                          item.dosage!,
                          style: LifeType.numCaption(
                            context,
                          ).copyWith(fontSize: 11),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Schedule time rows
            ...item.scheduleTimes.map((schedTime) {
              final isTaken = takenTimes.contains(schedTime);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: GestureDetector(
                  onTap: isTaken ? null : () => _markTaken(ref, schedTime),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isTaken
                          ? LifePalette.of(
                              context,
                            ).success.withValues(alpha: 0.10)
                          : LifePalette.of(context).bgInset,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isTaken
                            ? LifePalette.of(
                                context,
                              ).success.withValues(alpha: 0.30)
                            : LifePalette.of(context).line,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isTaken ? Icons.check_circle : Icons.access_time,
                          color: isTaken
                              ? LifePalette.of(context).success
                              : LifePalette.of(context).inkTertiary,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          schedTime,
                          style: LifeType.numInline(context).copyWith(
                            fontSize: 13,
                            color: LifePalette.of(context).inkSecondary,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          isTaken
                              ? AppLocalizations.of(context)!.todayMedsTaken
                              : AppLocalizations.of(
                                  context,
                                )!.todayMedsTapToTake,
                          style: LifeType.caption(context).copyWith(
                            color: isTaken
                                ? LifePalette.of(context).success
                                : LifePalette.of(context).inkTertiary,
                            fontSize: 12,
                            fontWeight: isTaken
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _markTaken(WidgetRef ref, String scheduleTime) async {
    final trackerType = item.category == 'med'
        ? TrackerTypes.medTaken
        : TrackerTypes.suppTaken;
    await ref
        .read(healthEntriesProvider(date).notifier)
        .addEntry(
          DailyEntry(
            date: date,
            trackerType: trackerType,
            value: 1,
            unit: 'count',
            source: EntrySources.manual,
            meta: {
              'itemId': item.id,
              'itemName': item.name,
              'scheduleTime': scheduleTime,
              'takenAt': DateTime.now().toIso8601String(),
            },
          ),
        );
  }
}

class _MissingDose {
  final MedPlanItem item;
  final String scheduleTime;
  const _MissingDose({required this.item, required this.scheduleTime});
}
