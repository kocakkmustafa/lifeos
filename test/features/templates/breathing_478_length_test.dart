// L2-195: 4-7-8 breathing says about 75 seconds, in the list of ready plans
// and on its own page, in Turkish, English and Japanese.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/templates/screens/template_library_screen.dart';
import 'package:lifeos/features/templates/screens/template_preview_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../layout/layout_harness.dart';

Future<void> _open(WidgetTester tester, String lang, Widget screen) async {
  // Wide: the words are read here, not how the screen is laid out.
  phone(tester, const Size(1200, 6000));
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const said = {
    'tr': ('Uyku başlatıcı · yaklaşık 75 saniye', 'yaklaşık 75 saniye'),
    'en': ('Sleep starter · about 75 seconds', 'About 75 seconds'),
    'ja': ('眠りへのきっかけ · 約75秒', '約75秒'),
  };

  for (final MapEntry(key: lang, value: (subtitle, length)) in said.entries) {
    testWidgets('[$lang] in the list', (tester) async {
      await _open(tester, lang, const TemplateLibraryScreen());
      await tester.enterText(find.byType(TextField), '4-7-8');
      await tester.pumpAndSettle();
      expect(find.text(subtitle), findsOneWidget);
      expect(find.text(length), findsOneWidget);
    });

    testWidgets('[$lang] on its page', (tester) async {
      await _open(
        tester,
        lang,
        const TemplatePreviewScreen(templateId: '4_7_8_breathing'),
      );
      expect(find.text(subtitle), findsOneWidget);
      expect(find.text(length), findsOneWidget);
    });
  }
}
