import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';

/// Cross-domain insights screen showing AI-generated correlations
/// across Health, Finance, Education, and Life modules.
class CrossDomainInsightsScreen extends StatelessWidget {
  const CrossDomainInsightsScreen({super.key});

  static final _insights = <_Insight>[
    const _Insight(
      title: 'Uyku & Stres & Harcama',
      description:
          'Uyku < 6 saat olan gunlerde stres %40 artis, harcama %25 fazla.',
      strength: 0.82,
      domains: ['health', 'finance'],
      period: 'Son 30 gun',
      trend: _Trend.negative,
    ),
    const _Insight(
      title: 'Egzersiz & Odaklanma',
      description: 'Egzersiz gunlerinde odaklanma suresi %30 daha uzun.',
      strength: 0.74,
      domains: ['health', 'education'],
      period: 'Son 30 gun',
      trend: _Trend.positive,
    ),
    const _Insight(
      title: 'Meditasyon & Uyku Kalitesi',
      description:
          'Meditasyon yapilan gunlerde uyku kalitesi %20 iyilesme.',
      strength: 0.68,
      domains: ['health', 'life'],
      period: 'Son 14 gun',
      trend: _Trend.positive,
    ),
    const _Insight(
      title: 'Sosyal Etkinlik & Motivasyon',
      description:
          'Sosyal etkinlik sonrasi 2 gun icerisinde gorev tamamlama %35 artis.',
      strength: 0.61,
      domains: ['life', 'education'],
      period: 'Son 30 gun',
      trend: _Trend.positive,
    ),
    const _Insight(
      title: 'Kahve & Uyku Gecikmesi',
      description:
          'Saat 15:00 sonrasi kafein tuketimi uykuya dalma suresini 23 dk uzatiyor.',
      strength: 0.77,
      domains: ['health'],
      period: 'Son 60 gun',
      trend: _Trend.negative,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: GlassTheme.backgroundGradient,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text('Capraz Alan Analizleri',
              style: GlassTheme.headingMedium),
        ),
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          children: [
            // -- Header explanation section --
            _buildHeaderSection(),
            const SizedBox(height: 16),

            // -- AI micro tip --
            const AiMicroTip(
              message:
                  'Verilerini ne kadar cok girersen, korelasyonlar o kadar guclu olur!',
              module: 'education',
            ),
            const SizedBox(height: 20),

            // -- Summary stats row --
            _buildStatsRow(),
            const SizedBox(height: 20),

            // -- Insight cards --
            ..._insights.asMap().entries.map(
                  (e) => _buildInsightCard(e.value, e.key),
                ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            GlassTheme.primary.withValues(alpha: 0.08),
            GlassTheme.info.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: GlassTheme.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient:
                      LinearGradient(colors: GlassTheme.primaryGradient),
                ),
                child: const Icon(Icons.hub_rounded,
                    size: 16, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Yapay Zeka Destekli Capraz Analiz',
                  style: GlassTheme.headingSmall.copyWith(fontSize: 15),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Saglik, finans, egitim ve yasam verileriniz arasindaki gizli baglantilari kesfediyoruz. '
            'Ne kadar cok veri girerseniz, korelasyonlar o kadar anlamli olur.',
            style: GlassTheme.bodyMedium.copyWith(
              color: GlassTheme.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _buildStatPill(
            '${_insights.length}', 'Korelasyon', GlassTheme.primary),
        const SizedBox(width: 10),
        _buildStatPill(
          '${_insights.where((i) => i.trend == _Trend.positive).length}',
          'Pozitif',
          GlassTheme.success,
        ),
        const SizedBox(width: 10),
        _buildStatPill(
          '${_insights.where((i) => i.trend == _Trend.negative).length}',
          'Negatif',
          GlassTheme.error,
        ),
      ],
    );
  }

  Widget _buildStatPill(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: GlassTheme.headingSmall.copyWith(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GlassTheme.bodySmall.copyWith(
                color: color.withValues(alpha: 0.8),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard(_Insight insight, int index) {
    // Determine gradient border colors based on domains
    final gradientColors = insight.domains.length >= 2
        ? [
            GlassTheme.moduleColor(insight.domains[0]),
            GlassTheme.moduleColor(insight.domains[1]),
          ]
        : [
            GlassTheme.moduleColor(insight.domains[0]),
            GlassTheme.moduleColor(insight.domains[0]).withValues(alpha: 0.4),
          ];

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + index * 80),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            colors: [
              gradientColors[0].withValues(alpha: 0.25),
              gradientColors[1].withValues(alpha: 0.25),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(1.5), // gradient border width
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: GlassTheme.bgSecondary,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // -- Header: title + trend icon --
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: (insight.trend == _Trend.positive
                              ? GlassTheme.success
                              : GlassTheme.error)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      insight.trend == _Trend.positive
                          ? Icons.trending_up_rounded
                          : Icons.trending_down_rounded,
                      color: insight.trend == _Trend.positive
                          ? GlassTheme.success
                          : GlassTheme.error,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child:
                        Text(insight.title, style: GlassTheme.headingSmall),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // -- Description --
              Text(
                insight.description,
                style: GlassTheme.bodyMedium
                    .copyWith(color: GlassTheme.textPrimary, height: 1.55),
              ),
              const SizedBox(height: 16),

              // -- Correlation strength bar --
              Row(
                children: [
                  const Text('Korelasyon', style: GlassTheme.label),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: insight.strength,
                        minHeight: 6,
                        backgroundColor: GlassTheme.bgElevated,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _strengthColor(insight.strength),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: _strengthColor(insight.strength)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '%${(insight.strength * 100).round()}',
                      style: GlassTheme.bodySmall.copyWith(
                        color: _strengthColor(insight.strength),
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // -- Domain pills + period --
              Row(
                children: [
                  ...insight.domains.map((d) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildDomainPill(d),
                      )),
                  const Spacer(),
                  const Icon(Icons.schedule_rounded,
                      size: 12, color: GlassTheme.textTertiary),
                  const SizedBox(width: 4),
                  Text(insight.period, style: GlassTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDomainPill(String domain) {
    final color = GlassTheme.moduleColor(domain);
    final label = _domainLabel(domain);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GlassTheme.bodySmall.copyWith(
            color: color, fontWeight: FontWeight.w600, fontSize: 11),
      ),
    );
  }

  static String _domainLabel(String key) {
    switch (key) {
      case 'health':
        return 'Saglik';
      case 'finance':
        return 'Finans';
      case 'education':
        return 'Egitim';
      case 'life':
        return 'Yasam';
      default:
        return key;
    }
  }

  static Color _strengthColor(double v) {
    if (v >= 0.7) return GlassTheme.success;
    if (v >= 0.4) return GlassTheme.warning;
    return GlassTheme.error;
  }
}

enum _Trend { positive, negative }

class _Insight {
  final String title;
  final String description;
  final double strength;
  final List<String> domains;
  final String period;
  final _Trend trend;

  const _Insight({
    required this.title,
    required this.description,
    required this.strength,
    required this.domains,
    required this.period,
    required this.trend,
  });
}
