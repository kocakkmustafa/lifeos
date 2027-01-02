// LIFE-UI-05 — Hareketler ve Hareket ayrıntısı (tuval Finans1).
// Kayıt ekleme sohbettedir. L2-080: a saved expense or income is corrected or
// deleted from its detail page, with an undo right after.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/data/database/app_database.dart'
    show FinanceTransactionData;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/finance/finance_category.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Eski AI kayıtları 'saving' (tekil) yazdı; ikisi de pozitif akış sayılır.
const Set<String> kFinPositiveTypes = {
  'income',
  'saving',
  'savings',
  'investment_allocation',
};

bool finTxIsPositive(FinanceTransactionData tx) =>
    kFinPositiveTypes.contains(tx.type);

String finTxTypeLabel(LifeStrings s, String type) => switch (type) {
  'expense' => s.finTypeExpense,
  'income' => s.finTypeIncome,
  'saving' || 'savings' => s.finTypeSavings,
  'transfer' || 'investment_allocation' => s.finTypeTransfer,
  _ => s.finTypeRecord,
};

/// The first line of a note: a note may hold the whole text of a photo
/// (L2-094), a row and a heading show one line; its own field shows it all.
String finNoteLine(String note) => note
    .split('\n')
    .map((l) => l.trim())
    .firstWhere((l) => l.isNotEmpty, orElse: () => '');

String finTxTime(FinanceTransactionData tx) {
  final t = tx.createdAt.toLocal();
  return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}

/// Tek hareket satırı: ±işaretli tutar (renk tek başına işaret değildir).
Widget buildFinTxRow(
  BuildContext context,
  FinanceTransactionData tx,
  String symbol, {
  bool divider = true,
}) {
  final s = LifeStrings.of(context);
  final p = LifePalette.of(context);
  final positive = finTxIsPositive(tx);
  final amount = formatFinanceMoney(
    positive ? tx.amount : -tx.amount,
    symbol: symbol,
    signed: true,
  );
  final note = finNoteLine(tx.note);
  final what = note.isEmpty ? finTxTypeLabel(s, tx.type) : note;
  return FinRow(
    title: finCategory(context, tx.category),
    subtitle: '$what · ${finTxTime(tx)}',
    value: amount,
    valueColor: positive ? p.success : p.danger,
    divider: divider,
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FinanceTransactionDetailScreen(tx: tx),
      ),
    ),
  );
}

class FinanceTransactionsScreen extends ConsumerStatefulWidget {
  const FinanceTransactionsScreen({super.key});

  @override
  ConsumerState<FinanceTransactionsScreen> createState() =>
      _FinanceTransactionsScreenState();
}

class _FinanceTransactionsScreenState
    extends ConsumerState<FinanceTransactionsScreen> {
  final _chosen = ChosenDay();

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final now = ref.watch(appDayProvider);
    final thisMonth = financeMonthStart(now);
    final month = _chosen.resolve(thisMonth);
    final months = [
      for (var i = 0; i < 3; i++) DateTime(now.year, now.month - i),
    ];
    final summary = ref.watch(financeMonthSummaryProvider(month));
    final txs = ref.watch(financeMonthTransactionsProvider(month));
    return LifeScreenScaffold(
      title: s.finTransactions,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          // L2-080: the history also from the list, so a deleted story
          // expense (no row here any more) can still be undone.
          StoryHistoryEntry(
            activeOwner: () =>
                FinanceOwnerRefs.forScope(ScopeService.currentScope()),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final m in months)
                LifeChip(
                  label: finMonthName(context, m),
                  selected: m == month,
                  onTap: () =>
                      setState(() => _chosen.choose(m, current: thisMonth)),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space4),
          finAsync(context, summary, s.finLoadError, (sum) {
            return LifeHeroCard(
              label: s.finMonthRange(
                finMonthName(context, month),
                1,
                sum.lastDay,
              ),
              value: formatFinanceMoney(-sum.expense, symbol: symbol),
              caption: s.finNetLine(
                formatFinanceMoney(sum.income, symbol: symbol, signed: true),
                formatFinanceMoney(sum.remaining, symbol: symbol),
              ),
            );
          }),
          finAsync(context, txs, s.finLoadError, (list) {
            if (list.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: LifeTokens.space4),
                child: FinNote(s.finNoTxMonth),
              );
            }
            final groups = <String, List<FinanceTransactionData>>{};
            for (final t in list) {
              groups.putIfAbsent(t.date, () => []).add(t);
            }
            final todayIso = financeIso(now);
            final yIso = financeIso(now.subtract(const Duration(days: 1)));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in groups.entries) ...[
                  FinSection(
                    e.key == todayIso
                        ? s.finToday
                        : e.key == yIso
                        ? s.finYesterday
                        : finDayMonth(
                            context,
                            DateTime.tryParse(e.key) ?? month,
                          ),
                  ),
                  FinRows(
                    rows: [
                      for (var i = 0; i < e.value.length; i++)
                        buildFinTxRow(
                          context,
                          e.value[i],
                          symbol,
                          divider: i != e.value.length - 1,
                        ),
                    ],
                  ),
                ],
              ],
            );
          }),
          const SizedBox(height: LifeTokens.space4),
          // Gider/gelir listesi: sohbet bu türü Drift'e yazar ve bu liste
          // aynı tabloyu okur.
          LifeChatLink(label: s.chatAdd),
        ],
      ),
    );
  }
}

