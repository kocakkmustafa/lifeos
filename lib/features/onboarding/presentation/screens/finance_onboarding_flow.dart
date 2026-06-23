// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/onboarding/presentation/providers/finance_onboarding_provider.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(financeOnboardingProvider);
    final notifier = ref.read(financeOnboardingProvider.notifier);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: LifeTokens.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: LifeTokens.bgPrimary,
        title: Text(AppLocalizations.of(context)!.onboardingFinanceAppBarTitle,
            style: LifeType.h2(context)),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new,
                    size: 18, color: LifeTokens.inkPrimary),
                onPressed: _prevPage,
              )
            : null,
        actions: [
          TextButton(
            onPressed: () => context.go('/finance'),
            child: Text(
              AppLocalizations.of(context)!.onboardingFinanceSkip,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              ),
            ),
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
                        color: i <= _currentPage
                            ? LifeTokens.accent
                            : LifeTokens.bgInset,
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
                  _buildStep2Baseline(state, notifier, symbol),
                  _buildStep3Debt(state, notifier),
                  _buildStep4Risk(state, notifier),
                  _buildStep5Portfolio(state, notifier, symbol),
                  _buildStep6Targets(state, notifier, symbol),
                  _buildStep7Review(state, notifier, symbol),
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
      title: AppLocalizations.of(context)!.onboardingFinanceStep1Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep1Subtitle,
      onNext: _nextPage,
      child: Column(
        children: [
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceIncomeSalary,
              'salary',
              state.incomeType,
              (v) =>
                  notifier.setIdentity(v, state.payFrequency, state.currency)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceIncomeSelfEmployed,
              'self_employed',
              state.incomeType,
              (v) =>
                  notifier.setIdentity(v, state.payFrequency, state.currency)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceIncomeMixed,
              'mixed',
              state.incomeType,
              (v) =>
                  notifier.setIdentity(v, state.payFrequency, state.currency)),
          const SizedBox(height: 24),
          Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  AppLocalizations.of(context)!.onboardingFinancePayFreqLabel,
                  style: LifeType.sectionLabel(context))),
          const SizedBox(height: 10),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinancePayWeekly,
              'weekly',
              state.payFrequency,
              (v) => notifier.setIdentity(state.incomeType, v, state.currency)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinancePayBiweekly,
              'biweekly',
              state.payFrequency,
              (v) => notifier.setIdentity(state.incomeType, v, state.currency)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinancePayMonthly,
              'monthly',
              state.payFrequency,
              (v) => notifier.setIdentity(state.incomeType, v, state.currency)),
        ],
      ),
    );
  }

  // ── Step 2: Baseline Numbers ────────────────────────────────────────────
  Widget _buildStep2Baseline(FinanceOnboardingState state,
      FinanceOnboardingNotifier notifier, String symbol) {
    if (_incomeCtrl.text.isEmpty && state.monthlyIncome > 0) {
      _incomeCtrl.text = state.monthlyIncome.toStringAsFixed(0);
    }
    if (_expenseCtrl.text.isEmpty && state.monthlyFixedExpense > 0) {
      _expenseCtrl.text = state.monthlyFixedExpense.toStringAsFixed(0);
    }
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingFinanceStep2Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep2Subtitle,
      onNext: () {
        final income = double.tryParse(_incomeCtrl.text) ?? 0;
        final expense = double.tryParse(_expenseCtrl.text) ?? 0;
        notifier.setBaseline(income, expense);
        _nextPage();
      },
      child: Column(
        children: [
          _buildTextField(_incomeCtrl,
              AppLocalizations.of(context)!.onboardingFinanceFieldMonthlyIncome,
              prefix: '$symbol '),
          const SizedBox(height: 16),
          _buildTextField(
              _expenseCtrl,
              AppLocalizations.of(context)!
                  .onboardingFinanceFieldMonthlyFixedExpense,
              prefix: '$symbol '),
          const SizedBox(height: 16),
          if (state.monthlyIncome > 0)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LifeTokens.bgElevated,
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                border: Border.all(color: LifeTokens.line),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                      AppLocalizations.of(context)!
                          .onboardingFinanceDailyNetBudget,
                      style: LifeType.body(context).copyWith(
                        fontSize: 14,
                        color: LifeTokens.inkSecondary,
                      )),
                  Text('$symbol${state.dailyNetBudget.toStringAsFixed(2)}',
                      style: LifeType.numInline(context).copyWith(
                        color: LifeTokens.accent,
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                      )),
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
      title: AppLocalizations.of(context)!.onboardingFinanceStep3Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep3Subtitle,
      onNext: _nextPage,
      child: Column(
        children: [
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceDebtNo,
              'no',
              state.hasDebt ? 'yes' : 'no',
              (v) => notifier.setDebt(
                  false, state.debtNotes, state.obligationLevel)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceDebtYes,
              'yes',
              state.hasDebt ? 'yes' : 'no',
              (v) => notifier.setDebt(
                  true, state.debtNotes, state.obligationLevel)),
          const SizedBox(height: 24),
          Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  AppLocalizations.of(context)!.onboardingFinanceObligationLabel,
                  style: LifeType.sectionLabel(context))),
          const SizedBox(height: 10),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceLevelLow,
              'low',
              state.obligationLevel,
              (v) => notifier.setDebt(state.hasDebt, state.debtNotes, v)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceLevelMedium,
              'medium',
              state.obligationLevel,
              (v) => notifier.setDebt(state.hasDebt, state.debtNotes, v)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceLevelHigh,
              'high',
              state.obligationLevel,
              (v) => notifier.setDebt(state.hasDebt, state.debtNotes, v)),
        ],
      ),
    );
  }

  // ── Step 4: Risk Profile ────────────────────────────────────────────────
  Widget _buildStep4Risk(
      FinanceOnboardingState state, FinanceOnboardingNotifier notifier) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingFinanceStep4Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep4Subtitle,
      onNext: _nextPage,
      child: Column(
        children: [
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceRiskConservative,
              'conservative',
              state.riskProfile,
              (v) => notifier.setRisk(v, state.investmentHorizon)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceRiskBalanced,
              'balanced',
              state.riskProfile,
              (v) => notifier.setRisk(v, state.investmentHorizon)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceRiskAggressive,
              'aggressive',
              state.riskProfile,
              (v) => notifier.setRisk(v, state.investmentHorizon)),
          const SizedBox(height: 24),
          Align(
              alignment: Alignment.centerLeft,
              child: Text(
                  AppLocalizations.of(context)!.onboardingFinanceHorizonLabel,
                  style: LifeType.sectionLabel(context))),
          const SizedBox(height: 10),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceHorizonShort,
              'short',
              state.investmentHorizon,
              (v) => notifier.setRisk(state.riskProfile, v)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceHorizonMedium,
              'medium',
              state.investmentHorizon,
              (v) => notifier.setRisk(state.riskProfile, v)),
          _buildOptionTile(
              AppLocalizations.of(context)!.onboardingFinanceHorizonLong,
              'long',
              state.investmentHorizon,
              (v) => notifier.setRisk(state.riskProfile, v)),
        ],
      ),
    );
  }

  // ── Step 5: Portfolio Baseline ──────────────────────────────────────────
  Widget _buildStep5Portfolio(FinanceOnboardingState state,
      FinanceOnboardingNotifier notifier, String symbol) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingFinanceStep5Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep5Subtitle,
      onNext: _nextPage,
      child: Column(
        children: [
          ...state.assets.map((a) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LifeTokens.bgElevated,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(color: LifeTokens.line),
                ),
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
                            style: LifeType.body(context).copyWith(
                              fontWeight: FontWeight.w600,
                            )),
                        if (a.currentValue != null)
                          Text('$symbol${a.currentValue!.toStringAsFixed(2)}',
                              style: LifeType.caption(context)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close,
                          size: 18, color: LifeTokens.danger),
                      onPressed: () => notifier.removeAsset(a.id),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: LifeButton.ghost(
              label: AppLocalizations.of(context)!.onboardingFinanceAddAsset,
              icon: Icons.add,
              onPressed: () => _showAddAssetDialog(notifier),
            ),
          ),
        ],
      ),
    );
  }

  // ── Step 6: Targets ─────────────────────────────────────────────────────
  Widget _buildStep6Targets(FinanceOnboardingState state,
      FinanceOnboardingNotifier notifier, String symbol) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingFinanceStep6Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep6Subtitle,
      onNext: _nextPage,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.onboardingFinanceSavingsRate,
                  style: LifeType.body(context)
                      .copyWith(fontWeight: FontWeight.w600)),
              Text('${state.targetSavingsRatePercent.toStringAsFixed(0)}%',
                  style: LifeType.numInline(context).copyWith(
                    color: LifeTokens.accent,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LifeTokens.accent,
              inactiveTrackColor: LifeTokens.bgInset,
              thumbColor: LifeTokens.accent,
              overlayColor: LifeTokens.accent.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: state.targetSavingsRatePercent,
              min: 0,
              max: 60,
              divisions: 12,
              onChanged: (val) =>
                  notifier.setTargets(val, state.emergencyFundMonths),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppLocalizations.of(context)!.onboardingFinanceEmergencyFund,
                  style: LifeType.body(context)
                      .copyWith(fontWeight: FontWeight.w600)),
              Text('${state.emergencyFundMonths} ay',
                  style: LifeType.numInline(context).copyWith(
                    color: LifeTokens.accent,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LifeTokens.accent,
              inactiveTrackColor: LifeTokens.bgInset,
              thumbColor: LifeTokens.accent,
              overlayColor: LifeTokens.accent.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: state.emergencyFundMonths.toDouble(),
              min: 1,
              max: 12,
              divisions: 11,
              onChanged: (val) => notifier.setTargets(
                  state.targetSavingsRatePercent, val.toInt()),
            ),
          ),
          const SizedBox(height: 24),
          if (state.monthlyIncome > 0) ...[
            _buildSummaryRow(
                AppLocalizations.of(context)!.onboardingFinanceMonthlySavings,
                '$symbol${state.monthlySavings.toStringAsFixed(2)}'),
            _buildSummaryRow(
                AppLocalizations.of(context)!
                    .onboardingFinanceEmergencyFundTarget,
                '$symbol${state.emergencyFundTarget.toStringAsFixed(0)}'),
          ],
        ],
      ),
    );
  }

  // ── Step 7: Review ──────────────────────────────────────────────────────
  Widget _buildStep7Review(FinanceOnboardingState state,
      FinanceOnboardingNotifier notifier, String symbol) {
    return _WizardPage(
      title: AppLocalizations.of(context)!.onboardingFinanceStep7Title,
      subtitle: AppLocalizations.of(context)!.onboardingFinanceStep7Subtitle,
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
                  SnackBar(
                      content: Text(AppLocalizations.of(context)!
                          .onboardingSetupFailedRetry(e))),
                );
              }
            },
      nextLabel: state.isSubmitting
          ? AppLocalizations.of(context)!.onboardingFlowBuilding
          : AppLocalizations.of(context)!.onboardingFinanceSubmitButton,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(state.error!,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.danger,
                  )),
            ),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSummaryIncomeType,
              state.incomeType.toUpperCase()),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSummaryPayFreq,
              state.payFrequency),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceFieldMonthlyIncome,
              '$symbol${state.monthlyIncome.toStringAsFixed(0)}'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSummaryFixedExpense,
              '$symbol${state.monthlyFixedExpense.toStringAsFixed(0)}'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSavingsRate,
              '${state.savingsRate.toStringAsFixed(1)}%'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSummaryRiskProfile,
              state.riskProfile.toUpperCase()),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSummaryHorizon,
              state.investmentHorizon),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceSummaryAssets,
              AppLocalizations.of(context)!
                  .onboardingItemsCount(state.assets.length)),
          _buildSummaryRow(
              AppLocalizations.of(context)!
                  .onboardingFinanceSummaryTargetSavings,
              '${state.targetSavingsRatePercent.toStringAsFixed(0)}%'),
          _buildSummaryRow(
              AppLocalizations.of(context)!.onboardingFinanceEmergencyFund,
              '${state.emergencyFundMonths} ay'),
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
          color: isSelected ? LifeTokens.accentSoft : LifeTokens.bgElevated,
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          border: Border.all(
              color: isSelected ? LifeTokens.accent : LifeTokens.line),
        ),
        child: Text(
          label,
          style: LifeType.body(context).copyWith(
            color: isSelected ? LifeTokens.accent : LifeTokens.inkPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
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
      style: LifeType.numInline(context).copyWith(fontSize: 20),
      cursorColor: LifeTokens.accent,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: LifeType.body(context).copyWith(
          fontSize: 14,
          color: LifeTokens.inkSecondary,
        ),
        prefixText: prefix,
        prefixStyle: LifeType.numInline(context).copyWith(
          fontSize: 20,
          color: LifeTokens.accent,
        ),
        filled: true,
        fillColor: LifeTokens.bgInset,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            borderSide: const BorderSide(color: LifeTokens.line)),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            borderSide: const BorderSide(color: LifeTokens.line)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            borderSide: const BorderSide(color: LifeTokens.accent)),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              )),
          Text(value,
              style: LifeType.numInline(context).copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }

  void _showAddAssetDialog(FinanceOnboardingNotifier notifier) {
    String name = '';
    String type = 'cash';
    String valueStr = '';

    InputDecoration dialogField(String label) => InputDecoration(
          labelText: label,
          labelStyle: LifeType.body(context).copyWith(
            fontSize: 14,
            color: LifeTokens.inkSecondary,
          ),
          filled: true,
          fillColor: LifeTokens.bgInset,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              borderSide: const BorderSide(color: LifeTokens.line)),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              borderSide: const BorderSide(color: LifeTokens.line)),
          focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              borderSide: const BorderSide(color: LifeTokens.accent)),
        );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
        title: Text(
            AppLocalizations.of(context)!.onboardingFinanceAddAssetDialogTitle,
            style: LifeType.h2(ctx)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              dropdownColor: LifeTokens.bgElevated,
              style: LifeType.body(ctx),
              decoration: dialogField(
                  AppLocalizations.of(context)!.onboardingFinanceAssetFieldType),
              items: ['cash', 'gold', 'crypto', 'stock', 'fund', 'other']
                  .map((t) =>
                      DropdownMenuItem(value: t, child: Text(t.toUpperCase())))
                  .toList(),
              onChanged: (v) => type = v ?? 'cash',
            ),
            const SizedBox(height: 12),
            TextField(
              style: LifeType.body(ctx),
              cursorColor: LifeTokens.accent,
              decoration: dialogField(
                  AppLocalizations.of(context)!.onboardingFinanceAssetFieldName),
              onChanged: (v) => name = v,
            ),
            const SizedBox(height: 12),
            TextField(
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: LifeType.body(ctx),
              cursorColor: LifeTokens.accent,
              decoration: dialogField(
                  AppLocalizations.of(context)!.onboardingFlowFinanceAssetValueLabel),
              onChanged: (v) => valueStr = v,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                  AppLocalizations.of(context)!.onboardingFinanceDialogCancel,
                  style: LifeType.body(ctx).copyWith(
                    fontSize: 14,
                    color: LifeTokens.inkSecondary,
                  ))),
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
            child: Text(
                AppLocalizations.of(context)!.onboardingFinanceDialogAdd,
                style: LifeType.body(ctx).copyWith(
                  fontSize: 14,
                  color: LifeTokens.accent,
                  fontWeight: FontWeight.w600,
                )),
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
  final String? nextLabel;

  const _WizardPage({
    required this.title,
    required this.subtitle,
    required this.child,
    this.onNext,
    this.nextLabel,
  });

  @override
  Widget build(BuildContext context) {
    final label = nextLabel ?? AppLocalizations.of(context)!.onboardingFlowNext;
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LifeType.h1(context)),
          const SizedBox(height: 8),
          Text(subtitle, style: LifeType.caption(context)),
          const SizedBox(height: 32),
          Expanded(child: SingleChildScrollView(child: child)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LifeTokens.accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: LifeTokens.bgInset,
                disabledForegroundColor: LifeTokens.inkTertiary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard)),
              ),
              onPressed: onNext,
              child: Text(label,
                  style: LifeType.body(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: onNext == null ? LifeTokens.inkTertiary : Colors.white,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
