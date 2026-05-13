import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/home` — five life-domain rows.
///
/// Rewritten 1:1 against `Main Flow.html` → screen-home (Claude Design V2).
/// Each row is a thin notebook entry: small domain dot + label, an italic
/// AI one-liner, mono metrics, and a hairline-thin sparkline. No cards, no
/// shadows, no glass.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: '5 alan · 29 Nis',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          _DomainRow(
            domain: LifeDomain.health,
            label: 'Sağlık',
            aiLine: '"Bugün iyi durumdasın."',
            metrics: const ['Readiness 78', 'Streak 12 gün'],
            spark: const [18, 16, 20, 12, 14, 9, 15, 10, 7, 11, 5, 8, 4],
            pending: true,
            route: '/health',
          ),
          _DomainRow(
            domain: LifeDomain.finance,
            label: 'Finans',
            aiLine: '"Bu ay +%2.3"',
            metrics: const ['Net değer ₺248.120', 'Bütçe %68'],
            spark: const [22, 20, 21, 16, 17, 14, 15, 11, 9, 12, 8, 7, 5],
            pending: true,
            route: '/finance',
          ),
          _DomainRow(
            domain: LifeDomain.education,
            label: 'Eğitim',
            aiLine: '"12 saat çalışma · 4 kurs aktif"',
            metrics: const ['Bu hafta 12s 20d', 'hedef 15s'],
            metricColors: const [null, LifeTokens.inkTertiary],
            spark: const [15, 18, 12, 20, 16, 8, 12, 18, 10, 14, 16, 9, 12],
            route: '/education',
          ),
          _DomainRow(
            domain: LifeDomain.life,
            label: 'Yaşam',
            aiLine: '"Hizalama 8.2/10 · 3 hedef aktif"',
            metrics: const ['Son 7 gün 7.9 ort.'],
            spark: const [14, 12, 15, 11, 13, 10, 9, 12, 8, 11, 9, 7, 8],
            route: '/life-dashboard',
          ),
          _DomainRow(
            domain: LifeDomain.vehicle,
            label: 'Araç · Honda Civic',
            aiLine: '"92.400 km · servis 3 hafta sonra"',
            metrics: const ['Bu ay 1.240 km', '5.6 lt/100km'],
            spark: const [12, 18, 14, 20, 16, 18, 11, 15, 17, 13, 18, 14, 16],
            pending: true,
            isLast: true,
            route: '/vehicle',
          ),
        ],
      ),
    );
  }
}

class _DomainRow extends StatelessWidget {
  final LifeDomain domain;
  final String label;
  final String aiLine;
  final List<String> metrics;
  final List<Color?>? metricColors;
  final List<double> spark;
  final bool pending;
  final bool isLast;
  final String route;

  const _DomainRow({
    required this.domain,
    required this.label,
    required this.aiLine,
    required this.metrics,
    required this.spark,
    required this.route,
    this.metricColors,
    this.pending = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          border: Border(
            top: const BorderSide(color: LifeTokens.line),
            bottom: isLast
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                DomainDot(domain: domain, size: 7),
                const SizedBox(width: 8),
                Text(
                  label.toUpperCase(),
                  style: LifeType.sectionLabel(context),
                ),
                const Spacer(),
                if (pending)
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: LifeTokens.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              aiLine,
              style: LifeType.aiVoice(context).copyWith(fontSize: 16),
            ),
            const SizedBox(height: 8),
            _MetricsLine(metrics: metrics, colors: metricColors),
            const SizedBox(height: 12),
            Sparkline(values: spark, color: LifeTokens.inkSecondary, height: 30),
          ],
        ),
      ),
    );
  }
}

class _MetricsLine extends StatelessWidget {
  final List<String> metrics;
  final List<Color?>? colors;
  const _MetricsLine({required this.metrics, this.colors});

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    for (var i = 0; i < metrics.length; i++) {
      spans.add(TextSpan(
        text: metrics[i],
        style: LifeType.numInline(context).copyWith(
          fontSize: 13,
          color: colors != null && i < colors!.length && colors![i] != null
              ? colors![i]
              : LifeTokens.inkPrimary,
        ),
      ));
      if (i < metrics.length - 1) {
        spans.add(TextSpan(
          text: '  ·  ',
          style: LifeType.caption(context).copyWith(
            color: LifeTokens.inkTertiary,
            fontSize: 13,
          ),
        ));
      }
    }
    return Text.rich(TextSpan(children: spans));
  }
}
