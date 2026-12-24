/// Engine-level tests for [FinanceRulesService.apply]. These cover the
/// matching algebra without touching Hive — we exercise the public API by
/// running the engine against an in-memory rule list using a tiny
/// subclass that overrides the `all()` reader.
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';

class _InMemoryEngine extends FinanceRulesService {
  _InMemoryEngine(this._rules);

  final List<FinanceRule> _rules;

  @override
  List<FinanceRule> all({bool includeDisabled = true}) {
    final list = includeDisabled
        ? _rules
        : _rules.where((r) => r.enabled).toList();
    return List.of(list)..sort((a, b) {
      final byPriority = a.priority.compareTo(b.priority);
      if (byPriority != 0) return byPriority;
      return a.createdAt.compareTo(b.createdAt);
    });
  }
}

FinanceRule _rule({
  required FinanceRuleField field,
  required FinanceRuleOp op,
  required String value,
  required String category,
  int priority = 100,
  bool enabled = true,
  String createdAt = '2026-05-12T00:00:00Z',
  String id = 'r',
}) {
  return FinanceRule(
    id: id,
    name: 'rule_$id',
    field: field,
    op: op,
    value: value,
    targetCategory: category,
    priority: priority,
    enabled: enabled,
    createdAt: createdAt,
  );
}

void main() {
  group('FinanceRulesService.apply — single rule', () {
    test('contains matches case-insensitively', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'STARBUCKS',
          category: 'cafes',
        ),
      ]);
      final result = engine.apply(
        const FinanceTransaction(merchant: 'Starbucks Bogazici 12'),
      );
      expect(result.category, 'cafes');
      expect(result.matchedRule?.id, 'r');
    });

    test('equals is case-insensitive', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.account,
          op: FinanceRuleOp.equals,
          value: 'GARANTI',
          category: 'main',
        ),
      ]);
      final result = engine.apply(const FinanceTransaction(account: 'garanti'));
      expect(result.category, 'main');
    });

    test('startsWith matches the prefix only', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.description,
          op: FinanceRuleOp.startsWith,
          value: 'IBAN-',
          category: 'transfers',
        ),
      ]);
      expect(
        engine
            .apply(const FinanceTransaction(description: 'IBAN-1234'))
            .category,
        'transfers',
      );
      expect(
        engine
            .apply(const FinanceTransaction(description: 'PAY IBAN-1234'))
            .category,
        isNull,
      );
    });

    test('greaterThan matches numeric amounts', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.amount,
          op: FinanceRuleOp.greaterThan,
          value: '5000',
          category: 'large',
        ),
      ]);
      expect(
        engine.apply(const FinanceTransaction(amount: 5000.01)).category,
        'large',
      );
      expect(
        engine.apply(const FinanceTransaction(amount: 4999.99)).category,
        isNull,
      );
    });

    test('lessThan rejects non-numeric rule values', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.amount,
          op: FinanceRuleOp.lessThan,
          value: 'NaN',
          category: 'tiny',
        ),
      ]);
      expect(
        engine.apply(const FinanceTransaction(amount: 100)).category,
        isNull,
      );
    });
  });

  group('FinanceRulesService.apply — priority + enabled', () {
    test('lower priority value wins', () {
      final engine = _InMemoryEngine([
        _rule(
          id: 'low_pri',
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'starbucks',
          category: 'cafes',
          priority: 50,
        ),
        _rule(
          id: 'high_pri',
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'starbucks',
          category: 'eating_out',
          priority: 10,
        ),
      ]);
      final result = engine.apply(
        const FinanceTransaction(merchant: 'Starbucks'),
      );
      expect(result.category, 'eating_out');
      expect(result.matchedRule?.id, 'high_pri');
    });

    test('disabled rules are skipped', () {
      final engine = _InMemoryEngine([
        _rule(
          id: 'off',
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'starbucks',
          category: 'cafes',
          priority: 10,
          enabled: false,
        ),
        _rule(
          id: 'on',
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'starbucks',
          category: 'eating_out',
          priority: 50,
        ),
      ]);
      final result = engine.apply(
        const FinanceTransaction(merchant: 'Starbucks'),
      );
      expect(result.matchedRule?.id, 'on');
    });

    test('no match yields a clean null result', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'starbucks',
          category: 'cafes',
        ),
      ]);
      final result = engine.apply(const FinanceTransaction(merchant: 'Migros'));
      expect(result.category, isNull);
      expect(result.matchedRule, isNull);
    });
  });

  group('FinanceRulesService.applyBatch', () {
    test('returns one result per transaction in order', () {
      final engine = _InMemoryEngine([
        _rule(
          field: FinanceRuleField.merchant,
          op: FinanceRuleOp.contains,
          value: 'starbucks',
          category: 'cafes',
        ),
      ]);
      final results = engine.applyBatch(const [
        FinanceTransaction(merchant: 'Starbucks'),
        FinanceTransaction(merchant: 'Migros'),
        FinanceTransaction(merchant: 'Starbucks Bogazici'),
      ]);
      expect(results.length, 3);
      expect(results[0].category, 'cafes');
      expect(results[1].category, isNull);
      expect(results[2].category, 'cafes');
    });
  });
}
