import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_of.dart';

String _kind(LifeStrings s, String kind) => finKindLabel(
  kind,
  sub: s.finKindSubscription,
  bill: s.finKindBill,
  rent: s.finKindRent,
  salary: s.finKindSalary,
);

bool _isDue(SubscriptionView sub) {
  final d = finParseDate(sub.nextChargeDate);
  if (d == null) return false;
  final now = DateTime.now();
  return !d.isAfter(DateTime(now.year, now.month, now.day));
}

/// `/finance/subscriptions` — Gümüş Erik Abonelikler (tuval Finans5).
/// Abonelik ekleme/düzeltme formu yok; sohbet abonelik yazmaz: "Sohbette sor".
/// Kullanım verisi tutulmadığı için "kullanmıyorsun" gibi içgörü uydurulmaz.
class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    ref.watch(appDayProvider); // what is due changes with the day
    final async = ref.watch(subscriptionsProvider);
    return LifeScreenScaffold(
      title: s.finSubsTitle,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          finAsync(
            context,
            async,
            s.finLoadError,
            (subs) =>
                subs.isEmpty ? FinNote(s.finNoSubs) : _Content(subs: subs),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.subs});
  final List<SubscriptionView> subs;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final symbol = CurrencyService.symbol(subs.first.currency);
    final same = subs.every((x) => x.currency == subs.first.currency);
    final p = LifePalette.of(context);
    final paying = [
      for (final x in subs)
        if (x.txType != 'income') x,
    ];
    final monthly = paying.fold<double>(
      0,
      (a, b) => b.counted ? a + b.monthly : a,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LifeHeroCard(
          label: s.finMonthlyTotal,
          // Farklı para birimleri tek sembolle toplanmaz.
          value: same
              ? '≈ ${formatFinanceMoney(monthly, symbol: symbol)}'
              : '${paying.length}',
          caption: same
              ? s.finSubsSummary(
                  paying.length,
                  formatFinanceMoney(monthly * 12, symbol: symbol),
                )
              : s.finSubsList,
        ),
        OpenChoiceTotalNote(
          form: 'recurring_payment',
          only: {for (final x in paying) x.id},
        ),
        FinSection(s.finSubsList),
        FinRows(
          rows: [
            for (var i = 0; i < subs.length; i++)
              _row(
                context,
                s,
                subs[i],
                CurrencyService.symbol(subs[i].currency),
                p,
                last: i == subs.length - 1,
              ),
          ],
        ),
        FinSection(s.finUpcomingTitle),
        FinRows(
          rows: [
            FinRow(
              title: s.finUpcomingTitle,
              divider: false,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const UpcomingPaymentsScreen(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    LifeStrings s,
    SubscriptionView sub,
    String symbol,
    LifePalette p, {
    required bool last,
  }) {
    final next = finParseDate(sub.nextChargeDate);
    final income = sub.txType == 'income';
    final per = sub.period == 'yearly' ? s.finPerYear : s.finPerMonth;
    return FinRow(
      title: sub.title,
      subtitle: [
        _kind(s, sub.kind),
        if (next != null) s.finNextCharge(finDayMonth(context, next)),
      ].join(' · '),
      value: sub.counted
          ? '${formatFinanceMoney(sub.amount, symbol: symbol, signed: income)}$per'
          : null,
      extra: OpenChoiceOf(form: 'recurring_payment', rowId: sub.id),
      valueColor: income ? p.success : null,
      caption: _isDue(sub) ? '↑ ${s.finDueBadge}' : null,
      captionColor: _isDue(sub) ? p.danger : null,
      divider: !last,
    );
  }
}

/// Yaklaşan ödemeler (tuval Finans5, ikinci pano): kayıtlı sonraki vade
/// tarihlerinden; bakiye bilinmediği için "ödemelerden sonra kalan" yoktur.
class UpcomingPaymentsScreen extends ConsumerWidget {
  const UpcomingPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final async = ref.watch(subscriptionsProvider);
    final now = ref.watch(appDayProvider);
    return LifeScreenScaffold(
      title: s.finUpcomingTitle,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          finAsync(context, async, s.finLoadError, (subs) {
            final pay = finPayments(subs);
            if (pay.isEmpty) return FinNote(s.finNoPayments);
            final today = DateTime(now.year, now.month, now.day);
            final due = <SubscriptionView>[];
            final groups = <DateTime, List<SubscriptionView>>{};
            for (final x in pay) {
              final d = finParseDate(x.nextChargeDate)!;
              if (d.isBefore(today)) {
                due.add(x);
              } else {
                groups.putIfAbsent(DateTime(d.year, d.month), () => []).add(x);
              }
            }
            final thisKey = DateTime(now.year, now.month);
            final leftThisMonth = [...due, ...?groups[thisKey]];
            final total = leftThisMonth.fold<double>(
              0,
              (a, b) => b.counted ? a + b.amount : a,
            );
            Widget group(String label, List<SubscriptionView> items) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FinSection(label),
                FinRows(
                  rows: [
                    for (var i = 0; i < items.length; i++)
                      FinRow(
                        title: items[i].title,
                        subtitle: [
                          finDayMonth(
                            context,
                            finParseDate(items[i].nextChargeDate)!,
                          ),
                          _kind(s, items[i].kind),
                          if (!finParseDate(
                            items[i].nextChargeDate,
                          )!.isAfter(today))
                            s.finDueToday,
                        ].join(' · '),
                        value: items[i].counted
                            ? formatFinanceMoney(
                                items[i].amount,
                                symbol: symbol,
                              )
                            : null,
                        extra: OpenChoiceOf(
                          form: 'recurring_payment',
                          rowId: items[i].id,
                        ),
                        divider: i != items.length - 1,
                      ),
                  ],
                ),
              ],
            );
            final keys = groups.keys.toList()..sort();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LifeHeroCard(
                  label: s.finRemainingPayments(finMonthName(context, now)),
                  value: formatFinanceMoney(total, symbol: symbol),
                  caption: s.finPaymentsCount(leftThisMonth.length),
                ),
                OpenChoiceTotalNote(
                  form: 'recurring_payment',
                  only: {for (final x in leftThisMonth) x.id},
                ),
                if (due.isNotEmpty) group(s.finDueGroup, due),
                for (final k in keys)
                  group(
                    k == thisKey ? s.finThisMonth : finMonthName(context, k),
                    groups[k]!,
                  ),
              ],
            );
          }),
          const SizedBox(height: LifeTokens.space4),
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}
