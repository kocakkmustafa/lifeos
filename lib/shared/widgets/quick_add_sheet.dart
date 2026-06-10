import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Universal quick-add bottom sheet for fast data entry from any screen.
class QuickAddSheet extends StatefulWidget {
  const QuickAddSheet({super.key});

  /// Show the quick-add sheet as a modal bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QuickAddSheet(),
    );
  }

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet>
    with SingleTickerProviderStateMixin {
  String? _activeForm;
  bool _showSuccess = false;
  late AnimationController _successController;
  late Animation<double> _successAnimation;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _successAnimation = CurvedAnimation(
      parent: _successController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _successController.dispose();
    super.dispose();
  }

  void _showSuccessFeedback() {
    setState(() => _showSuccess = true);
    _successController.forward(from: 0);
    HapticFeedback.mediumImpact();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _showSuccess = false;
          _activeForm = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: GlassTheme.bgSecondary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(
          top: BorderSide(color: GlassTheme.cardBorder, width: 1),
          left: BorderSide(color: GlassTheme.cardBorder, width: 1),
          right: BorderSide(color: GlassTheme.cardBorder, width: 1),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 8),
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: GlassTheme.textTertiary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded,
                    color: GlassTheme.primary, size: 22),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.miscQuickAddTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: GlassTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                if (_activeForm != null)
                  GestureDetector(
                    onTap: () => setState(() => _activeForm = null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: GlassTheme.cardGlass,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: GlassTheme.cardBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.arrow_back_rounded,
                              color: GlassTheme.textSecondary, size: 16),
                          const SizedBox(width: 4),
                          Text(AppLocalizations.of(context)!.miscQuickAddBack,
                              style: const TextStyle(
                                  color: GlassTheme.textSecondary,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: GlassTheme.cardBorder),
          // Content
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: 16 + bottomPadding,
              ),
              child: _showSuccess
                  ? _buildSuccessOverlay()
                  : _activeForm != null
                      ? _buildMiniForm(_activeForm!)
                      : _buildGrid(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return AnimatedBuilder(
      animation: _successAnimation,
      builder: (context, child) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Transform.scale(
              scale: _successAnimation.value,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: GlassTheme.success.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: GlassTheme.success.withValues(alpha: 0.3)),
                ),
                child: const Icon(Icons.check_rounded,
                    color: GlassTheme.success, size: 40),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildGrid(BuildContext context) {
    final items = _quickAddItems(context);
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.0,
      children: items.map((item) => _buildGridItem(item)).toList(),
    );
  }

  Widget _buildGridItem(_QuickAddItem item) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _activeForm = item.key);
      },
      child: Container(
        decoration: BoxDecoration(
          color: item.color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: item.color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: item.color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: item.color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              item.label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: item.color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniForm(String key) {
    switch (key) {
      case 'water':
        return _WaterForm(onSave: _showSuccessFeedback);
      case 'meal':
        return _MealForm(onSave: _showSuccessFeedback);
      case 'medication':
        return _MedicationForm(onSave: _showSuccessFeedback);
      case 'weight':
        return _WeightForm(onSave: _showSuccessFeedback);
      case 'mood':
        return _MoodForm(onSave: _showSuccessFeedback);
      case 'sleep':
        return _SleepForm(onSave: _showSuccessFeedback);
      case 'expense':
        return _ExpenseForm(onSave: _showSuccessFeedback);
      case 'income':
        return _IncomeForm(onSave: _showSuccessFeedback);
      case 'note':
        return _NoteForm(onSave: _showSuccessFeedback);
      case 'exercise':
        return _ExerciseForm(onSave: _showSuccessFeedback);
      case 'steps':
        return _StepsForm(onSave: _showSuccessFeedback);
      case 'routine':
        return _RoutineForm(onSave: _showSuccessFeedback);
      default:
        return const SizedBox.shrink();
    }
  }

  List<_QuickAddItem> _quickAddItems(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      _QuickAddItem(
          key: 'water',
          label: l10n.miscQuickAddWater,
          icon: Icons.water_drop_rounded,
          color: const Color(0xFF4DABF7)),
      _QuickAddItem(
          key: 'meal',
          label: l10n.miscQuickAddMeal,
          icon: Icons.restaurant_rounded,
          color: const Color(0xFFFF922B)),
      _QuickAddItem(
          key: 'medication',
          label: l10n.miscQuickAddMedication,
          icon: Icons.medication_rounded,
          color: const Color(0xFFDA77F2)),
      _QuickAddItem(
          key: 'weight',
          label: l10n.miscQuickAddWeight,
          icon: Icons.monitor_weight_rounded,
          color: const Color(0xFF51CF66)),
      _QuickAddItem(
          key: 'mood',
          label: l10n.miscQuickAddMood,
          icon: Icons.emoji_emotions_rounded,
          color: const Color(0xFFFFD43B)),
      _QuickAddItem(
          key: 'sleep',
          label: l10n.miscQuickAddSleep,
          icon: Icons.bedtime_rounded,
          color: const Color(0xFF748FFC)),
      _QuickAddItem(
          key: 'expense',
          label: l10n.miscQuickAddExpense,
          icon: Icons.shopping_cart_rounded,
          color: const Color(0xFFFF6B6B)),
      _QuickAddItem(
          key: 'income',
          label: l10n.miscQuickAddIncome,
          icon: Icons.account_balance_wallet_rounded,
          color: const Color(0xFF00D1B2)),
      _QuickAddItem(
          key: 'note',
          label: l10n.miscQuickAddNote,
          icon: Icons.note_add_rounded,
          color: const Color(0xFF8B949E)),
      _QuickAddItem(
          key: 'exercise',
          label: l10n.miscQuickAddExercise,
          icon: Icons.fitness_center_rounded,
          color: const Color(0xFFF06595)),
      _QuickAddItem(
          key: 'steps',
          label: l10n.miscQuickAddSteps,
          icon: Icons.directions_walk_rounded,
          color: const Color(0xFF20C997)),
      _QuickAddItem(
          key: 'routine',
          label: l10n.miscQuickAddRoutine,
          icon: Icons.checklist_rounded,
          color: const Color(0xFFCE9FFC)),
    ];
  }
}

