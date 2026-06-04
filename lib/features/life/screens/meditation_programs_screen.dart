import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Meditasyon Programları — yeni başlayandan ileri seviyeye 6 rehberli program.
/// Her program stil, hafta/seans sayısı, toplam süre belirtir ve bir oturum
/// taslağı açar.
class MeditationProgramsScreen extends StatelessWidget {
  const MeditationProgramsScreen({super.key});

  static const _programs = <_Program>[
    _Program(
      id: 'mindfulness7',
      title: '7 Günlük Mindfulness',
      style: 'Mindfulness',
      level: 'Başlangıç',
      duration: '7 gün × 10 dk',
      description: 'Nefese dönüş, vücut taraması, anı fark etme.',
      color: LifeTokens.success,
      sessions: [
        'Gün 1 — Sadece nefes (10 dk)',
        'Gün 2 — Vücut taraması (10 dk)',
        'Gün 3 — Düşüncelere bakma (12 dk)',
        'Gün 4 — Sesli farkındalık (10 dk)',
        'Gün 5 — Yürüyüş meditasyonu (15 dk)',
        'Gün 6 — Açık farkındalık (15 dk)',
        'Gün 7 — Şükran + niyet (12 dk)',
      ],
    ),
    _Program(
      id: 'metta',
      title: 'Metta (Sevgi-Şefkat)',
      style: 'Loving-Kindness',
      level: 'Başlangıç',
      duration: '14 gün × 12 dk',
      description:
          'Önce kendine, sonra yakınlarına, sonra herkese şefkat gönderme.',
      color: LifeTokens.domainLife,
      sessions: [
        'Hafta 1 — Kendine sevgi',
        'Hafta 2 — Sevdiklerine, tanımadıklarına, herkese',
      ],
    ),
    _Program(
      id: 'breathwork',
      title: 'Nefes Çalışması Programı',
      style: 'Pranayama',
      level: 'Orta',
      duration: '21 gün × 15 dk',
      description: '4-7-8, kutu nefes, alternatif burun deliği teknikleri.',
      color: LifeTokens.domainEducation,
      sessions: [
        'Hafta 1 — 4-7-8 nefes',
        'Hafta 2 — Kutu nefes (4-4-4-4)',
        'Hafta 3 — Nadi Shodhana (alternatif burun)',
      ],
    ),
    _Program(
      id: 'sleep',
      title: 'Uyku Meditasyonu',
      style: 'Yoga Nidra',
      level: 'Başlangıç',
      duration: 'Esnek × 20 dk',
      description: 'Yatakta yapılan tam vücut gevşeme + bilinç kaybetme.',
      color: LifeTokens.domainVehicle,
      sessions: [
        'Vücut taraması (20 dk)',
        'Yoga Nidra rotation (20 dk)',
        'Sayma + nefes (15 dk)',
      ],
    ),
    _Program(
      id: 'focus',
      title: 'Odak Geliştirme',
      style: 'Concentration',
      level: 'Orta',
      duration: '30 gün × 12 dk',
      description: 'Tek noktaya yöneliş, dikkatin sürekliliği.',
      color: LifeTokens.warning,
      sessions: [
        'Hafta 1 — Mum aleve bakma',
        'Hafta 2 — Mantra tekrarı',
        'Hafta 3 — Sayma (1-10)',
        'Hafta 4 — Açık dikkat',
      ],
    ),
    _Program(
      id: 'vipassana',
      title: 'Vipassana (Insight)',
      style: 'Insight',
      level: 'İleri',
      duration: '60 gün × 30 dk',
      description: 'Düşünce ve duyguların geçici doğasını gözlemleme.',
      color: LifeTokens.accent,
      sessions: [
        'Ay 1 — Anapana (nefes farkındalığı)',
        'Ay 2 — Vipassana (vücut sansasyonu)',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.lifeTopBarMeditation),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(AppLocalizations.of(context)!.lifeMeditationTitle,
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text(AppLocalizations.of(context)!.lifeMeditationSubtitle,
              style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space5),
          ..._programs.map((p) => _ProgramCard(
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
        builder: (ctx, scroll) => SingleChildScrollView(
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
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!
                            .lifeMeditationProgramStarted(p.title)),
                        backgroundColor: LifeTokens.success,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow, size: 18),
                  label: Text(AppLocalizations.of(context)!.lifeMeditationStart),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LifeTokens.accent,
                    foregroundColor: LifeTokens.bgPrimary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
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
