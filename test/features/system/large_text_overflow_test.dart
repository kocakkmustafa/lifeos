import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/features/system/recovery/recovery_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

Widget _host(double scale, String locale, Widget home) => MaterialApp(
  locale: Locale(locale),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  theme: buildAppTheme(brightness: Brightness.light),
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: child!,
  ),
  home: home,
);

void main() {
  for (final locale in ['tr', 'en']) {
    for (final scale in [2.0, 2.5, 3.0]) {
      testWidgets('RecoveryScreen $locale x$scale: kaydırılır, başlık '
          'kelime ortasında bölünmez, "Tekrar dene" erişilir', (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        var retries = 0;
        await tester.pumpWidget(
          _host(
            scale,
            locale,
            RecoveryScreen(
              status: DbBootStatus.failedStorageInit,
              error: StateError('x'),
              onRetry: () => retries++,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final l10n = AppLocalizations.of(
          tester.element(find.byType(RecoveryScreen)),
        )!;
        // Başlık: her kelime tek parça (satır sayısı = kelime sayısı en çok).
        final titleFinder = find.text(l10n.sysRecoveryDbFailed);
        expect(titleFinder, findsOneWidget);
        final title = tester.renderObject<RenderParagraph>(titleFinder);
        final words = l10n.sysRecoveryDbFailed.split(RegExp(r'\s+'));
        for (final word in words) {
          final start = l10n.sysRecoveryDbFailed.indexOf(word);
          final boxes = title.getBoxesForSelection(
            TextSelection(baseOffset: start, extentOffset: start + word.length),
          );
          final lineTops = boxes.map((b) => b.top.round()).toSet();
          expect(
            lineTops.length,
            1,
            reason: '"$word" birden çok satıra bölündü',
          );
        }

        expect(find.byType(Scrollable), findsWidgets);
        final retry = find.text(l10n.sysRecoveryRetry);
        await tester.scrollUntilVisible(retry, 200);
        await tester.tap(retry);
        expect(retries, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final scale in [2.0, 2.5, 3.0]) {
    testWidgets('LifeBottomTabBar x$scale: etiketler tek satır, hedef >=48dp', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _host(
          scale,
          'en',
          Scaffold(
            bottomNavigationBar: LifeBottomTabBar(
              selectedId: 'today',
              onChanged: (_) {},
              items: const [
                BottomTabItem('today', 'Today'),
                BottomTabItem('home', 'Areas'),
                BottomTabItem('insights', 'Insights'),
                BottomTabItem('me', 'Me'),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      for (final label in ['Today', 'Areas', 'Insights', 'Me']) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(label),
        );
        final lines = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: label.length),
            )
            .map((b) => b.top.round())
            .toSet();
        expect(lines.length, 1, reason: '"$label" tek satır olmalı');
        final target = tester.getSize(
          find
              .ancestor(of: find.text(label), matching: find.byType(InkWell))
              .first,
        );
        expect(target.height, greaterThanOrEqualTo(48));
        expect(target.width, greaterThanOrEqualTo(48));
      }
    });
  }
}
