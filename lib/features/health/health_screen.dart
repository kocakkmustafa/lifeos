import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/health` — Claude Design V2.
///
/// Hero: readiness ring (terracotta) + 3 mini metric rows.
/// AI line · pill nav (Bugün · Antrenman · Beslenme · Uyku · Stres · İlaç ·
/// Ölçüm · Kan tahlili) · saatlik plan timeline · "+ Log ekle" chip.
class HealthScreen extends ConsumerStatefulWidget {
  const HealthScreen({super.key});

  @override
  ConsumerState<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends ConsumerState<HealthScreen> {
  int _pill = 0;
  static const _pills = [
    'Bugün',
    'Antrenman',
    'Beslenme',
    'Uyku',
    'Stres',
    'İlaç',
    'Ölçüm',
    'Kan tahlili',
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Alanlar · Sağlık',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'KOÇ',
            body: '"Bugün iyi durumdasın. HRV 58 ms, dünden +6."',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pills,
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              // Wire pill nav to deep routes (Biology sub-screens).
              switch (i) {
                case 1:
                  context.push('/health/workout');
                case 2:
                  context.push('/health/nutrition');
                case 3:
                  context.push('/today/health/sleep');
                case 4:
                  context.push('/today/health/stress');
                case 5:
                  context.push('/health/medications');
                case 6:
                  context.push('/health/body-measurements');
                case 7:
                  context.push('/health/bloodwork');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._timeline(),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: '+ Etkinlik / log ekle',
              accent: true,
              leading: Icons.add,
              onTap: () => context.push('/quick-add'),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text('ŞABLON KÜTÜPHANESİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _hubRow(context, 'Antrenman programları (hazır)',
              'PPL, 5×5, Couch to 5K · 60+ egzersiz',
              '/templates/library/workout'),
          _hubRow(context, 'Beslenme planları (hazır)',
              'Akdeniz, Keto, IF, Cut/Bulk', '/templates/library/nutrition'),
          _hubRow(context, 'Supplement stack\'leri',
              'Sabah, akşam, pre-workout', '/templates/library/supplement'),
          _hubRow(context, 'Tüm sağlık şablonları',
              'Detaylı kütüphane', '/templates/library'),
          const SizedBox(height: LifeTokens.space5),
          Text('YÖNETİM MERKEZİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _hubRow(context, 'Antrenman programları',
              'Plan, set, ilerleme', '/health/training/manage'),
          _hubRow(context, 'Beslenme planları',
              'Makro hedefleri, öğün şablonları', '/health/nutrition/manage'),
          _hubRow(context, 'İlaç & supplement',
              'Aktif rejim ve etkileşimler', '/health/meds/manage'),
          _hubRow(context, 'Rutinler',
              'Sabah / akşam protokolleri', '/health/routines/manage'),
          _hubRow(context, 'Sağlık zaman çizelgesi',
              'Olaylar, milestone, geçmiş', '/health/timeline'),
          _hubRow(context, 'Toparlanma analizi',
              'HRV, uyku, stres yükü', '/health/recovery'),
          _hubRow(context, 'Stres analitiği',
              'NASA-TLX, frekans, kümeler', '/health/stress-analytics'),
          _hubRow(context, 'PSS-10 ölçeği',
              '10 soru · algılanan stres', '/health/pss10'),
          _hubRow(context, 'Sağlık entegrasyonları',
              'Apple Health / Watch / Fit', '/health/connect',
              isLast: true),
        ],
      ),
    );
  }

  Widget _hubRow(BuildContext context, String title, String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: LifeType.caption(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: LifeTokens.inkTertiary, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _hero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 124,
          height: 124,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(124, 124),
                painter: _RingPainter(
                  progress: 0.78,
                  trackColor: LifeTokens.bgInset,
                  fillColor: LifeTokens.accent,
                  strokeWidth: 6,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('78', style: LifeType.numLarge(context).copyWith(fontSize: 32)),
                  const SizedBox(height: 4),
                  Text('READINESS', style: LifeType.sectionLabel(context)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 24),
        const Expanded(
          child: Column(
            children: [
              MetricRow(
                label: 'Uyku',
                value: '7s 12d',
                sub: 'verim 88%',
                showTopBorder: false,
              ),
              MetricRow(
                label: 'Hareket',
                value: '7.240',
                sub: '/ 10.000',
              ),
              MetricRow(
                label: 'Beslenme',
                value: '1.220',
                sub: '/ 2.100 kcal',
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _timeline() {
    return const [
      TimelineRow(
        time: '06:30',
        title: 'Uyku bitti',
        detail: 'Verim %88 · derin 1s 42d · REM 1s 10d',
        trailing: '7s 12d',
      ),
      TimelineRow(
        time: '07:15',
        title: 'Sabah supplement\'ları',
        detail: 'D3, magnezyum, omega-3',
        trailing: 'tamam',
        done: true,
      ),
      TimelineRow(
        time: '08:00',
        title: 'Kahvaltı',
        detail: 'Yulaf, yumurta, meyve',
        trailing: '+680 kcal',
      ),
      TimelineRow(
        time: '12:30',
        title: 'Öğle yemeği',
        detail: 'Tavuk, bulgur, salata',
        trailing: '+540 kcal',
      ),
      TimelineRow(
        time: '14:00',
        title: 'Yürüyüş',
        detail: '2.1 km · 1.840 adım',
        trailing: '30 dk',
      ),
      TimelineRow(
        time: '17:00',
        title: 'Antrenman — planlanmış',
        detail: 'Upper body · 45 dk',
        trailing: '17:00',
        dim: true,
      ),
      TimelineRow(
        time: '22:00',
        title: 'Akşam ilaç — planlanmış',
        trailing: '—',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  final double strokeWidth;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.fillColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final fillPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = fillColor;
    const startAngle = -1.5707963267948966; // -π/2
    final sweep = 6.283185307179586 * progress.clamp(0.0, 1.0);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweep.toDouble(),
      false,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.trackColor != trackColor ||
      old.fillColor != fillColor ||
      old.strokeWidth != strokeWidth;
}
