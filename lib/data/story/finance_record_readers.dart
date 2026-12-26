/// L2-080 — reads the finance records a story saved back for the history:
/// budget, savings goal, subscription, holding and category rule, through the
/// ports the kinds write with. A deleted, a missing or another owner's record
/// reads as null.
library;

import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

const _span = SourceSpan(0, 0);

abstract class _FinanceReader extends StoryRowReader {
  const _FinanceReader();

  @override
  Set<WriteOp> get ops => const {WriteOp.update, WriteOp.delete};

  Future<Proposal?> read(String ownerRef, String recordId);

  @override
  Future<Proposal?> current(String ownerRef, String recordId) async {
    try {
      return await read(ownerRef, recordId);
    } on FinanceStoryForeignOwner {
      return null;
    }
  }
}

class BudgetRecordReader extends _FinanceReader {
  const BudgetRecordReader();

  @override
  Set<String> editable(Proposal now) => const {'category', 'amount'};

  @override
  Future<Proposal?> read(String ownerRef, String recordId) async {
    final rows = await FinanceBudgetPorts.current?.budgets(ownerRef);
    final r = rows?.where((r) => r.id == recordId).firstOrNull;
    if (r == null) return null;
    return BudgetProposal(
      partIndex: 0,
      span: _span,
      fields: [
        savedField('category', const TextSpec(), r.category),
        savedField('amount', const MoneySpec(), r.limit),
        savedField('period', const ChoiceSpec(budgetPeriods), budgetMonth),
      ],
    );
  }
}

class FinanceGoalRecordReader extends _FinanceReader {
  const FinanceGoalRecordReader();

  @override
  Set<String> editable(Proposal now) => const {'name', 'amount'};

  @override
  Future<Proposal?> read(String ownerRef, String recordId) async {
    final rows = await FinanceGoalPorts.current?.goals(ownerRef);
    final r = rows?.where((r) => r.id == recordId).firstOrNull;
    if (r == null) return null;
    return FinanceGoalProposal(
      partIndex: 0,
      span: _span,
      fields: [
        savedField('name', const TextSpec(), r.name),
        savedField('amount', const MoneySpec(), r.target),
      ],
    );
  }
}

class SubscriptionRecordReader extends _FinanceReader {
  const SubscriptionRecordReader();

  @override
  Set<String> editable(Proposal now) => const {
    'name',
    'amount',
    'period',
    'next',
  };

  @override
  Future<Proposal?> read(String ownerRef, String recordId) async {
    final rows = await FinanceSubscriptionPorts.current?.subscriptions(
      ownerRef,
    );
    final r = rows?.where((r) => r.id == recordId).firstOrNull;
    if (r == null) return null;
    return SubscriptionProposal(
      partIndex: 0,
      span: _span,
      fields: [
        savedField('name', const TextSpec(), r.name),
        savedField('amount', const MoneySpec(), r.amount),
        savedField('period', const ChoiceSpec(subscriptionPeriods), r.period),
        savedField('next', const DaySpec(), r.nextDate),
      ],
    );
  }
}

class PortfolioRecordReader extends _FinanceReader {
  const PortfolioRecordReader();

  /// The type stays: grams of gold are no shares.
  @override
  Set<String> editable(Proposal now) => const {
    'name',
    'quantity',
    'amount',
    'role',
  };

  @override
  Future<Proposal?> read(String ownerRef, String recordId) async {
    final port = FinancePortfolioPorts.current;
    if (port == null) return null;
    final code = await port.currency(ownerRef);
    final r = (await port.holdings(
      ownerRef,
    )).where((r) => r.id == recordId).firstOrNull;
    if (r == null || code == null) return null;
    final n = holdingNumbers(r, code.toUpperCase());
    final unit = r.type == 'gold' ? 'gram' : 'unit';
    return PortfolioProposal(
      partIndex: 0,
      span: _span,
      fields: [
        savedField('name', const TextSpec(), r.name),
        savedField('type', const ChoiceSpec(portfolioTypes), r.type),
        savedField(
          'quantity',
          QuantitySpec([unit]),
          Quantity(n.quantity, unit),
        ),
        savedField('amount', const MoneySpec(), n.amount),
        savedField('role', const ChoiceSpec(portfolioRoles), n.role),
      ],
    );
  }
}

class FinanceRuleRecordReader extends _FinanceReader {
  FinanceRuleRecordReader({FinanceRulePreviewRows? Function()? rows})
    : _rows = rows ?? (() => FinanceRulePreviewSources.current);

  final FinanceRulePreviewRows? Function() _rows;

  @override
  Set<String> editable(Proposal now) => const {'pattern', 'category'};

  @override
  Future<Proposal?> read(String ownerRef, String recordId) async {
    final store = FinanceRuleStores.current;
    if (store == null) return null;
    // The store gives the signed-in owner's rows only; the owner asked for
    // is checked on the row itself.
    final row = (await ownerRulesOf(
      store,
      ownerRef,
    )).where((r) => r.id == recordId).firstOrNull;
    // A rule the rules screen turned into another test (an amount, "equals")
    // is no words rule: it is shown by its words only.
    if (row == null ||
        row.op != FinanceRuleOp.contains ||
        row.field == FinanceRuleField.amount ||
        row.field == FinanceRuleField.account) {
      return null;
    }
    return FinanceRuleProposal(
      partIndex: 0,
      span: _span,
      fields: [
        savedField('pattern', const TextSpec(), row.value),
        savedField('category', const TextSpec(), row.targetCategory),
      ],
    );
  }

  /// The corrected words previewed like new ones, over the owner's OTHER
  /// rules: the rule itself is no double of its own correction.
  @override
  Future<Proposal> ready(String ownerRef, String recordId, Proposal p) async {
    final rows = _rows(), store = FinanceRuleStores.current;
    if (p is! FinanceRuleProposal || rows == null || store == null) return p;
    return previewFinanceRule(p, await rows.of(ownerRef), [
      for (final r in await ownerRulesOf(store, ownerRef))
        if (r.id != recordId) r,
    ]);
  }
}
