import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/assets` — Varlıklar listesi (v2 L5). Fiziksel varlık envanteri: araç,
/// beyaz eşya, elektronik, diğer. `vehicle_screen.dart`'ın yerini alır;
/// gerçek `assetsListProvider` verisi olmadan uydurma dashboard göstermez.
class AssetsListScreen extends ConsumerWidget {
  const AssetsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final assetsAsync = ref.watch(assetsListProvider);
    final dueItems = ref.watch(assetDueItemsProvider).value ?? const [];

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.assetsTitle,
        sync: SyncStatus.synced,
        trailing: [
          Tooltip(
            message: l10n.assetsEmptyCta,
            child: InkWell(
              onTap: () => context.push('/assets/new'),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.add,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: assetsAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (e, _) => Center(
          child: Text(
            '—',
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ),
        data: (assets) => assets.isEmpty
            ? _emptyView(context)
            : _listView(context, assets, dueItems),
      ),
    );
  }

  Widget _emptyView(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        const SizedBox(height: LifeTokens.space5),
        EmptyState(
          message: l10n.assetsEmpty,
          icon: Icons.inventory_2_outlined,
          cta: l10n.assetsEmptyCta,
          onCta: () => context.push('/assets/new'),
        ),
      ],
    );
  }

  Widget _listView(
    BuildContext context,
    List<PhysicalAssetData> assets,
    List<AssetDueItem> dueItems,
  ) {
    final dueCountByAsset = <String, int>{};
    for (final item in dueItems) {
      dueCountByAsset[item.assetId] = (dueCountByAsset[item.assetId] ?? 0) + 1;
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      itemCount: assets.length,
      itemBuilder: (context, i) {
        final asset = assets[i];
        return _assetRow(context, asset, dueCountByAsset[asset.id] ?? 0);
      },
    );
  }

  Widget _assetRow(
    BuildContext context,
    PhysicalAssetData asset,
    int dueCount,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final subtitle = asset.kind == 'vehicle' && asset.mileageKm != null
        ? '${_kindLabel(l10n, asset.kind)} · ${asset.mileageKm!.round()} km'
        : _kindLabel(l10n, asset.kind);

    return InkWell(
      onTap: () => context.push('/assets/${asset.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset.name,
                    style: LifeType.h2(context).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            if (dueCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).danger.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                ),
                child: Text(
                  '$dueCount',
                  style: LifeType.numCaption(context).copyWith(
                    color: LifePalette.of(context).danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _kindLabel(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'vehicle' => l10n.assetsKindVehicle,
        'appliance' => l10n.assetsKindAppliance,
        'electronics' => l10n.assetsKindElectronics,
        _ => l10n.assetsKindOther,
      };
}
