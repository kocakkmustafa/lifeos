import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart' show finCategory;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart'
    show HealthKvRow;
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/rules` — Kategori kuralları (LIFE-UI-05, tuval Finans7).
///
/// Ekran kuralları gösterir; kural ekleme/düzenleme formu kalktı. Sohbet
/// bugün kural YAZMAZ (yalnız gider/gelir, sağlık, eğitim, hizalama ve Nehir
/// yakalama); bu yüzden bağlantı "Sohbette sor" der, ekleme vaat etmez.
/// Ekranda kalan tek yazma: kuralı aç/kapa anahtarı (ayar anahtarı).
class FinanceRulesScreen extends ConsumerWidget {
  const FinanceRulesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final rules = ref.watch(financeRulesProvider);
    final active = rules.where((r) => r.enabled).length;

    return LifeScreenScaffold(
      title: s.financeRulesScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(s.financeRulesIntro, style: LifeType.body(context)),
          const SizedBox(height: 16),
          if (rules.isEmpty)
            LifeCard(
              key: const Key('rules-empty'),
              child: Text(
                s.financeRulesEmpty,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            )
          else
            LifeCard(
              title: s.financeRulesActiveCount(active, rules.length),
              child: Column(
                children: [
                  for (var i = 0; i < rules.length; i++)
                    _RuleRow(
                      rule: rules[i],
                      divider: i < rules.length - 1,
                      onToggle: (v) async {
                        // L-087: sonuç kontrol edilir; başarısızlıkta anahtar
                        // yenilemeyle geri döner ve kullanıcıya söylenir.
                        final ok = await ref
                            .read(financeRulesProvider.notifier)
                            .toggleEnabled(rules[i].id, v);
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.commonNotSavedSnack)),
                          );
                        }
                      },
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          // Dürüst: sohbet kural yazamaz => "Sohbette sor".
          LifeChatLink(label: s.chatAsk),
        ],
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final FinanceRule rule;
  final bool divider;
  final ValueChanged<bool> onToggle;
  const _RuleRow({
    required this.rule,
    required this.divider,
    required this.onToggle,
  });

  String _op(LifeStrings s) => switch (rule.op) {
    FinanceRuleOp.contains => s.financeRulesOpContains,
    FinanceRuleOp.equals => s.financeRulesOpEquals,
    FinanceRuleOp.startsWith => s.financeRulesOpStartsWith,
    FinanceRuleOp.lessThan => '<',
    FinanceRuleOp.greaterThan => '>',
  };

  String _field(AppLocalizations l10n) => switch (rule.field) {
    FinanceRuleField.merchant => l10n.financeMerchantLabel,
    FinanceRuleField.description => l10n.financeRulesFieldDescription,
    FinanceRuleField.amount => l10n.financeRulesFieldAmount,
    FinanceRuleField.account => l10n.financeRulesFieldAccount,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final condition = '${_field(l10n)} ${_op(s)} "${rule.value}"';
    final target = switch (rule.targetCategory) {
      final c? => finCategory(context, c),
      null => s.financeRulesClearsCategory,
    };
    final state = rule.enabled ? s.financeRulesOn : s.financeRulesOff;
    return HealthKvRow(
      title: condition,
      subtitle: '→ $target · ${s.financeRulesPriority(rule.priority)}',
      divider: divider,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Durum yalnız renkle değil, yazıyla da söylenir.
          Text(state, style: LifeType.caption(context)),
          const SizedBox(width: 8),
          Semantics(
            label: condition,
            child: Switch(value: rule.enabled, onChanged: onToggle),
          ),
        ],
      ),
    );
  }
}
