import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/life/domain/services/reflection_prompt_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

final _gratitudeItemsProvider =
    StateProvider<List<String>>((ref) => ['', '', '']);
final _reflectionResponseProvider = StateProvider<String>((ref) => '');
final _isExpandedProvider = StateProvider<bool>((ref) => false);

/// Gratitude + daily reflection card inspired by Reflectly.
class GratitudeJournalCard extends ConsumerWidget {
  const GratitudeJournalCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isEvening = DateTime.now().hour >= 17;
    const promptService = ReflectionPromptService();
    final gratitudePrompt = promptService.gratitudePrompt(DateTime.now());
    final reflectionPrompt = isEvening
        ? promptService.eveningPrompt(DateTime.now())
        : promptService.morningPrompt(DateTime.now());
    final isExpanded = ref.watch(_isExpandedProvider);
    final items = ref.watch(_gratitudeItemsProvider);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          GestureDetector(
            onTap: () => ref.read(_isExpandedProvider.notifier).state =
                !isExpanded,
            child: Row(
              children: [
                const Icon(Icons.auto_awesome,
                    color: GlassTheme.accentOrange, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('Daily Reflection',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      )),
                ),
                Icon(
                  isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: Colors.white38,
                ),
              ],
            ),
          ),

          // Gratitude prompt
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              gratitudePrompt,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),

          if (isExpanded) ...[
            const SizedBox(height: 12),

            // 3 gratitude text fields
            ...List.generate(3, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text('${index + 1}.',
                        style: const TextStyle(
                            color: GlassTheme.accentGreen, fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        style: const TextStyle(
                            color: Colors.white, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'I\'m grateful for...',
                          hintStyle:
                              const TextStyle(color: Colors.white24),
                          filled: true,
                          fillColor: Colors.white.withValues(alpha: 0.05),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onChanged: (value) {
                          final updated = List<String>.from(items);
                          updated[index] = value;
                          ref.read(_gratitudeItemsProvider.notifier).state =
                              updated;
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 8),
            const Divider(color: Colors.white12),
            const SizedBox(height: 8),

            // Reflection prompt
            Text(
              reflectionPrompt,
              style: const TextStyle(
                color: Colors.white60,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              maxLines: 3,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Write your thoughts...',
                hintStyle: const TextStyle(color: Colors.white24),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.05),
                contentPadding: const EdgeInsets.all(12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) => ref
                  .read(_reflectionResponseProvider.notifier)
                  .state = value,
            ),
            const SizedBox(height: 12),

            // Save button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _save(ref, items),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Save Reflection'),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      GlassTheme.accentGreen.withValues(alpha: 0.3),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _save(WidgetRef ref, List<String> gratitude) {
    final dateKey = DateTime.now().toIso8601String().split('T')[0];
    final reflection = ref.read(_reflectionResponseProvider);
    final nonEmpty = gratitude.where((g) => g.trim().isNotEmpty).toList();

    // Save to daily notes with gratitude data
    final existing = HiveService.readDailyNotes();
    final todayNote = existing.firstWhere(
      (n) => n['dateKey'] == dateKey,
      orElse: () => {'dateKey': dateKey, 'note': ''},
    );

    todayNote['gratitudeItems'] = nonEmpty;
    todayNote['reflectionResponse'] = reflection;
    todayNote['reflectionDate'] = DateTime.now().toIso8601String();

    final noteText = [
      if (nonEmpty.isNotEmpty) 'Grateful for: ${nonEmpty.join(', ')}',
      if (reflection.isNotEmpty) reflection,
      todayNote['note'] as String? ?? '',
    ].where((s) => s.isNotEmpty).join('\n');

    HiveService.writeDailyNoteRaw(
      dateKey: dateKey,
      note: noteText,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );

    // Reset state
    ref.read(_isExpandedProvider.notifier).state = false;
    ref.read(_gratitudeItemsProvider.notifier).state = ['', '', ''];
    ref.read(_reflectionResponseProvider.notifier).state = '';
  }
}
