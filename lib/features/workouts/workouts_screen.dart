import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/category_providers.dart';
import '../common/back_fab.dart';
import '../common/bottom_nav_bar.dart';

class WorkoutsScreen extends ConsumerWidget {
  const WorkoutsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final builtIn = ref.watch(builtInCategoryMapProvider);
    final workoutId = builtIn['workout'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workouts'),
        leading: Navigator.of(context).canPop()
            ? BackButton(onPressed: () => Navigator.of(context).maybePop())
            : null,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('Open Workout Category'),
              subtitle: const Text('Manage entries for Workout'),
              trailing: const Icon(Icons.chevron_right),
              onTap: workoutId == null
                  ? null
                  : () => context.push('/categories/$workoutId'),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNavBar(),
      floatingActionButton: const AppBackFab(),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
    );
  }
}
