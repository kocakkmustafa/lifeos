import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/finance_input.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/subscriptions` — real recurring subscriptions (Drift v16).
///
/// Monthly total + list are computed from the user-entered `Subscriptions`
/// table. No mock usage tracking, no fake savings claims.
class SubscriptionsScreen extends ConsumerWidget {
  const SubscriptionsScreen({super.key});

  static const _palette = [
    Color(0xFF8E6BA0),
    Color(0xFF4A6FA5),
    Color(0xFF6B8E5A),
    Color(0xFF8B7355),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final subsAsync = ref.watch(subscriptionsProvider);

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => context.go('/finance'),
                    icon: Icon(
                      Icons.chevron_left,
                      size: 18,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                    label: Text(
                      l10n.financeSubsBackLabel,
                      style: LifeType.body(context).copyWith(
                        fontSize: 14,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => _showForm(context, ref),
                    child: Text(
                      l10n.financeSubsAddButton,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifePalette.of(context).accent,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: subsAsync.when(
                loading: () => Center(
                  child: CircularProgressIndicator(
                    color: LifePalette.of(context).accent,
                  ),
                ),
                error: (e, _) => Center(
                  child: Text(
                    '—',
                    style: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
                  ),
                ),
                data: (subs) => subs.isEmpty
                    ? _emptyState(context, ref)
                    : _content(context, ref, subs),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.subscriptions_outlined,
              size: 32,
              color: LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.financeSubsEmptyTitle,
              style: LifeType.body(
                context,
              ).copyWith(color: LifePalette.of(context).inkSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.financeSubsEmptyBody,
              textAlign: TextAlign.center,
              style: LifeType.caption(
                context,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
            const SizedBox(height: 16),
            LifeButton(
              label: l10n.financeSubsAddSubscriptionButton,
              icon: Icons.add,
              onPressed: () => _showForm(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    WidgetRef ref,
    List<SubscriptionView> subs,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = CurrencyService.symbol(subs.first.currency);
    final monthlyTotal = subs.fold<double>(0, (s, sub) => s + sub.monthly);

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              symbol,
              style: LifeType.numCaption(context).copyWith(
                fontSize: 18,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              _fmt(monthlyTotal),
              style: LifeType.numLarge(context).copyWith(fontSize: 36),
            ),
            const SizedBox(width: 6),
            Text(
              l10n.financeSubsPerMonth,
              style: LifeType.numCaption(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.financeSubsActiveCount(subs.length),
          style: LifeType.caption(
            context,
          ).copyWith(color: LifePalette.of(context).inkTertiary),
        ),
        const SizedBox(height: 2),
        // v2 L4.1 — yıllık toplam (araştırma 09/11: yıllık maliyet farkındalığı).
        Text(
          l10n.financeSubsYearlyTotal('$symbol${_fmt(monthlyTotal * 12)}'),
          style: LifeType.caption(
            context,
          ).copyWith(color: LifePalette.of(context).inkTertiary),
        ),
        const SizedBox(height: LifeTokens.space5),
        Text(
          l10n.financeSubsSectionActive,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        for (var i = 0; i < subs.length; i++)
          _subRow(context, ref, subs[i], _palette[i % _palette.length], symbol),
      ],
    );
  }

  Widget _subRow(
    BuildContext context,
    WidgetRef ref,
    SubscriptionView sub,
    Color color,
    String symbol,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final perLabel = sub.period == 'yearly'
        ? l10n.financeSubsPerYear
        : l10n.financeSubsPerMonth;
    return InkWell(
      onTap: () => _showForm(context, ref, sub: sub),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 5),
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sub.title,
                    style: LifeType.h2(context).copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_kindLabel(l10n, sub.kind)} · ${sub.category}',
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                  if (_isDue(sub)) ...[
                    const SizedBox(height: 4),
                    Text(
                      l10n.financeSubsDueBadge,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 11,
                        color: LifePalette.of(context).warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$symbol${_fmt(sub.amount)}',
                  style: LifeType.numInline(context).copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  perLabel,
                  style: LifeType.numCaption(context).copyWith(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static bool _isDue(SubscriptionView sub) {
    final d = sub.nextChargeDate;
    if (d == null) return false;
    final now = DateTime.now();
    final today =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    return d.compareTo(today) <= 0;
  }

  static String _kindLabel(AppLocalizations l10n, String kind) =>
      switch (kind) {
        'bill' => l10n.financeSubKindBill,
        'rent' => l10n.financeSubKindRent,
        'salary' => l10n.financeSubKindSalary,
        _ => l10n.financeSubKindSubscription,
      };

  Future<bool> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.financeDeleteConfirmTitle),
        content: Text(l10n.financeDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.financeDeleteCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.financeDeleteConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _showForm(
    BuildContext context,
    WidgetRef ref, {
    SubscriptionView? sub,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController(text: sub?.title ?? '');
    final amountCtrl = TextEditingController(
      text: sub == null
          ? ''
          : formatFinanceAmountInput(sub.amount, locale: locale),
    );
    final categoryCtrl = TextEditingController(text: sub?.category ?? '');
    var period = sub?.period ?? 'monthly';
    var kind = sub?.kind ?? 'subscription';
    var nextCharge = sub?.nextChargeDate;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    sub == null
                        ? l10n.financeSubsFormAddTitle
                        : l10n.financeSubsFormEditTitle,
                    style: LifeType.h2(context),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const ValueKey('finance-subscription-name'),
                    controller: titleCtrl,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l10n.categoriesNameRequired
                        : null,
                    decoration: InputDecoration(
                      labelText: l10n.financeSubsFieldName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    key: const ValueKey('finance-subscription-amount'),
                    controller: amountCtrl,
                    validator: (value) => financeAmountValidationError(
                      value,
                      locale: locale,
                      invalidMessage: l10n.financeEntryInvalidAmountSnack,
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.financeSubsFieldAmount,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: categoryCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.financeSubsFieldCategory,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // v2 L4.1 — tür: abonelik/fatura/kira TEK kavramın görünümleri;
                  // Maaş gelir akışıdır (txType kuralı kaydetmede uygulanır).
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in const [
                        'subscription',
                        'bill',
                        'rent',
                        'salary',
                      ])
                        ChoiceChip(
                          label: Text(_kindLabel(l10n, k)),
                          selected: kind == k,
                          onSelected: (_) => setSheet(() => kind = k),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(l10n.financeSubsPeriodMonthly),
                        selected: period == 'monthly',
                        onSelected: (_) => setSheet(() => period = 'monthly'),
                      ),
                      ChoiceChip(
                        label: Text(l10n.financeSubsPeriodYearly),
                        selected: period == 'yearly',
                        onSelected: (_) => setSheet(() => period = 'yearly'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // v2 L4.1 — sonraki vade: verilirse hub'daki "vadesi gelenler"
                  // onay akışına ve hatırlatmalara girer; boş = yalnız envanter.
                  InkWell(
                    onTap: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: nextCharge == null
                            ? now
                            : (DateTime.tryParse(nextCharge!) ?? now),
                        firstDate: DateTime(now.year - 1),
                        lastDate: DateTime(now.year + 5),
                      );
                      if (picked != null) {
                        setSheet(
                          () => nextCharge =
                              '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}',
                        );
                      }
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.financeSubsFieldNextCharge,
                      ),
                      child: Text(
                        nextCharge ?? '—',
                        style: LifeType.body(context).copyWith(fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  LifeButton(
                    label: l10n.financeFormSaveButton,
                    onPressed: () async {
                      if (formKey.currentState?.validate() != true) return;
                      final title = titleCtrl.text.trim();
                      final amount = parseFinanceAmount(
                        amountCtrl.text,
                        locale: locale,
                      )!;
                      await ref
                          .read(financePlanningRepoProvider)
                          .upsertSubscription(
                            id: sub?.id,
                            title: title,
                            amount: amount,
                            period: period,
                            category: categoryCtrl.text.trim().isEmpty
                                ? l10n.financeAssetTypeOther
                                : categoryCtrl.text.trim(),
                            nextChargeDate: nextCharge,
                            currency: sub?.currency ?? 'USD',
                            kind: kind,
                            txType: kind == 'salary' ? 'income' : 'expense',
                          );
                      if (context.mounted) context.pop();
                      ref.invalidate(subscriptionsProvider);
                    },
                  ),
                  if (sub != null) ...[
                    const SizedBox(height: 8),
                    LifeButton.ghost(
                      label: l10n.financeFormDeleteButton,
                      onPressed: () async {
                        final confirmed = await _confirmDelete(context);
                        if (!confirmed) return;
                        await ref
                            .read(financePlanningRepoProvider)
                            .deleteSubscription(sub.id);
                        if (context.mounted) context.pop();
                        ref.invalidate(subscriptionsProvider);
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _fmt(double n) {
    final s = n.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
