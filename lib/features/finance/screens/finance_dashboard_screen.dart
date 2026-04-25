import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/providers/finance_dashboard_provider.dart';
import 'package:lifeos/features/finance/presentation/widgets/wealth_command_card.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';
import 'package:lifeos/features/finance/presentation/widgets/quick_action_buttons.dart';
import 'package:lifeos/features/finance/presentation/widgets/basic_financial_metrics_widget.dart';
import 'package:lifeos/features/finance/presentation/widgets/financial_health_widget.dart';
import 'package:lifeos/features/finance/presentation/widgets/fire_projection_widget.dart';
import 'package:lifeos/features/finance/presentation/widgets/rebalance_suggestion_widget.dart';
import 'package:lifeos/features/finance/presentation/widgets/risk_meter_widget.dart';
import 'package:lifeos/features/finance/presentation/widgets/news_feed_widget.dart';
import 'package:lifeos/shared/widgets/premium_lock_widget.dart';
import 'package:lifeos/features/paywall/paywall_sheet.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/ai_micro_tip.dart';
import 'package:lifeos/shared/widgets/module_empty_state.dart';

class FinanceDashboardScreen extends ConsumerWidget {
  const FinanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers
    final portfolioAsync = ref.watch(financeDashboardVMProvider);
    final healthAsync = ref.watch(financialHealthProvider);
    final fireAsync = ref.watch(fireProjectionProvider);
    final marketNewsAsync = ref.watch(marketNewsProvider);

