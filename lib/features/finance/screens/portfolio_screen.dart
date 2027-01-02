import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/finance_a_parts.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

/// `/finance/portfolio` — Gümüş Erik Portföy (tuval Finans4). Değerler
/// kullanıcının girdiği `Assets` kayıtlarından gelir; canlı fiyat yoktur.
/// Varlık ekleme sohbetin yazabildiği bir tür değil: "Sohbette sor".
class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final async = ref.watch(assetsProvider);
    return LifeScreenScaffold(
      title: s.finPortfolioTitle,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          finAsync(
            context,
            async,
            s.finLoadError,
            (assets) => assets.isEmpty
                ? FinNote(s.finNoAssets)
                : _Content(assets: assets),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
          FinTrust([
            s.notInvestment,
            s.finPricesDelayed,
            s.finValuesUserEntered,
          ]),
        ],
      ),
    );
  }
}

class _Content extends ConsumerWidget {
  const _Content({required this.assets});
  final List<AssetView> assets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final counted = [
      for (final a in assets)
        if (a.counted) a,
    ];
    final total = counted.fold<double>(0, (a, b) => a + b.value);
    final byType = <String, double>{};
    for (final a in counted) {
      byType[a.assetType] = (byType[a.assetType] ?? 0) + a.value;
    }
    final types = byType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeHeroCard(
          label: s.finNetWorth,
          value: formatFinanceMoney(total, symbol: symbol),
          caption: s.finAssetsCount(assets.length),
        ),
        const OpenChoiceTotalNote(form: 'finance_holding'),
        FinSection(s.finAllocation),
        FinRows(
          rows: [
            for (var i = 0; i < types.length; i++)
              FinRow(
                title: types[i].key,
                value: total <= 0
                    ? null
                    : lifePercent(types[i].value / total * 100),
                bar: total <= 0 ? 0 : types[i].value / total,
                caption: formatFinanceMoney(types[i].value, symbol: symbol),
                divider: i != types.length - 1,
              ),
          ],
        ),
        FinSection(s.finHoldings),
        FinRows(
          rows: [
            for (var i = 0; i < assets.length; i++)
              FinRow(
                title: assets[i].assetName,
                subtitle: assets[i].assetType,
                value: assets[i].counted
                    ? formatFinanceMoney(assets[i].value, symbol: symbol)
                    : null,
                extra: OpenChoiceOf(
                  form: 'finance_holding',
                  rowId: assets[i].id,
                ),
                divider: i != assets.length - 1,
                onTap: !assets[i].counted
                    ? null
                    : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PortfolioAssetDetailScreen(
                            asset: assets[i],
                            portfolioTotal: total,
                          ),
                        ),
                      ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Varlık ayrıntısı (tuval Finans4, ikinci pano). Kâr/zarar yalnız kullanıcı
/// güncel değer girmişse ve maliyet biliniyorsa gösterilir (↑ / ↓ + işaret).
class PortfolioAssetDetailScreen extends ConsumerWidget {
  const PortfolioAssetDetailScreen({
    super.key,
    required this.asset,
    required this.portfolioTotal,
  });
  final AssetView asset;
  final double portfolioTotal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final detail = ref.watch(assetDetailProvider(asset.id)).value;
    final share = portfolioTotal <= 0 ? 0.0 : asset.value / portfolioTotal;
    final cost = detail?.cost ?? 0;
    final showGain = detail != null && detail.hasOverride && cost > 0;
    final gain = asset.value - cost;
    final gainPct = cost <= 0 ? 0.0 : gain / cost * 100;
    final arrow = gain >= 0 ? '↑' : '↓';
    return LifeScreenScaffold(
      title: asset.assetName,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          LifeHeroCard(
            label: asset.assetType,
            value: formatFinanceMoney(asset.value, symbol: symbol),
            caption: showGain
                ? '$arrow ${formatFinanceMoney(gain, symbol: symbol, signed: true)} · ${s.finVsCost.toLowerCase()} ${gain >= 0 ? '+' : '−'}${formatFinancePercent1(gainPct.abs(), locale: s.l10n.localeName)}'
                : null,
          ),
          const SizedBox(height: LifeTokens.space4),
          FinRows(
            rows: [
              FinKv(
                s.finShare,
                lifePercent(share * 100, locale: s.l10n.localeName),
              ),
              if (detail != null && detail.quantity > 0)
                FinKv(s.finQuantity, detail.quantity.toString()),
              if (detail != null && detail.avgPrice > 0)
                FinKv(
                  s.finAvgCost,
                  formatFinanceMoney(detail.avgPrice, symbol: symbol),
                ),
              if (cost > 0)
                FinKv(s.finTotalCost, formatFinanceMoney(cost, symbol: symbol)),
              if (showGain)
                FinKv(
                  s.finVsCost,
                  '$arrow ${gain >= 0 ? '+' : '−'}${formatFinancePercent1(gainPct.abs(), locale: s.l10n.localeName)}',
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
          FinTrust([s.notInvestment, s.finPricesDelayed]),
        ],
      ),
    );
  }
}
