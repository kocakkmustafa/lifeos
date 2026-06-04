import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance` — Claude Design V2 (REFACTORED).
///
/// Pill nav sayfa değiştirmez — alt liste değişir. Bugün'de ödeme bildirimleri,
/// Portföy'de varlık listesi, Bütçe'de kategori-bazlı harcamalar, Hedefler'de
/// ilerleme, Abonelikler'de aktif/iptal, Haberler'de günlük gelişmeler.
class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  int _pill = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pills = [
      l10n.financePillToday,
      l10n.financePillPortfolio,
      l10n.financePillBudget,
      l10n.financePillGoals,
      l10n.financePillSubscriptions,
      l10n.financePillNews,
    ];
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarHome,
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _hero(context),
          const SizedBox(height: LifeTokens.space5),
          AiCard(
            roleTag: l10n.financeRoleTagFinance,
            body:
                '"Bu ay 3 abonelik kullanılmıyor. ₺240\'lık iptal fırsatı var."',
          ),
          const SizedBox(height: LifeTokens.space4),
          PillNav(
            items: pills,
            selectedIndex: _pill,
            onChanged: (i) {
              // Pill nav sadece alt listeyi değiştirir.
              setState(() => _pill = i);
            },
          ),
          const SizedBox(height: LifeTokens.space4),
          ..._pillContent(context),
          const SizedBox(height: LifeTokens.space4),
          Align(
            alignment: Alignment.centerLeft,
            child: ChipAtom(
              label: l10n.financeAddTransactionTemplateChip,
              accent: true,
              leading: Icons.add,
              onTap: () => _openHubSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  // ════════════════════════════════════════════════════════════════════
  // Pill-driven içerik — sayfa değişmiyor.
  // ════════════════════════════════════════════════════════════════════

  List<Widget> _pillContent(BuildContext context) {
    switch (_pill) {
      case 1:
        return _portfolioList();
      case 2:
        return _budgetList();
      case 3:
        return _goalsList();
      case 4:
        return _subscriptionsList();
      case 5:
        return _newsList();
      case 0:
      default:
        return _todayTimeline();
    }
  }

  /// 0 — Bugün: günlük işlemler + bugün yapılacak ödeme bildirimleri.
  List<Widget> _todayTimeline() {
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
      ),
      TimelineRow(
        time: '23:00',
        title: 'Kredi kartı ekstresi — planlanmış',
        detail: 'Garanti BBVA · son ödeme yarın',
        trailing: '-₺2.450',
        dim: true,
        showBottomBorder: true,
      ),
    ];
  }

  /// 1 — Portföy: varlık dağılımı + tek tek pozisyonlar.
  List<Widget> _portfolioList() {
    return const [
      TimelineRow(
        time: 'Hisse',
        title: 'BIST 100 endeks fonu',
        detail: '₺85.200 · YTD %+12',
        trailing: '34%',
      ),
      TimelineRow(
        time: 'Hisse',
        title: 'S&P 500 ETF',
        detail: '\$420 · YTD %+18',
        trailing: '8%',
      ),
      TimelineRow(
        time: 'Kripto',
        title: 'Bitcoin',
        detail: '0.85 BTC · ortalama maliyet \$45.200',
        trailing: '17%',
      ),
      TimelineRow(
        time: 'Kripto',
        title: 'Ethereum',
        detail: '4.2 ETH',
        trailing: '6%',
      ),
      TimelineRow(
        time: 'Nakit',
        title: 'TL mevduat',
        detail: 'Akbank · %48 faiz',
        trailing: '₺49.620',
      ),
      TimelineRow(
        time: 'Nakit',
        title: 'USD nakit',
        detail: 'Yastık altı + banka',
        trailing: '\$800',
      ),
      TimelineRow(
        time: 'Diğer',
        title: 'Altın (gram)',
        detail: '48 g · ortalama ₺2.180',
        trailing: '15%',
        showBottomBorder: true,
      ),
    ];
  }

  /// 2 — Bütçe: kategori bazlı bu ay harcaması.
  List<Widget> _budgetList() {
    return const [
      TimelineRow(
        time: '%82',
        title: 'Market',
        detail: '₺4.100 / ₺5.000',
        trailing: '₺900 kaldı',
      ),
      TimelineRow(
        time: '%48',
        title: 'Restoran/Cafe',
        detail: '₺1.440 / ₺3.000',
        trailing: '₺1.560 kaldı',
      ),
      TimelineRow(
        time: '%95',
        title: 'Yakıt',
        detail: '₺1.900 / ₺2.000',
        trailing: '₺100 kaldı ⚠️',
        trailingColor: LifeTokens.warning,
      ),
      TimelineRow(
        time: '%30',
        title: 'Eğlence',
        detail: '₺450 / ₺1.500',
        trailing: '₺1.050 kaldı',
      ),
      TimelineRow(
        time: '%62',
        title: 'Abonelikler',
        detail: '₺620 / ₺1.000',
        trailing: '₺380 kaldı',
      ),
      TimelineRow(
        time: 'TOPLAM',
        title: 'Bu ay harcama',
        detail: '₺8.510 / ₺12.500 · %68',
        trailing: '12 gün kaldı',
        showBottomBorder: true,
      ),
    ];
  }

  /// 3 — Hedefler: finansal hedefler ve ilerleme.
  List<Widget> _goalsList() {
    return const [
      TimelineRow(
        time: '%72',
        title: 'Acil fon (6 ay)',
        detail: '₺162k / ₺225k · ETA 3 ay',
        trailing: '₺63k',
      ),
      TimelineRow(
        time: '%24',
        title: 'Ev peşinatı',
        detail: '₺240k / ₺1M · ETA 2027',
        trailing: '₺760k',
      ),
      TimelineRow(
        time: '%88',
        title: 'Tatil — Japonya',
        detail: '₺22k / ₺25k · ETA Mayıs',
        trailing: '₺3k',
      ),
      TimelineRow(
        time: '%55',
        title: 'Yeni laptop',
        detail: '₺33k / ₺60k',
        trailing: '₺27k',
        showBottomBorder: true,
      ),
    ];
  }

  /// 4 — Abonelikler: aktif + kullanılmayan tespiti.
  List<Widget> _subscriptionsList() {
    return const [
      TimelineRow(
        time: '₺59',
        title: 'Spotify',
        detail: 'Aktif · son 30 gün 240 dk dinleme',
        trailing: 'aylık',
        done: true,
      ),
      TimelineRow(
        time: '₺149',
        title: 'Netflix',
        detail: 'Aktif · son 30 gün 5 saat izleme',
        trailing: 'aylık',
        done: true,
      ),
      TimelineRow(
        time: '₺99',
        title: 'iCloud 200GB',
        detail: 'Aktif · 145 GB kullanım',
        trailing: 'aylık',
        done: true,
      ),
      TimelineRow(
        time: '₺85',
        title: 'Adobe Photoshop',
        detail: 'Aktif · son kullanım 67 gün önce ⚠️',
        trailing: 'aylık',
        trailingColor: LifeTokens.warning,
      ),
      TimelineRow(
        time: '₺45',
        title: 'GymPass — premium',
        detail: 'Aktif · son giriş 41 gün önce ⚠️',
        trailing: 'aylık',
        trailingColor: LifeTokens.warning,
      ),
      TimelineRow(
        time: '₺120',
        title: 'NYTimes digital',
        detail: 'Aktif · son okuma 89 gün önce ⚠️',
        trailing: 'aylık',
        trailingColor: LifeTokens.warning,
        showBottomBorder: true,
      ),
    ];
  }

  /// 5 — Haberler: piyasa + portföy uyarıları.
  List<Widget> _newsList() {
    return const [
      TimelineRow(
        time: '09:30',
        title: 'TCMB faiz kararı',
        detail: 'Faiz %50\'de sabit tutuldu — beklenti üstü',
        trailing: 'önemli',
      ),
      TimelineRow(
        time: '11:15',
        title: 'BIST 100 günlük',
        detail: '%+1.8 · bankacılık öncülüğünde',
        trailing: '+1.8%',
        trailingColor: LifeTokens.success,
      ),
      TimelineRow(
        time: '14:00',
        title: 'AAPL temettü açıklaması',
        detail: 'Çeyrek temettü \$0.25 · ödeme 15 Mart',
        trailing: 'sahip',
      ),
      TimelineRow(
        time: '16:45',
        title: 'BTC \$45k civarı',
        detail: 'Son 7 gün %+3.2',
        trailing: '+3.2%',
        trailingColor: LifeTokens.success,
      ),
      TimelineRow(
        time: '18:30',
        title: 'USD/TRY 35.20',
        detail: 'Günlük %-0.4',
        trailing: '-0.4%',
        trailingColor: LifeTokens.danger,
        showBottomBorder: true,
      ),
    ];
  }

  // ════════════════════════════════════════════════════════════════════
  // "+ İşlem / Şablon ekle" tek buton bottom sheet.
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
                Text(l10n.financeHubSheetTitle,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                    l10n.financeHubSheetSubtitle,
                    style: LifeType.caption(context)),
                const SizedBox(height: LifeTokens.space4),

                Text(l10n.financeSectionQuickTransaction,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.add, l10n.financeHubQuickEntryTitle,
                    l10n.financeHubQuickEntrySub,
                    '/finance/quick-entry'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.financeSectionFinanceTemplates,
                    style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.pie_chart_outline,
                    l10n.financeHubBudgetSystemsTitle,
                    l10n.financeHubBudgetSystemsSub,
                    '/templates/library/budget'),
                _sheetRow(ctx, Icons.show_chart,
                    l10n.financeHubInvestmentStrategiesTitle,
                    l10n.financeHubInvestmentStrategiesSub,
                    '/templates/library/investment'),
                _sheetRow(ctx, Icons.payments_outlined,
                    l10n.financeHubDebtPlansTitle,
                    l10n.financeHubDebtPlansSub,
                    '/templates/library/debt'),

                const SizedBox(height: LifeTokens.space5),
                Text(l10n.financeSectionManagement, style: LifeType.sectionLabel(context)),
                const SizedBox(height: 8),
                _sheetRow(ctx, Icons.account_balance_wallet,
                    l10n.financeHubPortfolioMgmtTitle, l10n.financeHubPortfolioMgmtSub, '/finance/portfolio'),
                _sheetRow(ctx, Icons.savings_outlined, l10n.financePillBudget,
                    l10n.financeHubBudgetSub, '/finance/budget'),
                _sheetRow(ctx, Icons.flag, l10n.financePillGoals,
                    l10n.financeHubGoalsSub, '/finance/goals'),
                _sheetRow(ctx, Icons.subscriptions_outlined,
                    l10n.financePillSubscriptions, l10n.financeHubSubscriptionsSub,
                    '/finance/subscriptions'),
                _sheetRow(ctx, Icons.newspaper, l10n.financePillNews,
                    l10n.financeHubNewsSub, '/finance/news'),
                _sheetRow(ctx, Icons.rule, l10n.financeHubRulesTitle,
                    l10n.financeHubRulesSub, '/settings/finance-rules',
                    isLast: true),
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

  Widget _hero(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.financeHeroNetWorthLabel, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Text('₺248.120', style: LifeType.numLarge(context)),
        const SizedBox(height: 2),
        Text(
          '+₺420 · %0.17 bugün',
          style: LifeType.numCaption(context)
              .copyWith(fontSize: 13, color: LifeTokens.success),
        ),
      ],
    );
  }
}
