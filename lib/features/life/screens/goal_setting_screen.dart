import 'package:flutter/material.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/goals` — Claude Design V2.
///
/// SMART hedef oluşturma ekranı. Kategori, vade, ölçüt, son tarih,
/// kilometre taşları ve öncelik seçimi + aktif hedef listesi.
class GoalSettingScreen extends ConsumerStatefulWidget {
  const GoalSettingScreen({super.key});

  @override
  ConsumerState<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends ConsumerState<GoalSettingScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _targetController = TextEditingController();
  final _unitController = TextEditingController();

  // Stable internal keys (not user-visible); display labels resolved via
  // the localized mappers below.
  String _category = 'health';
  String _type = 'short';
  String _priority = 'medium';
  DateTime? _deadline;
  final List<_Milestone> _milestones = [];
  bool _saving = false;

  List<(String, IconData, Color)> get _categories => [
    ('health', Icons.favorite_rounded, LifePalette.of(context).domainHealth),
    (
      'finance',
      Icons.account_balance_wallet_rounded,
      LifePalette.of(context).domainFinance,
    ),
    (
      'education',
      Icons.school_rounded,
      LifePalette.of(context).domainEducation,
    ),
    ('career', Icons.work_rounded, LifePalette.of(context).warning),
    ('relationships', Icons.people_rounded, LifePalette.of(context).domainLife),
    ('growth', Icons.auto_awesome_rounded, LifePalette.of(context).accent),
  ];

  static const _types = ['short', 'medium', 'long'];

  List<(String, Color)> get _priorities => [
    ('low', LifePalette.of(context).inkTertiary),
    ('medium', LifePalette.of(context).accent),
    ('high', LifePalette.of(context).warning),
    ('critical', LifePalette.of(context).danger),
  ];

  // Gerçek kullanıcı hedefleri — uydurma demo verisi yok. Boş başlar;
  // kullanıcı hedef ekledikçe dolar.
  final List<_ActiveGoal> _activeGoals = [];

