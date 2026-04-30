import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

// ─── /life/quarterly — 12-week planner ──────────────────────────────────────
class QuarterlyPlannerScreen extends StatelessWidget {
  const QuarterlyPlannerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: '12-hafta plan', breadcrumb: 'Yaşam'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"Q2 2026 · 8/12 hafta geride. Hedef tempon yıllık planın %32\'sini tutuyor — hız iyi."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Q2 2026 hedefler'),
                _QuarterGoal(
                    title: 'İlk yarı maraton tamamla',
                    domain: 'health',
                    progress: 0.62,
                    weeks: '8/12'),
                _QuarterGoal(
                    title: '6 aylık acil fonu tamamla',
                    domain: 'finance',
                    progress: 0.74,
                    weeks: '8/12'),
                _QuarterGoal(
                    title: 'DDIA kitabını bitir',
                    domain: 'education',
                    progress: 0.69,
                    weeks: '8/12'),
                _QuarterGoal(
                    title: 'Apartman değiştir + yerleş',
                    domain: 'life',
                    progress: 0.30,
                    weeks: '8/12'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Haftalık takvim'),
                _WeekTimeline(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuarterGoal extends StatelessWidget {
  final String title;
  final String domain;
  final double progress;
  final String weeks;
  const _QuarterGoal({
    required this.title,
    required this.domain,
    required this.progress,
    required this.weeks,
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
              DomainDot(domain),
              const SizedBox(width: AppSpace.s2),
              Expanded(
                child: Text(title,
                    style: Theme.of(context).textTheme.titleSmall),
              ),
              Text(weeks,
                  style:
                      AppTypography.mono(size: 11, color: t.inkTertiary)),
            ],
          ),
          const SizedBox(height: AppSpace.s2),
          ProgressLine(
              value: progress, color: t.domainColor(domain)),
        ],
      ),
    );
  }
}

