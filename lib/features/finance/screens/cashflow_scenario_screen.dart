import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/forecast` — LIFE-P1-03c. Salt-okur "Önümüzdeki 30/90 gün" ekranı.
///
/// Veri: `cashflowScenario30Provider` / `cashflowScenario90Provider`
/// (LIFE-P1-03b). Para birimleri toplanmaz; her biri ayrı blok. Yeni
/// kalıcılık, hesaplama ya da yazma yok.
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
    final palette = LifePalette.of(context);
    final async = ref.watch(
      _horizon == 30 ? cashflowScenario30Provider : cashflowScenario90Provider,
    );

    return Scaffold(
      backgroundColor: palette.bgPrimary,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/finance');
                  }
                },
                icon: Icon(
                  Icons.chevron_left,
                  size: 18,
                  color: palette.inkSecondary,
                ),
                label: Text(
                  l10n.financeSubsBackLabel,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontSize: 14, color: palette.inkSecondary),
                ),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            const SizedBox(height: LifeTokens.space3),
            Text(l10n.financeForecastTitle, style: LifeType.h1(context)),
            const SizedBox(height: LifeTokens.space3),
            Wrap(
              spacing: LifeTokens.space2,
              runSpacing: LifeTokens.space2,
              children: [
                _rangeChip(l10n.financeForecastRange30, 30),
                _rangeChip(l10n.financeForecastRange90, 90),
              ],
            ),
            const SizedBox(height: LifeTokens.space4),
            async.when(
              loading: () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: CircularProgressIndicator(color: palette.accent),
                ),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  l10n.financeForecastError,
                  key: const Key('forecast-error'),
                  style: LifeType.body(
                    context,
                  ).copyWith(color: palette.inkTertiary),
                ),
              ),
              data: (result) => _content(context, result),
            ),
            const SizedBox(height: LifeTokens.space4),
            Text(
              l10n.financeForecastDisclaimer,
              key: const Key('forecast-disclaimer'),
              style: LifeType.caption(
                context,
              ).copyWith(color: palette.inkTertiary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rangeChip(String label, int days) {
    final selected = _horizon == days;
    return Semantics(
      selected: selected,
      button: true,
      child: ChipAtom(
        key: Key('forecast-range-$days'),
        label: label,
        accent: selected,
        onTap: () => setState(() => _horizon = days),
      ),
    );
  }

  Widget _content(BuildContext context, CashflowScenarioResult result) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final skipped = result.allSkippedIds.length;
    final blocks = result.scenario.currencies;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (blocks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              key: const Key('forecast-empty'),
              children: [
                Icon(
                  Icons.insights_outlined,
                  size: 28,
                  color: palette.inkTertiary,
                ),
                const SizedBox(height: LifeTokens.space3),
                Text(
                  l10n.financeForecastEmptyTitle,
                  textAlign: TextAlign.center,
                  style: LifeType.body(
                    context,
                  ).copyWith(color: palette.inkSecondary),
                ),
                const SizedBox(height: LifeTokens.space1),
                Text(
                  l10n.financeForecastEmptyBody,
                  textAlign: TextAlign.center,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: palette.inkTertiary),
                ),
              ],
            ),
          ),
        for (final p in blocks) _currencyBlock(context, p),
        if (skipped > 0) ...[
          const SizedBox(height: LifeTokens.space2),
          Row(
            key: const Key('forecast-skipped'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: palette.inkTertiary),
              const SizedBox(width: LifeTokens.space2),
              Expanded(
                child: Text(
                  l10n.financeForecastSkipped(skipped),
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: palette.inkSecondary),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _currencyBlock(BuildContext context, CurrencyProjection p) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final symbol = CurrencyService.symbol(p.currency);
    String money(double v) =>
        formatFinanceAmount(v, locale: locale, symbol: symbol);
    final net = p.netFlow;
    String signedMoney(double v) => v < 0 ? '−${money(-v)}' : money(v);
    final netText = signedMoney(net);

    return Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space4),
      child: Container(
        key: Key('forecast-block-${p.currency}'),
        padding: const EdgeInsets.all(LifeTokens.space4),
        decoration: BoxDecoration(
          border: Border.all(color: palette.line),
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(p.currency, style: LifeType.sectionLabel(context)),
            const SizedBox(height: LifeTokens.space2),
            _row(context, l10n.financeForecastLoad, money(p.subscriptionLoad)),
            _row(context, l10n.financeForecastIncome, money(p.recurringIncome)),
            _row(context, l10n.financeForecastVar, money(p.variableSpend)),
            _row(context, l10n.financeForecastNet, netText, strong: true),
            if (p.netRange case final range?) ...[
              const SizedBox(height: LifeTokens.space2),
              Text(
                l10n.financeForecastRangeLine(
                  signedMoney(range.low),
                  signedMoney(range.high),
                ),
                key: Key('forecast-range-line-${p.currency}'),
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 14, color: palette.inkSecondary),
              ),
              const SizedBox(height: LifeTokens.space1),
              Text(
                l10n.financeForecastRangeNote,
                key: Key('forecast-range-note-${p.currency}'),
                style: LifeType.caption(
                  context,
                ).copyWith(color: palette.inkTertiary),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    String label,
    String value, {
    bool strong = false,
  }) {
    final palette = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Expanded(
            child: Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: strong ? palette.inkPrimary : palette.inkSecondary,
              ),
            ),
          ),
          const SizedBox(width: LifeTokens.space2),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: strong
                  ? LifeType.numLarge(context).copyWith(fontSize: 20)
                  : LifeType.numInline(context),
            ),
          ),
        ],
      ),
    );
  }
}
