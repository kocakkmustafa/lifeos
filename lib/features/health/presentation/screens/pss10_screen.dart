import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/presentation/pss10_collection_policy.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';

/// Localized PSS-10 question texts (Cohen et al., 1983), index-mapped to the
/// canonical [PSS10Questions.items] order so scoring logic stays untouched.
String _pss10QuestionText(AppLocalizations l10n, int index) {
  switch (index) {
    case 0:
      return l10n.healthPss10Question1;
    case 1:
      return l10n.healthPss10Question2;
    case 2:
      return l10n.healthPss10Question3;
    case 3:
      return l10n.healthPss10Question4;
    case 4:
      return l10n.healthPss10Question5;
    case 5:
      return l10n.healthPss10Question6;
    case 6:
      return l10n.healthPss10Question7;
    case 7:
      return l10n.healthPss10Question8;
    case 8:
      return l10n.healthPss10Question9;
    default:
      return l10n.healthPss10Question10;
  }
}

/// Localized PSS-10 response option labels, index-mapped to
/// [PSS10Questions.options] (0 = Never … 4 = Very Often).
String _pss10OptionText(AppLocalizations l10n, int optIdx) {
  switch (optIdx) {
    case 0:
      return l10n.healthPss10OptionNever;
    case 1:
      return l10n.healthPss10OptionAlmostNever;
    case 2:
      return l10n.healthPss10OptionSometimes;
    case 3:
      return l10n.healthPss10OptionFairlyOften;
    default:
      return l10n.healthPss10OptionVeryOften;
  }
}

/// PSS-10 Questionnaire screen.
///
/// Implements the full 10-item Perceived Stress Scale with proper
/// reverse scoring for items 4, 5, 7, 8.
///
/// Reference: Cohen, S., Kamarck, T., & Mermelstein, R. (1983).
class PSS10Screen extends ConsumerStatefulWidget {
  const PSS10Screen({super.key});

  @override
  ConsumerState<PSS10Screen> createState() => _PSS10ScreenState();
}

class _PSS10ScreenState extends ConsumerState<PSS10Screen> {
  final List<int?> _responses = List.filled(10, null);
  bool _submitted = false;
  int? _total;

  bool get _allAnswered => _responses.every((r) => r != null);

  void _submit() {
    if (!ref.read(pss10CollectionEnabledProvider) || !_allAnswered) return;
    final total = PSS10Result.computeTotal(_responses.cast<int>());
    final result = PSS10Result(
      id: const Uuid().v4(),
      date: DateTime.now(),
      responses: _responses.cast<int>(),
      totalScore: total,
    );

    ref.read(latestPSS10Provider.notifier).state = result;
    setState(() {
      _submitted = true;
      _total = total;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.healthPss10ScreenTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.w600,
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
      body: !ref.watch(pss10CollectionEnabledProvider)
          ? _buildCollectionPaused()
          : _submitted
          ? _buildResult()
          : _buildQuestionnaire(),
    );
  }

  Widget _buildCollectionPaused() {
    final l10n = AppLocalizations.of(context)!;
    final previous = ref.watch(latestPSS10Provider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.healthPss10CollectionPaused),
          if (previous != null) ...[
            const SizedBox(height: 12),
            Text(l10n.healthStressPss10LatestScore(previous.totalScore)),
            Text(
              l10n.healthStressPss10Completed(
                '${previous.date.day}/${previous.date.month}/${previous.date.year}',
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(l10n.healthPss10ResultDisclaimer),
        ],
      ),
    );
  }

  Widget _buildResult() {
    final l10n = AppLocalizations.of(context)!;
    final color = LifePalette.of(context).accent;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          GlassHealthCard(
            child: Column(
              children: [
                Icon(
                  Icons.assignment_turned_in_outlined,
                  color: color,
                  size: 48,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.healthPss10ResultTitle,
                  style: TextStyle(
                    color: LifePalette.of(context).inkSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_total / 40',
                  style: TextStyle(
                    color: color,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.healthPss10ResultDisclaimer,
                    style: TextStyle(
                      color: LifePalette.of(context).inkSecondary,
                      fontSize: 11,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LifePalette.of(context).accentSoft,
                      foregroundColor: LifePalette.of(context).accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(l10n.healthPss10Done),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.healthPss10Reference,
            style: TextStyle(
              color: LifePalette.of(context).inkTertiary,
              fontSize: 9,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionnaire() {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        // Progress indicator
        LinearProgressIndicator(
          value: _responses.where((r) => r != null).length / 10,
          backgroundColor: LifePalette.of(context).bgInset,
          valueColor: AlwaysStoppedAnimation<Color>(
            LifePalette.of(context).accent,
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.healthPss10Heading,
                  style: TextStyle(
                    color: LifePalette.of(context).inkPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.healthPss10Instructions,
                  style: TextStyle(
                    color: LifePalette.of(context).inkSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(10, (index) {
                  final isReverse = PSS10Questions.reverseIndices.contains(
                    index,
                  );
                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LifePalette.of(context).bgInset,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _responses[index] != null
                            ? LifePalette.of(context).accent
                            : LifePalette.of(context).line,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}.',
                              style: TextStyle(
                                color: LifePalette.of(context).accent,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _pss10QuestionText(l10n, index),
                                style: TextStyle(
                                  color: LifePalette.of(context).inkPrimary,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (isReverse)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 20),
                            child: Text(
                              l10n.healthPss10ReverseScored,
                              style: TextStyle(
                                color: LifePalette.of(context).inkTertiary,
                                fontSize: 9,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          children: List.generate(5, (optIdx) {
                            final selected = _responses[index] == optIdx;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _responses[index] = optIdx),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? LifePalette.of(context).accentSoft
                                      : LifePalette.of(context).bgPrimary,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: selected
                                        ? LifePalette.of(context).accent
                                        : LifePalette.of(context).line,
                                  ),
                                ),
                                child: Text(
                                  _pss10OptionText(l10n, optIdx),
                                  style: TextStyle(
                                    color: selected
                                        ? LifePalette.of(context).accent
                                        : LifePalette.of(context).inkSecondary,
                                    fontSize: 11,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _allAnswered ? _submit : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LifePalette.of(context).accentSoft,
                      foregroundColor: LifePalette.of(context).accent,
                      disabledBackgroundColor: LifePalette.of(context).bgInset,
                      disabledForegroundColor: LifePalette.of(
                        context,
                      ).inkTertiary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _allAnswered
                          ? l10n.healthPss10Submit
                          : l10n.healthPss10AnsweredCount(
                              _responses.where((r) => r != null).length,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