    // Premium gating is handled by PremiumGate at the route level.
    const isPremium = true;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent, // Premium Dark Theme
      appBar: AppBar(
        title: const Text('Wealth Command',
            style: TextStyle(color: GlassTheme.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context.push('/onboarding/finance'),
            icon: const Icon(Icons.tune, color: GlassTheme.textTertiary),
            tooltip: 'Update Finance Setup',
          ),
          IconButton(
              tooltip: 'Bildirimler',
              onPressed: () {},
              icon: const Icon(Icons.notifications_outlined,
                  color: GlassTheme.textPrimary)),
        ],
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: Stack(
            children: [
              ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: 14,
                itemBuilder: (context, index) {
                  switch (index) {
                    case 0:
                      return portfolioAsync.when(
                        data: (vm) {
                          if (vm.netWorth == 0 && vm.totalAssets == 0) {
                            return ModuleEmptyState(
                              icon: Icons.account_balance_wallet_outlined,
                              title: 'Hen\u00fcz finansal veri yok',
                              subtitle: 'Varl\u0131klar\u0131n\u0131 ve bor\u00e7lar\u0131n\u0131 ekleyerek finansal durumunu takip etmeye ba\u015fla.',
                              ctaLabel: 'Varl\u0131k Ekle',
                              accentColor: GlassTheme.financeColor,
                              onCtaTap: () => context.push('/onboarding/finance'),
                            );
                          }
                          return WealthCommandCard(
                            netWorth: vm.netWorth,
                            formattedNetWorth: vm.formattedNetWorth,
                            formattedAssets: vm.formattedAssets,
                            formattedLiabilities: vm.formattedLiabilities,
                            formattedDailyChange: vm.formattedDailyChange,
                            formattedMonthlyChange: vm.formattedMonthlyChange,
                            formattedYtdChange: vm.formattedYtdChange,
                            totalAssets: vm.totalAssets,
                            totalLiabilities: vm.totalLiabilities,
                            dailyChangePercent: vm.dailyChangePercent,
                            monthlyChangePercent: vm.monthlyChangePercent,
                            ytdChangePercent: vm.ytdChangePercent,
                            allocation: vm.allocation,
                            historySpots: vm.history,
                          );
                        },
                        loading: () => const _LoadingCard(height: 220),
                        error: (err, stack) =>
                            _ErrorCard(message: err.toString()),
                      );
                    case 1:
                      return const Padding(
                        padding: EdgeInsets.only(top: 12, bottom: 4),
                        child: AiMicroTip(
                          message: 'Bu hafta harcamalar\u0131nda %15 art\u0131\u015f var. B\u00fct\u00e7eni g\u00f6zden ge\u00e7irmek ister misin?',
                          module: 'finance',
                        ),
                      );
                    case 2:
                      return const SizedBox(height: 24);
                    case 3:
                      return const QuickActionButtons();
                    case 4:
                      return const SizedBox(height: 24);
                    case 5:
                      return healthAsync.when(
                        data: (health) => BasicFinancialMetricsWidget(
                          savingsRate: health.savingsRate,
                          liquidityMonths: health.emergencyFundCoverage,
                          debtAssetRatio: health.debtToAssetRatio,
                          riskScore: health.riskScore,
                        ),
                        loading: () => const _LoadingCard(height: 120),
                        error: (err, stack) => const SizedBox.shrink(),
                      );
                    case 6:
                      return const SizedBox(height: 24);
                    case 7:
                      return PremiumLockWidget(
                        isLocked: !isPremium,
                        onUnlockTap: () => _showUpgradeDialog(context, ref),
                        child: healthAsync.when(
                          data: (health) =>
                              FinancialHealthWidget(healthScore: health),
                          loading: () => const _LoadingCard(height: 150),
                          error: (err, stack) =>
                              _ErrorCard(message: err.toString()),
                        ),
                      );
                    case 8:
                      return const SizedBox(height: 24);
                    case 9:
                      return PremiumLockWidget(
                        isLocked: !isPremium,
                        onUnlockTap: () => _showUpgradeDialog(context, ref),
                        child: fireAsync.when(
                          data: (projection) =>
                              FireProjectionWidget(projection: projection),
                          loading: () => const _LoadingCard(height: 150),
                          error: (err, stack) =>
                              _ErrorCard(message: err.toString()),
                        ),
                      );
                    case 10:
                      return const SizedBox(height: 24);
                    case 11:
                      return PremiumLockWidget(
                        isLocked: !isPremium,
                        onUnlockTap: () => _showUpgradeDialog(context, ref),
                        child: portfolioAsync.when(
                          data: (vm) => RebalanceSuggestionWidget(
                            currentAllocation: vm.allocation,
                            targetAllocation: const {
                              AssetType.stock: 60,
                              AssetType.etf: 20,
                              AssetType.crypto: 10,
                              AssetType.cash: 10,
                            }, // Mock target
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (e, s) => const SizedBox.shrink(),
                        ),
                      );
                    case 12:
                      return const SizedBox(height: 24);
                    case 13:
                      return Row(
                        children: [
                          Expanded(
                            flex: 6,
                            child: Container(), // Spacer or other widget
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 4,
                            child: healthAsync.when(
                              data: (health) => RiskMeterWidget(
                                riskScore: health.riskScore,
                                isAdvanced: isPremium,
                              ),
                              loading: () => const _LoadingCard(height: 150),
                              error: (err, stack) => const SizedBox.shrink(),
                            ),
                          ),
                        ],
                      );
                    default:
                      return const SizedBox.shrink();
                  }
                },
              ),

              // 7. News Feed Sheet (Apple Stocks Style)
              NotificationListener<DraggableScrollableNotification>(
                onNotification: (notification) {
                  // Optional: Adjust opacity of background based on extent
                  return true;
                },
                child: DraggableScrollableSheet(
                  initialChildSize: 0.12,
                  minChildSize: 0.12,
                  maxChildSize: 0.9,
                  builder: (context, scrollController) {
                    return marketNewsAsync.when(
                      data: (news) => ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24)),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              color: GlassTheme.bgSecondary
                                  .withValues(alpha: 0.6),
                              border: const Border(
                                  top: BorderSide(
                                      color: GlassTheme.cardBorder)),
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: 12),
                                Container(
                                    width: 40,
                                    height: 4,
                                    decoration: BoxDecoration(
                                        color: GlassTheme.textTertiary,
                                        borderRadius:
                                            BorderRadius.circular(2))),
                                const SizedBox(height: 12),
                                const Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 16.0),
                                  child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text('Market Intelligence',
                                          style: TextStyle(
                                              color: GlassTheme.textPrimary,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold))),
                                ),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: NewsFeedWidget(
                                    news: news,
                                    scrollController: scrollController,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      loading: () => ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(24)),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              color: GlassTheme.bgSecondary
                                  .withValues(alpha: 0.6),
                            ),
                            child: const Center(
                                child: CircularProgressIndicator()),
                          ),
                        ),
                      ),
                      error: (err, stack) => const SizedBox.shrink(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpgradeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GlassTheme.bgElevated,
        title: const Text('Upgrade to Premium',
            style: TextStyle(color: GlassTheme.textPrimary)),
        content: const Text(
          'Unlock advanced analytics, FIRE projections, and personalized financial health insights.',
          style: TextStyle(color: GlassTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: GlassTheme.textTertiary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              showPaywallSheet(context, domain: 'Finance');
            },
            style: ElevatedButton.styleFrom(backgroundColor: GlassTheme.financeColor),
            child: const Text('Upgrade Now',
                style: TextStyle(color: GlassTheme.bgPrimary)),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  final double height;
  const _LoadingCard({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: GlassTheme.cardDecoration(radius: 24),
      child:
          const Center(child: CircularProgressIndicator(color: GlassTheme.textTertiary)),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  const _ErrorCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(
        radius: 16,
        color: GlassTheme.error.withValues(alpha: 0.1),
        border: GlassTheme.error.withValues(alpha: 0.3),
      ),
      child: Text('Error: $message',
          style: const TextStyle(color: GlassTheme.error)),
    );
  }
}
