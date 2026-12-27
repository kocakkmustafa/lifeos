/// L2-224b — "can I afford this?" on the freedom screen. The person types a
/// price; beside it stand their own money records of the last full months,
/// each sum computed on the phone from the records it names and shown with
/// its sources one by one. No verdict, no advice, no action: the person
/// decides. Nothing leaves the phone.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/decisions/afford_check.dart';
import 'package:lifeos/core/decisions/money_text.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/decisions/decision_clock.dart';
import 'package:lifeos/features/decisions/decision_sources.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart'
    show searchAreasOnProvider, searchOwnerProvider;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// The records of the person now: rebuilt for every owner, erasure,
/// restore, change of the areas and saved record.
final affordViewProvider = FutureProvider.autoDispose<AffordView>((ref) async {
  ref.watch(appDayProvider);
  final owner = ref.watch(searchOwnerProvider).owner;
  final mask = await ref.watch(searchAreasOnProvider.future);
  ref.watch(appRefreshProvider);
  final now = ref.watch(decisionClockProvider)();
  return buildAffordView(
    ref.watch(searchIndexProvider),
    owner: owner,
    enabledMask: mask,
    now: now,
  );
});

class AffordPanel extends ConsumerStatefulWidget {
  const AffordPanel({super.key});

  @override
  ConsumerState<AffordPanel> createState() => _AffordPanelState();
}

class _AffordPanelState extends ConsumerState<AffordPanel> {
  final _price = TextEditingController();
  String? _currency;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final view = ref.watch(affordViewProvider);
    // Another owner, an erasure or a restore: the price typed before is not
    // shown to the next one.
    ref.listen(searchOwnerProvider, (_, _) {
      _price.clear();
      _currency = null;
    });
    return LifeCard(
      key: const ValueKey('afford-panel'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.affordTitle, style: LifeType.cardTitle(context)),
          const SizedBox(height: LifeTokens.space2),
          Text(l.affordIntro, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space3),
          switch (view) {
            AsyncData(:final value) when !value.isEmpty => _body(l, value),
            AsyncData(:final value) when !value.anyNotWhole => Text(
              l.affordNothing,
              key: const ValueKey('afford-nothing'),
              style: LifeType.body(context),
            ),
            AsyncData() || AsyncError() => Text(
              l.decisionNotWhole,
              key: const ValueKey('afford-nothing'),
              style: LifeType.body(context),
            ),
            _ => const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          },
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l, AffordView view) {
    final currencies = view.byCurrency.keys.toList();
    final currency = currencies.contains(_currency)
        ? _currency!
        : currencies.first;
    final months = view.byCurrency[currency]!;
    final locale = l.localeName;
    final typed = _price.text;
    final minor = affordPriceMinor(typed, currency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('afford-price'),
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l.affordPriceLabel),
                onChanged: (_) => setState(() {}),
              ),
            ),
            if (currencies.length > 1) ...[
              const SizedBox(width: LifeTokens.space3),
              DropdownButton<String>(
                key: const ValueKey('afford-currency'),
                value: currency,
                items: [
                  for (final c in currencies)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (c) => setState(() => _currency = c),
              ),
            ] else ...[
              const SizedBox(width: LifeTokens.space3),
              Text(currency, style: LifeType.body(context)),
            ],
          ],
        ),
        const SizedBox(height: LifeTokens.space2),
        if (typed.trim().isNotEmpty)
          Text(
            minor == null
                ? l.affordPriceInvalid
                : l.affordPriceLine(moneyText(minor, currency, locale)!),
            key: const ValueKey('afford-price-line'),
            style: LifeType.body(context),
          ),
        const SizedBox(height: LifeTokens.space3),
        for (final m in months) _month(l, m, currency),
      ],
    );
  }

  Widget _month(AppLocalizations l, AffordMonth m, String currency) {
    final locale = l.localeName;
    final title = DateFormat.yMMMM(locale).format(DateTime(m.year, m.month));
    if (!m.whole) {
      return Padding(
        key: ValueKey('afford-month-${m.year}-${m.month}'),
        padding: const EdgeInsets.only(bottom: LifeTokens.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: LifeType.caption(context)),
            Text(
              l.decisionNotWhole,
              key: ValueKey('afford-not-whole-${m.year}-${m.month}'),
              style: LifeType.body(context),
            ),
          ],
        ),
      );
    }
    Widget line(String label, AffordFigure? f, String key) {
      if (f == null) {
        return Text(
          '$label: ${l.affordNoRecords}',
          key: ValueKey(key),
          style: LifeType.body(context),
        );
      }
      final value = moneyText(f.proved.value, currency, locale)!;
      return DecisionSources(
        key: ValueKey(key),
        title: '$label: $value',
        sources: [
          for (final (i, hit) in f.sources.indexed)
            (hit, moneyText(f.proved.values[i], currency, locale)),
        ],
      );
    }

    return Padding(
      key: ValueKey('afford-month-${m.year}-${m.month}'),
      padding: const EdgeInsets.only(bottom: LifeTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LifeType.caption(context)),
          line(l.affordMoneyIn, m.moneyIn, 'afford-in-${m.year}-${m.month}'),
          line(l.affordMoneyOut, m.moneyOut, 'afford-out-${m.year}-${m.month}'),
        ],
      ),
    );
  }
}
