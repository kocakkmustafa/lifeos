import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

const moodEmojis = ['😞', '😔', '😐', '😊', '😄'];

String moodDayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// v2 L-034/L-039 — günlük metninin GÖRÜNÜR yüzeyi.
///
/// İki kaynak besler: kullanıcının bu ekranda yazdığı günlük/şükran notu ve
/// Daylio içe aktarımıyla gelen yılların günlüğü ve günlük kaygı ölçümü.
/// Not veya kaygı ölçümü yoksa bölüm tamamen gizlenir.
class MoodRecentNotes extends StatelessWidget {
  const MoodRecentNotes({super.key, required this.history});

  final AsyncValue<List<MoodEntry>> history;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = history;
    if (historyAsync.isLoading) return const SizedBox.shrink();

    final entries =
        historyAsync.value
            ?.where(
              (e) =>
                  (e.note?.isNotEmpty ?? false) ||
                  (e.gratitude?.isNotEmpty ?? false) ||
                  e.anxiety != null,
            )
            .take(10)
            .toList() ??
        const <MoodEntry>[];
    if (entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: GlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.brainMoodHistoryRecentEntries,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 12),
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (e.mood > 0) ...[
                      Text(
                        moodEmojis[(e.mood - 1).clamp(0, 4)],
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.date.day.toString().padLeft(2, '0')}.${e.date.month.toString().padLeft(2, '0')}.${e.date.year}',
                            style: LifeType.caption(context),
                          ),
                          if (e.anxiety != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.todayMoodAnxietyLevel}: ${e.anxiety}/10',
                              key: ValueKey(
                                'mood-history-anxiety-${moodDayKey(e.date)}',
                              ),
                              style: LifeType.body(context),
                            ),
                          ],
                          if (e.note != null) ...[
                            const SizedBox(height: 2),
                            Text(e.note!, style: LifeType.body(context)),
                          ],
                          if (e.gratitude != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.todayMoodGratitudeHeader}: ${e.gratitude}',
                              style: LifeType.caption(context).copyWith(
                                color: LifePalette.of(context).inkSecondary,
                              ),
                            ),
                          ],
                        ],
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
}
