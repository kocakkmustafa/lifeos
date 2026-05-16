import 'package:flutter/material.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/insights/cross-domain` — Claude Design V2.
///
/// 1:1 port of `Cross-Domain Insights.html`. Hero with serif H1 + italic
/// AI lede, filter chip row, then 6 insight rows with vertical dual
/// domain-dots, italic Fraunces body and mono confidence right-aligned.
/// Tapping a row expands it into a bg-elevated card with detail
/// paragraph + 2 sparklines + 3 actions.
class CrossDomainInsightsScreen extends StatefulWidget {
  const CrossDomainInsightsScreen({super.key});

  @override
  State<CrossDomainInsightsScreen> createState() =>
      _CrossDomainInsightsScreenState();
}

class _CrossDomainInsightsScreenState extends State<CrossDomainInsightsScreen> {
  static const _filters = [
    'Tümü · 6',
    'Sağlık × Finans',
    'Sağlık × Eğitim',
    'Yaşam × Sağlık',
    'Güçlü > 0.7',
  ];

  static const _insights = <_Insight>[
    _Insight(
      tag: 'UYKU × HARCAMA',
      body:
          '"Uyku 6 saatin altında olduğun günlerde haftalık harcama %12 artıyor."',
      confidence: 0.74,
      left: LifeDomain.health,
      right: LifeDomain.finance,
      detail:
          '"Son 90 günde 22 gece uykun 6 saatin altındaydı. O haftaların gider ortalaman ₺6.420, normal haftaların ₺5.730. Fark çoğunlukla akşam yemeği dışarıda ve online alışveriş kalemlerinden."',
      leftLabel: 'UYKU · 14 GÜN',
      leftValue: '5h 42m',
      leftSpark: [
        16, 12, 18, 14, 22, 20, 18, 24, 20, 22, 18, 24, 22
      ],
      leftColor: LifeTokens.domainHealth,
      rightLabel: 'HAFTALIK GİDER',
      rightValue: '₺6.420',
      rightSpark: [22, 24, 18, 20, 12, 14, 18, 10, 14, 12, 16, 8, 10],
      rightColor: LifeTokens.domainFinance,
    ),
    _Insight(
      tag: 'UYKU × ODAK',
      body:
          '"7+ saat uyuduğun günlerde pomodoro tamamlanma oranın %22 daha yüksek."',
      confidence: 0.81,
      left: LifeDomain.health,
      right: LifeDomain.education,
    ),
    _Insight(
      tag: 'JOURNAL × MOOD',
      body:
          '"Şükran yazdığın günleri 2 gün izleyen mood ortalaman +1.4 daha yüksek."',
      confidence: 0.69,
      left: LifeDomain.life,
      right: LifeDomain.health,
    ),
    _Insight(
      tag: 'BÜTÇE × MOOD',
      body:
          '"Yemek-dışarıda kategorin sınırı aştığı haftalarda mood -0.8 sapıyor."',
      confidence: 0.62,
      left: LifeDomain.finance,
      right: LifeDomain.life,
    ),
    _Insight(
      tag: 'HRV × SÜRÜŞ',
      body:
          '"HRV ortalamanın altında olduğu sabahlar sürüş skorun -0.6 düşüyor."',
      confidence: 0.71,
      left: LifeDomain.health,
      right: LifeDomain.vehicle,
    ),
    _Insight(
      tag: 'ODAK × VİZYON',
      body:
          '"Vizyonunu okuduğun haftalarda derin çalışma saatin +3.2 sa artıyor."',
      confidence: 0.58,
      left: LifeDomain.education,
      right: LifeDomain.life,
    ),
  ];

  int _filter = 0;
  int? _expanded;

