import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance` — Claude Design V2.
///
/// Hero: big mono net worth + today delta + 4-segment allocation bar +
/// legend. Pill nav · saatlik işlem timeline · "+ İşlem ekle" CTA.
class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  int _pill = 0;
  static const _pills = [
    'Bugün',
    'Portföy',
    'Bütçe',
    'Hedefler',
    'Abonelikler',
    'Haberler',
  ];

  // Allocation slices (color + share). Sourced from Main Flow.html.
  static const _alloc = [
    (Color(0xFF3D5C70), 0.42, 'Hisse 42%'),
    (Color(0xFF7E9AAE), 0.23, 'Kripto 23%'),
    (Color(0xFFB88A3E), 0.20, 'Nakit 20%'),
    (Color(0xFFC9A86F), 0.15, 'Diğer 15%'),
  ];

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Alanlar · Finans',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          const AiCard(
            roleTag: 'FİNANS',
            body:
                '"Bu ay 3 abonelik kullanılmıyor. ₺240\'lık iptal fırsatı var."',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: _pills,
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              // Wire pill nav to deep routes.
              switch (i) {
                case 1:
                  context.push('/finance/portfolio');
                case 2:
                  context.push('/finance/budget');
                case 3:
                  context.push('/finance/goals');
                case 4:
                  context.push('/finance/subscriptions');
                case 5:
                  context.push('/finance/news');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._timeline(),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: '+ İşlem ekle',
              accent: true,
              leading: Icons.add,
              onTap: () => context.push('/finance/quick-entry'),
            ),
          ),
          const SizedBox(height: LifeTokens.space5),
          Text('FİNANS ŞABLONLARI',
              style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          _hubRow(context, 'Bütçe sistemleri',
              '50/30/20, Zero-based, Envelope · 4 sistem',
              '/templates/library/budget'),
          _hubRow(context, 'Yatırım stratejileri',
              'DCA, 3-Fund, 60/40, All Weather, FIRE',
              '/templates/library/investment'),
          _hubRow(context, 'Borç ödeme planları',
              'Snowball, Avalanche, Birleştirme',
              '/templates/library/debt'),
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

  Widget _hero(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('NET DEĞER', style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Text('₺248.120', style: LifeType.numLarge(context)),
        const SizedBox(height: 2),
        Text(
          '+₺420 · %0.17 bugün',
          style: LifeType.numCaption(context)
              .copyWith(fontSize: 13, color: LifeTokens.success),
        ),
        const SizedBox(height: 16),
        _allocationBar(),
        const SizedBox(height: 10),
        _allocationLegend(context),
      ],
    );
  }

  Widget _allocationBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 4,
        child: Row(
          children: [
            for (var i = 0; i < _alloc.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: (_alloc[i].$2 * 100).round(),
                child: Container(color: _alloc[i].$1),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _allocationLegend(BuildContext context) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final slice in _alloc)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: slice.$1,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                slice.$3,
                style: LifeType.caption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
      ],
    );
  }

  List<Widget> _timeline() {
    return const [
      TimelineRow(
        time: '07:42',
        title: 'Maaş ödemesi',
        detail: 'Banka transferi · Kaan A.',
        trailing: '+₺18.500',
        trailingColor: LifeTokens.success,
      ),
      TimelineRow(
        time: '09:15',
        title: 'Kahve',
        detail: 'Kahve · cafe',
        trailing: '-₺45',
        trailingColor: LifeTokens.danger,
      ),
      TimelineRow(
        time: '12:30',
        title: 'Öğle yemeği',
        detail: 'Yemek · ofis civarı',
        trailing: '-₺140',
        trailingColor: LifeTokens.danger,
      ),
      TimelineRow(
        time: '14:20',
        title: 'AAPL · 5 hisse',
        detail: 'Borsa · ortalama maliyet',
        trailing: '-₺3.420',
      ),
      TimelineRow(
        time: '18:00',
        title: 'Spotify — planlanmış',
        detail: 'Aylık abonelik',
        trailing: '-₺59',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }
}
