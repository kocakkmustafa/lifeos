import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/rules` — Claude Design V2.
///
/// 1:1 port of `Finance Rules.html`: hero "Otomatik kategori kuralları.",
/// 3-stat strip (aktif · atama · doğruluk), rule rows with mono priority,
/// mono condition, italic serif category, compact toggle switch. No card,
/// only hairlines. "+ Yeni kural" top-right ghost link.
class FinanceRulesScreen extends ConsumerWidget {
  const FinanceRulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final rules = ref.watch(financeRulesProvider);
    final active = rules.where((r) => r.enabled).length;

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.chevron_left,
                      size: 18,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                    label: Text(
                      l10n.financeRulesBackLabel,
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
                  GestureDetector(
                    onTap: () => _openEditor(context, ref),
                    child: Text(
                      l10n.financeRulesNewRuleLink,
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                children: [
                  Text(
                    l10n.financeRulesHeroTitle,
                    style: LifeType.h1(
                      context,
                    ).copyWith(fontSize: 24, height: 1.15),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.financeRulesActiveCountLabel(active),
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.financeRulesHeroSubtitle,
                    style: LifeType.aiVoice(context),
                  ),
                  const SizedBox(height: 22),

                  // 3 stats
                  Row(
                    children: [
                      Expanded(
                        child: _StatTile(
                          v: '$active',
                          l: l10n.financeRulesStatActive,
                        ),
                      ),
                      Expanded(
                        child: _StatTile(
                          v: '${rules.length}',
                          l: l10n.financeRulesStatTotal,
                        ),
                      ),
                      Expanded(
                        child: _StatTile(
                          v: '%94',
                          l: l10n.financeRulesStatAccuracy,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  if (rules.isEmpty)
                    _EmptyState(onAdd: () => _openEditor(context, ref))
                  else
                    for (var i = 0; i < rules.length; i++)
                      _RuleRow(
                        index: i,
                        rule: rules[i],
                        // v2 L-087: sonuç kontrol edilir; başarısızlıkta
                        // refresh anahtarı görsel olarak geri döndürür.
                        onToggle: (v) async {
                          final ok = await ref
                              .read(financeRulesProvider.notifier)
                              .toggleEnabled(rules[i].id, v);
                          if (!ok && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.commonNotSavedSnack)),
                            );
                          }
                        },
                        onDelete: () async {
                          final id = rules[i].id;
                          final name = rules[i].name;
                          // v2 L-087: "silindi" yalnız GERÇEKTEN
                          // silindiyse söylenir.
                          final ok = await ref
                              .read(financeRulesProvider.notifier)
                              .delete(id);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? l10n.financeRulesDeletedSnack(name)
                                    : l10n.commonNotSavedSnack,
                              ),
                              duration: const Duration(seconds: 4),
                            ),
                          );
                        },
                      ),

                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: LifePalette.of(context).line),
                      ),
                    ),
                    child: Text(
                      l10n.financeRulesFooterNote,
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const _RuleEditorSheet(),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String v;
  final String l;
  const _StatTile({required this.v, required this.l});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(v, style: LifeType.numLarge(context).copyWith(fontSize: 22)),
        const SizedBox(height: 2),
        Text(l, style: LifeType.caption(context).copyWith(fontSize: 11)),
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  final int index;
  final FinanceRule rule;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  const _RuleRow({
    required this.index,
    required this.rule,
    required this.onToggle,
    required this.onDelete,
  });

  String get _opLabel {
    switch (rule.op) {
      case FinanceRuleOp.contains:
        return 'contains';
      case FinanceRuleOp.equals:
        return 'equals';
      case FinanceRuleOp.startsWith:
        return 'starts with';
      case FinanceRuleOp.lessThan:
        return '<';
      case FinanceRuleOp.greaterThan:
        return '>';
    }
  }

  String _fieldLabel(AppLocalizations l10n) {
    switch (rule.field) {
      case FinanceRuleField.merchant:
        return l10n.financeMerchantLabel;
      case FinanceRuleField.description:
        return l10n.financeRulesFieldDescription;
      case FinanceRuleField.amount:
        return l10n.financeRulesFieldAmount;
      case FinanceRuleField.account:
        return l10n.financeRulesFieldAccount;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dismissible(
      key: ValueKey(rule.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: LifePalette.of(context).danger,
        child: Text(
          l10n.financeRulesDismissDelete,
          style: LifeType.body(context).copyWith(
            color: LifePalette.of(context).bgPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: Opacity(
        opacity: rule.enabled ? 1.0 : 0.55,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: LifePalette.of(context).line),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    (index + 1).toString().padLeft(2, '0'),
                    style: LifeType.numCaption(context).copyWith(
                      fontSize: 12,
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${_fieldLabel(l10n)} $_opLabel "${rule.value}"',
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 13,
                            color: LifePalette.of(context).inkSecondary,
                          ),
                        ),
                        Text(
                          '  →  ',
                          style: LifeType.body(context).copyWith(
                            color: LifePalette.of(context).inkTertiary,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          rule.targetCategory ?? '(clear)',
                          style: LifeType.aiVoice(context).copyWith(
                            fontSize: 14,
                            color: LifePalette.of(context).inkPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.financeRulesPriorityLabel(rule.priority),
                      style: LifeType.caption(context).copyWith(fontSize: 11),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _CompactSwitch(on: rule.enabled, onChanged: onToggle),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactSwitch extends StatelessWidget {
  final bool on;
  final ValueChanged<bool> onChanged;
  const _CompactSwitch({required this.on, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!on),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 36,
        height: 20,
        decoration: BoxDecoration(
          color: on
              ? LifePalette.of(context).inkPrimary
              : LifePalette.of(context).bgInset,
          borderRadius: BorderRadius.circular(999),
        ),
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        padding: const EdgeInsets.all(2),
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgPrimary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: LifePalette.of(context).line, width: 2),
              ),
            ),
            child: Text(
              l10n.financeRulesEmptyState,
              style: LifeType.aiVoice(context).copyWith(fontSize: 15),
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton(
            onPressed: onAdd,
            style: OutlinedButton.styleFrom(
              foregroundColor: LifePalette.of(context).accent,
              side: BorderSide(color: LifePalette.of(context).accent),
              shape: const StadiumBorder(),
              minimumSize: const Size.fromHeight(44),
            ),
            child: Text(l10n.financeRulesCreateFirstButton),
          ),
        ],
      ),
    );
  }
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
  FinanceRuleField _field = FinanceRuleField.merchant;
  final FinanceRuleOp _op = FinanceRuleOp.contains;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _valueController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_valueController.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      final name = _nameController.text.trim().isEmpty
          ? '${_field.name} → ${_categoryController.text.trim()}'
          : _nameController.text.trim();
      await ref
          .read(financeRulesProvider.notifier)
          .add(
            name: name,
            field: _field,
            op: _op,
            value: _valueController.text.trim(),
            targetCategory: _categoryController.text.trim().isEmpty
                ? null
                : _categoryController.text.trim(),
          );
      if (!mounted) return;
      Navigator.of(context).maybePop();
    } catch (_) {
      // Add can throw (ArgumentError / persist failure) — surface it and keep
      // the editor open so the user can correct and retry instead of crashing.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.categoriesActionFailed),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        18,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.financeRulesEditorTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.financeRulesEditorSubtitle,
            style: LifeType.aiVoice(context),
          ),
          const SizedBox(height: 22),
          Text(
            l10n.financeRulesEditorIfLabel,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final f in FinanceRuleField.values)
                _Pill(
                  label: switch (f) {
                    FinanceRuleField.merchant => AppLocalizations.of(
                      context,
                    )!.financeMerchantLabel,
                    FinanceRuleField.description =>
                      l10n.financeRulesFieldDescription,
                    FinanceRuleField.amount => l10n.financeRulesFieldAmount,
                    FinanceRuleField.account => l10n.financeRulesFieldAccount,
                  },
                  on: _field == f,
                  onTap: () => setState(() => _field = f),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.financeRulesContainsLabel,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _valueController,
            style: LifeType.body(context).copyWith(fontSize: 15),
            decoration: InputDecoration(
              hintText: l10n.financeRulesValueHint,
              hintStyle: TextStyle(color: LifePalette.of(context).inkTertiary),
              filled: true,
              fillColor: LifePalette.of(context).bgInset,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.financeRulesAssignCategoryLabel,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _categoryController,
            style: LifeType.body(
              context,
            ).copyWith(fontSize: 15, fontStyle: FontStyle.italic),
            decoration: InputDecoration(
              hintText: l10n.financeRulesCategoryHint,
              hintStyle: TextStyle(color: LifePalette.of(context).inkTertiary),
              filled: true,
              fillColor: LifePalette.of(context).bgInset,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: LifePalette.of(context).accentSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              l10n.financeRulesApplyNote,
              style: LifeType.aiVoice(context).copyWith(
                fontSize: 13,
                color: LifePalette.of(context).inkPrimary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).maybePop(),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: LifePalette.of(context).inkSecondary,
                    side: BorderSide(color: LifePalette.of(context).line),
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(l10n.financeRulesCancelButton),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: LifePalette.of(context).accent,
                    foregroundColor: LifePalette.of(context).bgPrimary,
                    shape: const StadiumBorder(),
                    minimumSize: const Size.fromHeight(44),
                  ),
                  child: Text(_saving ? '…' : l10n.financeRulesSaveButton),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;
  const _Pill({required this.label, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: on
              ? LifePalette.of(context).inkPrimary
              : LifePalette.of(context).bgElevated,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: LifeType.numCaption(context).copyWith(
            fontSize: 12,
            color: on
                ? LifePalette.of(context).bgPrimary
                : LifePalette.of(context).inkSecondary,
          ),
        ),
      ),
    );
  }
}