  /// Filter chip mantığı:
  /// 0 → Tümü, 1 → Sağlık×Finans, 2 → Sağlık×Eğitim,
  /// 3 → Yaşam×Sağlık, 4 → Güç > 0.7
  List<_Insight> get _filteredInsights {
    switch (_filter) {
      case 1:
        return _insights
            .where((i) =>
                (i.left == LifeDomain.health && i.right == LifeDomain.finance) ||
                (i.left == LifeDomain.finance && i.right == LifeDomain.health))
            .toList();
      case 2:
        return _insights
            .where((i) =>
                (i.left == LifeDomain.health && i.right == LifeDomain.education) ||
                (i.left == LifeDomain.education && i.right == LifeDomain.health))
            .toList();
      case 3:
        return _insights
            .where((i) =>
                (i.left == LifeDomain.life && i.right == LifeDomain.health) ||
                (i.left == LifeDomain.health && i.right == LifeDomain.life))
            .toList();
      case 4:
        return _insights.where((i) => i.confidence > 0.7).toList();
      case 0:
      default:
        return _insights;
    }
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Insights · Cross-domain',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'insights'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          // Hero
          Text('Bu ay çapraz örüntü.', style: LifeType.h1(context)),
          const SizedBox(height: LifeTokens.space3),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: LifeTokens.accent, width: 2),
              ),
            ),
            child: Text(
              '"6 ilişki yakaladım — 4\'ü güçlü, 2\'si zayıf işaret. Hangisine bakmak istersin?"',
              style: LifeType.aiVoice(context),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),

          // Filter chips
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => setState(() => _filter = i),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _filter == i
                        ? LifeTokens.inkPrimary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _filters[i],
                    style: LifeType.caption(context).copyWith(
                      fontSize: 12,
                      color: _filter == i
                          ? LifeTokens.bgPrimary
                          : LifeTokens.inkSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: LifeTokens.space4),
          Builder(
            builder: (ctx) {
              final list = _filteredInsights;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SON 90 GÜN · ${list.length} ÖRÜNTÜ',
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: LifeTokens.space2),
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'Bu filtre için örüntü yok',
                          style: LifeType.caption(context)
                              .copyWith(color: LifeTokens.inkTertiary),
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < list.length; i++)
                      _InsightRow(
                        insight: list[i],
                        expanded: _expanded == i,
                        isLast: i == list.length - 1,
                        onTap: () => setState(
                          () => _expanded = _expanded == i ? null : i,
                        ),
                      ),
                ],
              );
            },
          ),

          const SizedBox(height: LifeTokens.space5),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              'Örüntüler 90 günlük korelasyon. Güç > 0.7 sağlam · 0.5-0.7 olası · < 0.5 zayıf. Nedensellik ima etmez — birlikte değişen sinyallerdir.',
              style: LifeType.caption(context).copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  final _Insight insight;
  final bool expanded;
  final bool isLast;
  final VoidCallback onTap;

  const _InsightRow({
    required this.insight,
    required this.expanded,
    required this.isLast,
    required this.onTap,
  });

  Color _domainColor(LifeDomain d) => LifeTokens.domain(d);

  @override
  Widget build(BuildContext context) {
    final row = Container(
      padding: EdgeInsets.symmetric(
        vertical: 16,
        horizontal: expanded ? 12 : 0,
      ),
      margin: expanded
          ? const EdgeInsets.symmetric(vertical: 8)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: expanded ? LifeTokens.bgElevated : null,
        borderRadius:
            expanded ? BorderRadius.circular(12) : BorderRadius.zero,
        border: expanded
            ? null
            : Border(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dual domain dots + link
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: _domainColor(insight.left),
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 8,
                      color: LifeTokens.inkTertiary.withValues(alpha: 0.4),
                    ),
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: _domainColor(insight.right),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(insight.tag,
                        style: LifeType.sectionLabel(context).copyWith(
                          fontSize: 10,
                        )),
                    const SizedBox(height: 6),
                    Text(insight.body, style: LifeType.aiVoice(context)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      insight.confidence.toStringAsFixed(2),
                      style: LifeType.numInline(context).copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'GÜÇ',
                      style: LifeType.sectionLabel(context).copyWith(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (expanded && insight.detail != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 23),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    insight.detail!,
                    style: LifeType.body(context).copyWith(
                      fontFamily: 'Fraunces',
                      fontSize: 13.5,
                      height: 1.6,
                      color: LifeTokens.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _ChartCard(
                          label: insight.leftLabel ?? '',
                          value: insight.leftValue ?? '',
                          spark: insight.leftSpark ?? const [],
                          color: insight.leftColor ?? LifeTokens.domainHealth,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _ChartCard(
                          label: insight.rightLabel ?? '',
                          value: insight.rightValue ?? '',
                          spark: insight.rightSpark ?? const [],
                          color: insight.rightColor ?? LifeTokens.domainFinance,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'Detaylı veriyi gör →',
                        style: LifeType.caption(context).copyWith(
                          fontSize: 12,
                          color: LifeTokens.accent,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Bu örüntüyü hatırla →',
                        style: LifeType.caption(context).copyWith(
                          fontSize: 12,
                          color: LifeTokens.accent,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Yanlış · gizle',
                        style: LifeType.caption(context).copyWith(
                          fontSize: 12,
                          color: LifeTokens.inkTertiary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: row,
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String label;
  final String value;
  final List<double> spark;
  final Color color;

  const _ChartCard({
    required this.label,
    required this.value,
    required this.spark,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: LifeTokens.bgPrimary,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: LifeType.sectionLabel(context).copyWith(fontSize: 10)),
          const SizedBox(height: 4),
          Text(value, style: LifeType.numInline(context).copyWith(fontSize: 14)),
          const SizedBox(height: 6),
          if (spark.isNotEmpty)
            Sparkline(
              values: spark,
              color: color,
              height: 32,
              strokeWidth: 1.4,
            ),
        ],
      ),
    );
  }
}

class _Insight {
  final String tag;
  final String body;
  final double confidence;
  final LifeDomain left;
  final LifeDomain right;
  final String? detail;
  final String? leftLabel;
  final String? leftValue;
  final List<double>? leftSpark;
  final Color? leftColor;
  final String? rightLabel;
  final String? rightValue;
  final List<double>? rightSpark;
  final Color? rightColor;

  const _Insight({
    required this.tag,
    required this.body,
    required this.confidence,
    required this.left,
    required this.right,
    this.detail,
    this.leftLabel,
    this.leftValue,
    this.leftSpark,
    this.leftColor,
    this.rightLabel,
    this.rightValue,
    this.rightSpark,
    this.rightColor,
  });
}
