import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as drift;

import '../../../../domain/compute/finance_compute_service.dart';
import '../../../../application/services/onboarding_service.dart';
import '../../../../data/models/models.dart';
import '../../../../core/database/database_provider.dart';
import '../../../../data/repositories/write/core_write_repository_impl.dart';
import '../../../../data/repositories/write/health_write_repository_impl.dart';
import '../../../../data/repositories/write/education_write_repository_impl.dart';
import '../../../../data/repositories/write/finance_write_repository_impl.dart';
import '../../../../data/repositories/write/life_write_repository_impl.dart';
import '../../../../data/repositories/write/cross_module_write_repository_impl.dart';

// ── Draft Models ──────────────────────────────────────────────────────────

class AssetDraft {
  final String id;
  final String assetType; // cash / gold / crypto / stock / fund / other
  final String assetName;
  final double? currentValue; // value-only quick entry

  AssetDraft({
    required this.id,
    required this.assetType,
    required this.assetName,
    this.currentValue,
  });
}

// ── State ─────────────────────────────────────────────────────────────────

class FinanceOnboardingState {
  // Step 1: Identity
  final String incomeType; // salary / self_employed / mixed
  final String payFrequency; // weekly / biweekly / monthly
  final String currency;

  // Step 2: Baseline
  final double monthlyIncome;
  final double monthlyFixedExpense;

  // Step 3: Debt
  final bool hasDebt;
  final String debtNotes;
  final String obligationLevel; // low / medium / high

  // Step 4: Risk
  final String riskProfile; // conservative / balanced / aggressive
  final String investmentHorizon; // short / medium / long

  // Step 5: Portfolio
  final List<AssetDraft> assets;

  // Step 6: Targets
  final double targetSavingsRatePercent;
  final int emergencyFundMonths;

  // Status
  final bool isSubmitting;
  final String? error;

  const FinanceOnboardingState({
    this.incomeType = 'salary',
    this.payFrequency = 'monthly',
    this.currency = 'USD',
    this.monthlyIncome = 0,
    this.monthlyFixedExpense = 0,
    this.hasDebt = false,
    this.debtNotes = '',
    this.obligationLevel = 'low',
    this.riskProfile = 'balanced',
    this.investmentHorizon = 'medium',
    this.assets = const [],
    this.targetSavingsRatePercent = 20.0,
    this.emergencyFundMonths = 3,
    this.isSubmitting = false,
    this.error,
  });

  FinanceOnboardingState copyWith({
    String? incomeType,
    String? payFrequency,
    String? currency,
    double? monthlyIncome,
    double? monthlyFixedExpense,
    bool? hasDebt,
    String? debtNotes,
    String? obligationLevel,
    String? riskProfile,
    String? investmentHorizon,
    List<AssetDraft>? assets,
    double? targetSavingsRatePercent,
    int? emergencyFundMonths,
    bool? isSubmitting,
    String? error,
  }) {
    return FinanceOnboardingState(
      incomeType: incomeType ?? this.incomeType,
      payFrequency: payFrequency ?? this.payFrequency,
      currency: currency ?? this.currency,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyFixedExpense: monthlyFixedExpense ?? this.monthlyFixedExpense,
      hasDebt: hasDebt ?? this.hasDebt,
      debtNotes: debtNotes ?? this.debtNotes,
      obligationLevel: obligationLevel ?? this.obligationLevel,
      riskProfile: riskProfile ?? this.riskProfile,
      investmentHorizon: investmentHorizon ?? this.investmentHorizon,
      assets: assets ?? this.assets,
      targetSavingsRatePercent: targetSavingsRatePercent ?? this.targetSavingsRatePercent,
      emergencyFundMonths: emergencyFundMonths ?? this.emergencyFundMonths,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error,
    );
  }

  // Computed values for the Review step
  double get dailyNetBudget => FinanceComputeService.dailyNetBudget(
        monthlyIncome: monthlyIncome,
        monthlyFixedExpense: monthlyFixedExpense,
      );

  double get monthlySavings => FinanceComputeService.monthlySavingsAmount(
        monthlyIncome: monthlyIncome,
        monthlyFixedExpense: monthlyFixedExpense,
        targetSavingsRatePercent: targetSavingsRatePercent,
      );

  double get emergencyFundTarget => FinanceComputeService.emergencyFundTarget(
        monthlyFixedExpense: monthlyFixedExpense,
        emergencyFundMonths: emergencyFundMonths,
      );

  double get savingsRate => FinanceComputeService.savingsRatePercent(
        monthlyIncome: monthlyIncome,
        monthlyFixedExpense: monthlyFixedExpense,
      );
}

