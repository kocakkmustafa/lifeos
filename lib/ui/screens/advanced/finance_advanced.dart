import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// Shared "see the strategy library" footer for finance advanced screens.
class _StrategiesLink extends StatelessWidget {
  const _StrategiesLink();

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s5),
      child: InkWell(
        onTap: () => context.go('/finance/strategies'),
        borderRadius: AppRadius.brMd,
        child: Container(
          padding: const EdgeInsets.all(AppSpace.s4),
          decoration: BoxDecoration(
            color: t.bgElevated,
            borderRadius: AppRadius.brMd,
            border: Border.all(color: t.line),
          ),
          child: Row(
            children: [
              Icon(Icons.menu_book_outlined, color: t.accent, size: 22),
              const SizedBox(width: AppSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Strateji kütüphanesi',
                        style: Theme.of(context).textTheme.titleSmall),
                    Text(
                        '50/30/20, FIRE 4%, Snowball/Avalanche, Three-Fund, DCA — kanıt-tabanlı',
                        style: TextStyle(
                            fontSize: 12,
                            color: t.inkTertiary,
                            height: 1.4)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, size: 12, color: t.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── /finance/debt — Debt Management ────────────────────────────────────────
class DebtScreen extends StatelessWidget {
  const DebtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Borçlar', breadcrumb: 'Finans'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: const [
                AiLineCard(
                  message:
                      '"Avalanche stratejisi ile 14 ay erken bitirebilirsin. Faiz tasarrufu ₺18.420."',
                ),
                SizedBox(height: AppSpace.s5),
                SectionHeader('Aktif borçlar'),
                _DebtCard(
                  name: 'Konut kredisi',
                  total: '₺184.000',
                  remaining: '₺142.000',
                  rate: '%1.42 aylık',
                  payoffEta: '38 ay',
                  progress: 0.23,
                ),
                _DebtCard(
                  name: 'Kredi kartı (Akbank)',
                  total: '₺18.000',
                  remaining: '₺12.420',
                  rate: '%4.25 aylık',
                  payoffEta: '8 ay',
                  progress: 0.31,
                ),
                _DebtCard(
                  name: 'Taşıt kredisi',
                  total: '₺68.000',
                  remaining: '₺24.000',
                  rate: '%2.18 aylık',
                  payoffEta: '11 ay',
                  progress: 0.65,
                ),
                SizedBox(height: AppSpace.s5),
                SectionHeader('Strateji'),
                MetricRow(
                    label: 'Avalanche (yüksek faiz önce)',
                    value: '✓ önerilen',
                    sub: '₺18.420 faiz tasarrufu'),
                MetricRow(
                    label: 'Snowball (küçük borç önce)',
                    value: '—',
                    sub: 'psikolojik motivasyon'),
                _StrategiesLink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  final String name;
  final String total;
  final String remaining;
  final String rate;
  final String payoffEta;
  final double progress;
  const _DebtCard({
    required this.name,
    required this.total,
    required this.remaining,
    required this.rate,
    required this.payoffEta,
    required this.progress,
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
          Text(name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text('$rate · ETA $payoffEta',
              style: AppTypography.mono(size: 11, color: t.inkTertiary)),
          const SizedBox(height: AppSpace.s2),
          ProgressLine(
              value: progress,
              label: '$remaining / $total',
              color: t.warning),
        ],
      ),
    );
  }
}

// ─── /finance/fire — FIRE projections ───────────────────────────────────────
class FireScreen extends StatelessWidget {
  const FireScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'FIRE projeksiyon', breadcrumb: 'Finans'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Text('FIRE 47 yaşında',
                    style: Theme.of(context).textTheme.displayMedium),
                Text('Monte Carlo · 10.000 simülasyon · %78 başarı',
                    style:
                        AppTypography.mono(size: 13, color: t.inkTertiary)),
                const SizedBox(height: AppSpace.s5),
                const AiLineCard(
                  message:
                      '"Tasarruf oranını %35 koruyarak 47 yaşında finansal özgürlüğe ulaşabilirsin."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Senaryolar'),
                const MetricRow(
                    label: 'Pesimistik (5%)',
                    value: '54 yaş',
                    sub: '%50 başarı'),
                const MetricRow(
                    label: 'Beklenen (50%)', value: '47 yaş', sub: '%78 başarı'),
                const MetricRow(
                    label: 'Optimistik (95%)',
                    value: '42 yaş',
                    sub: '%92 başarı'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Parametreler'),
                const MetricRow(label: 'Mevcut net değer', value: '₺248.120'),
                const MetricRow(label: 'Aylık tasarruf', value: '₺7.200'),
                const MetricRow(label: 'Beklenen getiri', value: '%8.5/yıl'),
                const MetricRow(label: 'Enflasyon', value: '%18/yıl'),
                const MetricRow(label: 'Hedef yaşam tarzı', value: '₺22.000/ay'),
                const MetricRow(label: 'Withdrawal rule', value: '%4 SWR'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Trajektori (sparkline)'),
                Container(
                  height: 80,
                  padding: const EdgeInsets.all(AppSpace.s3),
                  decoration: BoxDecoration(
                    color: t.bgElevated,
                    borderRadius: AppRadius.brMd,
                  ),
                  child: const Sparkline(values: [
                    0.25, 0.32, 0.41, 0.52, 0.64, 0.78, 0.94, 1.12, 1.34, 1.58,
                    1.86, 2.18, 2.54, 2.94, 3.40, 3.92, 4.50, 5.16, 5.92, 6.78
                  ]),
                ),
                const _StrategiesLink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /finance/risk — Risk Score ─────────────────────────────────────────────
class RiskScoreScreen extends StatelessWidget {
  const RiskScoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Risk skoru', breadcrumb: 'Finans · Portföy'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Center(
                  child: Text('64',
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                          fontSize: 96, color: t.warning)),
                ),
                Center(
                  child: Text('orta-yüksek risk',
                      style: AppTypography.label(color: t.inkTertiary)),
                ),
                const SizedBox(height: AppSpace.s5),
                const AiLineCard(
                  message:
                      '"Konsantrasyon yüksek (4 varlık portföyün %72\'si). 2-3 ETF eklemeyi düşün."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Risk bileşenleri'),
                const ProgressLine(
                    label: 'Volatilite (yıllık σ)', value: 0.42),
                SizedBox(height: AppSpace.s3),
                const ProgressLine(
                    label: 'Konsantrasyon (HHI)', value: 0.71),
                const SizedBox(height: AppSpace.s3),
                const ProgressLine(label: 'Likidite riski', value: 0.28),
                const SizedBox(height: AppSpace.s3),
                const ProgressLine(label: 'Maks. drawdown (12ay)', value: 0.52),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Drawdown geçmişi'),
                const MetricRow(label: 'Son 30 gün', value: '-3.2%'),
                const MetricRow(label: 'Son 90 gün', value: '-8.1%'),
                const MetricRow(label: 'Son 12 ay', value: '-14.5%'),
                const MetricRow(label: 'Tüm zaman', value: '-22.8%'),
                const _StrategiesLink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── /finance/budget-rules — 50/30/20, envelope, zero-based ─────────────────
class BudgetRulesScreen extends StatefulWidget {
  const BudgetRulesScreen({super.key});

  @override
  State<BudgetRulesScreen> createState() => _BudgetRulesScreenState();
}

class _BudgetRulesScreenState extends State<BudgetRulesScreen> {
  String _rule = '503020';
  late _BudgetSummary _summary;

  // Categorize transaction categories per Warren's 50/30/20 buckets.
  // Source: Warren E, Tyagi A. All Your Worth (2005).
  static const _needsCategories = {
    'rent', 'utilities', 'groceries', 'transport',
    'insurance', 'health', 'education', 'kira', 'fatura', 'market',
    'ulaşım', 'sağlık', 'sigorta', 'eğitim',
  };
  static const _wantsCategories = {
    'dining', 'entertainment', 'shopping', 'subscription', 'travel',
    'yemek', 'eğlence', 'alışveriş', 'abonelik', 'tatil',
  };
  static const _savingsCategories = {
    'investment', 'savings', 'debt', 'yatırım', 'tasarruf', 'borç',
  };

  @override
  void initState() {
    super.initState();
    _summary = _aggregate();
  }

  _BudgetSummary _aggregate() {
    final tx = HiveService.readBox('finance_transactions');
    final list = tx is List
        ? tx.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
        : <Map<String, dynamic>>[];

    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    double income = 0;
    double needs = 0;
    double wants = 0;
    double savings = 0;
    final envelopes = <String, double>{};

    for (final t in list) {
      final amount = (t['amount'] as num?)?.toDouble() ?? 0;
      final at = DateTime.tryParse((t['createdAt'] ?? '') as String);
      if (at == null || at.isBefore(monthStart)) continue;
      if (amount > 0) {
        income += amount;
        continue;
      }
      final spent = amount.abs();
      final cat = ((t['category'] as String?) ?? 'other').toLowerCase();
      envelopes[cat] = (envelopes[cat] ?? 0) + spent;
      if (_needsCategories.contains(cat)) {
        needs += spent;
      } else if (_savingsCategories.contains(cat)) {
        savings += spent;
      } else if (_wantsCategories.contains(cat)) {
        wants += spent;
      } else {
        wants += spent;
      }
    }

    return _BudgetSummary(
      hasData: list.isNotEmpty,
      income: income,
      needs: needs,
      wants: wants,
      savings: savings,
      envelopes: envelopes,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Bütçe kuralları', breadcrumb: 'Finans · Bütçe'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                Wrap(
                  spacing: AppSpace.s2,
                  children: [
                    AppChip(
                        label: '50/30/20',
                        active: _rule == '503020',
                        onTap: () => setState(() => _rule = '503020')),
                    AppChip(
                        label: 'Envelope',
                        active: _rule == 'envelope',
                        onTap: () => setState(() => _rule = 'envelope')),
                    AppChip(
                        label: 'Zero-based',
                        active: _rule == 'zero',
                        onTap: () => setState(() => _rule = 'zero')),
                  ],
                ),
                const SizedBox(height: AppSpace.s5),
                if (_rule == '503020') _Rule503020(s: _summary),
                if (_rule == 'envelope') _RuleEnvelope(s: _summary),
                if (_rule == 'zero') _RuleZero(s: _summary),
                const _StrategiesLink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetSummary {
  final bool hasData;
  final double income;
  final double needs;
  final double wants;
  final double savings;
  final Map<String, double> envelopes;
  const _BudgetSummary({
    required this.hasData,
    required this.income,
    required this.needs,
    required this.wants,
    required this.savings,
    required this.envelopes,
  });
}

class _Rule503020 extends StatelessWidget {
  final _BudgetSummary s;
  const _Rule503020({required this.s});

  @override
  Widget build(BuildContext context) {
    if (!s.hasData) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AiLineCard(
              message:
                  '"Henüz bu ay işlem yok. Quick Add ile bir gelir/gider girersen 50/30/20 kuralı buradan canlanır."'),
          SizedBox(height: AppSpace.s5),
          SectionHeader('Hedef dağılım (Warren E. 2005)'),
          ProgressLine(label: '%50 İhtiyaçlar', value: 0.0),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: '%30 İstekler', value: 0.0),
          SizedBox(height: AppSpace.s3),
          ProgressLine(label: '%20 Tasarruf', value: 0.0),
        ],
      );
    }
    final inc = s.income;
    final needsTarget = inc * 0.50;
    final wantsTarget = inc * 0.30;
    final savingsTarget = inc * 0.20;
    final overBudget = s.needs > needsTarget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiLineCard(
            message: overBudget
                ? '"İhtiyaçlar gelirinin %${((s.needs / inc) * 100).toStringAsFixed(0)}\'i — %50 hedefin üstünde. Sabit giderlere bak."'
                : '"50/30/20 hedef bandında — devam et."'),
        const SizedBox(height: AppSpace.s5),
        const SectionHeader('Bu ay'),
        ProgressLine(
            label: '%50 İhtiyaçlar',
            value: inc == 0 ? 0 : (s.needs / needsTarget).clamp(0.0, 2.0),
            current: s.needs,
            max: needsTarget),
        const SizedBox(height: AppSpace.s3),
        ProgressLine(
            label: '%30 İstekler',
            value: inc == 0 ? 0 : (s.wants / wantsTarget).clamp(0.0, 2.0),
            current: s.wants,
            max: wantsTarget),
        const SizedBox(height: AppSpace.s3),
        ProgressLine(
            label: '%20 Tasarruf',
            value: inc == 0 ? 0 : (s.savings / savingsTarget).clamp(0.0, 2.0),
            current: s.savings,
            max: savingsTarget),
      ],
    );
  }
}

class _RuleEnvelope extends StatelessWidget {
  final _BudgetSummary s;
  const _RuleEnvelope({required this.s});

  @override
  Widget build(BuildContext context) {
    if (!s.hasData) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader('Zarflar (kategori bazlı)'),
          AiLineCard(
              message:
                  '"İşlem ekledikçe her kategori bir zarfa dönüşür. YNAB tarzı görsel."'),
        ],
      );
    }
    final entries = s.envelopes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Zarflar (bu ayki harcama)'),
        for (final e in entries.take(8))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: ProgressLine(
                label: e.key,
                value: (e.value / (s.income > 0 ? s.income : 1)).clamp(0.0, 1.0),
                current: e.value,
                max: (s.income > 0 ? s.income : e.value)),
          ),
      ],
    );
  }
}

