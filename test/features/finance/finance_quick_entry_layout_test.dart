import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/finance/screens/finance_quick_entry_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

Finder get _outerScroll => find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

Future<void> _show(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: _outerScroll,
    maxScrolls: 40,
  );
  await tester.pump(const Duration(milliseconds: 40));
  expect(finder.hitTestable(), findsOneWidget);
}

void _textFits(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  final painter = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textAlign: paragraph.textAlign,
    textScaler: paragraph.textScaler,
    locale: paragraph.locale,
    textHeightBehavior: paragraph.textHeightBehavior,
  )..layout(maxWidth: paragraph.size.width);
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.size.height + 0.1,
    greaterThanOrEqualTo(painter.height),
    reason: 'Complete scaled text must fit its rendered height',
  );
  painter.dispose();
}

void _saveFullyVisible(
  WidgetTester tester,
  AppLocalizations l10n, {
  double width = 320,
  double height = 568,
  EdgeInsets safeInsets = EdgeInsets.zero,
}) {
  final text = find.text(l10n.financeQuickSaveButton);
  expect(text, findsOneWidget);
  final action = find.ancestor(of: text, matching: find.byType(InkWell)).first;
  final box = tester.getRect(action);
  final label = tester.getRect(text);
  expect(action.hitTestable(), findsOneWidget);
  expect(box.height, greaterThanOrEqualTo(52));
  expect(box.left, greaterThanOrEqualTo(safeInsets.left));
  expect(box.right, lessThanOrEqualTo(width - safeInsets.right));
  expect(box.top, greaterThanOrEqualTo(safeInsets.top));
  expect(box.bottom, lessThanOrEqualTo(height - safeInsets.bottom));
  expect(label.left, greaterThanOrEqualTo(box.left));
  expect(label.right, lessThanOrEqualTo(box.right));
  expect(label.top, greaterThanOrEqualTo(box.top));
  expect(label.bottom, lessThanOrEqualTo(box.bottom));
  _textFits(tester, text);
}

Future<AppLocalizations> _pump(
  WidgetTester tester, {
  required String locale,
  required double width,
  required double scale,
  FinanceEntryService? service,
  EdgeInsets safeInsets = EdgeInsets.zero,
}) async {
  tester.view.physicalSize = Size(width, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final router = GoRouter(
    initialLocation: '/finance/quick-entry',
    routes: [
      GoRoute(path: '/finance', builder: (_, _) => const Text('Finance hub')),
      GoRoute(
        path: '/finance/quick-entry',
        builder: (_, _) => const FinanceQuickEntryScreen(),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        currencySymbolProvider.overrideWith((_) async => '€'),
        financeTodayDateProvider.overrideWith((_) => DateTime(2026, 9, 8)),
        financeEntryServiceProvider.overrideWithValue(
          service ?? FinanceEntryService((_) async {}, (_) async {}),
        ),
      ],
      child: MaterialApp.router(
        theme: buildAppTheme(brightness: Brightness.dark),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            padding: safeInsets,
            viewPadding: safeInsets,
          ),
          child: child!,
        ),
      ),
    ),
  );
  // The cursor repeats forever, so never use pumpAndSettle here.
  await tester.pump(const Duration(milliseconds: 50));
  return AppLocalizations.of(
    tester.element(find.byType(FinanceQuickEntryScreen)),
  )!;
}

