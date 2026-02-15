import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/daily_entry.dart';
import '../../data/models/plan_models.dart';
import '../../domain/providers/health_entry_providers.dart';
import '../../domain/providers/plan_providers.dart';
import '../widgets/glass_screen_scaffold.dart';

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
      title: 'Meds & Supplements',
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overview
          GlassSection(
            child: Row(
              children: [
                const Icon(Icons.medication,
                    color: Colors.tealAccent, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          '$totalTaken / ${plan.totalScheduledDoses} Taken',
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      if (missing.isNotEmpty)
                        Text(
                          '${missing.length} remaining',
                          style: const TextStyle(
                              color: Colors.amberAccent, fontSize: 12),
                        ),
                    ],
                  ),
                ),
                _ring(totalTaken, plan.totalScheduledDoses),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Medications section
          if (plan.medications.isNotEmpty) ...[
            _groupHeader('Medications', Icons.local_pharmacy),
            ...plan.medications.map((med) => _MedItemCard(
                  item: med,
                  takenTimes: takenMap[med.id] ?? [],
                  date: date,
                )),
            const SizedBox(height: 16),
          ],

          // Supplements section
          if (plan.supplements.isNotEmpty) ...[
            _groupHeader('Supplements', Icons.eco),
            ...plan.supplements.map((supp) => _MedItemCard(
                  item: supp,
                  takenTimes: takenMap[supp.id] ?? [],
                  date: date,
                )),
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
                      const Icon(Icons.warning_amber,
                          color: Colors.amberAccent, size: 20),
                      const SizedBox(width: 8),
                      Text('Missing Today (${missing.length})',
                          style: const TextStyle(
                              color: Colors.amberAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...missing.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.amberAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${m.item.name}  @${m.scheduleTime}',
                                style: const TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                            ),
                            if (m.item.dosage != null)
                              Text(m.item.dosage!,
                                  style: const TextStyle(
                                      color: Colors.white38, fontSize: 11)),
                          ],
                        ),
                      )),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _groupHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.white38, size: 16),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  color: Colors.white54,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _ring(int done, int total) {
    final progress = total > 0 ? done / total : 0.0;
    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.tealAccent,
            strokeWidth: 4,
          ),
          Text('${(progress * 100).toInt()}%',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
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
                        ? Colors.redAccent.withValues(alpha: 0.1)
                        : Colors.tealAccent.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    item.category == 'med'
                        ? Icons.local_pharmacy
                        : Icons.eco,
                    color: item.category == 'med'
                        ? Colors.redAccent
                        : Colors.tealAccent,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      if (item.dosage != null)
                        Text(item.dosage!,
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 11)),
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
                  onTap: isTaken
                      ? null
                      : () => _markTaken(ref, schedTime),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isTaken
                          ? Colors.tealAccent.withValues(alpha: 0.08)
                          : Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isTaken
                            ? Colors.tealAccent.withValues(alpha: 0.3)
                            : Colors.white10,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isTaken ? Icons.check_circle : Icons.access_time,
                          color: isTaken
                              ? Colors.tealAccent
                              : Colors.white38,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Text(schedTime,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 13)),
                        const Spacer(),
                        Text(
                          isTaken ? 'Taken' : 'Tap to take',
                          style: TextStyle(
                            color: isTaken
                                ? Colors.tealAccent
                                : Colors.white24,
                            fontSize: 12,
                            fontWeight:
                                isTaken ? FontWeight.bold : FontWeight.normal,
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
    await ref.read(healthEntriesProvider(date).notifier).addEntry(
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
