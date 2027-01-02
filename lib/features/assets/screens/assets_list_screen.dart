import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/asset_reminders.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_varlik_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

/// `/assets` — Gümüş Erik Varlıklar (LIFE-UI-05, tuval Varlik1).
///
/// Okuma ekranı: varlık sayısı ve yaklaşan işler kahramanda, varlıklar kart
/// içinde satır satır. Varlık ekleme sohbetin yazabildiği bir tür değildir;
/// ekranda form yok, "Sohbette sor" bağlantısı var.
class AssetsListScreen extends ConsumerWidget {
  const AssetsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final assetsAsync = ref.watch(assetsListProvider);
    final dueItems = ref.watch(assetDueItemsProvider).value ?? const [];
    final open = ref.watch(openChoicesProvider).value ?? OpenChoices.none;

    return LifeScreenScaffold(
      title: l10n.assetsTitle,
      showBack: true,
      child: assetsAsync.when(
        loading: () =>
            Center(child: CircularProgressIndicator(color: p.accent)),
        error: (e, _) => Center(
          child: Text(
            '—',
            style: LifeType.body(context).copyWith(color: p.inkSecondary),
          ),
        ),
        data: (assets) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            if (assets.isEmpty)
              LifeCard(
                child: Text(
                  s.assetsEmptyNeutral,
                  style: LifeType.body(context).copyWith(color: p.inkSecondary),
                ),
              )
            else ...[
              _hero(context, s, assets.length, dueItems),
              const SizedBox(height: LifeTokens.space4),
              LifeCard(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    for (var i = 0; i < assets.length; i++) ...[
                      _assetRow(
                        context,
                        l10n,
                        s,
                        assets[i],
                        dueItems.where((d) => d.assetId == assets[i].id).length,
                        divider: i < assets.length - 1,
                        waits: open.withoutCommon('thing', assets[i].id),
                      ),
                      OpenChoiceOf(
                        form: 'thing',
                        rowId: assets[i].id,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: LifeTokens.space4),
            LifeChatLink(label: s.chatAsk),
          ],
        ),
      ),
    );
  }

  Widget _hero(
    BuildContext context,
    LifeStrings s,
    int count,
    List<AssetDueItem> dueItems,
  ) {
    final days = [
      for (final d in dueItems)
        if (d.dueInDays != null) d.dueInDays!,
    ]..sort();
    final caption = dueItems.isEmpty
        ? s.assetsNoUpcoming
        : [
            s.assetsUpcomingJobs(dueItems.length),
            if (days.isNotEmpty) s.assetsNearestInDays(days.first),
          ].join(' · ');
    return LifeHeroCard(
      label: s.assetsHeroLabel,
      value: '$count',
      caption: caption,
    );
  }

  Widget _assetRow(
    BuildContext context,
    AppLocalizations l10n,
    LifeStrings s,
    PhysicalAssetData asset,
    int dueCount, {
    required bool divider,
    required bool waits,
  }) {
    final p = LifePalette.of(context);
    final parts = <String>[
      _kindLabel(l10n, asset.kind),
      if (asset.kind == 'vehicle' && asset.mileageKm != null && !waits)
        s.assetsMileageLine(lifeGrouped(asset.mileageKm!.round())),
    ];
    return LifeRow(
      title: asset.name,
      subtitle: parts.join(' · '),
      divider: divider,
      onTap: () => context.push('/assets/${asset.id}'),
      // The count has words: at large text it wraps inside its part of the
      // row instead of pushing the row wider than the screen.
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dueCount > 0) ...[
              Flexible(
                child: Text(
                  s.assetsDueCount(dueCount),
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.danger, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Icon(Icons.chevron_right_rounded, size: 20, color: p.inkSecondary),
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
