import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

// ─── Category Data ──────────────────────────────────────────────────

class _CategoryItem {
  final String name;
  final IconData icon;

  const _CategoryItem(this.name, this.icon);
}

const _expenseCategories = [
  _CategoryItem('Yemek', Icons.restaurant),
  _CategoryItem('Market', Icons.shopping_cart),
  _CategoryItem('Ulaşım', Icons.directions_bus),
  _CategoryItem('Kira', Icons.home_outlined),
  _CategoryItem('Fatura', Icons.receipt_long),
  _CategoryItem('Eğlence', Icons.movie_outlined),
  _CategoryItem('Sağlık', Icons.local_hospital_outlined),
  _CategoryItem('Giyim', Icons.checkroom),
];

const _incomeCategories = [
  _CategoryItem('Maaş', Icons.account_balance),
  _CategoryItem('Freelance', Icons.laptop_mac),
  _CategoryItem('Yatırım', Icons.trending_up),
  _CategoryItem('Hediye', Icons.card_giftcard),
  _CategoryItem('İade', Icons.replay),
  _CategoryItem('Kira Geliri', Icons.apartment),
  _CategoryItem('Ek İş', Icons.work_outline),
  _CategoryItem('Diğer', Icons.more_horiz),
];

const _savingsCategories = [
  _CategoryItem('Acil Fon', Icons.shield_outlined),
  _CategoryItem('Yatırım', Icons.show_chart),
  _CategoryItem('Emeklilik', Icons.elderly),
  _CategoryItem('Tatil', Icons.flight),
  _CategoryItem('Ev', Icons.house_outlined),
  _CategoryItem('Araba', Icons.directions_car),
  _CategoryItem('Eğitim', Icons.school),
  _CategoryItem('Diğer', Icons.more_horiz),
];

// ─── Type Enum ──────────────────────────────────────────────────────

enum _TransactionType { gelir, gider, tasarruf }

extension _TransactionTypeExt on _TransactionType {
  String get label {
    switch (this) {
      case _TransactionType.gelir:
        return 'Gelir';
      case _TransactionType.gider:
        return 'Gider';
      case _TransactionType.tasarruf:
        return 'Tasarruf';
    }
  }

  Color get color {
    switch (this) {
      case _TransactionType.gelir:
        return const Color(0xFF51CF66);
      case _TransactionType.gider:
        return const Color(0xFFFF6B6B);
      case _TransactionType.tasarruf:
        return const Color(0xFF4DABF7);
    }
  }

  IconData get icon {
    switch (this) {
      case _TransactionType.gelir:
        return Icons.arrow_downward_rounded;
      case _TransactionType.gider:
        return Icons.arrow_upward_rounded;
      case _TransactionType.tasarruf:
        return Icons.savings_outlined;
    }
  }

  List<_CategoryItem> get categories {
    switch (this) {
      case _TransactionType.gelir:
        return _incomeCategories;
      case _TransactionType.gider:
        return _expenseCategories;
      case _TransactionType.tasarruf:
        return _savingsCategories;
    }
  }
}

// ─── Frequency Enum ─────────────────────────────────────────────────

const _frequencies = ['Günlük', 'Haftalık', 'Aylık', 'Yıllık'];

// ─── Recent Transaction Model ───────────────────────────────────────

class _RecentTransaction {
  final String category;
  final double amount;
  final _TransactionType type;
  final DateTime date;

  const _RecentTransaction({
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
  });
}

// ─── Screen ─────────────────────────────────────────────────────────

class FinanceQuickEntryScreen extends StatefulWidget {
  const FinanceQuickEntryScreen({super.key});

  @override
  State<FinanceQuickEntryScreen> createState() =>
      _FinanceQuickEntryScreenState();
}

