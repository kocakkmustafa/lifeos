import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/vehicle` — Honda Civic hero + tabs + günlük plan.
///
/// Hero reads `vehicles_list` from encrypted Hive. When empty (no
/// vehicle added yet), falls back to a clearly-labelled demo so the
/// screen is still navigable. A vehicle modal in v1.1 will write here.
class VehicleScreen extends StatefulWidget {
  const VehicleScreen({super.key});

  @override
  State<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends State<VehicleScreen> {
  int _activeTab = 0;
  static const _tabs = ['Bugün', 'Servis', 'Sigorta', 'Yakıt', 'Maliyet', 'Araçlar'];

  late _VehicleHero _hero;

  @override
  void initState() {
    super.initState();
    _hero = _aggregate();
  }

  _VehicleHero _aggregate() {
    final vehicles = _readList('vehicles_list');
    if (vehicles.isEmpty) {
      return const _VehicleHero(
        title: 'Honda Civic 2018',
        subtitle: 'demo veri · Ben → Araçlar\'dan kendi aracını ekle',
        kmMonth: '1.840',
        consumption: '6.4',
        cost: '₺4.820',
        aiLine:
            '"Demo araç gösteriliyor. Kendi aracını eklediğinde gerçek veriler buraya gelecek."',
      );
    }
    final v = vehicles.first;
    return _VehicleHero(
      title: (v['name'] as String?) ?? 'Araç',
      subtitle:
          '${v['totalKm'] ?? '—'} km · son dolum ${v['lastFuelDays'] ?? '—'} gün önce',
      kmMonth: '${v['kmThisMonth'] ?? '—'}',
      consumption: '${v['avgConsumption'] ?? '—'}',
      cost: '₺${v['costThisMonth'] ?? '—'}',
      aiLine: '"${v['aiInsight'] ?? 'Araç verilerin temiz görünüyor.'}"',
    );
  }

  static List<Map<String, dynamic>> _readList(String key) {
    final raw = HiveService.readBox(key);
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Araç', breadcrumb: 'Alanlar'),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_hero.title,
                          style: Theme.of(context).textTheme.displayMedium),
                      const SizedBox(height: AppSpace.s1),
                      Text(_hero.subtitle,
                          style: AppTypography.mono(
                              size: 13, color: t.inkTertiary)),
                      const SizedBox(height: AppSpace.s3),
                      // 3-stat row
                      Row(
                        children: [
                          Expanded(
                            child: _VehicleStat(
                                label: 'KM (bu ay)',
                                value: _hero.kmMonth,
                                hint: '+%4 ortalama'),
                          ),
                          Expanded(
                            child: _VehicleStat(
                                label: 'Tüketim',
                                value: _hero.consumption,
                                hint: 'lt/100 ort'),
                          ),
                          Expanded(
                            child: _VehicleStat(
                                label: 'Maliyet',
                                value: _hero.cost,
                                hint: 'bu ay'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpace.s5),
                  child: AiLineCard(message: _hero.aiLine),
                ),
                const SizedBox(height: AppSpace.s4),
                PillNav(
                  tabs: _tabs,
                  activeIndex: _activeTab,
                  onTap: (i) => setState(() => _activeTab = i),
                ),
                const SizedBox(height: AppSpace.s4),
                _buildTabContent(),
                const SizedBox(height: AppSpace.s8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_activeTab) {
      case 0:
        return const _VehicleTodayTimeline();
      case 1:
        return const _ServiceTab();
      case 2:
        return const _InsuranceTab();
      case 3:
        return const _FuelTab();
      case 4:
        return const _CostTab();
      case 5:
        return const _VehiclesListTab();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _VehicleHero {
  final String title;
  final String subtitle;
  final String kmMonth;
  final String consumption;
  final String cost;
  final String aiLine;
  const _VehicleHero({
    required this.title,
    required this.subtitle,
    required this.kmMonth,
    required this.consumption,
    required this.cost,
    required this.aiLine,
  });
}

class _VehicleStat extends StatelessWidget {
  final String label;
  final String value;
  final String hint;
  const _VehicleStat({
    required this.label,
    required this.value,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: AppTypography.label(color: t.inkTertiary)),
        Text(value,
            style: AppTypography.mono(
                size: 22, weight: FontWeight.w500, color: t.inkPrimary)),
        Text(hint,
            style: AppTypography.mono(
                size: 11, weight: FontWeight.w400, color: t.inkTertiary)),
      ],
    );
  }
}

class _VehicleTodayTimeline extends StatelessWidget {
  const _VehicleTodayTimeline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          SectionHeader('Bugün'),
          EmptyState(
              icon: Icons.directions_car_outlined,
              message: 'Bugün araçla ilgili etkinlik yok.'),
          SectionHeader('Geçen 7 gün'),
          TimelineRow(
            time: '17 Nis',
            title: 'Yakıt dolumu',
            meta: 'Petrol Ofisi · 38 L · 5.6 lt/100',
            trailing: '-₺2.140',
            domain: 'vehicle',
            done: true,
          ),
          TimelineRow(
            time: '14 Nis',
            title: 'Servis hatırlatma',
            meta: '25 gün kaldı · 15.000 km bakım',
            domain: 'vehicle',
            planned: true,
          ),
          TimelineRow(
            time: '10 Nis',
            title: 'Sigorta yenileme',
            meta: '2 ay sonra',
            domain: 'vehicle',
            planned: true,
          ),
          SizedBox(height: AppSpace.s3),
          AppChip(label: '+ Yakıt / Servis / Gider', icon: Icons.add),
        ],
      ),
    );
  }
}

class _ServiceTab extends StatelessWidget {
  const _ServiceTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Sıradaki bakım'),
          AiLineCard(
            message: '"15.000 km bakım. 25 gün veya 1.816 km kaldı."',
          ),
          SizedBox(height: AppSpace.s4),
          SectionHeader('Servis geçmişi'),
          MetricRow(
              label: '12 Şub 2026',
              value: '₺3.840',
              sub: 'Yağ + filtre · 88.500 km'),
          MetricRow(
              label: '20 Eki 2025',
              value: '₺6.200',
              sub: 'Periyodik bakım · 80.000 km'),
          MetricRow(
              label: '10 Tem 2025',
              value: '₺1.480',
              sub: 'Ön balata · 76.200 km'),
        ],
      ),
    );
  }
}

class _InsuranceTab extends StatelessWidget {
  const _InsuranceTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Aktif poliçeler'),
          MetricRow(
              label: 'Trafik sigortası',
              value: '₺2.180',
              sub: 'Anadolu · 28 Haz 2026 sona eriyor'),
          MetricRow(
              label: 'Kasko',
              value: '₺6.420',
              sub: 'Allianz · 18 Eyl 2026 sona eriyor'),
          MetricRow(
              label: 'Ferdi kaza',
              value: '₺480',
              sub: 'Allianz · 18 Eyl 2026 sona eriyor'),
        ],
      ),
    );
  }
}

class _FuelTab extends StatelessWidget {
  const _FuelTab();

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('6.4 lt/100',
              style: AppTypography.mono(
                  size: 32, weight: FontWeight.w500, color: t.inkPrimary)),
          Text('son 30 gün ortalaması',
              style: AppTypography.label(color: t.inkTertiary)),
          const SizedBox(height: AppSpace.s4),
          const Sparkline(values: [5.8, 6.0, 5.9, 6.1, 6.3, 6.4, 6.4], height: 50),
          const SizedBox(height: AppSpace.s4),
          const SectionHeader('Son dolumlar'),
          const MetricRow(
              label: '17 Nis · PO',
              value: '38 L',
              sub: '₺56.30/L · 5.6 lt/100'),
          const MetricRow(
              label: '8 Nis · OPET',
              value: '42 L',
              sub: '₺56.10/L · 6.2 lt/100'),
          const MetricRow(
              label: '28 Mar · Shell',
              value: '40 L',
              sub: '₺55.80/L · 6.4 lt/100'),
        ],
      ),
    );
  }
}

class _CostTab extends StatelessWidget {
  const _CostTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Bu ay'),
          ProgressLine(label: 'Yakıt', value: 0.50, current: 2400, max: 4800),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Servis', value: 0.20, current: 480, max: 2400),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Sigorta', value: 0.10, current: 240, max: 2400),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Vergi', value: 0.04, current: 100, max: 2400),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Diğer', value: 0.04, current: 100, max: 2400),
        ],
      ),
    );
  }
}

class _VehiclesListTab extends StatelessWidget {
  const _VehiclesListTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          MetricRow(label: 'Honda Civic 2018', value: '92.400 km', sub: 'aktif'),
          MetricRow(label: 'Renault Clio 2014', value: '184.200 km', sub: 'pasif'),
          AppChip(label: '+ Araç ekle', icon: Icons.add),
        ],
      ),
    );
  }
}