class _QuickAddItem {
  final String key;
  final String label;
  final IconData icon;
  final Color color;

  const _QuickAddItem({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
  });
}

// ── Mini Forms ──────────────────────────────────────────────────────────────

class _FormHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;

  const _FormHeader(
      {required this.title, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }
}

class _SaveButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color color;

  const _SaveButton(
      {required this.onTap, this.color = GlassTheme.primary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withValues(alpha: 0.7)],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          AppLocalizations.of(context)!.miscQuickAddSave,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _QuickChip({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : GlassTheme.cardGlass,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : GlassTheme.cardBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : GlassTheme.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

Widget _inputField({
  required TextEditingController controller,
  required String hint,
  TextInputType? keyboardType,
  int maxLines = 1,
}) {
  return TextField(
    controller: controller,
    keyboardType: keyboardType,
    maxLines: maxLines,
    style: const TextStyle(color: GlassTheme.textPrimary, fontSize: 15),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle:
          const TextStyle(color: GlassTheme.textTertiary, fontSize: 14),
      filled: true,
      fillColor: GlassTheme.cardGlass,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GlassTheme.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GlassTheme.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: GlassTheme.primary, width: 1.5),
      ),
    ),
  );
}

// ── Water Form ──

class _WaterForm extends StatelessWidget {
  final VoidCallback onSave;
  const _WaterForm({required this.onSave});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: AppLocalizations.of(context)!.miscWaterFormTitle,
          icon: Icons.water_drop_rounded,
          color: const Color(0xFF4DABF7),
        ),
        const SizedBox(height: 16),
        Text(AppLocalizations.of(context)!.miscWaterFormSelectAmount,
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 12),
        Row(
          children: [
            _waterButton('+250 ml', const Color(0xFF4DABF7)),
            const SizedBox(width: 10),
            _waterButton('+500 ml', const Color(0xFF339AF0)),
            const SizedBox(width: 10),
            _waterButton('+1000 ml', const Color(0xFF1C7ED6)),
          ],
        ),
      ],
    );
  }

  Widget _waterButton(String label, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: onSave,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

// ── Weight Form ──

class _WeightForm extends StatefulWidget {
  final VoidCallback onSave;
  const _WeightForm({required this.onSave});

  @override
  State<_WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<_WeightForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: AppLocalizations.of(context)!.miscWeightFormTitle,
          icon: Icons.monitor_weight_rounded,
          color: const Color(0xFF51CF66),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: AppLocalizations.of(context)!.miscWeightFormHint,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFF51CF66)),
      ],
    );
  }
}

