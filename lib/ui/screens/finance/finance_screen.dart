import 'package:flutter/material.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/finance` — net değer hero + tabs + günlük plan.
///
/// Hero numbers (today delta, net) come from encrypted Hive
/// `finance_transactions`. Net value is anchor + sum(amount). Anchor is
/// 0 by default — when the user has no transactions yet they see ₺0,
/// not a fake "₺248.120".
class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  int _activeTab = 0;
  static const _tabs = [
    'Bugün',
    'Portföy',
    'Bütçe',
    'Hedefler',
    'Abonelikler',
    'Haberler'
  ];

  late _FinanceHero _hero;

  @override
  void initState() {
    super.initState();
    _hero = _aggregate();
  }

  _FinanceHero _aggregate() {
    final tx = _readList('finance_transactions');
    final now = DateTime.now();
    final todayKey = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);

    double todayDelta = 0;
    double monthEarn = 0;
    double monthSpend = 0;
    double total = 0;
    for (final t in tx) {
      final amount = (t['amount'] as num?)?.toDouble() ?? 0;
      total += amount;
      final at = DateTime.tryParse((t['createdAt'] ?? '') as String);
      if (at == null) continue;
      final atDay = DateTime(at.year, at.month, at.day);
      if (atDay == todayKey) todayDelta += amount;
      if (at.isAfter(monthStart) || at.isAtSameMomentAs(monthStart)) {
        if (amount >= 0) {
          monthEarn += amount;
        } else {
          monthSpend += amount;
        }
      }
    }

    final netWorth = total; // baseline 0 — pure user data
    final mtdNet = monthEarn + monthSpend;

    return _FinanceHero(
      net: netWorth,
      todayDelta: todayDelta,
      mtdNet: mtdNet,
      hasTx: tx.isNotEmpty,
      aiLine: tx.isEmpty
          ? '"Henüz işlem yok. Hızlı ekle ile bir gelir veya gider gir."'
          : (mtdNet >= 0
              ? '"Bu ay net pozitif: ₺${mtdNet.toStringAsFixed(0)}."'
              : '"Bu ay giderler gelirin üstünde. Aboneliklere göz at."'),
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

  String _fmt(double v) {
    final sign = v < 0 ? '-' : '';
    final abs = v.abs();
    return '$sign₺${abs.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Finans', breadcrumb: 'Alanlar'),
          Expanded(
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpace.s5, AppSpace.s5, AppSpace.s5, AppSpace.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_fmt(_hero.net),
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium!
                              .copyWith(
                                  fontFeatures: const [],
                                  fontFamilyFallback: const ['JetBrains Mono'])),
                      const SizedBox(height: AppSpace.s1),
                      Row(
                        children: [
                          Text(
                              _hero.hasTx
                                  ? '${_hero.todayDelta >= 0 ? '+' : ''}${_fmt(_hero.todayDelta)} bugün'
                                  : 'kayıt bekleniyor',
                              style: AppTypography.mono(
                                  size: 13,
                                  color: _hero.todayDelta >= 0
                                      ? t.success
                                      : t.warning)),
                          const SizedBox(width: AppSpace.s3),
                          Text(
                              _hero.hasTx
                                  ? 'MTD ${_hero.mtdNet >= 0 ? '+' : ''}${_fmt(_hero.mtdNet)}'
                                  : '',
                              style: AppTypography.mono(
                                  size: 13, color: t.inkTertiary)),
                        ],
                      ),
                      const SizedBox(height: AppSpace.s4),
                      // Allocation bar
                      _AllocationBar(),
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
        return const _FinanceTodayTimeline();
      case 1:
        return const _PortfolioTab();
      case 2:
        return const _BudgetTab();
      case 3:
        return const _GoalsTab();
      case 4:
        return const _SubscriptionsTab();
      case 5:
        return const _NewsTab();
      default:
        return const SizedBox.shrink();
    }
  }
}

class _FinanceHero {
  final double net;
  final double todayDelta;
  final double mtdNet;
  final bool hasTx;
  final String aiLine;
  const _FinanceHero({
    required this.net,
    required this.todayDelta,
    required this.mtdNet,
    required this.hasTx,
    required this.aiLine,
  });
}

class _AllocationBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    final segments = [
      (0.45, t.finance, 'Hisse'),
      (0.20, t.education, 'Kripto'),
      (0.25, t.inkSecondary, 'Nakit'),
      (0.10, t.life, 'Diğer'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: AppRadius.brSm,
          child: SizedBox(
            height: 12,
            child: Row(
              children: segments
                  .map((s) =>
                      Expanded(flex: (s.$1 * 100).toInt(), child: Container(color: s.$2)))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        Wrap(
          spacing: AppSpace.s4,
          runSpacing: 4,
          children: segments
              .map((s) => Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                              color: s.$2, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text('${s.$3} ${(s.$1 * 100).toInt()}%',
                          style: AppTypography.mono(
                              size: 11, color: t.inkSecondary)),
                    ],
                  ))
              .toList(),
        ),
      ],
    );
  }
}

