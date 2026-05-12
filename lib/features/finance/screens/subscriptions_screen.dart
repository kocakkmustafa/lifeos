import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

// ─── Data Models ────────────────────────────────────────────────────

class _SubscriptionCategory {
  final String name;
  final IconData icon;
  final Color color;

  const _SubscriptionCategory(this.name, this.icon, this.color);
}

const _subscriptionCategories = [
  _SubscriptionCategory('Streaming', Icons.play_circle_outline, Color(0xFFFF6B6B)),
  _SubscriptionCategory('Yazılım', Icons.code, Color(0xFF4DABF7)),
  _SubscriptionCategory('Spor', Icons.fitness_center, Color(0xFF51CF66)),
  _SubscriptionCategory('Eğitim', Icons.school_outlined, Color(0xFFDA77F2)),
  _SubscriptionCategory('Bulut', Icons.cloud_outlined, Color(0xFF00D1B2)),
  _SubscriptionCategory('Müzik', Icons.music_note_outlined, Color(0xFFFFD43B)),
  _SubscriptionCategory('Diğer', Icons.more_horiz, Color(0xFF8B949E)),
];

class _BillingCycle {
  final String label;
  final int months;

  const _BillingCycle(this.label, this.months);
}

const _billingCycles = [
  _BillingCycle('Aylık', 1),
  _BillingCycle('3 Aylık', 3),
  _BillingCycle('6 Aylık', 6),
  _BillingCycle('Yıllık', 12),
];

class _Subscription {
  final String id;
  final String name;
  final double amount;
  final _BillingCycle billingCycle;
  final _SubscriptionCategory category;
  final DateTime startDate;
  final bool cancelReminder;

  _Subscription({
    required this.name,
    required this.amount,
    required this.billingCycle,
    required this.category,
    required this.startDate,
    this.cancelReminder = false,
  }) : id = DateTime.now().microsecondsSinceEpoch.toString();

  double get monthlyAmount => amount / billingCycle.months;

  DateTime get nextPaymentDate {
    DateTime next = startDate;
    final now = DateTime.now();
    while (next.isBefore(now)) {
      next = DateTime(next.year, next.month + billingCycle.months, next.day);
    }
    return next;
  }

  int get daysUntilPayment => nextPaymentDate.difference(DateTime.now()).inDays;
}

// ─── Screen ─────────────────────────────────────────────────────────

class SubscriptionsScreen extends StatefulWidget {
  const SubscriptionsScreen({super.key});

  @override
  State<SubscriptionsScreen> createState() => _SubscriptionsScreenState();
}

class _SubscriptionsScreenState extends State<SubscriptionsScreen> {
  final List<_Subscription> _subscriptions = [];

  double get _totalMonthlyCost =>
      _subscriptions.fold(0, (sum, s) => sum + s.monthlyAmount);

