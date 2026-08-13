import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/app/di/exports/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/presentation/alignment_suggestion_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class LifeCenterScreen extends ConsumerStatefulWidget {
  const LifeCenterScreen({super.key});

  @override
  ConsumerState<LifeCenterScreen> createState() => _LifeCenterScreenState();
}

class _LifeCenterScreenState extends ConsumerState<LifeCenterScreen> {
  final _textController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(lifeCenterDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));
    final entries = ref.watch(lifeCenterEntriesProvider(date));

    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.lifeCenterScreenTitle,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Alignment Score Overview ──────────────────────
            GlassSection(
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context)!.lifeCenterDailyAlignment,
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 16),
                  _AlignmentRing(score: alignment.score),
                  const SizedBox(height: 16),
                  // Score breakdown
                  _buildScoreRow(
                      context,
                      AppLocalizations.of(context)!.lifeCenterScoreEducation,
                      alignment.educationScore,
                      LifeTokens.accent),
                  _buildScoreRow(
                      context,
                      AppLocalizations.of(context)!.lifeCenterScoreHealth,
                      alignment.healthScore,
                      LifeTokens.success),
                  _buildScoreRow(
                      context,
                      AppLocalizations.of(context)!.lifeCenterScoreFinance,
                      alignment.financeScore,
                      LifeTokens.warning),
                  _buildScoreRow(
                      context,
                      AppLocalizations.of(context)!.lifeCenterScoreLifeCenter,
                      alignment.lifeCenterScore,
                      LifeTokens.domainLife),
                  _buildScoreRow(
                      context,
                      AppLocalizations.of(context)!.lifeCenterScoreSleep,
                      alignment.sleepScore,
                      LifeTokens.success),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: LifeTokens.bgInset,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: LifeTokens.line),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            color: LifeTokens.domainLife, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            alignmentSuggestionText(
                                AppLocalizations.of(context)!,
                                alignment.suggestion),
                            style: LifeType.aiVoice(context).copyWith(
                              fontSize: 12,
                              color: LifeTokens.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Log Entry Section ────────────────────────────
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.lifeCenterLongTermQuestion,
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _textController,
                    maxLines: 4,
                    style: LifeType.body(context),
                    decoration: InputDecoration(
                      hintText:
                          AppLocalizations.of(context)!.lifeCenterEntryHint,
                      hintStyle: LifeType.body(context).copyWith(
                          color: LifeTokens.inkTertiary, fontSize: 13),
                      filled: true,
                      fillColor: LifeTokens.bgInset,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: LifeTokens.line),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: LifeTokens.line),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category chips
                  Text(AppLocalizations.of(context)!.lifeCenterCategory,
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LifeCenterCategories.all.map((cat) {
                      final selected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? LifeTokens.domainLife
                                    .withValues(alpha: 0.15)
                                : LifeTokens.bgInset,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? LifeTokens.domainLife
                                      .withValues(alpha: 0.40)
                                  : LifeTokens.line,
                            ),
                          ),
                          child: Text(
                            LifeCenterCategories.label(cat),
                            style: LifeType.caption(context).copyWith(
                              color: selected
                                  ? LifeTokens.domainLife
                                  : LifeTokens.inkSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addEntry,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(AppLocalizations.of(context)!.lifeCenterAddEntry,
                          style: LifeType.body(context)
                              .copyWith(fontWeight: FontWeight.w600)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: LifeTokens.accent,
                        foregroundColor: LifeTokens.bgPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Today's entries ──────────────────────────────
            if (entries.isNotEmpty) ...[
              Text(
                AppLocalizations.of(context)!
                    .lifeCenterTodayEntries(entries.length),
                style: LifeType.sectionLabel(context),
              ),
              const SizedBox(height: 10),
              ...entries.map(_buildEntryRow),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    AppLocalizations.of(context)!.lifeCenterNoEntries,
                    style: LifeType.caption(context).copyWith(
                        color: LifeTokens.inkTertiary, fontSize: 13),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(
      BuildContext context, String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: LifeType.caption(context).copyWith(
                    color: LifeTokens.inkSecondary, fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                backgroundColor: LifeTokens.line,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.right,
              style: LifeType.numCaption(context).copyWith(
                  color: color, fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryRow(LifeCenterEntry entry) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GlassSection(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle_outline,
                color: LifeTokens.domainLife, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.text,
                      style: LifeType.body(context).copyWith(fontSize: 13)),
                  if (entry.category != null)
                    Text(
                      LifeCenterCategories.label(entry.category!),
                      style: LifeType.caption(context).copyWith(
                          color: LifeTokens.domainLife, fontSize: 10),
                    ),
                ],
              ),
            ),
            Text(time,
                style: LifeType.numCaption(context).copyWith(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void _addEntry() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              AppLocalizations.of(context)!.lifeCenterEmptyEntryWarning,
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.bgPrimary)),
          backgroundColor: LifeTokens.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final date = ref.read(lifeCenterDateProvider);
    final entry = LifeCenterEntry(
      date: date,
      text: text,
      category: _selectedCategory,
    );

    ref.read(lifeCenterEntriesProvider(date).notifier).addEntry(entry);

    _textController.clear();
    setState(() => _selectedCategory = null);
  }
}

// ─── Alignment Ring Widget ───────────────────────────────────────

class _AlignmentRing extends StatelessWidget {
  /// `null` = o gün hiçbir alanda kullanıcı sinyali yok → halka boş, ortada
  /// sayı yerine '—'. Kırmızı bir "0" göstermek, olmayan veriden hüküm
  /// çıkarmak olurdu.
  final int? score;
  const _AlignmentRing({required this.score});

  @override
  Widget build(BuildContext context) {
    final score = this.score;
    final fraction = score == null ? 0.0 : (score / 100).clamp(0.0, 1.0);
    final color =
        score == null ? LifeTokens.inkTertiary : _scoreColor(score);

    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
              value: fraction,
              strokeWidth: 6,
              backgroundColor: LifeTokens.line,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score == null ? '—' : '$score',
                style: LifeType.numLarge(context).copyWith(
                  color: color,
                  fontSize: 36,
                  fontWeight: FontWeight.w300,
                  height: 1,
                ),
              ),
              Text(
                score == null
                    ? AppLocalizations.of(context)!.alignNoDataYet
                    : '/ 100',
                style: LifeType.numCaption(context).copyWith(
                    color: LifeTokens.inkTertiary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _scoreColor(int s) {
    if (s >= 80) return LifeTokens.success;
    if (s >= 60) return LifeTokens.accent;
    if (s >= 40) return LifeTokens.warning;
    return LifeTokens.danger;
  }
}
