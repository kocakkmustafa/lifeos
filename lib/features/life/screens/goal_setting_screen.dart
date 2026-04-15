import 'package:flutter/material.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';

/// SMART goal setting screen with milestones and progress tracking.
class GoalSettingScreen extends StatefulWidget {
  const GoalSettingScreen({super.key});

  @override
  State<GoalSettingScreen> createState() => _GoalSettingScreenState();
}

class _GoalSettingScreenState extends State<GoalSettingScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _targetController = TextEditingController();
  final _unitController = TextEditingController();

  String _category = 'Saglik';
  String _type = 'Kisa Vadeli';
  String _priority = 'Orta';
  DateTime? _deadline;
  final List<_Milestone> _milestones = [];
  bool _saving = false;

  static const _categories = [
    ('Saglik', Icons.favorite_rounded, GlassTheme.healthColor),
    ('Finans', Icons.account_balance_wallet_rounded, GlassTheme.financeColor),
    ('Egitim', Icons.school_rounded, GlassTheme.educationColor),
    ('Kariyer', Icons.work_rounded, Color(0xFFFF922B)),
    ('Iliskiler', Icons.people_rounded, Color(0xFFF06595)),
    ('Kisisel Gelisim', Icons.auto_awesome_rounded, GlassTheme.lifeColor),
  ];

  static const _types = [
    ('Kisa Vadeli', '1-3 ay'),
    ('Orta Vadeli', '3-12 ay'),
    ('Uzun Vadeli', '1-5 yil'),
  ];

  static const _priorities = [
    ('Dusuk', GlassTheme.textTertiary),
    ('Orta', GlassTheme.info),
    ('Yuksek', GlassTheme.warning),
    ('Kritik', GlassTheme.error),
  ];

  // Demo active goals
  final List<_ActiveGoal> _activeGoals = [
    const _ActiveGoal(
        title: '10 km kosu',
        category: 'Saglik',
        progress: 0.6,
        color: GlassTheme.healthColor),
    const _ActiveGoal(
        title: 'Acil fon biriktir',
        category: 'Finans',
        progress: 0.35,
        color: GlassTheme.financeColor),
    const _ActiveGoal(
        title: 'Flutter kursu bitir',
        category: 'Egitim',
        progress: 0.8,
        color: GlassTheme.educationColor),
  ];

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
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Hedef Olustur',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              // ── Goal Info ──
              _sectionTitle('Hedef Bilgileri'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _textField('Baslik', _titleController,
                        hint: 'Hedefinin adi'),
                    const SizedBox(height: 12),
                    _textField('Aciklama', _descController,
                        hint: 'Hedefini detayli acikla', maxLines: 3),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Category ──
              _sectionTitle('Kategori'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _categories.map((c) {
                    final selected = _category == c.$1;
                    return GestureDetector(
                      onTap: () => setState(() => _category = c.$1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: selected
                              ? c.$3.withValues(alpha: 0.2)
                              : GlassTheme.cardGlass,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color:
                                selected ? c.$3 : GlassTheme.cardBorder,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(c.$2,
                                color: selected
                                    ? c.$3
                                    : GlassTheme.textTertiary,
                                size: 16),
                            const SizedBox(width: 6),
                            Text(
                              c.$1,
                              style: TextStyle(
                                color: selected
                                    ? c.$3
                                    : GlassTheme.textSecondary,
                                fontWeight: selected
                                    ? FontWeight.w700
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

              // ── Type ──
              _sectionTitle('Vade Tipi'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: _types.map((t) {
                    final selected = _type == t.$1;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _type = t.$1),
                        child: Container(
                          margin: EdgeInsets.only(
                              right: t != _types.last ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: selected
                                ? GlassTheme.primary.withValues(alpha: 0.2)
                                : GlassTheme.cardGlass,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? GlassTheme.primary
                                  : GlassTheme.cardBorder,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                t.$1,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: selected
                                      ? GlassTheme.primary
                                      : GlassTheme.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                t.$2,
                                style: TextStyle(
                                  color: selected
                                      ? GlassTheme.primary.withValues(alpha: 0.7)
                                      : GlassTheme.textTertiary,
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

              // ── Measurable Target ──
              _sectionTitle('Olculebilir Hedef'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: _textField('Hedef Deger', _targetController,
                          keyboardType: TextInputType.number, hint: '10'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _textField('Birim', _unitController,
                          hint: 'km, TL, kitap...'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Deadline ──
              _sectionTitle('Son Tarih'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate:
                          _deadline ?? DateTime.now().add(const Duration(days: 90)),
                      firstDate: DateTime.now(),
                      lastDate:
                          DateTime.now().add(const Duration(days: 365 * 5)),
                      builder: (ctx, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: GlassTheme.primary,
                            surface: GlassTheme.bgSecondary,
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (date != null) setState(() => _deadline = date);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 14),
                    decoration: BoxDecoration(
                      color: GlassTheme.cardGlass,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: GlassTheme.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_rounded,
                            color: GlassTheme.textTertiary, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          _deadline != null
                              ? '${_deadline!.day.toString().padLeft(2, '0')}/${_deadline!.month.toString().padLeft(2, '0')}/${_deadline!.year}'
                              : 'Tarih sec...',
                          style: TextStyle(
                            color: _deadline != null
                                ? GlassTheme.textPrimary
                                : GlassTheme.textTertiary,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ── Milestones ──
              _sectionTitle('Kilometre Taslari'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ..._milestones.asMap().entries.map((entry) {
                      final i = entry.key;
                      final m = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: GlassTheme.cardGlass,
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: GlassTheme.cardBorder),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: GlassTheme.primary
                                      .withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                        color: GlassTheme.primary,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(m.title,
                                        style: const TextStyle(
                                            color: GlassTheme.textPrimary,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                    if (m.date != null)
                                      Text(
                                        '${m.date!.day.toString().padLeft(2, '0')}/${m.date!.month.toString().padLeft(2, '0')}/${m.date!.year}',
                                        style: const TextStyle(
                                            color: GlassTheme.textTertiary,
                                            fontSize: 11),
                                      ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() => _milestones.removeAt(i));
                                },
                                child: const Icon(Icons.close_rounded,
                                    color: GlassTheme.textTertiary,
                                    size: 18),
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
                          color: GlassTheme.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color:
                                  GlassTheme.primary.withValues(alpha: 0.2)),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_rounded,
                                color: GlassTheme.primary, size: 18),
                            SizedBox(width: 6),
                            Text('Kilometre Tasi Ekle',
                                style: TextStyle(
                                    color: GlassTheme.primary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Priority ──
              _sectionTitle('Oncelik'),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: _priorities.map((p) {
                    final selected = _priority == p.$1;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _priority = p.$1),
                        child: Container(
                          margin: EdgeInsets.only(
                              right: p != _priorities.last ? 6 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? p.$2.withValues(alpha: 0.2)
                                : GlassTheme.cardGlass,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? p.$2
                                  : GlassTheme.cardBorder,
                              width: selected ? 1.5 : 1,
                            ),
                          ),
                          child: Text(
                            p.$1,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: selected
                                  ? p.$2
                                  : GlassTheme.textSecondary,
                              fontWeight: selected
                                  ? FontWeight.w700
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

              // ── Create Button ──
              GestureDetector(
                onTap: _saving ? null : _handleCreate,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: GlassTheme.primaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: GlassTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Hedef Olustur',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // ── Active Goals ──
              if (_activeGoals.isNotEmpty) ...[
                _sectionTitle('Aktif Hedefler'),
                const SizedBox(height: 8),
                ..._activeGoals.map((goal) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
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
                                  child: Text(goal.title,
                                      style: const TextStyle(
                                          color: GlassTheme.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14)),
                                ),
                                Text(
                                  '${(goal.progress * 100).toInt()}%',
                                  style: TextStyle(
                                    color: goal.color,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(goal.category,
                                style: const TextStyle(
                                    color: GlassTheme.textTertiary,
                                    fontSize: 11)),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: goal.progress,
                                backgroundColor:
                                    goal.color.withValues(alpha: 0.1),
                                valueColor: AlwaysStoppedAnimation(goal.color),
                                minHeight: 6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: GlassTheme.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _textField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    String? hint,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: GlassTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style:
              const TextStyle(color: GlassTheme.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
                color: GlassTheme.textTertiary, fontSize: 14),
            filled: true,
            fillColor: GlassTheme.cardGlass,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
              borderSide:
                  const BorderSide(color: GlassTheme.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _addMilestone() async {
    final titleCtrl = TextEditingController();
    DateTime? milestoneDate;

    final result = await showDialog<_Milestone>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: GlassTheme.bgElevated,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: GlassTheme.cardBorder),
          ),
          title: const Text('Kilometre Tasi',
              style: TextStyle(color: GlassTheme.textPrimary, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                style: const TextStyle(
                    color: GlassTheme.textPrimary, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Alt hedef adi',
                  hintStyle: const TextStyle(color: GlassTheme.textTertiary),
                  filled: true,
                  fillColor: GlassTheme.cardGlass,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: GlassTheme.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide:
                        const BorderSide(color: GlassTheme.cardBorder),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now()
                        .add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now()
                        .add(const Duration(days: 365 * 5)),
                    builder: (c, child) => Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                          primary: GlassTheme.primary,
                          surface: GlassTheme.bgSecondary,
                        ),
                      ),
                      child: child!,
                    ),
                  );
                  if (d != null) {
                    setDialogState(() => milestoneDate = d);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: GlassTheme.cardGlass,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: GlassTheme.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded,
                          color: GlassTheme.textTertiary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        milestoneDate != null
                            ? '${milestoneDate!.day.toString().padLeft(2, '0')}/${milestoneDate!.month.toString().padLeft(2, '0')}/${milestoneDate!.year}'
                            : 'Tarih sec (opsiyonel)',
                        style: TextStyle(
                          color: milestoneDate != null
                              ? GlassTheme.textPrimary
                              : GlassTheme.textTertiary,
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
              child: const Text('Iptal',
                  style: TextStyle(color: GlassTheme.textSecondary)),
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
              child: const Text('Ekle',
                  style: TextStyle(
                      color: GlassTheme.primary,
                      fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => _milestones.add(result));
    }
  }

  Future<void> _handleCreate() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lutfen bir hedef basligi girin'),
          backgroundColor: GlassTheme.error.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) {
      setState(() {
        _saving = false;
        _activeGoals.insert(
          0,
          _ActiveGoal(
            title: _titleController.text.trim(),
            category: _category,
            progress: 0.0,
            color: _categories
                .firstWhere((c) => c.$1 == _category)
                .$3,
          ),
        );
        _titleController.clear();
        _descController.clear();
        _targetController.clear();
        _unitController.clear();
        _milestones.clear();
        _deadline = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Hedef olusturuldu'),
          backgroundColor: GlassTheme.success.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