// ── Mood Form ──

class _MoodForm extends StatefulWidget {
  final VoidCallback onSave;
  const _MoodForm({required this.onSave});

  @override
  State<_MoodForm> createState() => _MoodFormState();
}

class _MoodFormState extends State<_MoodForm> {
  int? _selectedMood;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final moods = <(String, String)>[
      ('😢', l10n.miscMoodVeryBad),
      ('😟', l10n.miscMoodBad),
      ('😐', l10n.miscMoodNormal),
      ('😊', l10n.miscMoodGood),
      ('😄', l10n.miscMoodGreat),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscMoodFormTitle,
          icon: Icons.emoji_emotions_rounded,
          color: const Color(0xFFFFD43B),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(moods.length, (i) {
            final selected = _selectedMood == i;
            return GestureDetector(
              onTap: () => setState(() => _selectedMood = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFFFD43B).withValues(alpha: 0.2)
                      : GlassTheme.cardGlass,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected
                        ? const Color(0xFFFFD43B)
                        : GlassTheme.cardBorder,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(moods[i].$1, style: const TextStyle(fontSize: 28)),
                    const SizedBox(height: 4),
                    Text(
                      moods[i].$2,
                      style: TextStyle(
                        fontSize: 10,
                        color: selected
                            ? const Color(0xFFFFD43B)
                            : GlassTheme.textTertiary,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),
        _SaveButton(
          onTap: _selectedMood != null ? widget.onSave : () {},
          color: _selectedMood != null
              ? const Color(0xFFFFD43B)
              : GlassTheme.textTertiary,
        ),
      ],
    );
  }
}

// ── Expense Form ──

class _ExpenseForm extends StatefulWidget {
  final VoidCallback onSave;
  const _ExpenseForm({required this.onSave});

  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  final _controller = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = <String>[
      l10n.miscExpenseCatFood,
      l10n.miscExpenseCatTransport,
      l10n.miscExpenseCatShopping,
      l10n.miscExpenseCatBill,
      l10n.miscExpenseCatHealth,
      l10n.miscExpenseCatEducation,
      l10n.miscExpenseCatEntertainment,
      l10n.miscCategoryOther,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscExpenseFormTitle,
          icon: Icons.shopping_cart_rounded,
          color: const Color(0xFFFF6B6B),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: l10n.miscAmountTryHint,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        Text(l10n.miscCategoryLabel,
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories
              .map((c) => _QuickChip(
                    label: c,
                    selected: _selectedCategory == c,
                    color: const Color(0xFFFF6B6B),
                    onTap: () => setState(() => _selectedCategory = c),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFFFF6B6B)),
      ],
    );
  }
}

// ── Income Form ──

class _IncomeForm extends StatefulWidget {
  final VoidCallback onSave;
  const _IncomeForm({required this.onSave});

  @override
  State<_IncomeForm> createState() => _IncomeFormState();
}

class _IncomeFormState extends State<_IncomeForm> {
  final _controller = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final categories = <String>[
      l10n.miscIncomeCatSalary,
      l10n.miscIncomeCatFreelance,
      l10n.miscIncomeCatInvestment,
      l10n.miscIncomeCatGift,
      l10n.miscIncomeCatRefund,
      l10n.miscCategoryOther,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscIncomeFormTitle,
          icon: Icons.account_balance_wallet_rounded,
          color: const Color(0xFF00D1B2),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: l10n.miscAmountTryHint,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        Text(l10n.miscCategoryLabel,
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories
              .map((c) => _QuickChip(
                    label: c,
                    selected: _selectedCategory == c,
                    color: const Color(0xFF00D1B2),
                    onTap: () => setState(() => _selectedCategory = c),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFF00D1B2)),
      ],
    );
  }
}

