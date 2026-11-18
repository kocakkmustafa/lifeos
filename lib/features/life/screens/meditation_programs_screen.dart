import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Meditasyon Programları — yeni başlayandan ileri seviyeye 6 rehberli program.
/// Her program stil, hafta/seans sayısı, toplam süre belirtir ve bir oturum
/// taslağı açar.
class MeditationProgramsScreen extends StatelessWidget {
  const MeditationProgramsScreen({super.key});

  /// Localized program catalog. Built from [AppLocalizations] so program
  /// titles, levels, durations, and session outlines follow the device
  /// language instead of being hardcoded Turkish.
  static List<_Program> _programsFor(AppLocalizations l10n) => [
    _Program(
      title: l10n.meditationProg1Title,
      style: l10n.meditationProg1Style,
      level: l10n.meditationLevelBeginner,
      duration: l10n.meditationProg1Duration,
      description: l10n.meditationProg1Desc,
      sessions: [
        l10n.meditationProg1S1,
        l10n.meditationProg1S2,
        l10n.meditationProg1S3,
        l10n.meditationProg1S4,
        l10n.meditationProg1S5,
        l10n.meditationProg1S6,
        l10n.meditationProg1S7,
      ],
    ),
    _Program(
      title: l10n.meditationProg2Title,
      style: l10n.meditationProg2Style,
      level: l10n.meditationLevelBeginner,
      duration: l10n.meditationProg2Duration,
      description: l10n.meditationProg2Desc,
      sessions: [l10n.meditationProg2S1, l10n.meditationProg2S2],
    ),
    _Program(
      title: l10n.meditationProg3Title,
      style: l10n.meditationProg3Style,
      level: l10n.meditationLevelIntermediate,
      duration: l10n.meditationProg3Duration,
      description: l10n.meditationProg3Desc,
      sessions: [
        l10n.meditationProg3S1,
        l10n.meditationProg3S2,
        l10n.meditationProg3S3,
      ],
    ),
    _Program(
      title: l10n.meditationProg4Title,
      style: l10n.meditationProg4Style,
      level: l10n.meditationLevelBeginner,
      duration: l10n.meditationProg4Duration,
      description: l10n.meditationProg4Desc,
      sessions: [
        l10n.meditationProg4S1,
        l10n.meditationProg4S2,
        l10n.meditationProg4S3,
      ],
    ),
    _Program(
      title: l10n.meditationProg5Title,
      style: l10n.meditationProg5Style,
      level: l10n.meditationLevelIntermediate,
      duration: l10n.meditationProg5Duration,
      description: l10n.meditationProg5Desc,
      sessions: [
        l10n.meditationProg5S1,
        l10n.meditationProg5S2,
        l10n.meditationProg5S3,
        l10n.meditationProg5S4,
      ],
    ),
    _Program(
      title: l10n.meditationProg6Title,
      style: l10n.meditationProg6Style,
      level: l10n.meditationLevelAdvanced,
      duration: l10n.meditationProg6Duration,
      description: l10n.meditationProg6Desc,
      sessions: [l10n.meditationProg6S1, l10n.meditationProg6S2],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final programs = _programsFor(l10n);
    return LifeScreenScaffold(
      title: s.meditationScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.lifeMeditationSubtitle, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space4),
          LifeCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < programs.length; i++)
                  LifeRow(
                    title: programs[i].title,
                    subtitle:
                        '${programs[i].style} · ${programs[i].level} · ${programs[i].duration}',
                    divider: i < programs.length - 1,
                    onTap: () => _openProgram(context, programs[i]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openProgram(BuildContext context, _Program p) {
    final pal = LifePalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: pal.bgElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LifeTokens.radiusSheetTop),
        ),
      ),
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.title, style: LifeType.h2(sheetContext)),
              const SizedBox(height: 4),
              Text(
                '${p.style} · ${p.level} · ${p.duration}',
                style: LifeType.caption(sheetContext),
              ),
              const SizedBox(height: 16),
              Text(p.description, style: LifeType.body(sheetContext)),
              const SizedBox(height: 20),
              Text(
                LifeType.upperOf(
                  sheetContext,
                  AppLocalizations.of(sheetContext)!.lifeMeditationSessions,
                ),
                style: LifeType.label(sheetContext),
              ),
              const SizedBox(height: 8),
              LifeCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: Column(
                  children: [
                    for (var idx = 0; idx < p.sessions.length; idx++)
                      LifeRow(
                        title: '${idx + 1}. ${p.sessions[idx]}',
                        divider: idx < p.sessions.length - 1,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppLocalizations.of(sheetContext)!.lifeMeditationOutlineNote,
                style: LifeType.caption(sheetContext),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Program {
  final String title;
  final String style;
  final String level;
  final String duration;
  final String description;
  final List<String> sessions;

  const _Program({
    required this.title,
    required this.style,
    required this.level,
    required this.duration,
    required this.description,
    required this.sessions,
  });
}
