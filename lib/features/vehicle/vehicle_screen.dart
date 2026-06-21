import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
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
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LifeTokens.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: LifeTokens.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(l10n.miscVehicleHubSheetTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(l10n.miscVehicleHubSheetSubtitle,
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                Text(l10n.miscVehicleSectionQuickAdd,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.local_gas_station, l10n.miscVehicleQuickFuelTitle,
                    l10n.miscVehicleQuickFuelSub, '/quick-add'),
                _sheetRow(ctx, Icons.build, l10n.miscVehicleQuickServiceTitle,
                    l10n.miscVehicleQuickServiceSub, '/quick-add'),
                _sheetRow(ctx, Icons.receipt_long, l10n.miscVehicleQuickExpenseTitle,
                    l10n.miscVehicleQuickExpenseSub, '/quick-add'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.miscVehicleSectionTemplates,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.calendar_month, l10n.miscVehicleTplScheduleTitle,
                    l10n.miscVehicleTplScheduleSub,
                    '/templates/library/vehicle'),
                _sheetRow(ctx, Icons.directions_car, l10n.miscVehicleTplByFuelTitle,
                    l10n.miscVehicleTplByFuelSub,
                    '/templates/library/vehicle'),
                _sheetRow(ctx, Icons.ac_unit, l10n.miscVehicleTplSeasonalTitle,
                    l10n.miscVehicleTplSeasonalSub,
                    '/templates/library/vehicle', isLast: true),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetRow(BuildContext context, IconData icon, String title,
      String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        context.push(route);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: LifeTokens.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.body(context)
                          .copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: LifeType.caption(context)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                color: LifeTokens.inkTertiary, size: 18),
          ],
        ),
      ),
    );
  }

}
