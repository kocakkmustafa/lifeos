import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/features/today/widgets/today_domain_panel.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  testWidgets('capture draft survives recycling and domain switch', (
    tester,
  ) async {
    final container = ProviderContainer();
    final scroll = ScrollController();
    addTearDown(container.dispose);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                final selected = ref.watch(selectedTodayDomainProvider);
                return ListView(
                  controller: scroll,
                  children: [
                    TodayDomainHeader(onJournalFocus: () {}),
                    Column(
                      children: [
                        if (selected == LifeDomain.health)
                          const SizedBox(height: 40),
                      ],
                    ),
                    const CaptureBar(key: ValueKey('today-capture')),
                    const SizedBox(height: 1800),
                    const Text('End'),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kahve 45, su 500');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    scroll.jumpTo(scroll.position.maxScrollExtent);
    await tester.pumpAndSettle();
    container.read(selectedTodayDomainProvider.notifier).state =
        LifeDomain.finance;
    await tester.pumpAndSettle();
    scroll.jumpTo(0);
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'kahve 45, su 500',
    );
    expect(tester.takeException(), isNull);
  });
}
