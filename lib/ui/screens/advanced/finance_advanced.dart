import 'package:flutter/material.dart';

import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/theme/typography.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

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
                if (_rule == '503020') const _Rule503020(),
                if (_rule == 'envelope') const _RuleEnvelope(),
                if (_rule == 'zero') const _RuleZero(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Rule503020 extends StatelessWidget {
  const _Rule503020();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiLineCard(
            message:
                '"Sağlık skoru 78. İhtiyaçlar %52 (hedef: %50) — 2 puan üstünde. Yatırımları %22\'ye çıkar."'),
        SizedBox(height: AppSpace.s5),
        SectionHeader('Bu ay'),
        ProgressLine(
            label: '%50 İhtiyaçlar',
            value: 0.52,
            current: 14820,
            max: 14250),
        SizedBox(height: AppSpace.s3),
        ProgressLine(
            label: '%30 İstekler',
            value: 0.28,
            current: 7980,
            max: 8550),
        SizedBox(height: AppSpace.s3),
        ProgressLine(
            label: '%20 Yatırım',
            value: 0.18,
            current: 5130,
            max: 5700),
      ],
    );
  }
}

class _RuleEnvelope extends StatelessWidget {
  const _RuleEnvelope();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader('Zarflar'),
        ProgressLine(label: 'Yemek', value: 0.84, current: 4200, max: 5000),
        SizedBox(height: AppSpace.s3),
        ProgressLine(label: 'Ulaşım', value: 0.60, current: 1800, max: 3000),
        SizedBox(height: AppSpace.s3),
        ProgressLine(label: 'Eğlence', value: 0.45, current: 900, max: 2000),
        SizedBox(height: AppSpace.s3),
        ProgressLine(label: 'Faturalar', value: 0.95, current: 2850, max: 3000),
      ],
    );
  }
}

class _RuleZero extends StatelessWidget {
  const _RuleZero();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiLineCard(
            message:
                '"Her ₺\'nin görevi var. Bu ay ₺28.500 girdi → ₺28.500 atandı (₺0 boşta)."'),
        SizedBox(height: AppSpace.s5),
        MetricRow(label: 'Toplam gelir', value: '₺28.500'),
        MetricRow(label: 'Sabit giderler', value: '₺12.400'),
        MetricRow(label: 'Değişken giderler', value: '₺6.100'),
        MetricRow(label: 'Yatırım', value: '₺7.200'),
        MetricRow(label: 'Tasarruf', value: '₺2.800'),
        MetricRow(label: 'Atanmamış', value: '₺0', sub: 'sıfır-tabanlı OK'),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
