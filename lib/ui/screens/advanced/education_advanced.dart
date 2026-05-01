import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

class _LibraryLink extends StatelessWidget {
  final String title;
  final String body;
  final String route;
  const _LibraryLink({
    required this.title,
    required this.body,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s5),
      child: InkWell(
        onTap: () => context.go(route),
        borderRadius: AppRadius.brMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.s4),
          decoration: BoxDecoration(
            color: t.bgElevated,
            borderRadius: AppRadius.brMd,
            border: Border.all(color: t.line),
          ),
          child: Row(
            children: [
              Icon(Icons.menu_book_outlined, color: t.accent, size: 22),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.titleSmall),
                    Text(body,
                        style: TextStyle(
                            fontSize: 12,
                            color: t.inkTertiary,
                            height: 1.4)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 12, color: t.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── /education/flashcards — FSRS spaced repetition ─────────────────────────
class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  bool _showAnswer = false;
  final int _currentCard = 0;

  static const _cards = [
    ('Raft consensus protocol nedir?',
        'Distributed consensus için strong leader election + log replication algoritması. Paxos\'tan daha anlaşılır.'),
    ('FSRS algoritmasının amacı?',
        'Hafızadaki retrievability\'yi tahmin etmek için stability + difficulty + elapsedDays kullanır.'),
    ('CAP theorem üç köşesi?',
        'Consistency · Availability · Partition tolerance. Bir partition\'da en fazla 2 sağlanabilir.'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final card = _cards[_currentCard];
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Tekrar', breadcrumb: 'Eğitim'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${_currentCard + 1} / ${_cards.length}',
                        style:
                            AppTypography.label(color: t.inkTertiary)),
                    Text('System Design destesi',
                        style:
                            AppTypography.label(color: t.inkTertiary)),
                  ],
                ),
                const SizedBox(height: AppSpace.s4),
                // Question card
                Container(
                  padding: const EdgeInsets.all(AppSpace.s5),
                  decoration: BoxDecoration(
                    color: t.bgElevated,
                    borderRadius: AppRadius.brLg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SORU',
                          style:
                              AppTypography.label(color: t.inkTertiary)),
                      const SizedBox(height: AppSpace.s2),
                      Text(card.$1,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontSize: 22)),
                      if (_showAnswer) ...[
                        const SizedBox(height: AppSpace.s5),
                        const Divider(),
                        const SizedBox(height: AppSpace.s3),
                        Text('CEVAP',
                            style:
                                AppTypography.label(color: t.inkTertiary)),
                        const SizedBox(height: AppSpace.s2),
                        Text(card.$2,
                            style: TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: t.inkPrimary)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
                if (!_showAnswer)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => setState(() => _showAnswer = true),
                      child: const Text('Cevabı göster'),
                    ),
                  )
                else ...[
                  const SectionHeader('Ne kadar iyi hatırladın?'),
                  Row(
                    children: [
                      _GradeButton(label: 'Tekrar', color: t.danger, score: 1),
                      _GradeButton(label: 'Zor', color: t.warning, score: 2),
                      _GradeButton(label: 'İyi', color: t.success, score: 3),
                      _GradeButton(label: 'Kolay', color: t.accent, score: 4),
                    ].expand((b) => [b, const SizedBox(width: 6)]).toList()
                      ..removeLast(),
                  ),
                ],
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Desteler'),
                const MetricRow(
                    label: 'System Design',
                    value: '142 kart',
                    sub: '8 due bugün'),
                const MetricRow(
                    label: 'İngilizce',
                    value: '380 kart',
                    sub: '12 due bugün'),
                const MetricRow(
                    label: 'Rust',
                    value: '94 kart',
                    sub: '4 due bugün'),
                const MetricRow(
                    label: 'Algoritma',
                    value: '64 kart',
                    sub: '2 due bugün'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GradeButton extends StatelessWidget {
  final String label;
  final Color color;
  final int score;
  const _GradeButton({
    required this.label,
    required this.color,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
        ),
        child: Text(label),
      ),
    );
  }
}

// ─── /education/gamification — XP / level / badge ───────────────────────────
class GamificationScreen extends StatelessWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'İlerleme', breadcrumb: 'Eğitim'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Center(
                  child: Column(
                    children: [
                      Text('Level 14',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge!
                              .copyWith(fontSize: 64)),
                      Text('Disiplinli',
                          style:
                              AppTypography.label(color: t.inkTertiary)),
                      const SizedBox(height: AppSpace.s4),
                      const ProgressLine(
                          label: '4.820 / 6.000 XP', value: 0.80),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Bu hafta XP kazanımı'),
                const MetricRow(label: 'Antrenman', value: '+580 XP'),
                const MetricRow(label: 'Pomodoro', value: '+320 XP'),
                const MetricRow(label: 'Kitap', value: '+240 XP'),
                const MetricRow(label: 'Habit', value: '+180 XP'),
                const MetricRow(label: 'Z-Raporu', value: '+100 XP'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Açılan rozetler · 8/15'),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: [
                    _Badge(emoji: '🌱', label: 'İlk adım', earned: true),
                    _Badge(emoji: '🔥', label: '7 gün streak', earned: true),
                    _Badge(emoji: '📚', label: '10 kitap', earned: true),
                    _Badge(emoji: '💪', label: '50 antrenman', earned: true),
                    _Badge(emoji: '🎯', label: 'Hedef tamam', earned: true),
                    _Badge(emoji: '🌙', label: '30 gün uyku', earned: true),
                    _Badge(emoji: '💰', label: 'Bütçe ustası', earned: true),
                    _Badge(emoji: '🧘', label: 'Mindful 30', earned: true),
                    _Badge(emoji: '🏆', label: '100 antrenman', earned: false),
                    _Badge(emoji: '🌟', label: 'Level 20', earned: false),
                    _Badge(emoji: '📖', label: '50 kitap', earned: false),
                    _Badge(emoji: '🎓', label: 'Kurs ustası', earned: false),
                    _Badge(emoji: '⚡', label: 'Flow master', earned: false),
                    _Badge(emoji: '🏅', label: 'Yıllık kahraman', earned: false),
                    _Badge(emoji: '✨', label: 'Mükemmel ay', earned: false),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String emoji;
  final String label;
  final bool earned;
  const _Badge({
    required this.emoji,
    required this.label,
    required this.earned,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      width: 96,
      padding: const EdgeInsets.all(AppSpace.s3),
      decoration: BoxDecoration(
        color: earned ? t.accentSoft : t.bgInset,
        borderRadius: AppRadius.brMd,
        border:
            Border.all(color: earned ? t.accent : t.line, width: 1),
      ),
      child: Column(
        children: [
          Opacity(
              opacity: earned ? 1 : 0.3,
              child: Text(emoji, style: const TextStyle(fontSize: 24))),
          const SizedBox(height: 4),
          Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: earned ? FontWeight.w600 : FontWeight.w400,
                  color: earned ? t.accent : t.inkTertiary)),
        ],
      ),
    );
  }
}

// ─── /education/growth — Growth feed + ROI ──────────────────────────────────
class GrowthFeedScreen extends StatelessWidget {
  const GrowthFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Büyüme akışı', breadcrumb: 'Eğitim'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: const [
                AiLineCard(
                  message:
                      '"Bu ay öğrenmenin ROI\'si yüksek: ₺2.840 değerinde içerik (kurs + kitap + podcast) → 142 saat sonra çıktı 12 sayfa not."',
                ),
                SizedBox(height: AppSpace.s5),
                SectionHeader('Bu ay büyüdüğün şeyler'),
                MetricRow(label: 'Distributed Systems', value: '+34 saat'),
                MetricRow(label: 'Sistem tasarımı', value: '+22 saat'),
                MetricRow(label: 'İngilizce dinleme', value: '+18 saat'),
                MetricRow(label: 'Rust', value: '+14 saat'),
                MetricRow(label: 'Kişisel finans', value: '+8 saat'),
                SizedBox(height: AppSpace.s5),
                SectionHeader('ROI hesabı'),
                MetricRow(
                    label: 'Yatırım (içerik)',
                    value: '₺2.840',
                    sub: 'kurs + kitap + abonelik'),
                MetricRow(
                    label: 'Süre',
                    value: '142 saat',
                    sub: '~₺20/saat fırsat maliyeti'),
                MetricRow(
                    label: 'Toplam',
                    value: '₺5.680',
                    sub: 'gerçek + fırsat'),
                MetricRow(
                    label: 'Çıktı',
                    value: '12 sayfa not',
                    sub: '+3 PR + 1 sunum'),
                MetricRow(
                    label: 'ROI tahmini',
                    value: '+%140',
                    sub: '12-ay görüş ile'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /education/routines — Routine templates ────────────────────────────────
class RoutineTemplatesScreen extends StatelessWidget {
  const RoutineTemplatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Rutin şablonları', breadcrumb: 'Eğitim'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"3 aktif rutinin var. Sabah rutininin tamamlanma oranı %92 — alışkanlık oturmuş."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Aktif rutinler'),
                _RoutineCard(
                    name: 'Sabah rutini',
                    steps: 5,
                    duration: '35 dk',
                    completion: 0.92),
                _RoutineCard(
                    name: 'Antrenman öncesi',
                    steps: 3,
                    duration: '10 dk',
                    completion: 0.78),
                _RoutineCard(
                    name: 'Yatmadan önce',
                    steps: 4,
                    duration: '20 dk',
                    completion: 0.65),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Şablonlar'),
                _RoutineCard(
                    name: 'Pomodoro odak rutini',
                    steps: 4,
                    duration: '30 dk',
                    completion: 0,
                    isTemplate: true),
                _RoutineCard(
                    name: 'Yoga başlangıç',
                    steps: 6,
                    duration: '15 dk',
                    completion: 0,
                    isTemplate: true),
                const _LibraryLink(
                  title: 'Meditasyon programları',
                  body:
                      'MBSR, Box Breathing, NSDR, 4-7-8, Loving-Kindness — kanıt-tabanlı',
                  route: '/health/meditation',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutineCard extends StatelessWidget {
  final String name;
  final int steps;
  final String duration;
  final double completion;
  final bool isTemplate;
  const _RoutineCard({
    required this.name,
    required this.steps,
    required this.duration,
    required this.completion,
    this.isTemplate = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(name,
                    style: Theme.of(context).textTheme.titleSmall),
              ),
              if (isTemplate)
                Text('+ Ekle',
                    style: AppTypography.label(color: t.accent)),
            ],
          ),
          const SizedBox(height: 2),
          Text('$steps adım · $duration',
              style:
                  AppTypography.mono(size: 11, color: t.inkTertiary)),
          if (!isTemplate) ...[
            const SizedBox(height: AppSpace.s2),
            ProgressLine(
                value: completion,
                label: 'Bu hafta tamamlama'),
          ],
        ],
      ),
    );
  }
}
