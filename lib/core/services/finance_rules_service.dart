import 'package:meta/meta.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart';

/// Pure outcome of applying the rules to a transaction.
class RuleApplyResult {
  /// Category resolved by the first matching enabled rule, or `null` when
  /// no rule matches.
  final String? category;

  /// The rule that decided the category, or `null` when none matched.
  final FinanceRule? matchedRule;

  const RuleApplyResult({this.category, this.matchedRule});
}

/// Auto-categorisation engine for finance transactions. Persists rules in
/// the encrypted `finance_rules` Hive box (AES-256). Pure-domain — no UI or
/// network dependencies.
///
/// Inspired by Copilot Money's rules engine. Rules evaluate in priority
/// order (low → high) and the first match wins, which keeps the engine
/// O(n) per transaction with predictable precedence.
///
/// A/1: each rule row carries [FinanceOwnerEnvelope]. Only the current
/// owner's rules are listed, sorted and matched; another owner's or a legacy
/// (unclaimed) rule is never applied, toggled, edited or deleted, and the
/// result is the same `false` as for a missing ID.
class FinanceRulesService {
  final _lifetime = PrivateDataLifetime();
  static const _uuid = Uuid();

  Box<Map>? _box() =>
      _lifetime.isCurrent ? HiveService.financeRulesBox() : null;

  /// All rules sorted by priority asc, then `createdAt` asc.
  List<FinanceRule> all({bool includeDisabled = true}) {
    final box = _box();
    if (box == null) return const [];
    final owner = FinanceOwner.tryCapture();
    if (owner == null) return const [];
    final ownerRef = owner.ref;
    final rules = box.values
        .where((raw) => FinanceOwnerEnvelope.owns(raw, ownerRef))
        .map((raw) => FinanceRule.fromMap(raw))
        .where((r) => includeDisabled || r.enabled)
        .toList();
    rules.sort((a, b) {
      final byPriority = a.priority.compareTo(b.priority);
      if (byPriority != 0) return byPriority;
      return a.createdAt.compareTo(b.createdAt);
    });
    return rules;
  }

  Future<FinanceRule> add({
    required String name,
    required FinanceRuleField field,
    required FinanceRuleOp op,
    required String value,
    String? targetCategory,
    int priority = 100,
    bool enabled = true,
  }) => _lifetime.run(() async {
    if (name.trim().isEmpty) {
      throw ArgumentError('Rule name cannot be empty.');
    }
    if (value.trim().isEmpty) {
      throw ArgumentError('Rule value cannot be empty.');
    }
    if (!op.acceptsField(field)) {
      throw ArgumentError(
        'Operator ${op.id} is not compatible with field ${field.id}.',
      );
    }
    final box = _box();
    if (box == null) {
      throw StateError('Finance rules box is not open.');
    }
    final owner = FinanceOwner.capture();

    final rule = FinanceRule(
      id: _uuid.v4(),
      name: name.trim(),
      field: field,
      op: op,
      value: value.trim(),
      targetCategory: targetCategory?.trim().isEmpty ?? true
          ? null
          : targetCategory!.trim(),
      priority: priority,
      enabled: enabled,
      createdAt: DateTime.now().toIso8601String(),
    );
    owner.check();
    await box.put(rule.id, FinanceOwnerEnvelope.stamp(rule.toMap(), owner.ref));
    return rule;
  });

  /// This owner's raw rule row, or null (missing, legacy or foreign alike).
  Map<dynamic, dynamic>? _owned(Box<Map> box, String id, FinanceOwner owner) {
    final raw = box.get(id);
    return raw != null && FinanceOwnerEnvelope.owns(raw, owner.ref)
        ? raw
        : null;
  }

  /// v2 L-087: dönüş yazmanın sonucudur — yok sayılamaz (analizci kapısı).
  @useResult
  Future<bool> update(FinanceRule rule) => _lifetime.run(() async {
    final box = _box();
    final owner = FinanceOwner.tryCapture();
    if (box == null || owner == null) return false;
    if (_owned(box, rule.id, owner) == null) return false;
    await box.put(rule.id, FinanceOwnerEnvelope.stamp(rule.toMap(), owner.ref));
    return true;
  });

  /// v2 L-087: dönüş yazmanın sonucudur — yok sayılamaz (analizci kapısı).
  @useResult
  Future<bool> setEnabled(String id, bool enabled) => _lifetime.run(() async {
    final box = _box();
    final owner = FinanceOwner.tryCapture();
    if (box == null || owner == null) return false;
    final raw = _owned(box, id, owner);
    if (raw == null) return false;
    final existing = FinanceRule.fromMap(raw);
    await box.put(
      id,
      FinanceOwnerEnvelope.stamp(
        existing.copyWith(enabled: enabled).toMap(),
        owner.ref,
      ),
    );
    return true;
  });