/// L2-080: correct the amount or delete the movement; when that stands the
/// page closes and the list shows the new state, with the undo beside it.
class _TxActions extends ConsumerWidget {
  const _TxActions({required this.tx, required this.symbol});
  final FinanceTransactionData tx;
  final String symbol;

  /// The amount of a movement of a file is what the file says.
  bool get _corrects => SavedMoneyChange.covers(tx.id, tx.type);

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    SavedRecordChoice choice,
  ) async {
    final change = ref.read(savedMoneyChangeProvider);
    final done = await changeSavedRecord(
      context,
      SavedRecordActions(
        title: [
          tx.note.isEmpty ? finCategory(context, tx.category) : tx.note,
          formatFinanceMoney(tx.amount, symbol: symbol),
        ].join(' · '),
        value: tx.amount,
        unit: symbol,
        correct: !_corrects
            ? null
            : (v) => change.correct(tx.id, v, shown: tx.amount),
        delete: () => change.delete(tx.id, shown: tx.amount),
      ),
      choice,
    );
    if (done && context.mounted) await Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      children: [
        if (_corrects)
          TextButton.icon(
            key: const Key('saved_record_correct'),
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.storyHistoryCorrect),
            onPressed: () => _run(context, ref, SavedRecordChoice.correct),
          ),
        TextButton.icon(
          key: const Key('saved_record_delete'),
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.delete),
          onPressed: () => _run(context, ref, SavedRecordChoice.delete),
        ),
      ],
    );
  }
}

class FinanceTransactionDetailScreen extends ConsumerWidget {
  const FinanceTransactionDetailScreen({super.key, required this.tx});
  final FinanceTransactionData tx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final positive = finTxIsPositive(tx);
    final date = DateTime.tryParse(tx.date);
    final budgets = ref.watch(budgetsProvider).value ?? const <BudgetRow>[];
    BudgetRow? budget;
    final now = DateTime.now();
    // budgetsProvider yalnız içinde bulunulan ayı hesaplar: başka ayın
    // hareketinde "Bütçeye etkisi" gösterilmez.
    final sameMonth =
        date != null && date.year == now.year && date.month == now.month;
    if (tx.type == 'expense' && sameMonth) {
      for (final b in budgets) {
        if (b.counted &&
            financeCategoryKey(b.category) == financeCategoryKey(tx.category)) {
          budget = b;
        }
      }
    }
    final month = date ?? DateTime.now();
    String owner() => FinanceOwnerRefs.forScope(ScopeService.currentScope());
    // What a story saved is changed in the story's own history while that is
    // offered; in a build without it, like every other movement.
    final inHistory =
        storyRecordIdOfTx(tx.id) != null &&
        storyHistoryNow(activeOwner: owner) != null;
    return LifeScreenScaffold(
      title: s.finTxDetailTitle,
      showBack: true,
      child: ListView(
        padding: kFinPadding,
        children: [
          LifeHeroCard(
            label: finCategory(context, tx.category),
            value: formatFinanceMoney(
              positive ? tx.amount : -tx.amount,
              symbol: symbol,
              signed: true,
            ),
            caption: [
              if (date != null) finDayMonth(context, date),
              finTxTime(tx),
              if (tx.note.isNotEmpty) finNoteLine(tx.note),
            ].join(' · '),
          ),
          const SizedBox(height: LifeTokens.space4),
          FinRows(
            rows: [
              FinKv(s.finKvType, finTxTypeLabel(s, tx.type)),
              FinKv(s.finCategoryTitle, finCategory(context, tx.category)),
              if (tx.note.isNotEmpty) FinKv(s.finKvNote, tx.note),
              FinKv(
                s.finKvDate,
                date == null
                    ? tx.date
                    : DateFormat.yMMMd(
                        Localizations.localeOf(context).toString(),
                      ).format(date),
              ),
              FinKv(s.finKvTime, finTxTime(tx), divider: false),
            ],
          ),
          // L2-063: the sentence this record was saved from, when it was.
          StoryOriginLine(
            recordId: storyRecordIdOfTx(tx.id),
            ownerRefNow: owner,
          ),
          // L2-080: correct, delete and undo what the story saved.
          if (inHistory) StoryHistoryEntry(activeOwner: owner),
          // L2-080: every other saved expense or income, without a switch;
          // one of a file can only be deleted.
          if (!inHistory && SavedMoneyChange.deletes(tx.type))
            _TxActions(tx: tx, symbol: symbol),
          if (budget != null) ...[
            FinSection(s.finBudgetImpact),
            LifeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${finCategory(context, budget.category)} · ${finMonthName(context, month)}',
                    style: LifeType.body(context),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${formatFinanceMoney(budget.actual, symbol: symbol)} / '
                    '${formatFinanceMoney(budget.limit, symbol: symbol)}',
                    style: LifeType.numInline(context),
                  ),
                  const SizedBox(height: 8),
                  LifeBar(value: budget.ratio),
                  const SizedBox(height: 6),
                  Text(
                    budget.remaining >= 0
                        ? s.finBudgetLeft(
                            formatFinanceMoney(
                              budget.remaining,
                              symbol: symbol,
                            ),
                          )
                        : '↑ ${s.finBudgetOverBy(formatFinanceMoney(-budget.remaining, symbol: symbol))}',
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: budget.remaining >= 0 ? null : p.danger),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: LifeTokens.space4),
          // Düzeltme/silme sohbetin yazabildiği bir tür değil: yalnız sor.
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}
