import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

void main() {
  const expectedLabels = {
    'en': [
      'Add task / template',
      'Add transaction / template',
      'Add routine / log',
      'Add life',
    ],
    'tr': [
      'Görev / Şablon ekle',
      'İşlem / Şablon ekle',
      'Rutin / kayıt ekle',
      'Yaşam ekle',
    ],
  };

  for (final language in expectedLabels.keys) {
    for (final brightness in Brightness.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'hub add labels $language $brightness scale $scale have one icon',
          (tester) async {
            tester.view.physicalSize = const Size(320, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final semantics = tester.ensureSemantics();
            try {
              final taps = List.filled(4, 0);
              late List<String> labels;

              await tester.pumpWidget(
                MaterialApp(
                  theme: buildAppTheme(brightness: brightness),
                  locale: Locale(language),
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(textScaler: TextScaler.linear(scale)),
                    child: child!,
                  ),
                  home: Builder(
                    builder: (context) {
                      final l10n = AppLocalizations.of(context)!;
                      labels = [
                        l10n.educationAddTaskTemplateChip,
                        l10n.financeAddTransactionTemplateChip,
                        l10n.healthAddRoutineLog,
                        l10n.lifeAddLife,
                      ];
                      return Scaffold(
                        body: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < labels.length; i++)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: ChipAtom(
                                    key: ValueKey('hub-add-$i'),
                                    label: labels[i],
                                    accent: true,
                                    leading: Icons.add,
                                    onTap: () => taps[i]++,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
              await tester.pumpAndSettle();

              expect(labels, expectedLabels[language]);
              expect(find.byIcon(Icons.add), findsNWidgets(4));
              for (var i = 0; i < labels.length; i++) {
                final chip = find.byKey(ValueKey('hub-add-$i'));
                final text = find.descendant(
                  of: chip,
                  matching: find.text(expectedLabels[language]![i]),
                );
                await tester.ensureVisible(chip);
                await tester.pumpAndSettle();
                expect(text.hitTestable(), findsOneWidget);
                expect(
                  find.descendant(of: chip, matching: find.byIcon(Icons.add)),
                  findsOneWidget,
                );
                final widget = tester.widget<Text>(text);
                expect(widget.style!.fontSize, 13);
                expect(widget.textScaler, isNull);
                expect(widget.maxLines, isNull);
                final paragraph = tester.renderObject<RenderParagraph>(text);
                expect(paragraph.textScaler.scale(13), 13 * scale);
                expect(paragraph.didExceedMaxLines, isFalse);
                final chipRect = tester.getRect(chip);
                final textRect = tester.getRect(text);
                expect(chipRect.width, lessThanOrEqualTo(280));
                expect(
                  textRect.right,
                  lessThanOrEqualTo(chipRect.right - 14 + .1),
                );
                final node = tester.getSemantics(
                  find.bySemanticsLabel(labels[i]),
                );
                expect(node.label, expectedLabels[language]![i]);
                expect(
                  node.getSemanticsData().hasAction(SemanticsAction.tap),
                  isTrue,
                );
                await tester.tap(chip);
                await tester.pumpAndSettle();
                expect(taps[i], 1);
                expect(tester.takeException(), isNull);
              }
            } finally {
              semantics.dispose();
            }
          },
        );
      }
    }
  }
}
