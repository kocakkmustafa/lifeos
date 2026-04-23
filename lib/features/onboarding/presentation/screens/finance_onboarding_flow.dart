// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/presentation/providers/finance_onboarding_provider.dart';

class FinanceOnboardingFlow extends ConsumerStatefulWidget {
  const FinanceOnboardingFlow({super.key});

  @override
  ConsumerState<FinanceOnboardingFlow> createState() =>
      _FinanceOnboardingFlowState();
}

class _FinanceOnboardingFlowState extends ConsumerState<FinanceOnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Step 2 controllers
  final _incomeCtrl = TextEditingController();
  final _expenseCtrl = TextEditingController();

  @override
  void dispose() {
    _pageController.dispose();
    _incomeCtrl.dispose();
    _expenseCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 6) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  static const _bgColor = Color(0xFF0F1115);
  static const _surfaceColor = Color(0xFF1A1D24);
  static const _accentColor = Color(0xFF34A853);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeOnboardingProvider);
    final notifier = ref.read(financeOnboardingProvider.notifier);

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        title:
            const Text('Finance Setup', style: TextStyle(color: Colors.white)),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: _accentColor),
                tooltip: 'Geri',
                onPressed: _prevPage,
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => context.go('/finance'),
            child: const Text('Skip', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: List.generate(7, (i) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2.0),
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= _currentPage ? _accentColor : _surfaceColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                children: [
                  _buildStep1Identity(state, notifier),
                  _buildStep2Baseline(state, notifier),
                  _buildStep3Debt(state, notifier),
                  _buildStep4Risk(state, notifier),
                  _buildStep5Portfolio(state, notifier),
                  _buildStep6Targets(state, notifier),
                  _buildStep7Review(state, notifier),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Step 1: Finance Identity ────────────────────────────────────────────
  Widget _buildStep1Identity(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Income Type',
      subtitle: 'How do you earn your primary income?',
      onNext: _nextPage,
      child: Column(
        children: [
          _buildOptionTile(
              'Salary',
              'salary',
              state.incomeType,
              (v) =>
                  notifier.setIdentity(v, state.payFrequency, state.currency)),
          _buildOptionTile(
              'Self-Employed',
              'self_employed',
              state.incomeType,
              (v) =>
                  notifier.setIdentity(v, state.payFrequency, state.currency)),
          _buildOptionTile(
              'Mixed',
              'mixed',
              state.incomeType,
              (v) =>
                  notifier.setIdentity(v, state.payFrequency, state.currency)),
          const SizedBox(height: 24),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Pay Frequency',
                  style: TextStyle(color: Colors.white, fontSize: 16))),
          const SizedBox(height: 8),
          _buildOptionTile('Weekly', 'weekly', state.payFrequency,
              (v) => notifier.setIdentity(state.incomeType, v, state.currency)),
          _buildOptionTile('Biweekly', 'biweekly', state.payFrequency,
              (v) => notifier.setIdentity(state.incomeType, v, state.currency)),
          _buildOptionTile('Monthly', 'monthly', state.payFrequency,
              (v) => notifier.setIdentity(state.incomeType, v, state.currency)),
        ],
      ),
    );
  }

  // ── Step 2: Baseline Numbers ────────────────────────────────────────────
  Widget _buildStep2Baseline(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    if (_incomeCtrl.text.isEmpty && state.monthlyIncome > 0) {
      _incomeCtrl.text = state.monthlyIncome.toStringAsFixed(0);
    }
    if (_expenseCtrl.text.isEmpty && state.monthlyFixedExpense > 0) {
      _expenseCtrl.text = state.monthlyFixedExpense.toStringAsFixed(0);
    }
    return _WizardPage(
      title: 'Monthly Numbers',
      subtitle: 'Enter your approximate monthly figures.',
      onNext: () {
        final income = double.tryParse(_incomeCtrl.text) ?? 0;
        final expense = double.tryParse(_expenseCtrl.text) ?? 0;
        notifier.setBaseline(income, expense);
        _nextPage();
      },
      child: Column(
        children: [
          _buildTextField(_incomeCtrl, 'Monthly Income', prefix: '\$ '),
          const SizedBox(height: 16),
          _buildTextField(_expenseCtrl, 'Monthly Fixed Expenses',
              prefix: '\$ '),
          const SizedBox(height: 16),
          if (state.monthlyIncome > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(12)),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Daily Net Budget',
                      style: TextStyle(color: Colors.grey)),
                  Text('\$${state.dailyNetBudget.toStringAsFixed(2)}',
                      style: const TextStyle(
                          color: _accentColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 18)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── Step 3: Debt ────────────────────────────────────────────────────────
  Widget _buildStep3Debt(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Obligations',
      subtitle: 'Do you have any active debts or ongoing obligations?',
      onNext: _nextPage,
      child: Column(
        children: [
          _buildOptionTile(
              'No Debt',
              'no',
              state.hasDebt ? 'yes' : 'no',
              (v) => notifier.setDebt(
                  false, state.debtNotes, state.obligationLevel)),
          _buildOptionTile(
              'Has Debt',
              'yes',
              state.hasDebt ? 'yes' : 'no',
              (v) => notifier.setDebt(
                  true, state.debtNotes, state.obligationLevel)),
          const SizedBox(height: 24),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Obligation Level',
                  style: TextStyle(color: Colors.white, fontSize: 16))),
          const SizedBox(height: 8),
          _buildOptionTile('Low', 'low', state.obligationLevel,
              (v) => notifier.setDebt(state.hasDebt, state.debtNotes, v)),
          _buildOptionTile('Medium', 'medium', state.obligationLevel,
              (v) => notifier.setDebt(state.hasDebt, state.debtNotes, v)),
          _buildOptionTile('High', 'high', state.obligationLevel,
              (v) => notifier.setDebt(state.hasDebt, state.debtNotes, v)),
        ],
      ),
    );
  }

  // ── Step 4: Risk Profile ────────────────────────────────────────────────
  Widget _buildStep4Risk(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Risk Profile',
      subtitle: 'How comfortable are you with investment risk?',
      onNext: _nextPage,
      child: Column(
        children: [
          _buildOptionTile('Conservative', 'conservative', state.riskProfile,
              (v) => notifier.setRisk(v, state.investmentHorizon)),
          _buildOptionTile('Balanced', 'balanced', state.riskProfile,
              (v) => notifier.setRisk(v, state.investmentHorizon)),
          _buildOptionTile('Aggressive', 'aggressive', state.riskProfile,
              (v) => notifier.setRisk(v, state.investmentHorizon)),
          const SizedBox(height: 24),
          const Align(
              alignment: Alignment.centerLeft,
              child: Text('Investment Horizon',
                  style: TextStyle(color: Colors.white, fontSize: 16))),
          const SizedBox(height: 8),
          _buildOptionTile(
              'Short (< 2 years)',
              'short',
              state.investmentHorizon,
              (v) => notifier.setRisk(state.riskProfile, v)),
          _buildOptionTile(
              'Medium (2-5 years)',
              'medium',
              state.investmentHorizon,
              (v) => notifier.setRisk(state.riskProfile, v)),
          _buildOptionTile('Long (5+ years)', 'long', state.investmentHorizon,
              (v) => notifier.setRisk(state.riskProfile, v)),
        ],
      ),
    );
  }

  // ── Step 5: Portfolio Baseline ──────────────────────────────────────────
  Widget _buildStep5Portfolio(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Portfolio',
      subtitle: 'Optionally add your current assets. You can skip this.',
      onNext: _nextPage,
      child: Column(
        children: [
          ...state.assets.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            a.assetName.isNotEmpty
                                ? a.assetName
                                : a.assetType.toUpperCase(),
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        if (a.currentValue != null)
                          Text('\$${a.currentValue!.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.redAccent),
                      tooltip: 'Kaldır',
                      onPressed: () => notifier.removeAsset(a.id),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: _accentColor),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.add, color: _accentColor),
              label: const Text('Add Asset',
                  style: TextStyle(color: _accentColor)),
              onPressed: () => _showAddAssetDialog(notifier),
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 6: Targets ─────────────────────────────────────────────────────
  Widget _buildStep6Targets(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Savings Targets',
      subtitle: 'Set your financial targets.',
      onNext: _nextPage,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Savings Rate',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              Text('${state.targetSavingsRatePercent.toStringAsFixed(0)}%',
                  style: const TextStyle(
                      color: _accentColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: state.targetSavingsRatePercent,
            min: 0,
            max: 60,
            divisions: 12,
            activeColor: _accentColor,
            inactiveColor: _surfaceColor,
            onChanged: (val) =>
                notifier.setTargets(val, state.emergencyFundMonths),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Emergency Fund',
                  style: TextStyle(color: Colors.white, fontSize: 16)),
              Text('${state.emergencyFundMonths} months',
                  style: const TextStyle(
                      color: _accentColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
            ],
          ),
          Slider(
            value: state.emergencyFundMonths.toDouble(),
            min: 1,
            max: 12,
            divisions: 11,
            activeColor: _accentColor,
            inactiveColor: _surfaceColor,
            onChanged: (val) => notifier.setTargets(
                state.targetSavingsRatePercent, val.toInt()),
          ),
          const SizedBox(height: 24),
          if (state.monthlyIncome > 0) ...[
            _buildSummaryRow('Monthly Savings',
                '\$${state.monthlySavings.toStringAsFixed(2)}'),
            _buildSummaryRow('Emergency Fund Target',
                '\$${state.emergencyFundTarget.toStringAsFixed(0)}'),
          ],
        ],
      ),
    );
  }

  // ── Step 7: Review ──────────────────────────────────────────────────────
  Widget _buildStep7Review(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Review & Build',
      subtitle: 'Your finance environment is ready.',
      onNext: state.isSubmitting
          ? null
          : () async {
              try {
                await notifier.submit();
                if (!context.mounted) return;
                final currentState = ref.read(financeOnboardingProvider);
                if (currentState.error == null) {
                  context.go('/finance');
                }
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Setup failed: $e. Please retry.')),
                );
              }
            },
      nextLabel: state.isSubmitting ? 'Building...' : 'Finish Onboarding',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(state.error!,
                  style: const TextStyle(color: Colors.redAccent)),
            ),
          _buildSummaryRow('Income Type', state.incomeType.toUpperCase()),
          _buildSummaryRow('Pay Frequency', state.payFrequency),
          _buildSummaryRow(
              'Monthly Income', '\$${state.monthlyIncome.toStringAsFixed(0)}'),
          _buildSummaryRow('Fixed Expenses',
              '\$${state.monthlyFixedExpense.toStringAsFixed(0)}'),
          _buildSummaryRow(
              'Savings Rate', '${state.savingsRate.toStringAsFixed(1)}%'),
          _buildSummaryRow('Risk Profile', state.riskProfile.toUpperCase()),
          _buildSummaryRow('Horizon', state.investmentHorizon),
          _buildSummaryRow('Assets', '${state.assets.length} items'),
          _buildSummaryRow('Target Savings',
              '${state.targetSavingsRatePercent.toStringAsFixed(0)}%'),
          _buildSummaryRow(
              'Emergency Fund', '${state.emergencyFundMonths} months'),
        ],
      ),
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  Widget _buildOptionTile(
      String label, String value, String currentValue, Function(String) onTap) {
    final isSelected = value == currentValue;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected ? _accentColor : _surfaceColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? _accentColor : _surfaceColor),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String label,
      {String? prefix}) {
    return TextField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white, fontSize: 20),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixText: prefix,
        prefixStyle: const TextStyle(color: _accentColor, fontSize: 20),
        filled: true,
        fillColor: _surfaceColor,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: _accentColor)),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 15)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showAddAssetDialog(FinanceOnboardingNotifier notifier) {
    String name = '';
    String type = 'cash';
    String valueStr = '';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surfaceColor,
        title: const Text('Add Asset', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              dropdownColor: _surfaceColor,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Type',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: _bgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none),
              ),
              items: ['cash', 'gold', 'crypto', 'stock', 'fund', 'other']
                  .map((t) =>
                      DropdownMenuItem(value: t, child: Text(t.toUpperCase())))
                  .toList(),
              onChanged: (v) => type = v ?? 'cash',
            ),
            const SizedBox(height: 12),
            TextField(
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Name (optional)',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: _bgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none),
              ),
              onChanged: (v) => name = v,
            ),
            const SizedBox(height: 12),
            TextField(
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Current Value (\$)',
                labelStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor: _bgColor,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none),
              ),
              onChanged: (v) => valueStr = v,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  const Text('Cancel', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              final val = double.tryParse(valueStr);
              notifier.addAsset(
                assetType: type,
                assetName: name.isNotEmpty ? name : type,
                currentValue: val,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Add', style: TextStyle(color: _accentColor)),
          ),
        ],
      ),
    );
  }
}

// ── Wizard Page Shell ─────────────────────────────────────────────────────

class _WizardPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final VoidCallback? onNext;
  final String nextLabel;

  const _WizardPage({
    required this.title,
    required this.subtitle,
    required this.child,
    this.onNext,
    this.nextLabel = 'Next',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: const TextStyle(color: Colors.grey, fontSize: 16)),
          const SizedBox(height: 32),
          Expanded(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF34A853),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: onNext,
              child: Text(nextLabel,
                  style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
