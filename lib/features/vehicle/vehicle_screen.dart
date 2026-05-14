import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  static const _pills = ['Bugün', 'Servis', 'Sigorta', 'Yakıt', 'Maliyet', 'Araçlar'];
  static const _vehicles = ['Civic', 'Yamaha'];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Alanlar · Araç',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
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
            items: _pills,
            selectedIndex: _pill,
            onChanged: (i) => setState(() => _pill = i),
          ),
          const SizedBox(height: LifeTokens.space4),
          Text('GEÇEN 7 GÜN', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          ..._timeline(),
          const SizedBox(height: LifeTokens.space4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChipAtom(
                label: '+ Yakıt',
                leading: Icons.add,
                onTap: () => context.push('/quick-add'),
              ),
              ChipAtom(
                label: '+ Servis',
                leading: Icons.add,
                onTap: () => context.push('/quick-add'),
              ),
              ChipAtom(
                label: '+ Gider',
                leading: Icons.add,
                onTap: () => context.push('/quick-add'),
              ),
            ],
          ),
          const SizedBox(height: LifeTokens.space5),
          Text('BAKIM ŞABLONLARI', style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _hubRow(context, 'Servis takvimi',
              '10K/20K/40K/60K km · standart',
              '/templates/library/vehicle'),
          _hubRow(context, 'Yakıt tipine göre',
              'Benzinli, dizel, hybrid/EV özel',
              '/templates/library/vehicle'),
          _hubRow(context, 'Sezonluk hazırlık',
              'Kış (Ekim) · Yaz (Mart)',
              '/templates/library/vehicle'),
          _hubRow(context, 'Tüm şablonlar', 'Detaylı kütüphane',
              '/templates/library', isLast: true),
        ],
      ),
    );
  }

  Widget _hubRow(BuildContext context, String title, String sub, String route,
      {bool isLast = false}) {
    return InkWell(
      onTap: () => context.push(route),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isLast ? Colors.transparent : LifeTokens.line,
            ),
          ),
        ),
        child: Row(
          children: [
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
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _Kpi(
            label: 'TÜKETİM',
            value: '5.6',
            unit: 'lt/100km',
            sub: 'son 30 gün ort.',
          ),
        ),
        Expanded(
          child: _Kpi(
            label: 'BU AY',
            value: '1.240',
            unit: 'km',
            sub: '+18% geçen aydan',
          ),
        ),
        Expanded(
          child: _Kpi(
            label: 'AYLIK',
            value: '₺3.840',
            sub: 'yakıt + servis',
          ),
        ),
      ],
    );
  }

  List<Widget> _timeline() {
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
        title: 'Bugün araç olayı yok — planlanmış',
        detail: 'Hesap özetinde sıfır gider',
        trailing: '—',
        dim: true,
        showBottomBorder: true,
      ),
    ];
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
