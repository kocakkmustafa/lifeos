import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/features/finance/screens/finance_rules_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _RulesFixture extends FinanceRulesService {
  _RulesFixture(this.field);
  final FinanceRuleField field;

  @override
  List<FinanceRule> all({bool includeDisabled = true}) => [
    FinanceRule(
      id: 'locale-fixture',
      name: 'User rule',
      field: field,
      op: field == FinanceRuleField.amount
          ? FinanceRuleOp.greaterThan
          : FinanceRuleOp.contains,
      value: field == FinanceRuleField.amount ? '20' : 'User value',
      targetCategory: 'User category',
      createdAt: '2026-09-08T00:00:00Z',
    ),
  ];
}

void main() {
  for (final locale in ['en', 'tr']) {
    final labels = locale == 'en'
        ? ['Merchant', 'description', 'amount', 'account']
        : ['İşletme', 'açıklama', 'tutar', 'hesap'];
    for (final field in FinanceRuleField.values) {
      testWidgets('$locale renders ${field.name} in the active locale', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(800, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              financeRulesServiceProvider.overrideWithValue(
                _RulesFixture(field),
              ),
            ],
            child: MaterialApp(
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const FinanceRulesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final op = field == FinanceRuleField.amount
            ? '>'
            : (locale == 'en' ? 'contains' : 'içeriyorsa');
        final value = field == FinanceRuleField.amount ? '20' : 'User value';
        expect(
          find.text('${labels[field.index]} $op "$value"'),
          findsOneWidget,
        );
        // LIFE-UI-05: hedef kategori satır altında "→ kategori · öncelik N".
        expect(find.textContaining('User category'), findsOneWidget);
        expect(find.textContaining('→'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
