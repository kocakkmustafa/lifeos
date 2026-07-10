import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/hub_sheet.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/vehicle` — Claude Design V2.
///
/// Gerçek araç verisi bağlanana kadar dürüst boş-durum gösterir; uydurma
/// dashboard (Civic/Yamaha, sahte KPI/timeline) yok. Quick-add hub sheet
/// üzerinden veri ekleme yönlendirmesi sunar.
class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key});

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.miscVehicleTopBarLabel,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: _emptyView(context, l10n),
    );
  }

  /// Taze kurulumda (araç yok) dürüst boş-durum — uydurma dashboard yerine.
  Widget _emptyView(BuildContext context, AppLocalizations l10n) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        const SizedBox(height: LifeTokens.space5),
        EmptyState(
          message: l10n.miscVehicleEmpty,
          icon: Icons.directions_car_outlined,
          cta: l10n.miscVehicleEmptyCta,
          onCta: () => _openHubSheet(context),
        ),
      ],
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // Bottom sheet hub
  // ════════════════════════════════════════════════════════════════════

  void _openHubSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showHubSheet(
      context,
      title: l10n.miscVehicleHubSheetTitle,
      subtitle: l10n.miscVehicleHubSheetSubtitle,
      children: [
        Text(l10n.miscVehicleSectionQuickAdd,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.local_gas_station,
          title: l10n.miscVehicleQuickFuelTitle,
          subtitle: l10n.miscVehicleQuickFuelSub,
          route: '/quick-add',
        ),
        HubSheetRow(
          icon: Icons.build,
          title: l10n.miscVehicleQuickServiceTitle,
          subtitle: l10n.miscVehicleQuickServiceSub,
          route: '/quick-add',
        ),
        HubSheetRow(
          icon: Icons.receipt_long,
          title: l10n.miscVehicleQuickExpenseTitle,
          subtitle: l10n.miscVehicleQuickExpenseSub,
          route: '/quick-add',
        ),

        const SizedBox(height: LifeTokens.space5),
        Text(l10n.miscVehicleSectionTemplates,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: 8),
        HubSheetRow(
          icon: Icons.calendar_month,
          title: l10n.miscVehicleTplScheduleTitle,
          subtitle: l10n.miscVehicleTplScheduleSub,
          route: '/templates/library/vehicle',
        ),
        HubSheetRow(
          icon: Icons.directions_car,
          title: l10n.miscVehicleTplByFuelTitle,
          subtitle: l10n.miscVehicleTplByFuelSub,
          route: '/templates/library/vehicle',
        ),
        HubSheetRow(
          icon: Icons.ac_unit,
          title: l10n.miscVehicleTplSeasonalTitle,
          subtitle: l10n.miscVehicleTplSeasonalSub,
          route: '/templates/library/vehicle',
          isLast: true,
        ),
      ],
    );
  }
}
