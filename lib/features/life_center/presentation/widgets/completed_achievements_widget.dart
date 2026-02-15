import 'package:flutter/material.dart';
import '../../domain/models/achievement_model.dart';
import 'package:intl/intl.dart';

class CompletedAchievementsWidget extends StatelessWidget {
  final List<AchievementModel> achievements;

  const CompletedAchievementsWidget({
    super.key,
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    if (achievements.isEmpty) {
      return const SizedBox.shrink();
    }

    final grouped = _groupByCategory(achievements);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Trophy Room",
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ...grouped.entries.map((entry) {
          return ExpansionTile(
            title: Text(entry.key),
            children: entry.value.map((achievement) => ListTile(
              leading: const Icon(Icons.emoji_events, color: Colors.amber),
              title: Text(achievement.title, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(DateFormat('MMM yyyy').format(achievement.completionDate)),
            )).toList(),
          );
        }),
      ],
    );
  }

  Map<String, List<AchievementModel>> _groupByCategory(List<AchievementModel> list) {
    final map = <String, List<AchievementModel>>{};
    for (var item in list) {
      if (!map.containsKey(item.category)) {
        map[item.category] = [];
      }
      map[item.category]!.add(item);
    }
    return map;
  }
}