// ── Note Form ──

class _NoteForm extends StatefulWidget {
  final VoidCallback onSave;
  const _NoteForm({required this.onSave});

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: AppLocalizations.of(context)!.miscNoteFormTitle,
          icon: Icons.note_add_rounded,
          color: const Color(0xFF8B949E),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: AppLocalizations.of(context)!.miscNoteFormHint,
          maxLines: 4,
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFF8B949E)),
      ],
    );
  }
}

// ── Sleep Form ──

class _SleepForm extends StatefulWidget {
  final VoidCallback onSave;
  const _SleepForm({required this.onSave});

  @override
  State<_SleepForm> createState() => _SleepFormState();
}

class _SleepFormState extends State<_SleepForm> {
  double _hours = 7.0;
  double _quality = 3.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final qualityLabels = <String>[
      l10n.miscMoodVeryBad,
      l10n.miscMoodBad,
      l10n.miscMoodNormal,
      l10n.miscMoodGood,
      l10n.miscMoodGreat,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscSleepFormTitle,
          icon: Icons.bedtime_rounded,
          color: const Color(0xFF748FFC),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.miscSleepDurationLabel,
                style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
            Text(
              l10n.miscSleepHoursValue(_hours.toStringAsFixed(1)),
              style: const TextStyle(
                color: Color(0xFF748FFC),
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
        Slider(
          value: _hours,
          min: 0,
          max: 14,
          divisions: 28,
          activeColor: const Color(0xFF748FFC),
          inactiveColor: const Color(0xFF748FFC).withValues(alpha: 0.15),
          onChanged: (v) => setState(() => _hours = v),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.miscSleepQualityLabel,
                style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
            Text(
              qualityLabels[_quality.round() - 1],
              style: const TextStyle(
                color: Color(0xFF748FFC),
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
        Slider(
          value: _quality,
          min: 1,
          max: 5,
          divisions: 4,
          activeColor: const Color(0xFF748FFC),
          inactiveColor: const Color(0xFF748FFC).withValues(alpha: 0.15),
          onChanged: (v) => setState(() => _quality = v),
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFF748FFC)),
      ],
    );
  }
}

// ── Medication Form ──

class _MedicationForm extends StatefulWidget {
  final VoidCallback onSave;
  const _MedicationForm({required this.onSave});

  @override
  State<_MedicationForm> createState() => _MedicationFormState();
}

class _MedicationFormState extends State<_MedicationForm> {
  final List<bool> _checked = List<bool>.filled(6, false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final medLabels = <String>[
      l10n.miscMedVitaminD,
      l10n.miscMedOmega3,
      l10n.miscMedMultivitamin,
      l10n.miscMedProbiotic,
      l10n.miscMedIron,
      l10n.miscMedMagnesium,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscMedicationFormTitle,
          icon: Icons.medication_rounded,
          color: const Color(0xFFDA77F2),
        ),
        const SizedBox(height: 16),
        Text(l10n.miscMedicationTodayLabel,
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        ...List.generate(medLabels.length, (i) {
          final checked = _checked[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GestureDetector(
              onTap: () => setState(() => _checked[i] = !checked),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: checked
                      ? const Color(0xFFDA77F2).withValues(alpha: 0.12)
                      : GlassTheme.cardGlass,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: checked
                        ? const Color(0xFFDA77F2).withValues(alpha: 0.4)
                        : GlassTheme.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      checked
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: checked
                          ? const Color(0xFFDA77F2)
                          : GlassTheme.textTertiary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      medLabels[i],
                      style: TextStyle(
                        color: checked
                            ? GlassTheme.textPrimary
                            : GlassTheme.textSecondary,
                        fontWeight:
                            checked ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFFDA77F2)),
      ],
    );
  }
}

// ── Exercise Form ──

class _ExerciseForm extends StatefulWidget {
  final VoidCallback onSave;
  const _ExerciseForm({required this.onSave});

  @override
  State<_ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<_ExerciseForm> {
  final _durationController = TextEditingController();
  String? _selectedType;

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final types = <String>[
      l10n.miscExerciseRunning,
      l10n.miscExerciseWalking,
      l10n.miscExerciseWeights,
      l10n.miscExerciseYoga,
      l10n.miscExerciseSwimming,
      l10n.miscExerciseCycling,
      'HIIT',
      l10n.miscExercisePilates,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscExerciseFormTitle,
          icon: Icons.fitness_center_rounded,
          color: const Color(0xFFF06595),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _durationController,
          hint: l10n.miscExerciseDurationHint,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        Text(l10n.miscExerciseTypeLabel,
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: types
              .map((t) => _QuickChip(
                    label: t,
                    selected: _selectedType == t,
                    color: const Color(0xFFF06595),
                    onTap: () => setState(() => _selectedType = t),
                  ))
              .toList(),
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFFF06595)),
      ],
    );
  }
}

// ── Steps Form ──

class _StepsForm extends StatefulWidget {
  final VoidCallback onSave;
  const _StepsForm({required this.onSave});

  @override
  State<_StepsForm> createState() => _StepsFormState();
}

class _StepsFormState extends State<_StepsForm> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: AppLocalizations.of(context)!.miscStepsFormTitle,
          icon: Icons.directions_walk_rounded,
          color: const Color(0xFF20C997),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: AppLocalizations.of(context)!.miscStepsFormHint,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFF20C997)),
      ],
    );
  }
}