class _FinanceQuickEntryScreenState extends State<FinanceQuickEntryScreen> {
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  _TransactionType _selectedType = _TransactionType.gider;
  String? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;
  String _recurringFrequency = 'Aylık';
  final List<_RecentTransaction> _recentTransactions = [];

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = double.tryParse(
        _amountController.text.replaceAll(',', '.').replaceAll(' ', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lütfen geçerli bir tutar girin'),
          backgroundColor: GlassTheme.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Lütfen bir kategori seçin'),
          backgroundColor: GlassTheme.warning,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    setState(() {
      _recentTransactions.insert(
        0,
        _RecentTransaction(
          category: _selectedCategory!,
          amount: amount,
          type: _selectedType,
          date: _selectedDate,
        ),
      );
      if (_recentTransactions.length > 5) {
        _recentTransactions.removeLast();
      }
      _amountController.clear();
      _noteController.clear();
      _selectedCategory = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            '${_selectedType.label} kaydedildi: ₺${amount.toStringAsFixed(2)}'),
        backgroundColor: _selectedType.color.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: _selectedType.color,
              surface: GlassTheme.bgSecondary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _selectedType.color;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Geri',
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white70, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Hızlı İşlem',
          style: TextStyle(
            color: GlassTheme.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // ── Amount Input ──
                _GlassCard(
                  child: Column(
                    children: [
                      Text('Tutar',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 13)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text('₺',
                                style: TextStyle(
                                    color: typeColor,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w300)),
                          ),
                          const SizedBox(width: 4),
                          SizedBox(
                            width: 200,
                            child: TextField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                    RegExp(r'[\d.,]')),
                              ],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: typeColor,
                                fontSize: 42,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1,
                              ),
                              decoration: InputDecoration(
                                hintText: '0.00',
                                hintStyle: TextStyle(
                                    color: typeColor.withValues(alpha: 0.3),
                                    fontSize: 42,
                                    fontWeight: FontWeight.w700),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Type Selector ──
                _GlassCard(
                  padding: const EdgeInsets.all(6),
                  child: Row(
                    children: _TransactionType.values.map((type) {
                      final selected = type == _selectedType;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() {
                            _selectedType = type;
                            _selectedCategory = null;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? type.color.withValues(alpha: 0.2)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              border: selected
                                  ? Border.all(
                                      color: type.color.withValues(alpha: 0.4))
                                  : null,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(type.icon,
                                    size: 16,
                                    color: selected
                                        ? type.color
                                        : GlassTheme.textTertiary),
                                const SizedBox(width: 6),
                                Text(
                                  type.label,
                                  style: TextStyle(
                                    color: selected
                                        ? type.color
                                        : GlassTheme.textTertiary,
                                    fontSize: 14,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w400,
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
                const SizedBox(height: 12),

                // ── Category Grid ──
                _GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Kategori',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: _selectedType.categories.length,
                        itemBuilder: (context, index) {
                          final cat = _selectedType.categories[index];
                          final selected = _selectedCategory == cat.name;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = cat.name),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                color: selected
                                    ? typeColor.withValues(alpha: 0.15)
                                    : Colors.white.withValues(alpha: 0.03),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? typeColor.withValues(alpha: 0.5)
                                      : Colors.white.withValues(alpha: 0.06),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(cat.icon,
                                      size: 22,
                                      color: selected
                                          ? typeColor
                                          : GlassTheme.textSecondary),
                                  const SizedBox(height: 6),
                                  Text(
                                    cat.name,
                                    style: TextStyle(
                                      color: selected
                                          ? typeColor
                                          : GlassTheme.textSecondary,
                                      fontSize: 11,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Date & Note ──
                _GlassCard(
                  child: Column(
                    children: [
                      // Date
                      GestureDetector(
                        onTap: _pickDate,
                        child: Row(
                          children: [
                            Icon(Icons.calendar_today,
                                size: 18, color: typeColor),
                            const SizedBox(width: 10),
                            Text(
                              DateFormat('d MMMM yyyy', 'tr_TR')
                                  .format(_selectedDate),
                              style: const TextStyle(
                                  color: GlassTheme.textPrimary, fontSize: 14),
                            ),
                            const Spacer(),
                            Icon(Icons.edit,
                                size: 14,
                                color:
                                    Colors.white.withValues(alpha: 0.3)),
                          ],
                        ),
                      ),
                      Divider(
                          color: Colors.white.withValues(alpha: 0.06),
                          height: 24),
                      // Note
                      TextField(
                        controller: _noteController,
                        style: const TextStyle(
                            color: GlassTheme.textPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Not ekle (isteğe bağlı)',
                          hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.3),
                              fontSize: 14),
                          prefixIcon: Icon(Icons.note_outlined,
                              size: 18, color: typeColor),
                          prefixIconConstraints: const BoxConstraints(
                              minWidth: 36, minHeight: 0),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // ── Recurring Toggle ──
                _GlassCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(Icons.repeat,
                              size: 18, color: typeColor),
                          const SizedBox(width: 10),
                          const Text('Tekrarlayan mı?',
                              style: TextStyle(
                                  color: GlassTheme.textPrimary,
                                  fontSize: 14)),
                          const Spacer(),
                          Switch.adaptive(
                            value: _isRecurring,
                            onChanged: (v) =>
                                setState(() => _isRecurring = v),
                            activeColor: typeColor,
                          ),
                        ],
                      ),
                      if (_isRecurring) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          children: _frequencies.map((f) {
                            final selected = f == _recurringFrequency;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _recurringFrequency = f),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 150),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? typeColor.withValues(alpha: 0.2)
                                      : Colors.white
                                          .withValues(alpha: 0.04),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: selected
                                        ? typeColor
                                            .withValues(alpha: 0.5)
                                        : Colors.white
                                            .withValues(alpha: 0.08),
                                  ),
                                ),
                                child: Text(
                                  f,
                                  style: TextStyle(
                                    color: selected
                                        ? typeColor
                                        : GlassTheme.textSecondary,
                                    fontSize: 13,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ── Save Button ──
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: typeColor,
                      foregroundColor: GlassTheme.bgPrimary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: const Text('Kaydet',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Recent Transactions ──
                if (_recentTransactions.isNotEmpty) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Son İşlemler',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.5),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5)),
                  ),
                  const SizedBox(height: 10),
                  ..._recentTransactions.map((tx) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _GlassCard(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color:
                                      tx.type.color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(tx.type.icon,
                                    size: 16, color: tx.type.color),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(tx.category,
                                        style: const TextStyle(
                                            color: GlassTheme.textPrimary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500)),
                                    Text(
                                        DateFormat('d MMM, HH:mm', 'tr_TR')
                                            .format(tx.date),
                                        style: TextStyle(
                                            color: Colors.white
                                                .withValues(alpha: 0.4),
                                            fontSize: 11)),
                                  ],
                                ),
                              ),
                              Text(
                                '${tx.type == _TransactionType.gider ? '-' : '+'}₺${tx.amount.toStringAsFixed(2)}',
                                style: TextStyle(
                                    color: tx.type.color,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      )),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Glass Card ─────────────────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: const Color(0xFF101014).withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
