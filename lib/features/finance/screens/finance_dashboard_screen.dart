import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/asset.dart';
import '../providers/finance_provider.dart';
import '../../subscription/providers/subscription_provider.dart';
import '../presentation/widgets/wealth_command_card.dart';
import '../presentation/widgets/quick_action_buttons.dart';
import '../presentation/widgets/basic_financial_metrics_widget.dart';
import '../presentation/widgets/financial_health_widget.dart';
import '../presentation/widgets/fire_projection_widget.dart';
import '../presentation/widgets/rebalance_suggestion_widget.dart';
import '../presentation/widgets/risk_meter_widget.dart';
import '../presentation/widgets/news_feed_widget.dart';
import '../../../shared/widgets/premium_lock_widget.dart';

class FinanceDashboardScreen extends ConsumerWidget {
  const FinanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch providers
    final portfolioAsync = ref.watch(portfolioProvider);
    final healthAsync = ref.watch(financialHealthProvider);
    final fireAsync = ref.watch(fireProjectionProvider);
    final marketNewsAsync = ref.watch(marketNewsProvider);
    final subscriptionState = ref.watch(subscriptionProvider);

    final isPremium = subscriptionState.isPremium;

    return Scaffold(
      backgroundColor: Colors.black, // Premium Dark Theme
      appBar: AppBar(
        title: const Text('Wealth Command', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => context.push('/onboarding/finance'),
            icon: const Icon(Icons.tune, color: Colors.white54),
            tooltip: 'Update Finance Setup',
          ),
          Switch(
            value: isPremium,
            onChanged: (val) {
              if (val) {
                ref.read(subscriptionProvider.notifier).upgradeToPremium();
              } else {
                ref.read(subscriptionProvider.notifier).downgradeToFree();
              }
            },
            activeColor: Colors.amber,
          ),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined, color: Colors.white)),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Wealth Command Card
                  portfolioAsync.when(
                    data: (portfolio) => WealthCommandCard(
                      netWorth: portfolio.netWorth,
                      totalAssets: portfolio.totalAssets,
                      totalLiabilities: portfolio.totalLiabilities,
                      dailyChangePercent: portfolio.dailyGrowthPercent,
                      monthlyChangePercent: portfolio.monthlyGrowthPercent,
                      ytdChangePercent: portfolio.ytdGrowthPercent,
                      allocation: portfolio.allocation,
                      historySpots: portfolio.history,
                    ),
                    loading: () => const _LoadingCard(height: 220),
                    error: (err, stack) => _ErrorCard(message: err.toString()),
                  ),
                  const SizedBox(height: 24),

                  // 2. Quick Action Buttons
                  const QuickActionButtons(),
                  const SizedBox(height: 24),

                  // 3. Basic Financial Metrics (FREE)
                  healthAsync.when(
                    data: (health) => BasicFinancialMetricsWidget(
                      savingsRate: health.savingsRate,
                      liquidityMonths: health.emergencyFundCoverage,
                      debtAssetRatio: health.debtToAssetRatio,
                      riskScore: health.riskScore,
                    ),
                    loading: () => const _LoadingCard(height: 120),
                    error: (err, stack) => const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 24),

                  // 4. Financial Health (PREMIUM)
                  PremiumLockWidget(
                    isLocked: !isPremium,
                    onUnlockTap: () => _showUpgradeDialog(context, ref),
                    child: healthAsync.when(
                      data: (health) => FinancialHealthWidget(healthScore: health),
                      loading: () => const _LoadingCard(height: 150),
                      error: (err, stack) => _ErrorCard(message: err.toString()),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 5. FIRE Projection (PREMIUM)
                  PremiumLockWidget(
                    isLocked: !isPremium,
                    onUnlockTap: () => _showUpgradeDialog(context, ref),
                    child: fireAsync.when(
                      data: (projection) => FireProjectionWidget(projection: projection),
                      loading: () => const _LoadingCard(height: 150),
                      error: (err, stack) => _ErrorCard(message: err.toString()),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 6. Rebalance Suggestions
                  PremiumLockWidget(
                    isLocked: !isPremium,
                    onUnlockTap: () => _showUpgradeDialog(context, ref),
                    child: portfolioAsync.when(
                      data: (portfolio) => RebalanceSuggestionWidget(
                          currentAllocation: portfolio.allocation,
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
                  ),

                   const SizedBox(height: 24),

                  // 6. Risk Meter
                   Row(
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
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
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
                  data: (news) => Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                      boxShadow: [
                         BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -5))
                      ]
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),
                        Container(
                          width: 40, 
                          height: 4, 
                          decoration: BoxDecoration(color: Colors.grey[800], borderRadius: BorderRadius.circular(2))
                        ),
                        const SizedBox(height: 12),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.0),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text('Market Intelligence', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))
                          ),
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
                  loading: () => Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, stack) => const SizedBox.shrink(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showUpgradeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Upgrade to Premium', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Unlock advanced analytics, FIRE projections, and personalized financial health insights.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(subscriptionProvider.notifier).upgradeToPremium();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Upgrade Now', style: TextStyle(color: Colors.black)),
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
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Center(child: CircularProgressIndicator(color: Colors.white24)),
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
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text('Error: $message', style: const TextStyle(color: Colors.redAccent)),
    );
  }
}