// ── Meal Form ──

class _MealForm extends StatefulWidget {
  final VoidCallback onSave;
  const _MealForm({required this.onSave});

  @override
  State<_MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<_MealForm> {
  final _nameController = TextEditingController();
  final _caloriesController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: AppLocalizations.of(context)!.miscMealFormTitle,
          icon: Icons.restaurant_rounded,
          color: const Color(0xFFFF922B),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _nameController,
          hint: AppLocalizations.of(context)!.miscMealNameHint,
        ),
        const SizedBox(height: 10),
        _inputField(
          controller: _caloriesController,
          hint: AppLocalizations.of(context)!.miscMealCaloriesHint,
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFFFF922B)),
      ],
    );
  }
}

// ── Routine Form ──

class _RoutineForm extends StatefulWidget {
  final VoidCallback onSave;
  const _RoutineForm({required this.onSave});

  @override
  State<_RoutineForm> createState() => _RoutineFormState();
}

class _RoutineFormState extends State<_RoutineForm> {
  final List<bool> _checked = List<bool>.filled(6, false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final routineLabels = <String>[
      l10n.miscRoutineMorningMeditation,
      l10n.miscRoutineBreakfast,
      l10n.miscRoutineExercise,
      l10n.miscRoutineReading,
      l10n.miscRoutineJournaling,
      l10n.miscRoutineEarlySleep,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormHeader(
          title: l10n.miscRoutineFormTitle,
          icon: Icons.checklist_rounded,
          color: const Color(0xFFCE9FFC),
        ),
        const SizedBox(height: 16),
        Text(l10n.miscRoutineTodayLabel,
            style: const TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        ...List.generate(routineLabels.length, (i) {
          final checked = _checked[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GestureDetector(
              onTap: () => setState(() => _checked[i] = !checked),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: checked
                      ? const Color(0xFFCE9FFC).withValues(alpha: 0.12)
                      : GlassTheme.cardGlass,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: checked
                        ? const Color(0xFFCE9FFC).withValues(alpha: 0.4)
                        : GlassTheme.cardBorder,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      checked
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: checked
                          ? const Color(0xFFCE9FFC)
                          : GlassTheme.textTertiary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      routineLabels[i],
                      style: TextStyle(
                        color: checked
                            ? GlassTheme.textPrimary
                            : GlassTheme.textSecondary,
                        fontWeight:
                            checked ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFFCE9FFC)),
      ],
    );
  }
}