// ── Notifier ──────────────────────────────────────────────────────────────

class FinanceOnboardingNotifier extends StateNotifier<FinanceOnboardingState> {
  final OnboardingService _onboardingService;
  final _uuid = const Uuid();

  FinanceOnboardingNotifier(this._onboardingService)
      : super(const FinanceOnboardingState());

  // Step 1
  void setIdentity(String incomeType, String payFrequency, String currency) {
    state = state.copyWith(
      incomeType: incomeType,
      payFrequency: payFrequency,
      currency: currency,
    );
  }

  // Step 2
  void setBaseline(double income, double fixedExpense) {
    state = state.copyWith(
      monthlyIncome: income,
      monthlyFixedExpense: fixedExpense,
    );
  }

  // Step 3
  void setDebt(bool hasDebt, String notes, String obligationLevel) {
    state = state.copyWith(
      hasDebt: hasDebt,
      debtNotes: notes,
      obligationLevel: obligationLevel,
    );
  }

  // Step 4
  void setRisk(String riskProfile, String investmentHorizon) {
    state = state.copyWith(
      riskProfile: riskProfile,
      investmentHorizon: investmentHorizon,
    );
  }

  // Step 5
  void addAsset({
    required String assetType,
    required String assetName,
    double? currentValue,
  }) {
    final newAsset = AssetDraft(
      id: _uuid.v4(),
      assetType: assetType,
      assetName: assetName,
      currentValue: currentValue,
    );
    state = state.copyWith(assets: [...state.assets, newAsset]);
  }

  void removeAsset(String id) {
    final updated = state.assets.where((a) => a.id != id).toList();
    state = state.copyWith(assets: updated);
  }

  // Step 6
  void setTargets(double savingsRate, int emergencyMonths) {
    state = state.copyWith(
      targetSavingsRatePercent: savingsRate,
      emergencyFundMonths: emergencyMonths,
    );
  }

  // Step 7: Submit
  Future<void> submit() async {
    state = state.copyWith(isSubmitting: true, error: null);

    try {
      const userId = 'local_user';

      // 1. AppSettings
      final settingsProfile = AppSettingsCompanion.insert(
        themeMode: const drift.Value('system'),
        onboardingCompleted: const drift.Value(true),
      );

      // 2. Finance Profile
      final financeProfile = FinanceProfilesCompanion.insert(
        userId: userId,
        monthlyIncome: state.monthlyIncome,
        monthlyFixedExpense: state.monthlyFixedExpense,
        riskProfile: state.riskProfile,
        incomeType: drift.Value(state.incomeType),
        payFrequency: drift.Value(state.payFrequency),
        currency: drift.Value(state.currency),
        investmentHorizon: drift.Value(state.investmentHorizon),
        targetSavingsRatePercent: drift.Value(state.targetSavingsRatePercent),
        emergencyFundMonths: drift.Value(state.emergencyFundMonths),
      );

      // 3. Assets
      final driftAssets = state.assets.map((a) => AssetsCompanion.insert(
            id: a.id,
            assetName: a.assetName,
            assetType: a.assetType,
            currentValueOverride: drift.Value(a.currentValue),
          )).toList();

      // 4. Initial Today Entry
      final todayDate = DateTime.now().toIso8601String().split('T')[0];
      final initialDailyEntry = DailyEntriesCompanion.insert(
        date: todayDate,
        hasHealthEntry: false,
        hasFinanceEntry: false,
        hasEducationEntry: false,
        hasLifeEntry: false,
      );

      await _onboardingService.completeFinanceOnboarding(
        financeProfile: financeProfile,
        settingsProfile: settingsProfile,
        assets: driftAssets,
        initialDailyEntry: initialDailyEntry,
      );

      state = state.copyWith(isSubmitting: false);
    } catch (e) {
      state = state.copyWith(isSubmitting: false, error: e.toString());
    }
  }
}

// ── Dependency Providers ──────────────────────────────────────────────────

final financeOnboardingServiceProvider = Provider<OnboardingService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  return OnboardingService(
    CoreWriteRepositoryImpl(db),
    HealthWriteRepositoryImpl(db),
    EducationWriteRepositoryImpl(db),
    FinanceWriteRepositoryImpl(db),
    LifeWriteRepositoryImpl(db),
    CrossModuleWriteRepositoryImpl(db),
  );
});

final financeOnboardingProvider = StateNotifierProvider<FinanceOnboardingNotifier, FinanceOnboardingState>((ref) {
  final service = ref.watch(financeOnboardingServiceProvider);
  return FinanceOnboardingNotifier(service);
});
