/// Field the rule inspects on an incoming transaction.
enum FinanceRuleField {
  merchant,
  description,
  amount,
  account,
}

extension FinanceRuleFieldCodec on FinanceRuleField {
  String get id => switch (this) {
        FinanceRuleField.merchant => 'merchant',
        FinanceRuleField.description => 'description',
        FinanceRuleField.amount => 'amount',
        FinanceRuleField.account => 'account',
      };

  static FinanceRuleField fromId(String? id) {
    return switch (id) {
      'description' => FinanceRuleField.description,
      'amount' => FinanceRuleField.amount,
      'account' => FinanceRuleField.account,
      _ => FinanceRuleField.merchant,
    };
  }
}

/// Comparison the rule applies to the chosen field.
enum FinanceRuleOp {
  /// Case-insensitive substring match — works on string fields.
  contains,

  /// Exact (case-insensitive) match — works on string fields.
  equals,

  /// Starts-with (case-insensitive) match — works on string fields.
  startsWith,

  /// Numeric comparison — works on `amount` only.
  greaterThan,

  /// Numeric comparison — works on `amount` only.
  lessThan,
}

extension FinanceRuleOpCodec on FinanceRuleOp {
  String get id => switch (this) {
        FinanceRuleOp.contains => 'contains',
        FinanceRuleOp.equals => 'equals',
        FinanceRuleOp.startsWith => 'startsWith',
        FinanceRuleOp.greaterThan => 'greaterThan',
        FinanceRuleOp.lessThan => 'lessThan',
      };

  static FinanceRuleOp fromId(String? id) {
    return switch (id) {
      'equals' => FinanceRuleOp.equals,
      'startsWith' => FinanceRuleOp.startsWith,
      'greaterThan' => FinanceRuleOp.greaterThan,
      'lessThan' => FinanceRuleOp.lessThan,
      _ => FinanceRuleOp.contains,
    };
  }

  /// True when [field] is compatible with this operator.
  bool acceptsField(FinanceRuleField field) {
    if (this == FinanceRuleOp.greaterThan ||
        this == FinanceRuleOp.lessThan) {
      return field == FinanceRuleField.amount;
    }
    return field != FinanceRuleField.amount;
  }
}

/// A single auto-categorisation rule.
///
/// Rules apply to transactions in **priority order** (lower priority value
/// wins). The first rule whose predicate matches sets the target category;
/// subsequent rules are skipped. A `null` `targetCategory` clears the
/// category, which is useful for "ignore" rules.
class FinanceRule {
  /// UUID.
  final String id;

  /// Display name shown in the rule list ("Coffee → Cafés").
  final String name;

  final FinanceRuleField field;
  final FinanceRuleOp op;

  /// Comparison value. Numbers are stored as decimal strings to avoid
  /// double-precision drift in storage; the engine parses on use.
  final String value;

  /// Category to assign on match. `null` = clear / ignore.
  final String? targetCategory;

  /// Priority — lower wins. Defaults to 100 so user-added rules can slot
  /// before or after by editing this number.
  final int priority;

  final bool enabled;

  /// ISO8601 timestamp the rule was created. Audit trail / sorting tiebreaker.
  final String createdAt;

  const FinanceRule({
    required this.id,
    required this.name,
    required this.field,
    required this.op,
    required this.value,
    required this.createdAt,
    this.targetCategory,
    this.priority = 100,
    this.enabled = true,
  });

  factory FinanceRule.fromMap(Map<dynamic, dynamic> raw) {
    return FinanceRule(
      id: raw['id'] as String,
      name: raw['name'] as String,
      field: FinanceRuleFieldCodec.fromId(raw['field'] as String?),
      op: FinanceRuleOpCodec.fromId(raw['op'] as String?),
      value: raw['value']?.toString() ?? '',
      targetCategory: raw['targetCategory'] as String?,
      priority: (raw['priority'] as num?)?.toInt() ?? 100,
      enabled: (raw['enabled'] as bool?) ?? true,
      createdAt: raw['createdAt'] as String,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'field': field.id,
        'op': op.id,
        'value': value,
        'targetCategory': targetCategory,
        'priority': priority,
        'enabled': enabled,
        'createdAt': createdAt,
      };

  FinanceRule copyWith({
    String? name,
    FinanceRuleField? field,
    FinanceRuleOp? op,
    String? value,
    String? targetCategory,
    bool clearTargetCategory = false,
    int? priority,
    bool? enabled,
  }) {
    return FinanceRule(
      id: id,
      name: name ?? this.name,
      field: field ?? this.field,
      op: op ?? this.op,
      value: value ?? this.value,
      targetCategory:
          clearTargetCategory ? null : (targetCategory ?? this.targetCategory),
      priority: priority ?? this.priority,
      enabled: enabled ?? this.enabled,
      createdAt: createdAt,
    );
  }
}

/// Slim transaction shape the engine evaluates. Plain map-style on purpose
/// so it can wrap any future Drift / Hive transaction model without a
/// hard-coded dependency in this domain layer.
class FinanceTransaction {
  final String merchant;
  final String description;
  final double amount;
  final String account;

  const FinanceTransaction({
    this.merchant = '',
    this.description = '',
    this.amount = 0,
    this.account = '',
  });
}