class _FinanceTodayTimeline extends StatelessWidget {
  const _FinanceTodayTimeline();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        children: const [
          TimelineRow(
            time: '07:42',
            title: 'Maaş ödemesi',
            meta: 'Yıllık net',
            trailing: '+₺18.500',
            domain: 'finance',
            done: true,
          ),
          TimelineRow(
            time: '09:15',
            title: 'Kahve',
            meta: 'Coffee shop',
            trailing: '-₺45',
            domain: 'finance',
          ),
          TimelineRow(
            time: '12:30',
            title: 'Öğle yemeği',
            meta: 'Yemek',
            trailing: '-₺140',
            domain: 'finance',
          ),
          TimelineRow(
            time: '14:20',
            title: 'AAPL +5 hisse',
            meta: 'Borsa işlemi',
            trailing: '-₺3.420',
            domain: 'finance',
          ),
          TimelineRow(
            time: '18:00',
            title: 'Spotify (planlanmış)',
            meta: 'Aylık abonelik',
            trailing: '-₺59',
            domain: 'finance',
            planned: true,
          ),
          SizedBox(height: AppSpace.s3),
          AppChip(label: '+ İşlem ekle', icon: Icons.add),
        ],
      ),
    );
  }
}

class _PortfolioTab extends StatelessWidget {
  const _PortfolioTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Holdings'),
          MetricRow(label: 'AAPL', value: '12 hisse', sub: 'ort ₺6.320 · K/Z +%8.4'),
          MetricRow(label: 'BTC', value: '0.18 BTC', sub: 'ort ₺2.1M · K/Z +%12.1'),
          MetricRow(label: 'ETH', value: '1.4 ETH', sub: 'ort ₺85K · K/Z -%2.8'),
          MetricRow(label: 'BIST 30 ETF', value: '120 lot', sub: 'ort ₺48 · K/Z +%5.2'),
          MetricRow(label: 'Altın', value: '15g', sub: 'ort ₺2.420 · K/Z +%6.8'),
          MetricRow(label: 'USD', value: '\$1.200', sub: 'ort 32.10 · K/Z +%2.1'),
        ],
      ),
    );
  }
}

class _BudgetTab extends StatelessWidget {
  const _BudgetTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Bu ay · 24 Nisan'),
          MetricRow(label: 'Toplam gelir', value: '₺28.500'),
          MetricRow(label: 'Toplam gider', value: '₺18.420'),
          MetricRow(label: 'Kalan', value: '₺10.080', sub: 'tasarruf %35'),
          SizedBox(height: AppSpace.s4),
          SectionHeader('Kategoriler'),
          ProgressLine(label: 'Yemek', value: 0.84, current: 4200, max: 5000),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Ulaşım', value: 0.60, current: 1800, max: 3000),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Eğlence', value: 0.45, current: 900, max: 2000),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Abonelikler', value: 1.0, current: 480, max: 480),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: 'Sağlık', value: 0.30, current: 600, max: 2000),
        ],
      ),
    );
  }
}

class _GoalsTab extends StatelessWidget {
  const _GoalsTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Aktif hedefler'),
          _GoalCard(
            title: 'Acil fon',
            progress: 0.67,
            current: '₺40.200',
            target: '₺60.000',
            eta: 'Aralık 2026',
          ),
          _GoalCard(
            title: 'Ev peşinatı',
            progress: 0.34,
            current: '₺170.000',
            target: '₺500.000',
            eta: 'Haziran 2028',
          ),
          _GoalCard(
            title: 'Macera fonu',
            progress: 0.82,
            current: '₺16.400',
            target: '₺20.000',
            eta: 'Eylül 2026',
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String title;
  final double progress;
  final String current;
  final String target;
  final String eta;
  const _GoalCard({
    required this.title,
    required this.progress,
    required this.current,
    required this.target,
    required this.eta,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpace.s2),
          ProgressLine(
            value: progress,
            label: '$current / $target',
          ),
          const SizedBox(height: 4),
          Text('Hedef: $eta',
              style: AppTypography.mono(size: 11, color: t.inkTertiary)),
        ],
      ),
    );
  }
}

class _SubscriptionsTab extends StatelessWidget {
  const _SubscriptionsTab();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SectionHeader('Bu ay · ₺480 toplam'),
          MetricRow(label: 'Spotify', value: '₺59', sub: 'sonraki 18 May'),
          MetricRow(label: 'iCloud 2TB', value: '₺79', sub: 'sonraki 22 May'),
          MetricRow(label: 'YouTube Premium', value: '₺99', sub: 'sonraki 25 May'),
          MetricRow(label: 'Notion', value: '₺120', sub: 'kullanılmıyor'),
          MetricRow(label: 'Figma', value: '₺75', sub: 'sonraki 12 Haz'),
          MetricRow(label: 'Hetzner VPS', value: '₺48', sub: 'sonraki 1 May'),
        ],
      ),
    );
  }
}

class _NewsTab extends StatelessWidget {
  const _NewsTab();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s5),
      child: EmptyState(
        icon: Icons.newspaper_outlined,
        message: 'Henüz haber kaynağı yok.\nFinans → Kaynaklar\'dan RSS ekle.',
      ),
    );
  }
}
