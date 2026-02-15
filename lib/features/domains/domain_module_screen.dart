import 'package:flutter/material.dart';

import '../../app/drawer/app_drawer.dart';
import '../motion/chart_draw_controller.dart';
import '../settings/settings_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DomainModuleScreen extends ConsumerWidget {
  const DomainModuleScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reduceMotion = ref.watch(reduceMotionProvider);
    final series = const [12.0, 14.0, 11.0, 16.0, 18.0, 17.0, 19.0];
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add entry (coming soon)')),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$title Summary',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text('No data yet'),
                  const SizedBox(height: 12),
                  AnimatedLineChart(
                    values: series,
                    color: Theme.of(context).colorScheme.primary,
                    reduceMotion: reduceMotion,
                    height: 80,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Entries',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('No entries yet'),
              subtitle: const Text('Start adding data to see it here'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}
