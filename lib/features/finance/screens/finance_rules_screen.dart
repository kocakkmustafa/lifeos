import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Settings sub-screen that lets the user define merchant → category
/// auto-tagging rules. Backed by [FinanceRulesService].
class FinanceRulesScreen extends ConsumerWidget {
  const FinanceRulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(financeRulesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Finance Rules')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New rule'),
      ),
      body: rules.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: rules.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, i) => _RuleTile(rule: rules[i]),
            ),
    );
  }

  Future<void> _openEditor(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _RuleEditorSheet(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'No rules yet. Tap “New rule” to auto-categorise '
          'future transactions (e.g. "merchant contains Starbucks → cafés").',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _RuleTile extends ConsumerWidget {
  const _RuleTile({required this.rule});
  final FinanceRule rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final subtitle =
        '${_fieldLabel(rule.field)} ${_opLabel(rule.op)} "${rule.value}"'
        ' → ${rule.targetCategory ?? "(clear)"}';
    return Dismissible(
      key: ValueKey(rule.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: theme.colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.onErrorContainer,
        ),
      ),
      onDismissed: (_) {
        ref.read(financeRulesProvider.notifier).delete(rule.id);
      },
      child: SwitchListTile.adaptive(
        value: rule.enabled,
        onChanged: (v) =>
            ref.read(financeRulesProvider.notifier).toggleEnabled(rule.id, v),
        title: Text(rule.name),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        secondary: Container(
          alignment: Alignment.center,
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text('${rule.priority}'),
        ),
      ),
    );
  }

  static String _fieldLabel(FinanceRuleField f) => switch (f) {
        FinanceRuleField.merchant => 'Merchant',
        FinanceRuleField.description => 'Description',
        FinanceRuleField.amount => 'Amount',
        FinanceRuleField.account => 'Account',
      };

  static String _opLabel(FinanceRuleOp o) => switch (o) {
        FinanceRuleOp.contains => 'contains',
        FinanceRuleOp.equals => 'equals',
        FinanceRuleOp.startsWith => 'starts with',
        FinanceRuleOp.greaterThan => '>',
        FinanceRuleOp.lessThan => '<',
      };
}

class _RuleEditorSheet extends ConsumerStatefulWidget {
  const _RuleEditorSheet();
  @override
  ConsumerState<_RuleEditorSheet> createState() => _RuleEditorSheetState();
}

class _RuleEditorSheetState extends ConsumerState<_RuleEditorSheet> {
  final _nameController = TextEditingController();
  final _valueController = TextEditingController();
  final _categoryController = TextEditingController();
  final _priorityController = TextEditingController(text: '100');

  FinanceRuleField _field = FinanceRuleField.merchant;
  FinanceRuleOp _op = FinanceRuleOp.contains;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    _categoryController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, viewInsets + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'New finance rule',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Rule name',
                hintText: 'e.g. "Coffee → Cafés"',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<FinanceRuleField>(
                    initialValue: _field,
                    decoration: const InputDecoration(labelText: 'Field'),
                    items: const [
                      DropdownMenuItem(
                          value: FinanceRuleField.merchant,
                          child: Text('Merchant')),
                      DropdownMenuItem(
                          value: FinanceRuleField.description,
                          child: Text('Description')),
                      DropdownMenuItem(
                          value: FinanceRuleField.account,
                          child: Text('Account')),
                      DropdownMenuItem(
                          value: FinanceRuleField.amount,
                          child: Text('Amount')),
                    ],
                    onChanged: (v) => setState(() {
                      _field = v ?? FinanceRuleField.merchant;
                      if (!_op.acceptsField(_field)) {
                        _op = _field == FinanceRuleField.amount
                            ? FinanceRuleOp.greaterThan
                            : FinanceRuleOp.contains;
                      }
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<FinanceRuleOp>(
                    initialValue: _op,
                    decoration: const InputDecoration(labelText: 'Op'),
                    items: FinanceRuleOp.values
                        .where((o) => o.acceptsField(_field))
                        .map((op) => DropdownMenuItem(
                              value: op,
                              child: Text(op.id),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => _op = v ?? _op),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _valueController,
              keyboardType: _field == FinanceRuleField.amount
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              decoration: const InputDecoration(
                labelText: 'Value',
                hintText: 'e.g. "starbucks" or "500"',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _categoryController,
              decoration: const InputDecoration(
                labelText: 'Target category',
                hintText: 'e.g. cafes',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priorityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Priority (lower wins)',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text(l10n.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    final value = _valueController.text.trim();
    final category = _categoryController.text.trim();
    final priority = int.tryParse(_priorityController.text.trim()) ?? 100;
    setState(() => _error = null);

    if (name.isEmpty) {
      setState(() => _error = 'Name is required.');
      return;
    }
    if (value.isEmpty) {
      setState(() => _error = 'Value is required.');
      return;
    }
    try {
      await ref.read(financeRulesProvider.notifier).add(
            name: name,
            field: _field,
            op: _op,
            value: value,
            targetCategory: category.isEmpty ? null : category,
            priority: priority,
          );
      if (mounted) Navigator.of(context).maybePop();
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }
}
