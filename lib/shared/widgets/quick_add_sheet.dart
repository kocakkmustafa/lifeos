import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
                const Text(
                  'Hizli Ekle',
                  style: TextStyle(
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
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back_rounded,
                              color: GlassTheme.textSecondary, size: 16),
                          SizedBox(width: 4),
                          Text('Geri',
                              style: TextStyle(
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
                      : _buildGrid(),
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

  Widget _buildGrid() {
    final items = _quickAddItems;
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

  List<_QuickAddItem> get _quickAddItems => const [
        _QuickAddItem(
            key: 'water',
            label: 'Su',
            icon: Icons.water_drop_rounded,
            color: Color(0xFF4DABF7)),
        _QuickAddItem(
            key: 'meal',
            label: 'Yemek',
            icon: Icons.restaurant_rounded,
            color: Color(0xFFFF922B)),
        _QuickAddItem(
            key: 'medication',
            label: 'Ilac',
            icon: Icons.medication_rounded,
            color: Color(0xFFDA77F2)),
        _QuickAddItem(
            key: 'weight',
            label: 'Kilo',
            icon: Icons.monitor_weight_rounded,
            color: Color(0xFF51CF66)),
        _QuickAddItem(
            key: 'mood',
            label: 'Ruh Hali',
            icon: Icons.emoji_emotions_rounded,
            color: Color(0xFFFFD43B)),
        _QuickAddItem(
            key: 'sleep',
            label: 'Uyku',
            icon: Icons.bedtime_rounded,
            color: Color(0xFF748FFC)),
        _QuickAddItem(
            key: 'expense',
            label: 'Harcama',
            icon: Icons.shopping_cart_rounded,
            color: Color(0xFFFF6B6B)),
        _QuickAddItem(
            key: 'income',
            label: 'Gelir',
            icon: Icons.account_balance_wallet_rounded,
            color: Color(0xFF00D1B2)),
        _QuickAddItem(
            key: 'note',
            label: 'Not',
            icon: Icons.note_add_rounded,
            color: Color(0xFF8B949E)),
        _QuickAddItem(
            key: 'exercise',
            label: 'Egzersiz',
            icon: Icons.fitness_center_rounded,
            color: Color(0xFFF06595)),
        _QuickAddItem(
            key: 'steps',
            label: 'Adim',
            icon: Icons.directions_walk_rounded,
            color: Color(0xFF20C997)),
        _QuickAddItem(
            key: 'routine',
            label: 'Rutin',
            icon: Icons.checklist_rounded,
            color: Color(0xFFCE9FFC)),
      ];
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
  final String label;
  final Color color;

  // ignore: unused_element_parameter — `label` is part of the public API for
  // ad-hoc reuse from sibling sheets even when callers omit it today.
  const _SaveButton(
      {required this.onTap, this.label = 'Kaydet', this.color = GlassTheme.primary});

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
          label,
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
        const _FormHeader(
          title: 'Su Ekle',
          icon: Icons.water_drop_rounded,
          color: Color(0xFF4DABF7),
        ),
        const SizedBox(height: 16),
        const Text('Miktar sec:',
            style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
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
        const _FormHeader(
          title: 'Kilo Kaydet',
          icon: Icons.monitor_weight_rounded,
          color: Color(0xFF51CF66),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: 'Kilonuz (kg)',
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

  static const _moods = [
    ('😢', 'Cok Kotu'),
    ('😟', 'Kotu'),
    ('😐', 'Normal'),
    ('😊', 'Iyi'),
    ('😄', 'Harika'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FormHeader(
          title: 'Ruh Halin Nasil?',
          icon: Icons.emoji_emotions_rounded,
          color: Color(0xFFFFD43B),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(_moods.length, (i) {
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
                    Text(_moods[i].$1, style: const TextStyle(fontSize: 28)),
                    const SizedBox(height: 4),
                    Text(
                      _moods[i].$2,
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

  static const _categories = [
    'Yiyecek',
    'Ulasim',
    'Alisveris',
    'Fatura',
    'Saglik',
    'Egitim',
    'Eglence',
    'Diger',
  ];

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
        const _FormHeader(
          title: 'Harcama Ekle',
          icon: Icons.shopping_cart_rounded,
          color: Color(0xFFFF6B6B),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: 'Tutar (TL)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        const Text('Kategori:',
            style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories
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

  static const _categories = [
    'Maas',
    'Serbest',
    'Yatirim',
    'Hediye',
    'Iade',
    'Diger',
  ];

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
        const _FormHeader(
          title: 'Gelir Ekle',
          icon: Icons.account_balance_wallet_rounded,
          color: Color(0xFF00D1B2),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: 'Tutar (TL)',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        const SizedBox(height: 12),
        const Text('Kategori:',
            style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _categories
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
        const _FormHeader(
          title: 'Hizli Not',
          icon: Icons.note_add_rounded,
          color: Color(0xFF8B949E),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: 'Notunuzu yazin...',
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

  static const _qualityLabels = ['Cok Kotu', 'Kotu', 'Normal', 'Iyi', 'Harika'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FormHeader(
          title: 'Uyku Kaydet',
          icon: Icons.bedtime_rounded,
          color: Color(0xFF748FFC),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Sure:',
                style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
            Text(
              '${_hours.toStringAsFixed(1)} saat',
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
            const Text('Kalite:',
                style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
            Text(
              _qualityLabels[_quality.round() - 1],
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
  final Map<String, bool> _meds = {
    'Vitamin D': false,
    'Omega 3': false,
    'Multivitamin': false,
    'Probiyotik': false,
    'Demir': false,
    'Magnezyum': false,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FormHeader(
          title: 'Ilac Takibi',
          icon: Icons.medication_rounded,
          color: Color(0xFFDA77F2),
        ),
        const SizedBox(height: 16),
        const Text("Bugunun ilaclari:",
            style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        ..._meds.entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: GestureDetector(
                onTap: () => setState(() => _meds[e.key] = !e.value),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: e.value
                        ? const Color(0xFFDA77F2).withValues(alpha: 0.12)
                        : GlassTheme.cardGlass,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: e.value
                          ? const Color(0xFFDA77F2).withValues(alpha: 0.4)
                          : GlassTheme.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        e.value
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: e.value
                            ? const Color(0xFFDA77F2)
                            : GlassTheme.textTertiary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        e.key,
                        style: TextStyle(
                          color: e.value
                              ? GlassTheme.textPrimary
                              : GlassTheme.textSecondary,
                          fontWeight:
                              e.value ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )),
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

  static const _types = [
    'Kosu',
    'Yuruyus',
    'Agirlik',
    'Yoga',
    'Yuzme',
    'Bisiklet',
    'HIIT',
    'Pilates',
  ];

  @override
  void dispose() {
    _durationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FormHeader(
          title: 'Egzersiz Ekle',
          icon: Icons.fitness_center_rounded,
          color: Color(0xFFF06595),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _durationController,
          hint: 'Sure (dakika)',
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        const Text('Tur:',
            style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _types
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
        const _FormHeader(
          title: 'Adim Sayisi',
          icon: Icons.directions_walk_rounded,
          color: Color(0xFF20C997),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _controller,
          hint: 'Adim sayisi',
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
        const _FormHeader(
          title: 'Yemek Ekle',
          icon: Icons.restaurant_rounded,
          color: Color(0xFFFF922B),
        ),
        const SizedBox(height: 16),
        _inputField(
          controller: _nameController,
          hint: 'Yemek adi',
        ),
        const SizedBox(height: 10),
        _inputField(
          controller: _caloriesController,
          hint: 'Kalori (kcal)',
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
  final Map<String, bool> _routines = {
    'Sabah meditasyonu': false,
    'Kahvalti': false,
    'Egzersiz': false,
    'Kitap okuma': false,
    'Jurnal yazma': false,
    'Erken yatma': false,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _FormHeader(
          title: 'Gunluk Rutinler',
          icon: Icons.checklist_rounded,
          color: Color(0xFFCE9FFC),
        ),
        const SizedBox(height: 16),
        const Text("Bugunun rutinleri:",
            style: TextStyle(color: GlassTheme.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        ..._routines.entries.map((e) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: GestureDetector(
                onTap: () => setState(() => _routines[e.key] = !e.value),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: e.value
                        ? const Color(0xFFCE9FFC).withValues(alpha: 0.12)
                        : GlassTheme.cardGlass,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: e.value
                          ? const Color(0xFFCE9FFC).withValues(alpha: 0.4)
                          : GlassTheme.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        e.value
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: e.value
                            ? const Color(0xFFCE9FFC)
                            : GlassTheme.textTertiary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        e.key,
                        style: TextStyle(
                          color: e.value
                              ? GlassTheme.textPrimary
                              : GlassTheme.textSecondary,
                          fontWeight:
                              e.value ? FontWeight.w600 : FontWeight.w400,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )),
        const SizedBox(height: 12),
        _SaveButton(onTap: widget.onSave, color: const Color(0xFFCE9FFC)),
      ],
    );
  }
}
