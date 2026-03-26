import 'package:lifeos/domain/models/finance/finance_profile.dart';
import 'package:lifeos/domain/models/finance/asset.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/domain/models/finance/portfolio_snapshot.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:drift/drift.dart';

extension FinanceProfileMapper on FinanceProfile {
  static FinanceProfile fromData(FinanceProfileData data) {
    return FinanceProfile(
      userId: data.userId,
      monthlyIncome: data.monthlyIncome,
      monthlyFixedExpense: data.monthlyFixedExpense,
      riskProfile: data.riskProfile,
      incomeType: data.incomeType,
      payFrequency: data.payFrequency,
      currency: data.currency,
      investmentHorizon: data.investmentHorizon,
      targetSavingsRatePercent: data.targetSavingsRatePercent,
      emergencyFundMonths: data.emergencyFundMonths,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  FinanceProfilesCompanion toCompanion() {
    return FinanceProfilesCompanion(
      userId: Value(userId),
      monthlyIncome: Value(monthlyIncome),
      monthlyFixedExpense: Value(monthlyFixedExpense),
      riskProfile: Value(riskProfile),
      incomeType: Value(incomeType),
      payFrequency: Value(payFrequency),
      currency: Value(currency),
      investmentHorizon: Value(investmentHorizon),
      targetSavingsRatePercent: Value(targetSavingsRatePercent),
      emergencyFundMonths: Value(emergencyFundMonths),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension AssetMapper on Asset {
  static Asset fromData(AssetData data) {
    return Asset(
      id: data.id,
      assetName: data.assetName,
      assetType: data.assetType,
      quantity: data.quantity,
      avgPrice: data.avgPrice,
      currentValueOverride: data.currentValueOverride,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  AssetsCompanion toCompanion() {
    return AssetsCompanion(
      id: Value(id),
      assetName: Value(assetName),
      assetType: Value(assetType),
      quantity: Value(quantity),
      avgPrice: Value(avgPrice),
      currentValueOverride: Value(currentValueOverride),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension FinanceTransactionMapper on FinanceTransaction {
  static FinanceTransaction fromData(FinanceTransactionData data) {
    return FinanceTransaction(
      id: data.id,
      date: data.date,
      type: data.type,
      amount: data.amount,
      category: data.category,
      note: data.note,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  FinanceTransactionsCompanion toCompanion() {
    return FinanceTransactionsCompanion(
      id: Value(id),
      date: Value(date),
      type: Value(type),
      amount: Value(amount),
      category: Value(category),
      note: Value(note),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}

extension PortfolioSnapshotMapper on PortfolioSnapshot {
  static PortfolioSnapshot fromData(PortfolioSnapshotData data) {
    return PortfolioSnapshot(
      id: data.id,
      date: data.date,
      totalValue: data.totalValue,
      dailyChange: data.dailyChange,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      deletedAt: data.deletedAt,
    );
  }

  PortfolioSnapshotsCompanion toCompanion() {
    return PortfolioSnapshotsCompanion(
      id: Value(id),
      date: Value(date),
      totalValue: Value(totalValue),
      dailyChange: Value(dailyChange),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: Value(deletedAt),
    );
  }
}
