import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/life/domain/services/mood_service.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

final _selectedMoodProvider = StateProvider<int?>((ref) => null);
final _selectedEnergyProvider = StateProvider<int?>((ref) => null);
final _selectedActivitiesProvider = StateProvider<Set<String>>((ref) => {});
final _moodNoteProvider = StateProvider<String>((ref) => '');

class MoodCheckInCard extends ConsumerWidget {
  const MoodCheckInCard({super.key});

  static const _emojis = ['😣', '😔', '😐', '😊', '😄'];
  static const _labels = ['Awful', 'Bad', 'Meh', 'Good', 'Great'];
  static const _colors = [
    Color(0xFFE53935),
    Color(0xFFFF7043),
    Color(0xFFFFCA28),
    Color(0xFF66BB6A),
    Color(0xFF43A047),
  ];

  static const _energyEmojis = ['🪫', '😴', '😐', '⚡', '🔥'];
  static const _energyLabels = ['Empty', 'Low', 'OK', 'High', 'Peak'];
  static const _energyColors = [
    Color(0xFF9E9E9E),
    Color(0xFFFF7043),
    Color(0xFFFFCA28),
    Color(0xFF42A5F5),
    Color(0xFF7C4DFF),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMood = ref.watch(_selectedMoodProvider);
    final selectedEnergy = ref.watch(_selectedEnergyProvider);
    final selectedActivities = ref.watch(_selectedActivitiesProvider);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.emoji_emotions_outlined,
                  color: GlassTheme.accentOrange, size: 20),
              SizedBox(width: 8),
              Text('How are you feeling?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: 16),

          // Mood emoji picker row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              final isSelected = selectedMood == (index + 1);
              return GestureDetector(
                onTap: () {
                  ref.read(_selectedMoodProvider.notifier).state = index + 1;
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _colors[index].withValues(alpha: 0.3)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                    border: isSelected
                        ? Border.all(color: _colors[index], width: 2)
                        : null,
                  ),
                  child: Column(
                    children: [
                      Text(_emojis[index],
                          style: TextStyle(
                              fontSize: isSelected ? 32 : 26)),
                      const SizedBox(height: 4),
                      Text(_labels[index],
                          style: TextStyle(
                            color: isSelected
                                ? _colors[index]
                                : Colors.white38,
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          )),
                    ],
                  ),
                ),
              );
            }),
          ),

          // Energy level picker (shown after mood selection)
          if (selectedMood != null) ...[
            const SizedBox(height: 16),
            const Divider(color: Colors.white12),
            const SizedBox(height: 12),
            const Row(
              children: [
                Icon(Icons.bolt, color: Color(0xFF7C4DFF), size: 20),
                SizedBox(width: 8),
                Text('Energy Level',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    )),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final isSelected = selectedEnergy == (index + 1);
                return GestureDetector(
                  onTap: () {
                    ref.read(_selectedEnergyProvider.notifier).state =
                        index + 1;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _energyColors[index].withValues(alpha: 0.3)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      border: isSelected
                          ? Border.all(
                              color: _energyColors[index], width: 2)
                          : null,
                    ),
                    child: Column(
                      children: [
                        Text(_energyEmojis[index],
                            style: TextStyle(
                                fontSize: isSelected ? 28 : 22)),
                        const SizedBox(height: 4),
                        Text(_energyLabels[index],
                            style: TextStyle(
                              color: isSelected
                                  ? _energyColors[index]
                                  : Colors.white38,
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                            )),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ],

          // Activity tags (shown after both mood and energy selection)
          if (selectedMood != null && selectedEnergy != null) ...[
            const SizedBox(height: 16),
            const Text('What have you been up to?',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MoodService.defaultActivities.map((activity) {
                final isActive = selectedActivities.contains(activity);
                return FilterChip(
                  label: Text(activity,
                      style: TextStyle(
                        color: isActive ? Colors.white : Colors.white70,
                        fontSize: 12,
                      )),
                  selected: isActive,
                  onSelected: (selected) {
                    final current =
                        Set<String>.from(ref.read(_selectedActivitiesProvider));
                    if (selected) {
                      current.add(activity);
                    } else {
                      current.remove(activity);
                    }
                    ref.read(_selectedActivitiesProvider.notifier).state =
                        current;
                  },
                  selectedColor:
                      GlassTheme.accentGreen.withValues(alpha: 0.3),
                  backgroundColor: Colors.white10,
                  side: BorderSide(
                    color: isActive
                        ? GlassTheme.accentGreen
                        : Colors.white24,
                  ),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),

            // Save button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _saveMood(ref, selectedMood, selectedEnergy,
                    selectedActivities, ref.read(_moodNoteProvider)),
                icon: const Icon(Icons.check, size: 18),
                label: const Text('Save'),
                style: FilledButton.styleFrom(
                  backgroundColor:
                      _colors[selectedMood - 1].withValues(alpha: 0.4),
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

  void _saveMood(WidgetRef ref, int level, int? energyLevel,
      Set<String> activities, String note) {
    const MoodService().saveMoodEntry(MoodEntry(
      date: DateTime.now(),
      level: level,
      activities: activities.toList(),
      note: note.isEmpty ? null : note,
      energyLevel: energyLevel,
    ));
    ref.read(_selectedMoodProvider.notifier).state = null;
    ref.read(_selectedEnergyProvider.notifier).state = null;
    ref.read(_selectedActivitiesProvider.notifier).state = {};
    ref.read(_moodNoteProvider.notifier).state = '';
  }
}
