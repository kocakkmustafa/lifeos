import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/domain/lifestyle_activity.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Lifestyle Hub — film/dizi izleme listesi, kitap kütüphanesi, oyun ve hobi.
class LifestyleActivitiesScreen extends ConsumerWidget {
  const LifestyleActivitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activities = ref.watch(lifestyleActivitiesProvider);

    return DefaultTabController(
      length: 3,
      child: LifePageScaffold(
        topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.lifeTopBarLifestyle,
        ),
        floatingAction: FloatingActionButton(
          backgroundColor: LifePalette.of(context).accent,
          foregroundColor: LifePalette.of(context).bgPrimary,
          elevation: 0,
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)!.lifeLifestyleAddComingSoon,
                ),
              ),
            );
          },
          child: const Icon(Icons.add),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  AppLocalizations.of(context)!.lifeLifestyleHubTitle,
                  style: LifeType.h1(context).copyWith(fontSize: 24),
                ),
              ),
            ),
            TabBar(
              labelColor: LifePalette.of(context).inkPrimary,
              unselectedLabelColor: LifePalette.of(context).inkTertiary,
              indicatorColor: LifePalette.of(context).accent,
              dividerColor: LifePalette.of(context).line,
              tabs: [
                Tab(
                  icon: const Icon(Icons.movie_outlined),
                  text: AppLocalizations.of(context)!.lifeLifestyleTabWatch,
                ),
                Tab(
                  icon: const Icon(Icons.menu_book_outlined),
                  text: AppLocalizations.of(context)!.lifeLifestyleTabLibrary,
                ),
                Tab(
                  icon: const Icon(Icons.sports_esports_outlined),
                  text: AppLocalizations.of(context)!.lifeLifestyleTabPlay,
                ),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _ActivityList(
                    activities: activities
                        .where((a) => a.category == ActivityCategory.watch)
                        .toList(),
                    emptyIcon: Icons.movie_outlined,
                    emptyLabel: AppLocalizations.of(
                      context,
                    )!.lifeLifestyleEmptyWatch,
                    onDelete: (id) => LifestyleWriter.deleteActivity(id),
                  ),
                  _ActivityList(
                    activities: activities
                        .where((a) => a.category == ActivityCategory.read)
                        .toList(),
                    emptyIcon: Icons.menu_book_outlined,
                    emptyLabel: AppLocalizations.of(
                      context,
                    )!.lifeLifestyleEmptyRead,
                    onDelete: (id) => LifestyleWriter.deleteActivity(id),
                  ),
                  _ActivityList(
                    activities: activities
                        .where(
                          (a) =>
                              a.category == ActivityCategory.play ||
                              a.category == ActivityCategory.hobby,
                        )
                        .toList(),
                    emptyIcon: Icons.sports_esports_outlined,
                    emptyLabel: AppLocalizations.of(
                      context,
                    )!.lifeLifestyleEmptyPlay,
                    onDelete: (id) => LifestyleWriter.deleteActivity(id),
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

class _ActivityList extends StatelessWidget {
  const _ActivityList({
    required this.activities,
    required this.emptyIcon,
    required this.emptyLabel,
    required this.onDelete,
  });
  final List<LifestyleActivity> activities;
  final IconData emptyIcon;
  final String emptyLabel;
  final Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    if (activities.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              emptyIcon,
              size: 48,
              color: LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(height: 12),
            Text(emptyLabel, style: LifeType.caption(context)),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: activities.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = activities[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: LifeType.body(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.status.name.toUpperCase(),
                      style: LifeType.sectionLabel(
                        context,
                      ).copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: LifePalette.of(context).inkTertiary,
                  size: 18,
                ),
                onPressed: () => onDelete(item.id),
              ),
            ],
          ),
        );
      },
    );
  }
}
