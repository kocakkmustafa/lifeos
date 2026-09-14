import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/project` — Claude Design V2.
class ProjectDetailScreen extends StatelessWidget {
  final LifeProject project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(
          context,
        )!.lifeProjectTitle(project.title),
        sync: SyncStatus.synced,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.lifeProjectDetailHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 6),
          Text(
            project.title,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 16),
          // Status card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgInset,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: project.progress,
                        strokeWidth: 5,
                        backgroundColor: LifePalette.of(context).line,
                        color: LifePalette.of(context).accent,
                      ),
                      Text(
                        '${(project.progress * 100).toInt()}%',
                        style: LifeType.numCaption(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.lifeProjectStatus,
                        style: LifeType.sectionLabel(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        project.isCompleted
                            ? AppLocalizations.of(context)!.lifeProjectCompleted
                            : AppLocalizations.of(
                                context,
                              )!.lifeProjectInProgress,
                        style: LifeType.body(
                          context,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (project.deadline != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          AppLocalizations.of(context)!.lifeProjectDeadline(
                            project.deadline!.toString().split(' ')[0],
                          ),
                          style: LifeType.caption(context),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.lifeProjectMilestones,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          if (project.milestones.isEmpty)
            EmptyState(
              icon: Icons.flag_outlined,
              message: AppLocalizations.of(context)!.lifeProjectMilestonesEmpty,
            )
          else
            ...project.milestones.map((m) => _milestone(context, false, m)),
          const SizedBox(height: LifeTokens.space5),
          Text(
            AppLocalizations.of(context)!.lifeProjectRequiredResources,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 10),
          EmptyState(
            icon: Icons.inventory_2_outlined,
            message: AppLocalizations.of(context)!.lifeProjectResourcesEmpty,
          ),
        ],
      ),
    );
  }

  Widget _milestone(BuildContext context, bool done, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 18,
              color: done
                  ? LifePalette.of(context).success
                  : LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: LifeType.body(context).copyWith(
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done
                      ? LifePalette.of(context).inkTertiary
                      : LifePalette.of(context).inkPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
