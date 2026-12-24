import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';

void main() {
  group('FinanceRuleOpCodec.acceptsField', () {
    test('numeric operators require the amount field', () {
      expect(
        FinanceRuleOp.greaterThan.acceptsField(FinanceRuleField.amount),
        isTrue,
      );
      expect(
        FinanceRuleOp.lessThan.acceptsField(FinanceRuleField.amount),
        isTrue,
      );
      expect(
        FinanceRuleOp.greaterThan.acceptsField(FinanceRuleField.merchant),
        isFalse,
      );
    });

    test('text operators reject the amount field', () {
      expect(
        FinanceRuleOp.contains.acceptsField(FinanceRuleField.amount),
        isFalse,
      );
      expect(
        FinanceRuleOp.startsWith.acceptsField(FinanceRuleField.amount),
        isFalse,
      );
      expect(
        FinanceRuleOp.equals.acceptsField(FinanceRuleField.amount),
        isFalse,
      );
    });

    test('text operators accept string fields', () {
      expect(
        FinanceRuleOp.contains.acceptsField(FinanceRuleField.merchant),
        isTrue,
      );
      expect(
        FinanceRuleOp.equals.acceptsField(FinanceRuleField.description),
        isTrue,
      );
      expect(
        FinanceRuleOp.startsWith.acceptsField(FinanceRuleField.account),
        isTrue,
      );
    });
  });

  group('FinanceRule serialisation', () {
    test('round-trips through toMap / fromMap', () {
      final original = const FinanceRule(
        id: 'r1',
        name: 'Coffee → Cafés',
        field: FinanceRuleField.merchant,
        op: FinanceRuleOp.contains,
        value: 'starbucks',
        targetCategory: 'cafes',
        priority: 10,
        enabled: true,
        createdAt: '2026-05-12T00:00:00Z',
      );
      final round = FinanceRule.fromMap(original.toMap());
      expect(round.id, 'r1');
      expect(round.name, 'Coffee → Cafés');
      expect(round.field, FinanceRuleField.merchant);
      expect(round.op, FinanceRuleOp.contains);
      expect(round.value, 'starbucks');
      expect(round.targetCategory, 'cafes');
      expect(round.priority, 10);
      expect(round.enabled, isTrue);
      expect(round.createdAt, '2026-05-12T00:00:00Z');
    });

    test('fromMap defaults priority + enabled when missing', () {
      final rule = FinanceRule.fromMap(<String, dynamic>{
        'id': 'r2',
        'name': 'rent',
        'field': 'merchant',
        'op': 'contains',
        'value': 'rent',
        'createdAt': '2026-05-12T00:00:00Z',
      });
      expect(rule.priority, 100);
      expect(rule.enabled, isTrue);
    });

    test('copyWith clears the target category on demand', () {
      final original = const FinanceRule(
        id: 'r3',
        name: 'r',
        field: FinanceRuleField.merchant,
        op: FinanceRuleOp.contains,
        value: 'x',
        targetCategory: 'food',
        createdAt: '2026-05-12T00:00:00Z',
      );
      final cleared = original.copyWith(clearTargetCategory: true);
      expect(cleared.targetCategory, isNull);
      // copyWith respects id + createdAt immutability.
      expect(cleared.id, 'r3');
      expect(cleared.createdAt, '2026-05-12T00:00:00Z');
    });
  });
}