  String _categoryLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    return switch (key) {
      'health' => l10n.lifeGoalCatHealth,
      'finance' => l10n.lifeGoalCatFinance,
      'education' => l10n.lifeGoalCatEducation,
      'career' => l10n.lifeGoalCatCareer,
      'relationships' => l10n.lifeGoalCatRelationships,
      'growth' => l10n.lifeGoalCatPersonalGrowth,
      _ => key,
    };
  }

  String _termLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    return switch (key) {
      'short' => l10n.lifeGoalTermShort,
      'medium' => l10n.lifeGoalTermMedium,
      'long' => l10n.lifeGoalTermLong,
      _ => key,
    };
  }

  String _termRange(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    return switch (key) {
      'short' => l10n.lifeGoalTermShortRange,
      'medium' => l10n.lifeGoalTermMediumRange,
      'long' => l10n.lifeGoalTermLongRange,
      _ => '',
    };
  }

  String _priorityLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    return switch (key) {
      'low' => l10n.lifeGoalPriorityLow,
      'medium' => l10n.lifeGoalPriorityMedium,
      'high' => l10n.lifeGoalPriorityHigh,
      'critical' => l10n.lifeGoalPriorityCritical,
      _ => key,
    };
  }

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.lifeTopBarGoals,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            AppLocalizations.of(context)!.lifeGoalCreateTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 4),
          Text(
            AppLocalizations.of(context)!.lifeGoalCreateSubtitle,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // ── Hedef Bilgileri ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalInfoSection,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _textField(
                  AppLocalizations.of(context)!.lifeGoalFieldTitle,
                  _titleController,
                  hint: AppLocalizations.of(context)!.lifeGoalTitleHint,
                ),
                const SizedBox(height: 12),
                _textField(
                  AppLocalizations.of(context)!.lifeGoalFieldDescription,
                  _descController,
                  hint: AppLocalizations.of(context)!.lifeGoalDescriptionHint,
                  maxLines: 3,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Kategori ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalCategory,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.map((c) {
                final selected = _category == c.$1;
                return GestureDetector(
                  onTap: () => setState(() => _category = c.$1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? c.$3.withValues(alpha: 0.12)
                          : LifePalette.of(context).bgPrimary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? c.$3 : LifePalette.of(context).line,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          c.$2,
                          color: selected
                              ? c.$3
                              : LifePalette.of(context).inkTertiary,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _categoryLabel(context, c.$1),
                          style: LifeType.body(context).copyWith(
                            color: selected
                                ? c.$3
                                : LifePalette.of(context).inkSecondary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // ── Vade ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalTermType,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: Row(
              children: _types.map((t) {
                final selected = _type == t;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _type = t),
                    child: Container(
                      margin: EdgeInsets.only(right: t != _types.last ? 8 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(
                        color: selected
                            ? LifePalette.of(
                                context,
                              ).accent.withValues(alpha: 0.12)
                            : LifePalette.of(context).bgPrimary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? LifePalette.of(context).accent
                              : LifePalette.of(context).line,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _termLabel(context, t),
                            textAlign: TextAlign.center,
                            style: LifeType.body(context).copyWith(
                              color: selected
                                  ? LifePalette.of(context).accent
                                  : LifePalette.of(context).inkSecondary,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _termRange(context, t),
                            style: LifeType.caption(context).copyWith(
                              color: selected
                                  ? LifePalette.of(
                                      context,
                                    ).accent.withValues(alpha: 0.7)
                                  : LifePalette.of(context).inkTertiary,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // ── Ölçülebilir Hedef ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalMeasurable,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _textField(
                    AppLocalizations.of(context)!.lifeGoalTargetValue,
                    _targetController,
                    keyboardType: TextInputType.number,
                    hint: '10',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _textField(
                    AppLocalizations.of(context)!.lifeGoalUnit,
                    _unitController,
                    hint: AppLocalizations.of(context)!.lifeGoalUnitHint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Son Tarih ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalDeadline,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate:
                      _deadline ?? DateTime.now().add(const Duration(days: 90)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (date != null) setState(() => _deadline = date);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).bgPrimary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: LifePalette.of(context).line),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_rounded,
                      color: LifePalette.of(context).inkTertiary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _deadline != null
                          ? '${_deadline!.day.toString().padLeft(2, '0')}/${_deadline!.month.toString().padLeft(2, '0')}/${_deadline!.year}'
                          : AppLocalizations.of(context)!.lifeGoalPickDate,
                      style: LifeType.body(context).copyWith(
                        color: _deadline != null
                            ? LifePalette.of(context).inkPrimary
                            : LifePalette.of(context).inkTertiary,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Kilometre Taşları ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalMilestones,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: Column(
              children: [
                ..._milestones.asMap().entries.map((entry) {
                  final i = entry.key;
                  final m = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: LifePalette.of(context).bgPrimary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: LifePalette.of(context).line),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: LifePalette.of(
                                context,
                              ).accent.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: LifeType.numCaption(context).copyWith(
                                  color: LifePalette.of(context).accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.title,
                                  style: LifeType.body(context).copyWith(
                                    color: LifePalette.of(context).inkPrimary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (m.date != null)
                                  Text(
                                    '${m.date!.day.toString().padLeft(2, '0')}/${m.date!.month.toString().padLeft(2, '0')}/${m.date!.year}',
                                    style: LifeType.caption(context).copyWith(
                                      color: LifePalette.of(
                                        context,
                                      ).inkTertiary,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() => _milestones.removeAt(i));
                            },
                            child: Icon(
                              Icons.close_rounded,
                              color: LifePalette.of(context).inkTertiary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                GestureDetector(
                  onTap: _addMilestone,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: LifePalette.of(
                        context,
                      ).accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: LifePalette.of(
                          context,
                        ).accent.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          color: LifePalette.of(context).accent,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppLocalizations.of(context)!.lifeGoalAddMilestone,
                          style: LifeType.body(context).copyWith(
                            color: LifePalette.of(context).accent,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Öncelik ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalPriority,
          ),
          const SizedBox(height: 8),
          _flatCard(
            child: Row(
              children: _priorities.map((p) {
                final selected = _priority == p.$1;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _priority = p.$1),
                    child: Container(
                      margin: EdgeInsets.only(
                        right: p != _priorities.last ? 6 : 0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? p.$2.withValues(alpha: 0.12)
                            : LifePalette.of(context).bgPrimary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected ? p.$2 : LifePalette.of(context).line,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        _priorityLabel(context, p.$1),
                        textAlign: TextAlign.center,
                        style: LifeType.body(context).copyWith(
                          color: selected
                              ? p.$2
                              : LifePalette.of(context).inkSecondary,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 24),

          // ── Oluştur Butonu ──
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saving ? null : _handleCreate,
              style: ElevatedButton.styleFrom(
                backgroundColor: LifePalette.of(context).accent,
                foregroundColor: LifePalette.of(context).bgPrimary,
                disabledBackgroundColor: LifePalette.of(
                  context,
                ).accent.withValues(alpha: 0.5),
                disabledForegroundColor: LifePalette.of(context).bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _saving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: LifePalette.of(context).bgPrimary,
                      ),
                    )
                  : Text(
                      AppLocalizations.of(context)!.lifeGoalCreateButton,
                      style: LifeType.body(context).copyWith(
                        color: LifePalette.of(context).bgPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 32),

          // ── Aktif Hedefler ──
          _sectionTitle(
            context,
            AppLocalizations.of(context)!.lifeGoalActiveGoals,
          ),
          const SizedBox(height: 8),
          if (_activeGoals.isEmpty)
            EmptyState(
              icon: Icons.flag_outlined,
              message: AppLocalizations.of(context)!.lifeGoalActiveGoalsEmpty,
            )
          else
            ..._activeGoals.map(
              (goal) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                    border: Border.all(color: LifePalette.of(context).line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: goal.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              goal.title,
                              style: LifeType.body(context).copyWith(
                                color: LifePalette.of(context).inkPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Text(
                            '${(goal.progress * 100).toInt()}%',
                            style: LifeType.numInline(context).copyWith(
                              color: goal.color,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _categoryLabel(context, goal.category),
                        style: LifeType.caption(context).copyWith(
                          color: LifePalette.of(context).inkTertiary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: goal.progress,
                          backgroundColor: goal.color.withValues(alpha: 0.12),
                          valueColor: AlwaysStoppedAnimation(goal.color),
                          minHeight: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  // ── Yardımcılar ──

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(text.toUpperCase(), style: LifeType.sectionLabel(context)),
    );
  }

  Widget _flatCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: child,
    );
  }

  Widget _textField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    String? hint,
    int maxLines = 1,
  }) {
    return Builder(
      builder: (context) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: LifeType.caption(context).copyWith(
                color: LifePalette.of(context).inkSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: controller,
              keyboardType: keyboardType,
              maxLines: maxLines,
              style: LifeType.body(context).copyWith(
                color: LifePalette.of(context).inkPrimary,
                fontSize: 15,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).inkTertiary,
                  fontSize: 14,
                ),
                filled: true,
                fillColor: LifePalette.of(context).bgPrimary,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: LifePalette.of(context).line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: LifePalette.of(context).accent,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _addMilestone() async {
    final titleCtrl = TextEditingController();
    DateTime? milestoneDate;

    final result = await showDialog<_Milestone>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: LifePalette.of(context).bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
            side: BorderSide(color: LifePalette.of(context).line),
          ),
          title: Text(
            AppLocalizations.of(context)!.lifeMilestoneDialogTitle,
            style: LifeType.h2(context).copyWith(fontSize: 16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                style: LifeType.body(context).copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.lifeMilestoneNameHint,
                  hintStyle: LifeType.body(context).copyWith(
                    color: LifePalette.of(context).inkTertiary,
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: LifePalette.of(context).bgInset,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: LifePalette.of(context).line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: LifePalette.of(context).line),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
                  );
                  if (d != null) {
                    setDialogState(() => milestoneDate = d);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: LifePalette.of(context).line),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.event_rounded,
                        color: LifePalette.of(context).inkTertiary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        milestoneDate != null
                            ? '${milestoneDate!.day.toString().padLeft(2, '0')}/${milestoneDate!.month.toString().padLeft(2, '0')}/${milestoneDate!.year}'
                            : AppLocalizations.of(
                                context,
                              )!.lifeMilestoneDateOptional,
                        style: LifeType.body(context).copyWith(
                          color: milestoneDate != null
                              ? LifePalette.of(context).inkPrimary
                              : LifePalette.of(context).inkTertiary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                AppLocalizations.of(context)!.lifeMilestoneCancelButton,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ),
            TextButton(
              onPressed: () {
                if (titleCtrl.text.trim().isNotEmpty) {
                  Navigator.pop(
                    ctx,
                    _Milestone(
                      title: titleCtrl.text.trim(),
                      date: milestoneDate,
                    ),
                  );
                }
              },
              child: Text(
                AppLocalizations.of(context)!.lifeMilestoneAddButton,
                style: LifeType.body(context).copyWith(
                  color: LifePalette.of(context).accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => _milestones.add(result));
    }
  }

  /// Ekran tipi (short/medium/long) → tablo ufku (1Y/3Y/10Y).
  static String _horizonFor(String type) => switch (type) {
    'short' => '1Y',
    'medium' => '3Y',
    _ => '10Y',
  };

  /// "10 kg" gibi ölçülebilir hedef; ikisi de boşsa null (uydurma yok).
  String? _measurableTarget() {
    final target = _targetController.text.trim();
    final unit = _unitController.text.trim();
    if (target.isEmpty && unit.isEmpty) return null;
    return [target, unit].where((e) => e.isNotEmpty).join(' ');
  }

  /// Kayıtlı hedefleri okur — liste artık widget state'inden değil GERÇEK
  /// depodan gelir (DEFTER L-024).
  Future<void> _loadGoals() async {
    try {
      final goals = await ref
          .read(lifeReadRepositoryProvider)
          .getLongTermGoals();
      if (!mounted) return;
      setState(() {
        _activeGoals
          ..clear()
          ..addAll(
            goals.map(
              (g) => _ActiveGoal(
                title: g.title,
                category: g.linkedModule ?? 'growth',
                progress: 0.0, // ilerleme GoalProgressLogs işi — uydurulmaz
                color: _categories
                    .firstWhere(
                      (c) => c.$1 == (g.linkedModule ?? 'growth'),
                      orElse: () => _categories.last,
                    )
                    .$3,
              ),
            ),
          );
      });
    } catch (_) {
      // okuma başarısızsa liste boş kalır — sahte hedef gösterilmez
    }
  }

  Future<void> _handleCreate() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.lifeGoalEmptyTitleWarning,
          ),
          backgroundColor: LifePalette.of(context).danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    // GERÇEK yazım (DEFTER L-024). Eskiden burada 600 ms sahte gecikme vardı
    // ve hedef yalnız widget state'indeki `_activeGoals` listesine ekleniyor,
    // ardından "Hedef oluşturuldu" BAŞARI mesajı gösteriliyordu — ekran
    // kapanınca hedef yok oluyordu.
    final deadline = _deadline;
    await ref
        .read(lifeWriteRepositoryProvider)
        .insertLongTermGoal(
          LongTermGoal(
            id: '', // repo boşsa uuid üretir
            horizon: _horizonFor(_type),
            title: _titleController.text.trim(),
            description: _descController.text.trim(),
            targetDate: deadline?.toIso8601String() ?? '',
            linkedModule: _category,
            measurableTarget: _measurableTarget(),
            milestonesJson: _milestones.isEmpty
                ? null
                : jsonEncode([
                    for (final m in _milestones)
                      {'title': m.title, 'date': m.date?.toIso8601String()},
                  ]),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
    await _loadGoals();

    if (mounted) {
      setState(() {
        _saving = false;
        _titleController.clear();
        _descController.clear();
        _targetController.clear();
        _unitController.clear();
        _milestones.clear();
        _deadline = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.lifeGoalCreated),
          backgroundColor: LifePalette.of(context).success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}

class _Milestone {
  final String title;
  final DateTime? date;
  const _Milestone({required this.title, this.date});
}

class _ActiveGoal {
  final String title;
  final String category;
  final double progress;
  final Color color;
  const _ActiveGoal({
    required this.title,
    required this.category,
    required this.progress,
    required this.color,
  });
}