  void _showAddSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddSubscriptionSheet(
        onAdd: (sub) {
          setState(() => _subscriptions.add(sub));
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _removeSubscription(int index) {
    final name = _subscriptions[index].name;
    setState(() => _subscriptions.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name aboneliği silindi'),
        backgroundColor: GlassTheme.error.withValues(alpha: 0.9),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.white70, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Abonelikler',
          style: TextStyle(
            color: GlassTheme.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _showAddSheet,
            icon: const Icon(Icons.add_circle_outline,
                color: GlassTheme.primary),
          ),
        ],
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: Column(
            children: [
              // ── Total Monthly Cost Card ──
              Padding(
                padding: const EdgeInsets.all(16),
                child: _GlassCard(
                  child: Column(
                    children: [
                      Text('Aylık Toplam Maliyet',
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5)),
                      const SizedBox(height: 8),
                      Text(
                        '₺${_totalMonthlyCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: GlassTheme.primary,
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_subscriptions.length} aktif abonelik',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Subscription List ──
              Expanded(
                child: _subscriptions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.subscriptions_outlined,
                                size: 56,
                                color:
                                    Colors.white.withValues(alpha: 0.15)),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.noSubscriptionsYet,
                              style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.4),
                                  fontSize: 15),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              AppLocalizations.of(context)!.addSubscriptionHint,
                              style: TextStyle(
                                  color:
                                      Colors.white.withValues(alpha: 0.25),
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _subscriptions.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final sub = _subscriptions[index];
                          return Dismissible(
                            key: ValueKey(sub.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => _removeSubscription(index),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: GlassTheme.error
                                    .withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(Icons.delete_outline,
                                  color: GlassTheme.error),
                            ),
                            child: _SubscriptionCard(subscription: sub),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        backgroundColor: GlassTheme.primary,
        child: const Icon(Icons.add, color: GlassTheme.bgPrimary),
      ),
    );
  }
}

// ─── Subscription Card ──────────────────────────────────────────────

class _SubscriptionCard extends StatelessWidget {
  final _Subscription subscription;

  const _SubscriptionCard({required this.subscription});

  @override
  Widget build(BuildContext context) {
    final sub = subscription;
    final daysLeft = sub.daysUntilPayment;

    return _GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Category icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: sub.category.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(sub.category.icon, size: 22, color: sub.category.color),
          ),
          const SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sub.name,
                    style: const TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(sub.billingCycle.label,
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.4),
                            fontSize: 12)),
                    const SizedBox(width: 8),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(sub.category.name,
                        style: TextStyle(
                            color: sub.category.color.withValues(alpha: 0.7),
                            fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule,
                        size: 12,
                        color: daysLeft <= 3
                            ? GlassTheme.error
                            : Colors.white.withValues(alpha: 0.35)),
                    const SizedBox(width: 4),
                    Text(
                      daysLeft == 0
                          ? 'Bugün ödeme'
                          : daysLeft == 1
                              ? 'Yarın ödeme'
                              : '$daysLeft gün sonra ödeme',
                      style: TextStyle(
                        color: daysLeft <= 3
                            ? GlassTheme.error
                            : Colors.white.withValues(alpha: 0.35),
                        fontSize: 11,
                        fontWeight:
                            daysLeft <= 3 ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                    if (sub.cancelReminder) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.notifications_active,
                          size: 12,
                          color: GlassTheme.warning.withValues(alpha: 0.7)),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Amount
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₺${sub.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                    color: GlassTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700),
              ),
              if (sub.billingCycle.months > 1)
                Text(
                  '₺${sub.monthlyAmount.toStringAsFixed(0)}/ay',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.35),
                      fontSize: 11),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Add Subscription Sheet ─────────────────────────────────────────

class _AddSubscriptionSheet extends StatefulWidget {
  final void Function(_Subscription) onAdd;

  const _AddSubscriptionSheet({required this.onAdd});

  @override
  State<_AddSubscriptionSheet> createState() => _AddSubscriptionSheetState();
}

class _AddSubscriptionSheetState extends State<_AddSubscriptionSheet> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  _SubscriptionCategory? _selectedCategory;
  _BillingCycle _selectedCycle = _billingCycles[0]; // Aylık
  DateTime _startDate = DateTime.now();
  bool _cancelReminder = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    final amount = double.tryParse(
        _amountController.text.replaceAll(',', '.').replaceAll(' ', ''));

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pleaseEnterSubscriptionName),
          backgroundColor: GlassTheme.warning,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.pleaseEnterValidAmount),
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
          content: Text(l10n.pleaseSelectCategory),
          backgroundColor: GlassTheme.warning,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    widget.onAdd(_Subscription(
      name: name,
      amount: amount,
      billingCycle: _selectedCycle,
      category: _selectedCategory!,
      startDate: _startDate,
      cancelReminder: _cancelReminder,
    ));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: GlassTheme.primary,
              surface: GlassTheme.bgSecondary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _startDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: GlassTheme.bgSecondary,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Handle ──
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Yeni Abonelik',
                style: TextStyle(
                    color: GlassTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 20),

            // ── Name ──
            TextField(
              controller: _nameController,
              style:
                  const TextStyle(color: GlassTheme.textPrimary, fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Abonelik Adı',
                labelStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4)),
                prefixIcon: const Icon(Icons.subscriptions_outlined,
                    color: GlassTheme.primary, size: 20),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: GlassTheme.primary),
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.04),
              ),
            ),
            const SizedBox(height: 14),

            // ── Amount ──
            TextField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
              style:
                  const TextStyle(color: GlassTheme.textPrimary, fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Tutar (₺)',
                labelStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.4)),
                prefixIcon: const Icon(Icons.payments_outlined,
                    color: GlassTheme.primary, size: 20),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                      color: Colors.white.withValues(alpha: 0.1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: GlassTheme.primary),
                ),
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.04),
              ),
            ),
            const SizedBox(height: 16),

            // ── Billing Cycle ──
            Text('Ödeme Periyodu',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _billingCycles.map((cycle) {
                final selected = cycle.label == _selectedCycle.label;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCycle = cycle),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? GlassTheme.primary.withValues(alpha: 0.2)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? GlassTheme.primary.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Text(
                      cycle.label,
                      style: TextStyle(
                        color: selected
                            ? GlassTheme.primary
                            : GlassTheme.textSecondary,
                        fontSize: 13,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // ── Category ──
            Text('Kategori',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _subscriptionCategories.map((cat) {
                final selected = _selectedCategory?.name == cat.name;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected
                          ? cat.color.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected
                            ? cat.color.withValues(alpha: 0.5)
                            : Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat.icon,
                            size: 14,
                            color: selected
                                ? cat.color
                                : GlassTheme.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          cat.name,
                          style: TextStyle(
                            color: selected
                                ? cat.color
                                : GlassTheme.textSecondary,
                            fontSize: 13,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // ── Start Date ──
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 18, color: GlassTheme.primary),
                    const SizedBox(width: 10),
                    Text(
                      'Başlangıç: ${DateFormat('d MMMM yyyy', 'tr_TR').format(_startDate)}',
                      style: const TextStyle(
                          color: GlassTheme.textPrimary, fontSize: 14),
                    ),
                    const Spacer(),
                    Icon(Icons.edit,
                        size: 14,
                        color: Colors.white.withValues(alpha: 0.3)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ── Cancel Reminder ──
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.notifications_outlined,
                      size: 18, color: GlassTheme.warning),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text('İptal hatırlatıcısı',
                        style: TextStyle(
                            color: GlassTheme.textPrimary, fontSize: 14)),
                  ),
                  Switch.adaptive(
                    value: _cancelReminder,
                    onChanged: (v) =>
                        setState(() => _cancelReminder = v),
                    activeColor: GlassTheme.warning,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Save Button ──
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: GlassTheme.primary,
                  foregroundColor: GlassTheme.bgPrimary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text('Abonelik Ekle',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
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
