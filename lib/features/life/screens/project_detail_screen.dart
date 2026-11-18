import 'package:flutter/material.dart';

import 'package:lifeos/features/life/models/life_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/project` — Gümüş Erik (LIFE-UI-04, tuval Yasam8). Ekran yalnız
/// gösterir; proje sohbette güncellenir.
class ProjectDetailScreen extends StatelessWidget {
  final LifeProject project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final pal = LifePalette.of(context);
    final deadline = project.deadline;
    return LifeScreenScaffold(
      title: project.title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          LifeHeroCard(
            label: project.isCompleted
                ? l10n.lifeProjectCompleted
                : l10n.lifeProjectInProgress,
            value: lifePercent(project.progress * 100),
            caption: deadline == null
                ? null
                : l10n.lifeProjectDeadline(deadline.toString().split(' ')[0]),
            progress: project.progress,
          ),
          const SizedBox(height: LifeTokens.space5),
          Text(
            LifeType.upperOf(context, s.projectSteps),
            style: LifeType.label(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: project.milestones.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      s.projectNoSteps,
                      style: LifeType.body(
                        context,
                      ).copyWith(color: pal.inkSecondary),
                    ),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < project.milestones.length; i++)
                        LifeRow(
                          title: project.milestones[i],
                          divider: i < project.milestones.length - 1,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: LifeTokens.space5),
          LifeChatLink(label: s.projectChatUpdate),
        ],
      ),
    );
  }
}
