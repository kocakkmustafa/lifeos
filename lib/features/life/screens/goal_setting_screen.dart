import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/life/goals` — Claude Design V2.
///
/// SMART hedef oluşturma ekranı. Kategori, vade, ölçüt, son tarih,
/// kilometre taşları ve öncelik seçimi + aktif hedef listesi.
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

  String _category = 'Sağlık';
  String _type = 'Kısa Vadeli';
  String _priority = 'Orta';
  DateTime? _deadline;
  final List<_Milestone> _milestones = [];
  bool _saving = false;

  static const _categories = [
    ('Sağlık', Icons.favorite_rounded, LifeTokens.domainHealth),
    ('Finans', Icons.account_balance_wallet_rounded, LifeTokens.domainFinance),
    ('Eğitim', Icons.school_rounded, LifeTokens.domainEducation),
    ('Kariyer', Icons.work_rounded, LifeTokens.warning),
    ('İlişkiler', Icons.people_rounded, LifeTokens.domainLife),
    ('Kişisel Gelişim', Icons.auto_awesome_rounded, LifeTokens.accent),
  ];

  static const _types = [
    ('Kısa Vadeli', '1-3 ay'),
    ('Orta Vadeli', '3-12 ay'),
    ('Uzun Vadeli', '1-5 yıl'),
  ];

  static const _priorities = [
    ('Düşük', LifeTokens.inkTertiary),
    ('Orta', LifeTokens.accent),
    ('Yüksek', LifeTokens.warning),
    ('Kritik', LifeTokens.danger),
  ];

  // Demo aktif hedefler
  final List<_ActiveGoal> _activeGoals = [
    const _ActiveGoal(
        title: '10 km koşu',
        category: 'Sağlık',
        progress: 0.6,
        color: LifeTokens.domainHealth),
    const _ActiveGoal(
        title: 'Acil fon biriktir',
        category: 'Finans',
        progress: 0.35,
        color: LifeTokens.domainFinance),
    const _ActiveGoal(
        title: 'Flutter kursu bitir',
        category: 'Eğitim',
        progress: 0.8,
        color: LifeTokens.domainEducation),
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
    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'Yaşam · Hedefler'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Hedef Oluştur',
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 4),
          Text('SMART hedef tanımla',
              style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space5),

          // ── Hedef Bilgileri ──
          _sectionTitle(context, 'Hedef Bilgileri'),
          const SizedBox(height: 8),
          _flatCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _textField('Başlık', _titleController, hint: 'Hedefinin adı'),
                const SizedBox(height: 12),
                _textField('Açıklama', _descController,
                    hint: 'Hedefini detaylı açıkla', maxLines: 3),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Kategori ──
          _sectionTitle(context, 'Kategori'),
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
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected
                          ? c.$3.withValues(alpha: 0.12)
                          : LifeTokens.bgPrimary,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? c.$3 : LifeTokens.line,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(c.$2,
                            color: selected ? c.$3 : LifeTokens.inkTertiary,
                            size: 16),
                        const SizedBox(width: 6),
                        Text(
                          c.$1,
                          style: LifeType.body(context).copyWith(
                            color:
                                selected ? c.$3 : LifeTokens.inkSecondary,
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
          _sectionTitle(context, 'Vade Tipi'),
          const SizedBox(height: 8),
          _flatCard(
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
                            ? LifeTokens.accent.withValues(alpha: 0.12)
                            : LifeTokens.bgPrimary,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? LifeTokens.accent
                              : LifeTokens.line,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            t.$1,
                            textAlign: TextAlign.center,
                            style: LifeType.body(context).copyWith(
                              color: selected
                                  ? LifeTokens.accent
                                  : LifeTokens.inkSecondary,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            t.$2,
                            style: LifeType.caption(context).copyWith(
                              color: selected
                                  ? LifeTokens.accent.withValues(alpha: 0.7)
                                  : LifeTokens.inkTertiary,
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
          _sectionTitle(context, 'Ölçülebilir Hedef'),
          const SizedBox(height: 8),
          _flatCard(
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _textField('Hedef Değer', _targetController,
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

          // ── Son Tarih ──
          _sectionTitle(context, 'Son Tarih'),
          const SizedBox(height: 8),
          _flatCard(
            child: GestureDetector(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _deadline ??
                      DateTime.now().add(const Duration(days: 90)),
                  firstDate: DateTime.now(),
                  lastDate:
                      DateTime.now().add(const Duration(days: 365 * 5)),
                );
                if (date != null) setState(() => _deadline = date);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: LifeTokens.bgPrimary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: LifeTokens.line),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.event_rounded,
                        color: LifeTokens.inkTertiary, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      _deadline != null
                          ? '${_deadline!.day.toString().padLeft(2, '0')}/${_deadline!.month.toString().padLeft(2, '0')}/${_deadline!.year}'
                          : 'Tarih seç...',
                      style: LifeType.body(context).copyWith(
                        color: _deadline != null
                            ? LifeTokens.inkPrimary
                            : LifeTokens.inkTertiary,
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
          _sectionTitle(context, 'Kilometre Taşları'),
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
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: LifeTokens.bgPrimary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: LifeTokens.line),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: LifeTokens.accent
                                  .withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: LifeType.numCaption(context).copyWith(
                                  color: LifeTokens.accent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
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
                                    style:
                                        LifeType.body(context).copyWith(
                                      color: LifeTokens.inkPrimary,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    )),
                                if (m.date != null)
                                  Text(
                                    '${m.date!.day.toString().padLeft(2, '0')}/${m.date!.month.toString().padLeft(2, '0')}/${m.date!.year}',
                                    style: LifeType.caption(context)
                                        .copyWith(
                                      color: LifeTokens.inkTertiary,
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
                            child: const Icon(Icons.close_rounded,
                                color: LifeTokens.inkTertiary, size: 18),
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
                      color: LifeTokens.accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color:
                              LifeTokens.accent.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_rounded,
                            color: LifeTokens.accent, size: 18),
                        const SizedBox(width: 6),
                        Text('Kilometre Taşı Ekle',
                            style: LifeType.body(context).copyWith(
                              color: LifeTokens.accent,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Öncelik ──
          _sectionTitle(context, 'Öncelik'),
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
                          right: p != _priorities.last ? 6 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? p.$2.withValues(alpha: 0.12)
                            : LifeTokens.bgPrimary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected ? p.$2 : LifeTokens.line,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        p.$1,
                        textAlign: TextAlign.center,
                        style: LifeType.body(context).copyWith(
                          color: selected ? p.$2 : LifeTokens.inkSecondary,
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
                backgroundColor: LifeTokens.accent,
                foregroundColor: LifeTokens.bgPrimary,
                disabledBackgroundColor:
                    LifeTokens.accent.withValues(alpha: 0.5),
                disabledForegroundColor: LifeTokens.bgPrimary,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: LifeTokens.bgPrimary,
                      ),
                    )
                  : Text(
                      'Hedef Oluştur',
                      style: LifeType.body(context).copyWith(
                        color: LifeTokens.bgPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 32),

          // ── Aktif Hedefler ──
          if (_activeGoals.isNotEmpty) ...[
            _sectionTitle(context, 'Aktif Hedefler'),
            const SizedBox(height: 8),
            ..._activeGoals.map((goal) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: LifeTokens.bgInset,
                      borderRadius:
                          BorderRadius.circular(LifeTokens.radiusCard),
                      border: Border.all(color: LifeTokens.line),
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
                              child: Text(goal.title,
                                  style: LifeType.body(context).copyWith(
                                    color: LifeTokens.inkPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  )),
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
                        Text(goal.category,
                            style: LifeType.caption(context).copyWith(
                              color: LifeTokens.inkTertiary,
                              fontSize: 11,
                            )),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: goal.progress,
                            backgroundColor:
                                goal.color.withValues(alpha: 0.12),
                            valueColor:
                                AlwaysStoppedAnimation(goal.color),
                            minHeight: 4,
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
    );
  }

  // ── Yardımcılar ──

  Widget _sectionTitle(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4.0),
      child: Text(
        text.toUpperCase(),
        style: LifeType.sectionLabel(context),
      ),
    );
  }

  Widget _flatCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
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
    return Builder(builder: (context) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: LifeType.caption(context).copyWith(
                color: LifeTokens.inkSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              )),
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: LifeType.body(context).copyWith(
                color: LifeTokens.inkPrimary, fontSize: 15),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: LifeType.body(context).copyWith(
                  color: LifeTokens.inkTertiary, fontSize: 14),
              filled: true,
              fillColor: LifeTokens.bgPrimary,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: LifeTokens.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: LifeTokens.line),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide:
                    const BorderSide(color: LifeTokens.accent, width: 1.5),
              ),
            ),
          ),
        ],
      );
    });
  }

  void _addMilestone() async {
    final titleCtrl = TextEditingController();
    DateTime? milestoneDate;

    final result = await showDialog<_Milestone>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: LifeTokens.bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
            side: const BorderSide(color: LifeTokens.line),
          ),
          title: Text('Kilometre Taşı',
              style: LifeType.h2(context).copyWith(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                style: LifeType.body(context).copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Alt hedef adı',
                  hintStyle: LifeType.body(context).copyWith(
                      color: LifeTokens.inkTertiary, fontSize: 14),
                  filled: true,
                  fillColor: LifeTokens.bgInset,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: LifeTokens.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        const BorderSide(color: LifeTokens.line),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate:
                        DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate:
                        DateTime.now().add(const Duration(days: 365 * 5)),
                  );
                  if (d != null) {
                    setDialogState(() => milestoneDate = d);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: LifeTokens.bgInset,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: LifeTokens.line),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_rounded,
                          color: LifeTokens.inkTertiary, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        milestoneDate != null
                            ? '${milestoneDate!.day.toString().padLeft(2, '0')}/${milestoneDate!.month.toString().padLeft(2, '0')}/${milestoneDate!.year}'
                            : 'Tarih seç (opsiyonel)',
                        style: LifeType.body(context).copyWith(
                          color: milestoneDate != null
                              ? LifeTokens.inkPrimary
                              : LifeTokens.inkTertiary,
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
              child: Text('İptal',
                  style: LifeType.body(context).copyWith(
                      color: LifeTokens.inkSecondary)),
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
              child: Text('Ekle',
                  style: LifeType.body(context).copyWith(
                    color: LifeTokens.accent,
                    fontWeight: FontWeight.w700,
                  )),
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
          content: const Text('Lütfen bir hedef başlığı girin'),
          backgroundColor: LifeTokens.danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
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
            color:
                _categories.firstWhere((c) => c.$1 == _category).$3,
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
          content: const Text('Hedef oluşturuldu'),
          backgroundColor: LifeTokens.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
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
