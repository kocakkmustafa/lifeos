import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/finance/finance_input.dart';
import 'package:lifeos/features/finance/domain/services/currency_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/portfolio` — real holdings net-worth tracker.
///
/// Net worth, allocation and holdings are computed from the user-entered Drift
/// `Assets` table (value = `currentValueOverride`, else `quantity × avgPrice`).
/// No live market prices, no tickers — fully on-device, user-entered values.
class PortfolioScreen extends ConsumerStatefulWidget {
  const PortfolioScreen({super.key});

  @override
  ConsumerState<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends ConsumerState<PortfolioScreen> {
  int _pill = 1;

  static const _palette = [
    Color(0xFFB88A3E),
    Color(0xFF3E5C36),
    Color(0xFF7E6520),
    Color(0xFF8B5A2E),
    Color(0xFF3E4459),
    Color(0xFF5C5470),
  ];

  static List<String> _financePills(AppLocalizations l10n) => [
    l10n.financePillToday,
    l10n.financePillPortfolio,
    l10n.financePillBudget,
    l10n.financePillGoals,
    l10n.financePillSubscriptions,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final assetsAsync = ref.watch(assetsProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarPortfolio,
        sync: SyncStatus.synced,
        trailing: [
          InkWell(
            onTap: () => _showAssetForm(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Icon(
                Icons.add,
                size: 20,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ],
      ),
      bottomBar: const LifeMainTabs(activeId: 'home'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          PillNav(
            items: _financePills(l10n),
            selectedIndex: _pill,
            onChanged: (i) {
              setState(() => _pill = i);
              switch (i) {
                case 0:
                  context.go('/finance');
                case 2:
                  context.go('/finance/budget');
                case 3:
                  context.go('/finance/goals');
                case 4:
                  context.go('/finance/subscriptions');
                default:
                  break;
              }
            },
          ),
          const SizedBox(height: LifeTokens.space5),
          assetsAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: CircularProgressIndicator(
                  color: LifePalette.of(context).accent,
                ),
              ),
            ),
            error: (e, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  '—',
                  style: LifeType.body(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkTertiary),
                ),
              ),
            ),
            data: (assets) => assets.isEmpty
                ? _emptyState(context)
                : _content(context, assets),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 32,
            color: LifePalette.of(context).inkTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.financePortfolioEmptyTitle,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.financePortfolioEmptyBody,
            textAlign: TextAlign.center,
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
          const SizedBox(height: 16),
          LifeButton(
            label: l10n.financePortfolioAddAssetButton,
            icon: Icons.add,
            onPressed: () => _showAssetForm(context),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context, List<AssetView> assets) {
    final l10n = AppLocalizations.of(context)!;
    final symbol = CurrencyService.symbol('USD');
    final netWorth = assets.fold<double>(0, (s, a) => s + a.value);

    // Allocation by asset type.
    final byType = <String, double>{};
    for (final a in assets) {
      byType[a.assetType] = (byType[a.assetType] ?? 0) + a.value;
    }
    final typeEntries = byType.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.financePortfolioNetWorthLabel,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 6),
        Text('$symbol${_fmt(netWorth)}', style: LifeType.numLarge(context)),
        const SizedBox(height: LifeTokens.space5),
        if (typeEntries.isNotEmpty) ...[
          Text(
            l10n.financePortfolioSectionAllocation,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          _allocationBar(typeEntries, netWorth),
          const SizedBox(height: LifeTokens.space3),
          _legend(context, typeEntries, netWorth),
          const SizedBox(height: LifeTokens.space5),
        ],
        Text(
          l10n.financePortfolioSectionHoldings,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        for (final a in assets) _holdingRow(context, a, symbol),
      ],
    );
  }

  Widget _allocationBar(List<MapEntry<String, double>> entries, double total) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 6,
        child: Row(
          children: [
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                flex: total <= 0
                    ? 1
                    : (entries[i].value / total * 1000).round().clamp(1, 1000),
                child: Container(color: _palette[i % _palette.length]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _legend(
    BuildContext context,
    List<MapEntry<String, double>> entries,
    double total,
  ) {
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (var i = 0; i < entries.length; i++)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _palette[i % _palette.length],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${entries[i].key} %${total <= 0 ? 0 : (entries[i].value / total * 100).round()}',
                style: LifeType.caption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
      ],
    );
  }

  Widget _holdingRow(BuildContext context, AssetView a, String symbol) {
    return InkWell(
      onTap: () => _showAssetForm(context, asset: a),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    a.assetName,
                    style: LifeType.body(context).copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    a.assetType,
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              '$symbol${_fmt(a.value)}',
              style: LifeType.numInline(context).copyWith(fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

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

  Future<void> _showAssetForm(BuildContext context, {AssetView? asset}) async {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: asset?.assetName ?? '');
    final typeCtrl = TextEditingController(text: asset?.assetType ?? '');
    final valueCtrl = TextEditingController(
      text: asset == null
          ? ''
          : formatFinanceAmountInput(asset.value, locale: locale),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      builder: (ctx) => Padding(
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
                  asset == null
                      ? l10n.financePortfolioFormAddTitle
                      : l10n.financePortfolioFormEditTitle,
                  style: LifeType.h2(context),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const ValueKey('finance-asset-name'),
                  controller: nameCtrl,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.categoriesNameRequired
                      : null,
                  decoration: InputDecoration(
                    labelText: l10n.financePortfolioFieldName,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: typeCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.financePortfolioFieldType,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('finance-asset-value'),
                  controller: valueCtrl,
                  validator: (value) => financeAmountValidationError(
                    value,
                    locale: locale,
                    invalidMessage: l10n.financeEntryInvalidAmountSnack,
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.financePortfolioFieldValue,
                  ),
                ),
                const SizedBox(height: 20),
                LifeButton(
                  label: l10n.financeFormSaveButton,
                  onPressed: () async {
                    if (formKey.currentState?.validate() != true) return;
                    final name = nameCtrl.text.trim();
                    final type = typeCtrl.text.trim().isEmpty
                        ? l10n.financeAssetTypeOther
                        : typeCtrl.text.trim();
                    final value = parseFinanceAmount(
                      valueCtrl.text,
                      locale: locale,
                    )!;
                    await ref
                        .read(financePlanningRepoProvider)
                        .upsertAsset(
                          id: asset?.id,
                          assetName: name,
                          assetType: type,
                          currentValueOverride: value,
                        );
                    // Dismiss the sheet via the SCREEN context (not the sheet
                    // builder's ctx): the modal is a pageless route on the shell
                    // navigator, so popping it through the screen context never
                    // routes through go_router's page stack — using the builder ctx
                    // empties the single-match stack and crashes ("popped the last
                    // page off of the stack").
                    if (context.mounted) context.pop();
                    ref.invalidate(assetsProvider);
                  },
                ),
                if (asset != null) ...[
                  const SizedBox(height: 8),
                  LifeButton.ghost(
                    label: l10n.financeFormDeleteButton,
                    onPressed: () async {
                      final confirmed = await _confirmDelete(context);
                      if (!confirmed) return;
                      await ref
                          .read(financePlanningRepoProvider)
                          .deleteAsset(asset.id);
                      if (context.mounted) context.pop();
                      ref.invalidate(assetsProvider);
                    },
                  ),
                ],
              ],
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