class _RuleZero extends StatelessWidget {
  final _BudgetSummary s;
  const _RuleZero({required this.s});

  @override
  Widget build(BuildContext context) {
    if (!s.hasData) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AiLineCard(
              message:
                  '"Sıfır-tabanlı bütçe — her gelir kalemine iş ver. Henüz işlem yok."'),
        ],
      );
    }
    final unassigned = s.income - s.needs - s.wants - s.savings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiLineCard(
            message: unassigned <= 0
                ? '"₺${s.income.toStringAsFixed(0)} girdi → her ₺ atandı (Ramsey 2003 sıfır-tabanlı OK)."'
                : '"₺${unassigned.toStringAsFixed(0)} hâlâ atanmamış — bir kategoriye yönlendir."'),
        const SizedBox(height: AppSpace.s5),
        MetricRow(label: 'Toplam gelir', value: '₺${s.income.toStringAsFixed(0)}'),
        MetricRow(label: 'İhtiyaçlar', value: '₺${s.needs.toStringAsFixed(0)}'),
        MetricRow(label: 'İstekler', value: '₺${s.wants.toStringAsFixed(0)}'),
        MetricRow(label: 'Tasarruf', value: '₺${s.savings.toStringAsFixed(0)}'),
        MetricRow(
            label: 'Atanmamış',
            value: '₺${unassigned.toStringAsFixed(0)}',
            sub: unassigned <= 0 ? 'sıfır-tabanlı OK' : 'henüz görevsiz'),
      ],
    );
  }
}