void main() {
  for (final locale in ['en', 'tr']) {
    for (final width in [320.0, 390.0, 402.0]) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('full categories and save fit $locale $width at $scale', (
          tester,
        ) async {
          final l10n = await _pump(
            tester,
            locale: locale,
            width: width,
            scale: scale,
            safeInsets: const EdgeInsets.only(top: 24, bottom: 34),
          );
          expect(
            tester.state<ScrollableState>(_outerScroll).position.pixels,
            0,
          );
          _saveFullyVisible(
            tester,
            l10n,
            width: width,
            safeInsets: const EdgeInsets.only(top: 24, bottom: 34),
          );
          expect(tester.takeException(), isNull);
          final date = find.text(
            DateFormat.yMMMMd(locale).format(DateTime(2026, 9, 8)),
          );
          await _show(tester, date);
          _textFits(tester, date);
          final dateRow = find
              .ancestor(of: date, matching: find.byType(Row))
              .first;
          expect(
            tester.getRect(date).right,
            closeTo(tester.getRect(dateRow).right, 0.01),
            reason: 'Date value must retain the field right alignment',
          );
          final labels = [
            l10n.financeCategoryGroceries,
            l10n.financeCategoryFood,
            l10n.financeCategoryTransport,
            l10n.financeCategoryBills,
            l10n.financeCategoryHealth,
            l10n.financeCategoryEntertainment,
            l10n.financeCategoryEducation,
            l10n.financeCategoryOther,
          ];
          for (final label in labels) {
            final text = find.text(label);
            await _show(tester, text);
            final widget = tester.widget<Text>(text);
            expect(widget.maxLines, isNull);
            expect(widget.overflow, isNot(TextOverflow.ellipsis));
            _textFits(tester, text);
            final tile = find
                .ancestor(of: text, matching: find.byType(GestureDetector))
                .first;
            final tileRect = tester.getRect(tile);
            final textRect = tester.getRect(text);
            expect(tileRect.width, greaterThanOrEqualTo(48));
            expect(tileRect.height, greaterThanOrEqualTo(48));
            expect(textRect.left, greaterThanOrEqualTo(tileRect.left));
            expect(textRect.right, lessThanOrEqualTo(tileRect.right));
            expect(textRect.top, greaterThanOrEqualTo(tileRect.top));
            expect(textRect.bottom, lessThanOrEqualTo(tileRect.bottom));
            await tester.tap(text);
            await tester.pump();
            expect(tester.takeException(), isNull);
          }
          final save = find.text(l10n.financeQuickSaveButton);
          _saveFullyVisible(
            tester,
            l10n,
            width: width,
            safeInsets: const EdgeInsets.only(top: 24, bottom: 34),
          );
          _textFits(tester, save);
          await tester.tap(save);
          await tester.pump();
          expect(
            find.text(l10n.financeEntryInvalidAmountSnack),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  for (final locale in ['en', 'tr']) {
    testWidgets(
      'small large-text entry preserves cents/category/busy $locale',
      (tester) async {
        final gate = Completer<void>();
        final hive = <DailyFinanceEntry>[];
        final drift = <FinanceTransaction>[];
        final l10n = await _pump(
          tester,
          locale: locale,
          width: 320,
          scale: 2,
          service: FinanceEntryService((entry) async {
            hive.add(entry);
            await gate.future;
          }, (entry) async => drift.add(entry)),
        );
        final entertainment = find.text(l10n.financeCategoryEntertainment);
        await _show(tester, entertainment);
        await tester.tap(entertainment);
        final separator = locale == 'en' ? '.' : ',';
        for (final key in ['4', '5', separator, '6', '7']) {
          final finder = find.text(key);
          await _show(tester, finder);
          _textFits(tester, finder);
          await tester.tap(finder);
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
        tester.state<ScrollableState>(_outerScroll).position.jumpTo(0);
        await tester.pump();
        expect(find.text('€'), findsOneWidget);
        expect(find.text('45'), findsOneWidget);
        expect(find.text('${separator}67'), findsOneWidget);
        final amountScroll = find.ancestor(
          of: find.text('45'),
          matching: find.byType(SingleChildScrollView),
        );
        final amountPosition = tester
            .state<ScrollableState>(
              find.descendant(
                of: amountScroll,
                matching: find.byType(Scrollable),
              ),
            )
            .position;
        expect(amountPosition.maxScrollExtent, greaterThan(0));
        await tester.drag(amountScroll, const Offset(-700, 0));
        await tester.pump();
        expect(find.text('${separator}67').hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);

        final save = find.text(l10n.financeQuickSaveButton);
        _saveFullyVisible(tester, l10n);
        await tester.tap(save);
        await tester.pump();
        _textFits(tester, save);
        _saveFullyVisible(tester, l10n);
        expect(tester.takeException(), isNull);
        await tester.tap(save);
        expect(hive, hasLength(1));
        expect(drift, isEmpty);
        gate.complete();
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(drift, hasLength(1));
        expect(hive.single.amount, 45.67);
        expect(drift.single.amount, 45.67);
        expect(drift.single.category, l10n.financeCategoryEntertainment);
        expect(drift.single.type, 'expense');
        expect(drift.single.date, '2026-09-08');
        expect(find.text('Finance hub'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final locale in ['en', 'tr']) {
    testWidgets('closing quick entry does not save $locale', (tester) async {
      var writes = 0;
      await _pump(
        tester,
        locale: locale,
        width: 320,
        scale: 2,
        service: FinanceEntryService(
          (_) async {
            writes++;
          },
          (_) async {
            writes++;
          },
        ),
      );
      await tester.tap(find.byIcon(Icons.close));
      for (var frame = 0; frame < 8; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Finance hub'), findsOneWidget);
      expect(writes, 0);
      expect(tester.takeException(), isNull);
    });
  }
}
