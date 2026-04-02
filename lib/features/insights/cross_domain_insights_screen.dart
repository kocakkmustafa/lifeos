import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Cross-domain insights screen showing AI-generated correlations
/// across Health, Finance, Education, and Life modules.
class CrossDomainInsightsScreen extends StatelessWidget {
  const CrossDomainInsightsScreen({super.key});

  static final _insights = <_Insight>[
    _Insight(
      title: 'Uyku & Stres & Harcama',
      description: 'Uyku < 6 saat olan gunlerde stres %40 artis, harcama %25 fazla.',
      strength: 0.82,
      domains: ['health', 'finance'],
      period: 'Son 30 gun',
      trend: _Trend.negative,
    ),
    _Insight(
      title: 'Egzersiz & Odaklanma',
      description: 'Egzersiz gunlerinde odaklanma suresi %30 daha uzun.',
      strength: 0.74,
      domains: ['health', 'education'],
      period: 'Son 30 gun',
      trend: _Trend.positive,
    ),
    _Insight(
      title: 'Meditasyon & Uyku Kalitesi',
      description: 'Meditasyon yapilan gunlerde uyku kalitesi %20 iyilesme.',
      strength: 0.68,
      domains: ['health', 'life'],
      period: 'Son 14 gun',
      trend: _Trend.positive,
    ),
    _Insight(
      title: 'Sosyal Etkinlik & Motivasyon',
      description: 'Sosyal etkinlik sonrasi 2 gun icerisinde gorev tamamlama %35 artis.',
      strength: 0.61,
      domains: ['life', 'education'],
      period: 'Son 30 gun',
      trend: _Trend.positive,
    ),
    _Insight(
      title: 'Kahve & Uyku Gecikmesi',
      description: 'Saat 15:00 sonrasi kafein tuketimi uykuya dalma suresini 23 dk uzatiyor.',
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
          title: Text('Capraz Alan Analizleri', style: GlassTheme.headingMedium),
        ),
        body: ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          itemCount: _insights.length,
          itemBuilder: (context, index) => _buildInsightCard(_insights[index]),
        ),
      ),
    );
  }

  Widget _buildInsightCard(_Insight insight) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: title + trend icon ──
          Row(
            children: [
              Icon(
                insight.trend == _Trend.positive
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: insight.trend == _Trend.positive
                    ? GlassTheme.success
                    : GlassTheme.error,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(insight.title, style: GlassTheme.headingSmall),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ── Description ──
          Text(
            insight.description,
            style: GlassTheme.bodyMedium.copyWith(color: GlassTheme.textPrimary, height: 1.5),
          ),
          const SizedBox(height: 14),

          // ── Correlation strength bar ──
          Row(
            children: [
              Text('Korelasyon', style: GlassTheme.label),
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
              Text(
                '%${(insight.strength * 100).round()}',
                style: GlassTheme.bodySmall.copyWith(
                  color: _strengthColor(insight.strength),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Domain pills + period ──
          Row(
            children: [
              ...insight.domains.map((d) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _buildDomainPill(d),
                  )),
              const Spacer(),
              Icon(Icons.schedule_rounded, size: 12, color: GlassTheme.textTertiary),
              const SizedBox(width: 4),
              Text(insight.period, style: GlassTheme.bodySmall),
            ],
          ),
        ],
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
        style: GlassTheme.bodySmall.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 11),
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