class _WeekTimeline extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      child: Row(
        children: List.generate(12, (i) {
          final completed = i < 8;
          final current = i == 8;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Container(
                height: 32,
                decoration: BoxDecoration(
                  color: completed
                      ? t.accent
                      : current
                          ? t.accentSoft
                          : t.bgInset,
                  borderRadius: AppRadius.brSm,
                  border: current ? Border.all(color: t.accent, width: 1.5) : null,
                ),
                alignment: Alignment.center,
                child: Text('${i + 1}',
                    style: AppTypography.mono(
                        size: 11,
                        color: completed
                            ? t.bgPrimary
                            : current
                                ? t.accent
                                : t.inkTertiary)),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── /life/radar — Radar / Hexagon balance chart ────────────────────────────
class LifeRadarScreen extends StatelessWidget {
  const LifeRadarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final values = [0.82, 0.78, 0.65, 0.74, 0.58, 0.71];
    final labels = [
      'Sağlık',
      'Finans',
      'Eğitim',
      'İlişki',
      'Vizyon',
      'Hobiler'
    ];
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Yaşam dengesi', breadcrumb: 'Yaşam'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"Vizyon ve eğitim hafifçe geride. Sağlık ve finans tarafında dengeli."',
                ),
                const SizedBox(height: AppSpace.s5),
                Center(
                  child: SizedBox(
                    width: 280,
                    height: 280,
                    child: CustomPaint(
                      painter: _RadarPainter(
                        values: values,
                        labels: labels,
                        line: t.line,
                        accent: t.accent,
                        ink: t.inkPrimary,
                        inkTertiary: t.inkTertiary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Boyut skorları'),
                ...List.generate(labels.length, (i) {
                  return MetricRow(
                      label: labels[i],
                      value: '${(values[i] * 10).toStringAsFixed(1)} / 10');
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color line;
  final Color accent;
  final Color ink;
  final Color inkTertiary;

  _RadarPainter({
    required this.values,
    required this.labels,
    required this.line,
    required this.accent,
    required this.ink,
    required this.inkTertiary,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 30;
    final n = values.length;

    // Grid rings
    for (var r = 1; r <= 4; r++) {
      final rPath = Path();
      for (var i = 0; i < n; i++) {
        final angle = -math.pi / 2 + (2 * math.pi * i / n);
        final dx = center.dx + radius * (r / 4) * math.cos(angle);
        final dy = center.dy + radius * (r / 4) * math.sin(angle);
        if (i == 0) {
          rPath.moveTo(dx, dy);
        } else {
          rPath.lineTo(dx, dy);
        }
      }
      rPath.close();
      canvas.drawPath(
          rPath,
          Paint()
            ..color = line
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1);
    }

    // Spokes
    for (var i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final dx = center.dx + radius * math.cos(angle);
      final dy = center.dy + radius * math.sin(angle);
      canvas.drawLine(
          center,
          Offset(dx, dy),
          Paint()
            ..color = line
            ..strokeWidth = 1);
    }

    // Filled value polygon
    final valuePath = Path();
    for (var i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final v = values[i].clamp(0.0, 1.0);
      final dx = center.dx + radius * v * math.cos(angle);
      final dy = center.dy + radius * v * math.sin(angle);
      if (i == 0) {
        valuePath.moveTo(dx, dy);
      } else {
        valuePath.lineTo(dx, dy);
      }
    }
    valuePath.close();
    canvas.drawPath(
        valuePath,
        Paint()
          ..color = accent.withValues(alpha: 0.18)
          ..style = PaintingStyle.fill);
    canvas.drawPath(
        valuePath,
        Paint()
          ..color = accent
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke);

    // Labels
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (var i = 0; i < n; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / n);
      final dx = center.dx + (radius + 18) * math.cos(angle);
      final dy = center.dy + (radius + 18) * math.sin(angle);
      tp.text = TextSpan(
          text: labels[i],
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: ink));
      tp.layout();
      tp.paint(
          canvas, Offset(dx - tp.width / 2, dy - tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) =>
      old.values != values;
}

// ─── /life/freedom — Freedom Simulator ──────────────────────────────────────
class FreedomSimulatorScreen extends StatefulWidget {
  const FreedomSimulatorScreen({super.key});

  @override
  State<FreedomSimulatorScreen> createState() =>
      _FreedomSimulatorScreenState();
}

class _FreedomSimulatorScreenState extends State<FreedomSimulatorScreen> {
  double _autonomy = 7;
  double _location = 6;
  double _time = 5;
  double _purpose = 8;

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final score = ((_autonomy + _location + _time + _purpose) / 4) * 10;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Özgürlük simülatörü', breadcrumb: 'Yaşam'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Center(
                  child: Text(score.toStringAsFixed(0),
                      style: Theme.of(context)
                          .textTheme
                          .displayLarge!
                          .copyWith(fontSize: 96)),
                ),
                Center(
                  child: Text('toplam özgürlük skoru',
                      style: AppTypography.label(color: t.inkTertiary)),
                ),
                const SizedBox(height: AppSpace.s5),
                AiLineCard(
                  message: score >= 70
                      ? '"Özgürlük dengen iyi. Vizyona daha çok zaman ayırabilirsin."'
                      : '"Lokasyon ve zaman özgürlüğün düşük. Uzaktan çalışma fırsatları araştırılabilir."',
                ),
                const SizedBox(height: AppSpace.s5),
                _SimSlider(
                    label: 'Özerklik (kararlarını sen veriyor musun?)',
                    value: _autonomy,
                    onChanged: (v) => setState(() => _autonomy = v)),
                _SimSlider(
                    label: 'Lokasyon (istediğin yerde olabiliyor musun?)',
                    value: _location,
                    onChanged: (v) => setState(() => _location = v)),
                _SimSlider(
                    label: 'Zaman (zamanın senin mi?)',
                    value: _time,
                    onChanged: (v) => setState(() => _time = v)),
                _SimSlider(
                    label: 'Amaç (anlam buluyor musun?)',
                    value: _purpose,
                    onChanged: (v) => setState(() => _purpose = v)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SimSlider extends StatelessWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  const _SimSlider({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                  child: Text(label,
                      style: TextStyle(fontSize: 13, color: t.inkPrimary))),
              Text(value.round().toString(),
                  style: AppTypography.mono(
                      size: 14,
                      weight: FontWeight.w500,
                      color: t.accent)),
            ],
          ),
          Slider(
            value: value,
            min: 1,
            max: 10,
            divisions: 9,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
