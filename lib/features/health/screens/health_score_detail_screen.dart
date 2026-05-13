import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/health/models/health_score_models.dart';
import 'package:lifeos/features/health/providers/health_engine_provider.dart';
import 'package:lifeos/features/health/providers/health_provider.dart'; // for selectedDateProvider

class HealthScoreDetailScreen extends ConsumerWidget {
  final HealthScoreResult? scoreResult;

  const HealthScoreDetailScreen({super.key, this.scoreResult});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // If passed via navigation extra, use it. Otherwise fetch today's selected date.
    final selectedDate = ref.watch(selectedDateProvider);
    // Normalize date to ensure cache hits (strip time)
    final date =
        DateTime(selectedDate.year, selectedDate.month, selectedDate.day);

    final result =
        scoreResult ?? ref.watch(healthScoreEngineProvider(date)).valueOrNull;

    if (result == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Health Wellness Score')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wellness Score Breakdown'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Score
            Center(
              child: Column(
                children: [
                  Text(
                    result.overallScore.toInt().toString(),
                    style: TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                      color: _getScoreColor(result.overallScore),
                    ),
                  ),
                  const Text('Overall Wellness\n(Daily Readiness)',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF8A887F))),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Confidence Warning
            if (result.confidence < 0.8)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Color(0xFFEADFCF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Color(0xFFE2DFD7)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Color(0xFFB88A3E)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Low Confidence (${(result.confidence * 100).toInt()}%). Some data is missing (Sleep, HRV, or Activity).',
                        style: TextStyle(color: Color(0xFF1F1E1B)),
                      ),
                    ),
                  ],
                ),
              ),

            const Text(
              'Domain Breakdown',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            ...result.breakdown.map((item) => _buildBreakdownCard(item)),

            const SizedBox(height: 24),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Informational only; not medical advice.',
                  style: TextStyle(color: Color(0xFF8A887F), fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBreakdownCard(ScoreBreakdownItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.domain,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getScoreColor(item.score0to100).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.score0to100.toInt().toString(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getScoreColor(item.score0to100),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.summary,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
            const Divider(height: 24),
            const Text('Factors:',
                style: TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
            ...item.reasons.map((r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_right,
                          size: 16, color: Color(0xFF8A887F)),
                      Expanded(
                          child: Text(r, style: const TextStyle(fontSize: 14))),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
            if (item.nextActions.isNotEmpty) ...[
              const Text('Suggestion:',
                  style: TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
              const SizedBox(height: 4),
              ...item.nextActions.map((a) => Row(
                    children: [
                      Icon(Icons.lightbulb_outline,
                          size: 16, color: Color(0xFF5A6B8E)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(a,
                              style: const TextStyle(
                                  fontSize: 14, fontStyle: FontStyle.italic))),
                    ],
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Color(0xFF6B8E5A);
    if (score >= 50) return Color(0xFFC86B3C);
    return Color(0xFFA84A3A);
  }
}
