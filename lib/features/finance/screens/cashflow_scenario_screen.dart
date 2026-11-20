import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart'
    show HealthKvRow;
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/forecast` — Nakit akışı tahmini (LIFE-UI-05, tuval Finans7).
/// Salt-okur "Önümüzdeki 30/90 gün" ekranı (LIFE-P1-03c).
///
/// Veri: `cashflowScenario30Provider` / `cashflowScenario90Provider`
/// (LIFE-P1-03b). Para birimleri toplanmaz; her biri ayrı blok. Yeni
/// kalıcılık, hesaplama ya da yazma yok. Bu ekran fiyat göstermez; güven
/// metni "tahmindir, kesin değildir" + "yatırım tavsiyesi değildir".
class CashflowScenarioScreen extends ConsumerStatefulWidget {
  const CashflowScenarioScreen({super.key});

  @override
  ConsumerState<CashflowScenarioScreen> createState() =>
      _CashflowScenarioScreenState();
}

class _CashflowScenarioScreenState
    extends ConsumerState<CashflowScenarioScreen> {
  int _horizon = 30;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final async = ref.watch(
      _horizon == 30 ? cashflowScenario30Provider : cashflowScenario90Provider,
    );

    return LifeScreenScaffold(
      title: s.cashflowScreenTitle,
      showBack: true,
      trailing: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text(
          LifeType.upperOf(context, s.cashflowBeta),
          style: LifeType.label(context).copyWith(color: p.accentText),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(l10n.financeForecastTitle, style: LifeType.h2(context)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _rangeChip(l10n.financeForecastRange30, 30),
              _rangeChip(l10n.financeForecastRange90, 90),
            ],
          ),
          const SizedBox(height: 16),
          async.when(
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(child: CircularProgressIndicator(color: p.accent)),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                l10n.financeForecastError,
                key: const Key('forecast-error'),
                style: LifeType.body(context).copyWith(color: p.inkSecondary),
              ),
            ),
            data: (result) => _content(context, result),
          ),
          const SizedBox(height: 16),
          // Güven metni: tahmin kesin değildir + yatırım tavsiyesi değildir.
          Text(
            l10n.financeForecastDisclaimer,
            key: const Key('forecast-disclaimer'),
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            s.notInvestment,
            key: const Key('forecast-not-advice'),
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
        ],
      ),
    );
  }

  Widget _rangeChip(String label, int days) => LifeChip(
    key: Key('forecast-range-$days'),
    label: label,
    selected: _horizon == days,
    onTap: () => setState(() => _horizon = days),
  );

  Widget _content(BuildContext context, CashflowScenarioResult result) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final skipped = result.allSkippedIds.length;
    final blocks = result.scenario.currencies;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocks.isEmpty)
          LifeCard(
            key: const Key('forecast-empty'),
            child: Column(
              children: [
                Icon(Icons.insights_outlined, size: 28, color: p.inkSecondary),
                const SizedBox(height: 12),
                Text(
                  l10n.financeForecastEmptyTitle,
                  textAlign: TextAlign.center,
                  style: LifeType.body(context),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.financeForecastEmptyBody,
                  textAlign: TextAlign.center,
                  style: LifeType.caption(context),
                ),
              ],
            ),
          ),
        for (final c in blocks) _currencyBlock(context, c),
        if (skipped > 0)
          Row(
            key: const Key('forecast-skipped'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: p.inkSecondary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.financeForecastSkipped(skipped),
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// TRY: `12.430 ₺` (Gümüş Erik); diğer para birimleri kendi biçimiyle.
  String _money(String currency, double v, String locale) {
    final symbol = CurrencyService.symbol(currency);
    if (currency == 'TRY') return lifeMoney(v, symbol: symbol);
    return formatFinanceAmount(v, locale: locale, symbol: symbol);
  }

  /// İşaret renge bırakılmaz: `+` / `−` yazılır.
  String _signed(String currency, double v, String locale) {
    final body = _money(currency, v.abs(), locale);
    if (v < 0) return '\u2212$body';
    if (v > 0) return '+$body';
    return body;
  }

  Widget _currencyBlock(BuildContext context, CurrencyProjection c) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    String money(double v) => _money(c.currency, v, locale);
    String signed(double v) => _signed(c.currency, v, locale);

    final weeks = c.weeks;
    final showChart = weeks.length >= 2 && weeks.length <= 7;
    final outs = [for (final w in weeks) w.recurringOut + w.variableOut];
    var peak = 0;
    for (var i = 1; i < outs.length; i++) {
      if (outs[i] > outs[peak]) peak = i;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LifeCard(
            key: Key('forecast-block-${c.currency}'),
            title: c.currency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HealthKvRow(
                  title: l10n.financeForecastLoad,
                  value: money(c.subscriptionLoad),
                ),
                HealthKvRow(
                  title: l10n.financeForecastIncome,
                  value: money(c.recurringIncome),
                ),
                HealthKvRow(
                  title: l10n.financeForecastVar,
                  value: money(c.variableSpend),
                ),
                HealthKvRow(
                  title: l10n.financeForecastNet,
                  value: signed(c.netFlow),
                  divider: c.netRange != null,
                ),
                if (c.netRange case final range?) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.financeForecastRangeLine(
                      signed(range.low),
                      signed(range.high),
                    ),
                    key: Key('forecast-range-line-${c.currency}'),
                    style: LifeType.body(
                      context,
                    ).copyWith(color: p.inkSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.financeForecastRangeNote,
                    key: Key('forecast-range-note-${c.currency}'),
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: p.inkSecondary),
                  ),
                ],
              ],
            ),
          ),
          if (showChart) ...[
            const SizedBox(height: 12),
            LifeCard(
              title: s.cashflowWeeklyOutTitle,
              child: LifeColumnChart(
                values: outs,
                labels: [
                  for (var i = 0; i < weeks.length; i++)
                    s.cashflowWeekLabel(i + 1),
                ],
                highlight: peak,
                semanticLabel: s.cashflowChartSemantics(
                  s.cashflowInsightPeak(peak + 1, money(outs[peak])),
                ),
              ),
            ),
            const SizedBox(height: 12),
            LifeInsightCard(
              tag: s.cashflowInsightTag,
              text: s.cashflowInsightPeak(peak + 1, money(outs[peak])),
            ),
          ],
        ],
      ),
    );
  }
}
