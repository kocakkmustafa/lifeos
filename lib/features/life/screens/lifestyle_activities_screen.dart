import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';

// Reusing the logic from old LifeScreen but as a standalone sub-screen
class LifestyleActivitiesScreen extends ConsumerWidget {
  const LifestyleActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(lifestyleActivitiesProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: const Text('Lifestyle Hub'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.movie_outlined), text: 'Watchlist'),
              Tab(icon: Icon(Icons.menu_book_outlined), text: 'Library'),
              Tab(icon: Icon(Icons.sports_esports_outlined), text: 'Arcade'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _ActivityList(
              activities: activities
                  .where((a) => a.category == ActivityCategory.watch)
                  .toList(),
              emptyIcon: Icons.movie_outlined,
              emptyLabel: 'No movies or series yet',
              onDelete: (id) => LifestyleWriter.deleteActivity(id),
            ),
            _ActivityList(
              activities: activities
                  .where((a) => a.category == ActivityCategory.read)
                  .toList(),
              emptyIcon: Icons.menu_book_outlined,
              emptyLabel: 'No books yet',
              onDelete: (id) => LifestyleWriter.deleteActivity(id),
            ),
            _ActivityList(
              activities: activities
                  .where((a) =>
                      a.category == ActivityCategory.play ||
                      a.category == ActivityCategory.hobby)
                  .toList(),
              emptyIcon: Icons.sports_esports_outlined,
              emptyLabel: 'No games or hobbies yet',
              onDelete: (id) => LifestyleWriter.deleteActivity(id),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            // We need to re-implement the showActivitySheet or import it if available
            // Assuming showActivitySheet was in a separate file we can try to use it
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text("Add Activity feature coming soon!")));
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList(
      {required this.activities,
      required this.emptyIcon,
      required this.emptyLabel,
      required this.onDelete});
  final List<LifestyleActivity> activities;
  final IconData emptyIcon;
  final String emptyLabel;
  final Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(emptyIcon, size: 56, color: Colors.grey),
        const SizedBox(height: 12),
        Text(emptyLabel, style: const TextStyle(color: Colors.grey))
      ]));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: activities.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = activities[index];
        return Card(
          child: ListTile(
            title: Text(item.title,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(item.status.name.toUpperCase(),
                style: const TextStyle(fontSize: 10)),
            trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Sil',
                onPressed: () => onDelete(item.id)),
          ),
        );
      },
    );
  }
}
