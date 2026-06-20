import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';
import 'package:lifeos/features/health/providers/health_engine_provider.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

class HealthScoreDetailScreen extends ConsumerWidget {
  final HealthScoreResult? scoreResult;

  const HealthScoreDetailScreen({super.key, this.scoreResult});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(selectedDateProvider);
    final date =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    HealthScoreResult? result = scoreResult;

    if (result == null) {
      final asyncScore = ref.watch(healthScoreEngineProvider(date));

      // Still loading the (potential) score → spinner.
      if (asyncScore.isLoading) {
        return LifePageScaffold(
          topBar: LifeTopBar(
              leftLabel:
                  AppLocalizations.of(context)!.healthWellnessTopBarLabel),
          child: const Center(
              child: CircularProgressIndicator(color: LifeTokens.accent)),
        );
      }

      result = asyncScore.value;

      // Resolved but there is no real health data yet → honest empty state.
      // We do NOT fabricate a readiness score from constants.
      if (result == null) {
        return LifePageScaffold(
          topBar: LifeTopBar(
              leftLabel:
                  AppLocalizations.of(context)!.healthWellnessTopBarLabel),
          child: Center(
            child: EmptyState(
              icon: Icons.favorite_outline,
              message: AppLocalizations.of(context)!.healthScoreEmptyMessage,
              cta: AppLocalizations.of(context)!.healthScoreEmptyCta,
              onCta: () => context.go('/health/connect'),
            ),
          ),
        );
      }
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
          leftLabel: AppLocalizations.of(context)!.healthWellnessTopBarLabel),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.healthWellnessScoreTitle,
                style: LifeType.h1(context).copyWith(fontSize: 24)),
            const SizedBox(height: 4),
            Text(AppLocalizations.of(context)!.healthDailyReadinessSubtitle,
                style: LifeType.caption(context)),
            const SizedBox(height: LifeTokens.space5),

            // Üst skor
            Center(
              child: Column(
                children: [
                  Text(
                    result.overallScore.toInt().toString(),
                    style: LifeType.numLarge(context).copyWith(
                      fontSize: 64,
                      fontWeight: FontWeight.w600,
                      color: _getScoreColor(result.overallScore),
                    ),
                  ),
                  Text(AppLocalizations.of(context)!.healthTotalWellness,
                      textAlign: TextAlign.center,
                      style: LifeType.caption(context)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Düşük güven uyarısı
            if (result.confidence < 0.8)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: LifeTokens.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(
                      color: LifeTokens.warning.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: LifeTokens.warning),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context)!.healthLowConfidenceWarning(
                            (result.confidence * 100).toInt()),
                        style: LifeType.body(context).copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),

            Text(AppLocalizations.of(context)!.healthDomainDistribution,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 12),

            ...result.breakdown.map((item) => _buildBreakdownCard(context, item)),

            const SizedBox(height: 24),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  AppLocalizations.of(context)!.healthMedicalDisclaimer,
                  style: LifeType.caption(context).copyWith(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownCard(BuildContext context, ScoreBreakdownItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.domain,
                style: LifeType.h2(context).copyWith(fontSize: 17),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getScoreColor(item.score0to100)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.score0to100.toInt().toString(),
                  style: LifeType.numInline(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _getScoreColor(item.score0to100),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.summary,
            style: LifeType.body(context).copyWith(fontSize: 14),
          ),
          const Divider(height: 24, color: LifeTokens.line),
          Text(AppLocalizations.of(context)!.healthFactors,
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 6),
          ...item.reasons.map((r) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_right,
                        size: 16, color: LifeTokens.inkTertiary),
                    Expanded(
                        child: Text(r,
                            style: LifeType.body(context)
                                .copyWith(fontSize: 13))),
                  ],
                ),
              )),
          const SizedBox(height: 12),
          if (item.nextActions.isNotEmpty) ...[
            Text(AppLocalizations.of(context)!.healthSuggestion,
                style: LifeType.sectionLabel(context)),
            const SizedBox(height: 6),
            ...item.nextActions.map((a) => Row(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        size: 16, color: LifeTokens.accent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(a,
                          style: LifeType.body(context).copyWith(
                              fontSize: 13, fontStyle: FontStyle.italic)),
                    ),
                  ],
                )),
          ],
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return LifeTokens.success;
    if (score >= 50) return LifeTokens.accent;
    return LifeTokens.danger;
  }
}