  /// v2 L-087: dönüş yazmanın sonucudur — yok sayılamaz (analizci kapısı).
  @useResult
  Future<bool> delete(String id) => _lifetime.run(() async {
    final box = _box();
    final owner = FinanceOwner.tryCapture();
    if (box == null || owner == null) return false;
    if (_owned(box, id, owner) == null) return false;
    await RecordErasureHook.left('hive/${box.name}', id, owner.ref);
    await box.delete(id);
    return true;
  });

  /// Evaluates [transaction] against the active rules; returns the first
  /// match (in priority order) or a no-match result.
  RuleApplyResult apply(FinanceTransaction transaction) {
    final rules = all(includeDisabled: false);
    for (final rule in rules) {
      if (_matches(rule, transaction)) {
        return RuleApplyResult(
          category: rule.targetCategory,
          matchedRule: rule,
        );
      }
    }
    return const RuleApplyResult();
  }

  /// Convenience: applies rules to a batch of transactions, returning a list
  /// of results in the same order.
  List<RuleApplyResult> applyBatch(List<FinanceTransaction> transactions) {
    final rules = all(includeDisabled: false);
    return transactions
        .map((tx) => _evaluate(tx, rules))
        .toList(growable: false);
  }

  RuleApplyResult _evaluate(FinanceTransaction tx, List<FinanceRule> rules) {
    for (final rule in rules) {
      if (_matches(rule, tx)) {
        return RuleApplyResult(
          category: rule.targetCategory,
          matchedRule: rule,
        );
      }
    }
    return const RuleApplyResult();
  }

  bool _matches(FinanceRule rule, FinanceTransaction tx) {
    final lhsRaw = switch (rule.field) {
      FinanceRuleField.merchant => tx.merchant,
      FinanceRuleField.description => tx.description,
      FinanceRuleField.account => tx.account,
      FinanceRuleField.amount => tx.amount.toString(),
    };
    final rhsRaw = rule.value;
    switch (rule.op) {
      case FinanceRuleOp.contains:
        return lhsRaw.toLowerCase().contains(rhsRaw.toLowerCase());
      case FinanceRuleOp.equals:
        return lhsRaw.toLowerCase() == rhsRaw.toLowerCase();
      case FinanceRuleOp.startsWith:
        return lhsRaw.toLowerCase().startsWith(rhsRaw.toLowerCase());
      case FinanceRuleOp.greaterThan:
        final rhs = double.tryParse(rhsRaw);
        if (rhs == null) return false;
        return tx.amount > rhs;
      case FinanceRuleOp.lessThan:
        final rhs = double.tryParse(rhsRaw);
        if (rhs == null) return false;
        return tx.amount < rhs;
    }
  }
}

// ── Riverpod surface ─────────────────────────────────────────────────

final financeRulesServiceProvider = Provider<FinanceRulesService>((ref) {
  ref.watch(financeOwnerEpochProvider);
  return FinanceRulesService();
});

final financeRulesProvider =
    StateNotifierProvider<FinanceRulesNotifier, List<FinanceRule>>((ref) {
      // Rebuilt per owner so the list never shows a previous owner's rules.
      return FinanceRulesNotifier(ref.watch(financeRulesServiceProvider));
    });

class FinanceRulesNotifier extends StateNotifier<List<FinanceRule>> {
  FinanceRulesNotifier(this._service) : super(_service.all());

  final FinanceRulesService _service;

  void refresh() {
    state = _service.all();
  }

  Future<void> add({
    required String name,
    required FinanceRuleField field,
    required FinanceRuleOp op,
    required String value,
    String? targetCategory,
    int priority = 100,
  }) async {
    await _service.add(
      name: name,
      field: field,
      op: op,
      value: value,
      targetCategory: targetCategory,
      priority: priority,
    );
    refresh();
  }

  /// v2 L-087: sonuç çağırana taşınır — ekran sahte "silindi" göstermesin.
  @useResult
  Future<bool> delete(String id) async {
    final ok = await _service.delete(id);
    refresh();
    return ok;
  }

  /// v2 L-087: sonuç çağırana taşınır; başarısızlıkta refresh eski durumu
  /// geri getirir (anahtar görsel olarak yerine döner).
  @useResult
  Future<bool> toggleEnabled(String id, bool enabled) async {
    final ok = await _service.setEnabled(id, enabled);
    refresh();
    return ok;
  }
}
