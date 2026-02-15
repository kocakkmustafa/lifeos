import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../health/tracker_module_screen.dart';
import '../../core/domain/category_models.dart';

class WorkoutsScreen extends ConsumerWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TrackerModuleScreen(
      title: 'Workout',
      accent: Colors.teal,
      matcher: (trackers) => _matchByTitle(trackers, 'workout'),
    );
  }

  Tracker? _matchByTitle(List<Tracker> trackers, String keyword) {
    for (final t in trackers) {
      if (t.title.toLowerCase().contains(keyword)) return t;
    }
    return null;
  }
}
