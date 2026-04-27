import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';

/// Meditation Programs — 6 guided programs from beginner to advanced.
/// Each program lists style, sessions/week, total duration, and tap to
/// open a session player (currently shows a session blueprint).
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
      color: Color(0xFF95E1D3),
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
      description: 'Önce kendine, sonra yakınlarına, sonra herkese şefkat gönderme.',
      color: Color(0xFFFF8FAB),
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
      color: Color(0xFF4ECDC4),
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
      color: Color(0xFF8800DE),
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
      color: Color(0xFFFFD93D),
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
      color: Color(0xFFC3F400),
      sessions: [
        'Ay 1 — Anapana (nefes farkındalığı)',
        'Ay 2 — Vipassana (vücut sansasyonu)',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? GlassTheme.bgPrimary : GlassTheme.lightBg;
    final fg = isDark ? Colors.white : GlassTheme.lightOnSurface;
    final muted = isDark ? Colors.white60 : GlassTheme.lightOnSurfaceVariant;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: fg),
          tooltip: 'Geri',
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Meditasyon Programları',
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: _programs.length,
        itemBuilder: (context, i) {
          final p = _programs[i];
          return _ProgramCard(
            program: p,
            isDark: isDark,
            fg: fg,
            muted: muted,
            onTap: () => _openProgram(context, p, isDark, fg, muted),
          );
        },
      ),
    );
  }

  void _openProgram(
    BuildContext context,
    _Program p,
    bool isDark,
    Color fg,
    Color muted,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: isDark ? GlassTheme.bgSecondary : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                    color: muted.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: p.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(Icons.self_improvement,
                    color: p.color, size: 36),
              ),
              const SizedBox(height: 16),
              Text(
                p.title,
                style: TextStyle(
                  color: fg,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${p.style}  ·  ${p.level}  ·  ${p.duration}',
                style: TextStyle(color: muted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Text(
                p.description,
                style: TextStyle(color: fg, fontSize: 15, height: 1.4),
              ),
              const SizedBox(height: 20),
              Text(
                'OTURUMLAR',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w700,
                ),
              ),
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
                          style: TextStyle(
                            color: p.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.sessions[idx],
                          style: TextStyle(color: fg, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${p.title} programı başlatıldı'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('PROGRAMI BAŞLAT'),
                  style: FilledButton.styleFrom(
                    backgroundColor: p.color,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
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
  final bool isDark;
  final Color fg;
  final Color muted;
  final VoidCallback onTap;

  const _ProgramCard({
    required this.program,
    required this.isDark,
    required this.fg,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.white.withValues(alpha: 0.04)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : GlassTheme.lightOutlineVariant,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: program.color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.self_improvement,
                  color: program.color, size: 28),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    program.title,
                    style: TextStyle(
                      color: fg,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${program.style} · ${program.level} · ${program.duration}',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    program.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: muted, fontSize: 12, height: 1.3),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: muted),
          ],
        ),
      ),
    );
  }
}
