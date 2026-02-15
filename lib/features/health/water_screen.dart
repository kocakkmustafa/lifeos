import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'tracker_module_screen.dart';
import '../../core/domain/category_models.dart';

class WaterScreen extends ConsumerWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TrackerModuleScreen(
      title: 'Water/Drinks',
      accent: Colors.blue,
      matcher: (trackers) =>
          _matchByTitle(trackers, 'water') ??
          _matchByUnit(trackers, 'ml') ??
          _matchByTitle(trackers, 'drink'),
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
