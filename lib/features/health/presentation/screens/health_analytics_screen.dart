import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/services/health_insights_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Full Health Analytics screen with correlations, trends, and evidence-based analysis.
class HealthAnalyticsScreen extends ConsumerWidget {
  const HealthAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insightsAsync = ref.watch(healthInsightsProvider);

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.healthAnalyticsScreenTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        backgroundColor: LifePalette.of(context).bgPrimary,
        scrolledUnderElevation: 0,
        elevation: 0,
        iconTheme: IconThemeData(
          color: LifePalette.of(context).inkPrimary,
          size: 18,
        ),
      ),
      body: insightsAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (_, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              AppLocalizations.of(context)!.healthAnalyticsLoadError,
              style: TextStyle(color: LifePalette.of(context).danger),
            ),
          ),
        ),
        data: (insights) {
          // Fresh install / no real health data → no insights to analyze.
          // Render the honest empty state instead of placeholder cards, in line
          // with the other de-mocked detail screens.
          if (insights.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: EmptyState(
                  message: AppLocalizations.of(context)!.healthAnalyticsEmpty,
                  icon: Icons.insights_outlined,
                ),
              ),
            );
          }
          return _buildAnalytics(context, insights);
        },
      ),
    );
  }

  Widget _buildAnalytics(BuildContext context, List<HealthInsight> insights) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // v2 L12.2 — "Korelasyon Matrisi" ve "Sakatlık Tahmini" kartları
          // KALDIRILDI. İkisi de veriden bağımsız, KOŞULSUZ `EmptyState`
          // çiziyordu: hiçbir hesap çağrısı yoktu, yani "birkaç haftalık
          // veri gerekiyor" mesajı ödeyen kullanıcıyı ASLA dolmayacak bir
          // kart için beklemeye ikna ediyordu (bu ekran Pro kapısının
          // arkasında). Gerçek korelasyon motoru zaten var ve ayrı bir
          // yüzeyde çalışıyor: `/brain/insights`. Sakatlık tahmini ise
          // olmayan bir risk modeli — üstelik uydurulsa tıbbi iddia olurdu.
          // Performance Analysis
          GlassHealthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCardHeader(
                  title: AppLocalizations.of(
                    context,
                  )!.healthAnalyticsPerformanceTitle,
                  icon: Icons.trending_down,
                  accentColor: LifePalette.of(context).accent,
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final training = insights
                        .where(
                          (i) =>
                              i.id.contains('fitness') ||
                              i.id.contains('strength') ||
                              i.id.contains('load'),
                        )
                        .toList();
                    if (training.isEmpty) {
                      return Text(
                        AppLocalizations.of(
                          context,
                        )!.healthAnalyticsNoPerformanceIssues,
                        style: TextStyle(
                          color: LifePalette.of(context).success,
                          fontSize: 12,
                        ),
                      );
                    }
                    return Column(
                      children: training
                          .map(
                            (i) => _AnalysisRow(
                              title: i.title,
                              body: i.reason,
                              severity: i.severity,
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Deficiency Detection
          GlassHealthCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GlassCardHeader(
                  title: AppLocalizations.of(
                    context,
                  )!.healthAnalyticsDeficiencyTitle,
                  icon: Icons.science,
                  accentColor: LifePalette.of(context).accent,
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final nutrition = insights
                        .where(
                          (i) =>
                              i.id.contains('nutrition') ||
                              i.id.contains('cardiometabolic'),
                        )
                        .toList();
                    if (nutrition.isEmpty) {
                      return Text(
                        AppLocalizations.of(
                          context,
                        )!.healthAnalyticsNoDeficiencies,
                        style: TextStyle(
                          color: LifePalette.of(context).success,
                          fontSize: 12,
                        ),
                      );
                    }
                    return Column(
                      children: nutrition
                          .map(
                            (i) => _AnalysisRow(
                              title: i.title,
                              body: i.reason,
                              severity: i.severity,
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _AnalysisRow extends StatelessWidget {
  final String title;
  final String body;
  final InsightSeverity severity;
  const _AnalysisRow({
    required this.title,
    required this.body,
    required this.severity,
  });

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(context, severity);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              body,
              style: TextStyle(
                color: LifePalette.of(context).inkSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _severityColor(BuildContext context, InsightSeverity severity) {
    switch (severity) {
      case InsightSeverity.alert:
        return LifePalette.of(context).danger;
      case InsightSeverity.warning:
        return LifePalette.of(context).warning;
      case InsightSeverity.nudge:
        return LifePalette.of(context).success;
      case InsightSeverity.info:
        return LifePalette.of(context).inkTertiary;
    }
  }
}