// ─── /finance/performance — Sharpe / Sortino / Calmar ───────────────────────
class PerformanceScreen extends StatelessWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'Performans', breadcrumb: 'Finans · Portföy'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const AiLineCard(
                  message:
                      '"Sortino ratio 1.42 — risk-ayarlı getiri sağlam. Sharpe\'tan farkı: aşağı volatiliteyi cezalandırır."',
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Risk-ayarlı getiri'),
                const MetricRow(
                    label: 'Sharpe ratio',
                    value: '1.18',
                    sub: 'volatilite başına getiri'),
                const MetricRow(
                    label: 'Sortino ratio',
                    value: '1.42',
                    sub: 'aşağı volatilite cezalı'),
                const MetricRow(
                    label: 'Calmar ratio',
                    value: '0.84',
                    sub: 'maks drawdown\'a göre'),
                const MetricRow(
                    label: 'Information ratio',
                    value: '0.58',
                    sub: 'BIST 30 vs portföy'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Getiri'),
                const MetricRow(label: '1 ay', value: '+%2.3'),
                const MetricRow(label: '3 ay', value: '+%5.8'),
                const MetricRow(label: '12 ay', value: '+%18.4'),
                const MetricRow(
                    label: 'Yıllık ortalama (3yr)', value: '+%14.2'),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Benchmark karşılaştırması'),
                const MetricRow(
                    label: 'BIST 30',
                    value: '+%12.1',
                    sub: 'portföy +%6.3 üstünde'),
                const MetricRow(
                    label: 'S&P 500 (USD)',
                    value: '+%14.8',
                    sub: 'portföy +%3.6 üstünde'),
                const _StrategiesLink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
