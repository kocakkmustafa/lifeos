import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/widgets/today_domain_panel.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  for (final (domain, label) in [
    (LifeDomain.health, 'Health'),
    (LifeDomain.finance, 'Finance'),
    (LifeDomain.vehicle, 'Assets'),
    (LifeDomain.education, 'Education'),
    (LifeDomain.life, 'Life'),
  ]) {
    testWidgets('English add record semantics preserve full $label name', (
      tester,
    ) async {
      // testWidgets enables and disposes semantics automatically.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            selectedTodayDomainProvider.overrideWith((ref) => domain),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: TodayDomainHeader(onJournalFocus: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(label), findsOneWidget);
      expect(find.byTooltip('Add a record in $label'), findsOneWidget);
      // Flutter exposes Tooltip through Semantics.tooltip, not its label.
      expect(
        tester.getSemantics(find.byType(IconButton)).tooltip,
        'Add a record in $label',
      );
      expect(find.byTooltip('Add a $label record'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
