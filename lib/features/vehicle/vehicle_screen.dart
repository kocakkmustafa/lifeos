import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/vehicle` — Claude Design V2.
///
/// Hero: active vehicle title + multi-vehicle switcher + 3 mono KPI grid
/// (consumption · this month km · monthly cost). Pill nav · last-7-days
/// timeline · 3 quick-add chips.
class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key});

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen> {
  int _pill = 0;
  int _vehicleIdx = 0;
  // Gerçek araç verisi bağlanana kadar boş — uydurma "Civic/Yamaha" yok.
  static const _vehicles = <String>[];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pills = <String>[
      l10n.miscVehiclePillToday,
      l10n.miscVehiclePillService,
      l10n.miscVehiclePillInsurance,
      l10n.miscVehiclePillFuel,
      l10n.miscVehiclePillCost,
      l10n.miscVehiclePillVehicles,
    ];
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.miscVehicleTopBarLabel,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: _vehicles.isEmpty
          ? _emptyView(context, l10n)
          : ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  'Honda Civic 2018',
                  style: LifeType.h1(context).copyWith(fontSize: 24),
                ),
              ),
              _vehicleSwitcher(),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '92.400 km · son dolum 4 gün önce · servis 3 hafta sonra',
            style: LifeType.numCaption(context).copyWith(fontSize: 13),
          ),
          const SizedBox(height: LifeTokens.space5),
          _kpiGrid(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'ASİSTAN',
            body:
                '"Yakıt tüketimin son 3 ay %12 arttı. Lastik basıncını kontrol etmeyi düşün."',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: pills,
            selectedIndex: _pill,
            onChanged: (i) => setState(() => _pill = i),
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: l10n.miscVehicleHubChip,
              accent: true,
              leading: Icons.add,
              onTap: () => _openHubSheet(context),
            ),
          ),
        ],
      ),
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
  // Pill-driven liste
  // ════════════════════════════════════════════════════════════════════

  List<Widget> _pillContent() {
    switch (_pill) {
      case 1:
        return _serviceList();
      case 2:
        return _insuranceList();
      case 3:
        return _fuelList();
      case 4:
        return _costList();
      case 5:
        return _vehiclesList();
      case 0:
      default:
        return _todayTimeline();
    }
  }

  List<Widget> _todayTimeline() {
    return const [
      TimelineRow(
        time: '17 Nis',
        title: 'Yakıt dolumu',
        detail: '38 L · ₺56.30/L · OPET Maslak',
        trailing: '₺2.140',
      ),
      TimelineRow(
        time: '14 Nis',
        title: 'Servis hatırlatması',
        detail: 'Periyodik bakım · 25 gün kaldı',
        trailing: '●',
        trailingColor: LifeTokens.warning,
      ),
      TimelineRow(
        time: '10 Nis',
        title: 'Sigorta yenileme',
        detail: 'Kasko · 2 ay sonra',
        trailing: '2 ay',
      ),
      TimelineRow(
        time: '29 Nis',
        title: 'Bugün araç olayı yok',
        detail: 'Hesap özetinde sıfır gider',
        trailing: '—',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }

  List<Widget> _serviceList() {
    return const [
      TimelineRow(
        time: '95K km',
        title: 'Periyodik bakım — planlanmış',
        detail: 'Yağ + filtreler · 25 gün kaldı',
        trailing: '₺1.800',
        dim: true,
      ),
      TimelineRow(
        time: '80K km',
        title: 'Yağ değişimi',
        detail: 'TotalEnergies 5W-30 · 18 Eki',
        trailing: '₺1.450',
        done: true,
      ),
      TimelineRow(
        time: '75K km',
        title: 'Fren balatası',
        detail: 'Ön takım · 02 Eki',
        trailing: '₺2.200',
        done: true,
      ),
      TimelineRow(
        time: '60K km',
        title: 'Triger seti + su pompası',
        detail: '15 Tem',
        trailing: '₺6.800',
        done: true,
      ),
      TimelineRow(
        time: '50K km',
        title: 'Hava + polen filtresi',
        detail: '03 May',
        trailing: '₺850',
        done: true,
        showBottomBorder: true,
      ),
    ];
  }

  List<Widget> _insuranceList() {
    return const [
      TimelineRow(
        time: '02 Tem',
        title: 'Kasko sigortası',
        detail: 'AXA · yenileme 2 ay kaldı',
        trailing: '₺8.400',
        dim: true,
      ),
      TimelineRow(
        time: '15 Eyl',
        title: 'Trafik sigortası',
        detail: 'Allianz · yenileme 5 ay kaldı',
        trailing: '₺1.200',
        dim: true,
      ),
      TimelineRow(
        time: '2025',
        title: 'Bu yıl toplam',
        detail: 'Kasko + trafik',
        trailing: '₺9.600',
        showBottomBorder: true,
      ),
    ];
  }

  List<Widget> _fuelList() {
    return const [
      TimelineRow(
        time: '17 Nis',
        title: '38 L · OPET',
        detail: '₺56.30/L · tank dolduruldu',
        trailing: '₺2.140',
        done: true,
      ),
      TimelineRow(
        time: '11 Nis',
        title: '30 L · Shell',
        detail: '₺56.10/L · yarım depo',
        trailing: '₺1.683',
        done: true,
      ),
      TimelineRow(
        time: '04 Nis',
        title: '40 L · BP',
        detail: '₺55.90/L · tank dolduruldu',
        trailing: '₺2.236',
        done: true,
      ),
      TimelineRow(
        time: 'Ay',
        title: 'Bu ay tüketim',
        detail: '5.6 lt/100km · 1.240 km',
        trailing: '108 L',
      ),
      TimelineRow(
        time: 'Trend',
        title: 'Son 3 ay',
        detail: '%+12 tüketim — lastik basıncı ⚠️',
        trailing: '⚠️',
        showBottomBorder: true,
      ),
    ];
  }

  List<Widget> _costList() {
    return const [
      TimelineRow(time: 'Nis', title: 'Yakıt', trailing: '₺6.059'),
      TimelineRow(time: 'Nis', title: 'Servis (yağ)', trailing: '₺1.450'),
      TimelineRow(time: 'Nis', title: 'Otopark + köprü', trailing: '₺320'),
      TimelineRow(
        time: 'Nis TOPLAM',
        title: '4 ay ortalaması ₺3.840/ay',
        trailing: '₺3.829',
      ),
      TimelineRow(
        time: 'Yıl',
        title: 'YTD 2025',
        detail: 'Yakıt + servis + sigorta',
        trailing: '₺28.400',
        showBottomBorder: true,
      ),
    ];
  }

  List<Widget> _vehiclesList() {
    return const [
      TimelineRow(
        time: 'AKTİF',
        title: 'Honda Civic 2018',
        detail: '92.400 km · benzinli',
        trailing: '⭐',
        done: true,
      ),
      TimelineRow(
        time: '',
        title: 'Yamaha MT-07',
        detail: '24.100 km · benzinli',
        trailing: 'değiştir',
        showBottomBorder: true,
      ),
    ];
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

  Widget _vehicleSwitcher() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(_vehicles.length, (i) {
          final selected = i == _vehicleIdx;
          return InkWell(
            borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
            onTap: () => setState(() => _vehicleIdx = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:
                    selected ? LifeTokens.inkPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
              ),
              child: Text(
                _vehicles[i],
                style: LifeType.caption(context).copyWith(
                  fontSize: 12,
                  color:
                      selected ? LifeTokens.bgPrimary : LifeTokens.inkTertiary,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _kpiGrid(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Kpi(
            label: l10n.miscVehicleKpiConsumption,
            value: '5.6',
            unit: 'lt/100km',
            sub: l10n.miscVehicleKpiConsumptionSub,
          ),
        ),
        Expanded(
          child: _Kpi(
            label: l10n.miscVehicleKpiThisMonth,
            value: '1.240',
            unit: 'km',
            sub: '+18% geçen aydan',
          ),
        ),
        Expanded(
          child: _Kpi(
            label: l10n.miscVehicleKpiMonthly,
            value: '₺3.840',
            sub: l10n.miscVehicleKpiMonthlySub,
          ),
        ),
      ],
    );
  }

}

class _Kpi extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final String? sub;
  const _Kpi({required this.label, required this.value, this.unit, this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              value,
              style: LifeType.numLarge(context).copyWith(fontSize: 28),
            ),
            if (unit != null) ...[
              const SizedBox(width: 4),
              Text(
                unit!,
                style: LifeType.numCaption(context).copyWith(fontSize: 12),
              ),
            ],
          ],
        ),
        if (sub != null) ...[
          const SizedBox(height: 4),
          Text(
            sub!,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifeTokens.inkTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
