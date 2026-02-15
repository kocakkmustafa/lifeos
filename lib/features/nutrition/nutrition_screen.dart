import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../health/tracker_module_screen.dart';
import '../../core/domain/category_models.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TrackerModuleScreen(
      title: 'Nutrition',
      accent: Colors.teal,
      matcher: (trackers) =>
          _matchByUnit(trackers, 'kcal') ??
          _matchByTitle(trackers, 'nutrition') ??
          _matchByTitle(trackers, 'diet'),
    );
  }

  Tracker? _matchByTitle(List<Tracker> trackers, String keyword) {
    for (final t in trackers) {
      if (t.title.toLowerCase().contains(keyword)) return t;
    }
    return null;
  }

  Tracker? _matchByUnit(List<Tracker> trackers, String keyword) {
    for (final t in trackers) {
      if (t.unit.toLowerCase().contains(keyword)) return t;
    }
    return null;
  }
}
