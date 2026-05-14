import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/aggregators/daily_aggregator.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_bottom_sheet.dart';

class MedsModal extends ConsumerWidget {
  const MedsModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailySummaryProvider);

    return GlassBottomSheet(
      child: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Text("Error: $err", style: const TextStyle(color: Color(0xFFA84A3A))),
        data: (summary) {
          final health = summary.health;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text("Meds & Supplements",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text("${health.medsTaken}/${health.medsTotal} Taken",
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 13)),
              const SizedBox(height: 24),

              // Meds List
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  itemCount: health.meds.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final med = health.meds[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: med.isTaken
                                ? const Color(0xFF6B8E5A).withValues(alpha: 0.3)
                                : Colors.transparent),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: med.isTaken
                                  ? const Color(0xFF6B8E5A).withValues(alpha: 0.1)
                                  : Colors.white10,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.medication,
                              color: med.isTaken
                                  ? const Color(0xFF6B8E5A)
                                  : const Color(0xFF8A887F),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(med.name,
                                    style: TextStyle(
                                        color: med.isTaken
                                            ? const Color(0xFF8A887F)
                                            : Colors.white,
                                        fontWeight: FontWeight.bold,
                                        decoration: med.isTaken
                                            ? TextDecoration.lineThrough
                                            : null)),
                                Text(med.time,
                                    style: TextStyle(
                                        color: _getTimeColor(med),
                                        fontSize: 12)),
                              ],
                            ),
                          ),
                          if (!med.isTaken)
                            PopupMenuButton<String>(
                              icon: const Icon(Icons.more_vert,
                                  color: Colors.white30),
                              color: const Color(0xFF222222),
                              onSelected: (value) {
                                if (value == 'snooze') {
                                  ref
                                      .read(dailySummaryProvider.notifier)
                                      .snoozeMed(med.name);
                                  Navigator.pop(context); // Close popup
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text("Snoozed for 30 min")));
                                }
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'snooze',
                                  child: Text('Snooze 30 min',
                                      style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            ),
                          const SizedBox(width: 8),
                          Transform.scale(
                            scale: 1.2,
                            child: Checkbox(
                              value: med.isTaken,
                              activeColor: const Color(0xFF6B8E5A),
                              checkColor: Colors.black,
                              shape: const CircleBorder(),
                              onChanged: (_) {
                                ref
                                    .read(dailySummaryProvider.notifier)
                                    .toggleMed(med.name);
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Color _getTimeColor(DailyMed med) {
    if (med.isTaken) return const Color(0xFF8A887F);
    // Mock check for overdue
    // In real app compare med.time (parsed) with DateTime.now()
    return const Color(0xFF5C5A53);
  }
}
