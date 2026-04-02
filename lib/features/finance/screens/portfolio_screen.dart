import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portfolioAsync = ref.watch(portfolioProvider);

    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      appBar: AppBar(
        title: const Text("Portfolio Holdings",
            style: TextStyle(color: GlassTheme.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: GlassTheme.textPrimary,
      ),
      body: portfolioAsync.when(
        data: (portfolio) {
          final assets = portfolio.assets;
          // Sort by value desc
          final sortedAssets = List<Asset>.from(assets)
            ..sort((a, b) => b.totalValue.compareTo(a.totalValue));

          if (sortedAssets.isEmpty) {
            return const Center(
                child: Text("No assets found",
                    style: TextStyle(color: GlassTheme.textSecondary)));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sortedAssets.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final asset = sortedAssets[index];
              return _AssetCard(asset: asset);
            },
          );
        },
        loading: () =>
            const Center(child: CircularProgressIndicator(color: GlassTheme.financeColor)),
        error: (err, stack) => Center(
            child: Text('Error: $err',
                style: const TextStyle(color: GlassTheme.error))),
      ),
    );
  }
}

class _AssetCard extends StatelessWidget {
  final Asset asset;

  const _AssetCard({required this.asset});

  @override
  Widget build(BuildContext context) {
    final isProfit = asset.unrealizedProfit >= 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(radius: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: GlassTheme.financeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                asset.name.substring(0, 1),
                style: const TextStyle(
                    color: GlassTheme.financeColor,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(asset.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: GlassTheme.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  "${asset.quantity} ${asset.ticker.isNotEmpty ? asset.ticker : 'Units'} @ \$${asset.currentPrice}",
                  style: const TextStyle(
                      color: GlassTheme.textSecondary, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "\$${asset.totalValue.toStringAsFixed(0)}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: GlassTheme.textPrimary),
              ),
              const SizedBox(height: 2),
              Text(
                "${isProfit ? '+' : ''}${asset.profitPercent.toStringAsFixed(1)}%",
                style: TextStyle(
                  color: isProfit ? GlassTheme.success : GlassTheme.error,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
