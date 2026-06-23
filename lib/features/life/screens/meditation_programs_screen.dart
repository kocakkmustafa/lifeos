import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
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
          id: 'mindfulness7',
          title: l10n.meditationProg1Title,
          style: l10n.meditationProg1Style,
          level: l10n.meditationLevelBeginner,
          duration: l10n.meditationProg1Duration,
          description: l10n.meditationProg1Desc,
          color: LifeTokens.success,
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
          id: 'metta',
          title: l10n.meditationProg2Title,
          style: l10n.meditationProg2Style,
          level: l10n.meditationLevelBeginner,
          duration: l10n.meditationProg2Duration,
          description: l10n.meditationProg2Desc,
          color: LifeTokens.domainLife,
          sessions: [
            l10n.meditationProg2S1,
            l10n.meditationProg2S2,
          ],
        ),
        _Program(
          id: 'breathwork',
          title: l10n.meditationProg3Title,
          style: l10n.meditationProg3Style,
          level: l10n.meditationLevelIntermediate,
          duration: l10n.meditationProg3Duration,
          description: l10n.meditationProg3Desc,
          color: LifeTokens.domainEducation,
          sessions: [
            l10n.meditationProg3S1,
            l10n.meditationProg3S2,
            l10n.meditationProg3S3,
          ],
        ),
        _Program(
          id: 'sleep',
          title: l10n.meditationProg4Title,
          style: l10n.meditationProg4Style,
          level: l10n.meditationLevelBeginner,
          duration: l10n.meditationProg4Duration,
          description: l10n.meditationProg4Desc,
          color: LifeTokens.domainVehicle,
          sessions: [
            l10n.meditationProg4S1,
            l10n.meditationProg4S2,
            l10n.meditationProg4S3,
          ],
        ),
        _Program(
          id: 'focus',
          title: l10n.meditationProg5Title,
          style: l10n.meditationProg5Style,
          level: l10n.meditationLevelIntermediate,
          duration: l10n.meditationProg5Duration,
          description: l10n.meditationProg5Desc,
          color: LifeTokens.warning,
          sessions: [
            l10n.meditationProg5S1,
            l10n.meditationProg5S2,
            l10n.meditationProg5S3,
            l10n.meditationProg5S4,
          ],
        ),
        _Program(
          id: 'vipassana',
          title: l10n.meditationProg6Title,
          style: l10n.meditationProg6Style,
          level: l10n.meditationLevelAdvanced,
          duration: l10n.meditationProg6Duration,
          description: l10n.meditationProg6Desc,
          color: LifeTokens.accent,
          sessions: [
            l10n.meditationProg6S1,
            l10n.meditationProg6S2,
          ],
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final programs = _programsFor(l10n);
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.lifeTopBarMeditation),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(l10n.lifeMeditationTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text(l10n.lifeMeditationSubtitle,
              style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space5),
          ...programs.map((p) => _ProgramCard(
                program: p,
                onTap: () => _openProgram(context, p),
              )),
        ],
      ),
    );
  }

  void _openProgram(BuildContext context, _Program p) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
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
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: LifeTokens.inkTertiary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: p.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.self_improvement, color: p.color, size: 32),
              ),
              const SizedBox(height: 16),
              Text(p.title,
                  style: LifeType.h1(context).copyWith(fontSize: 22)),
              const SizedBox(height: 4),
              Text(
                '${p.style}  ·  ${p.level}  ·  ${p.duration}',
                style: LifeType.caption(context),
              ),
              const SizedBox(height: 16),
              Text(p.description, style: LifeType.body(context)),
              const SizedBox(height: 20),
              Text(AppLocalizations.of(context)!.lifeMeditationSessions,
                  style: LifeType.sectionLabel(context)),
              const SizedBox(height: 8),
              for (var idx = 0; idx < p.sessions.length; idx++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.color.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${idx + 1}',
                          style: LifeType.numCaption(context).copyWith(
                            color: p.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(p.sessions[idx],
                            style: LifeType.body(context)
                                .copyWith(fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Text(AppLocalizations.of(context)!.lifeMeditationOutlineNote,
                  style: LifeType.caption(context)
                      .copyWith(color: LifeTokens.inkTertiary)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Program {
  final String id;
  final String title;
  final String style;
  final String level;
  final String duration;
  final String description;
  final Color color;
  final List<String> sessions;

  const _Program({
    required this.id,
    required this.title,
    required this.style,
    required this.level,
    required this.duration,
    required this.description,
    required this.color,
    required this.sessions,
  });
}

class _ProgramCard extends StatelessWidget {
  final _Program program;
  final VoidCallback onTap;

  const _ProgramCard({
    required this.program,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: LifeTokens.bgInset,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: program.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  Icon(Icons.self_improvement, color: program.color, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.title,
                    style: LifeType.body(context).copyWith(
                      color: LifeTokens.inkPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${program.style} · ${program.level} · ${program.duration}',
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    program.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: LifeType.caption(context).copyWith(
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: LifeTokens.inkTertiary),
          ],
        ),
      ),
    );
  }
}
