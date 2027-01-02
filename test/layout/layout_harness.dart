// L2-194: shared by the layout checks in this folder. A screen is opened at
// 200 % text on a small phone, in one of the app's languages, light or dark,
// and then read for what a person could not see or reach.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const largeText = TextScaler.linear(2.0);

/// The app as the layout checks open it: large text over [home] or [router].
Widget layoutApp({
  required Locale locale,
  required Brightness brightness,
  Widget? home,
  RouterConfig<Object>? router,
  TextScaler textScaler = largeText,
}) {
  Widget large(BuildContext context, Widget? child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: textScaler),
    child: child!,
  );
  final theme = buildAppTheme(brightness: brightness);
  const delegates = AppLocalizations.localizationsDelegates;
  const locales = AppLocalizations.supportedLocales;
  return router != null
      ? MaterialApp.router(
          routerConfig: router,
          theme: theme,
          locale: locale,
          localizationsDelegates: delegates,
          supportedLocales: locales,
          builder: large,
        )
      : MaterialApp(
          theme: theme,
          locale: locale,
          localizationsDelegates: delegates,
          supportedLocales: locales,
          builder: large,
          home: home,
        );
}

/// A small phone of [size] for this test.
void phone(WidgetTester t, Size size) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// Every exception thrown since the last call, one line each.
List<String> thrown(WidgetTester t) {
  final out = <String>[];
  Object? e;
  while ((e = t.takeException()) != null) {
    final text = e is FlutterError
        ? e.diagnostics.map((d) => d.toDescription()).join(' ')
        : e.toString();
    out.add(text.replaceAll('\n', ' '));
  }
  return out;
}

/// Opens [path] of the app's router and returns what is wrong with it.
Future<List<String>> checkRoute(
  WidgetTester t,
  AppDatabase db,
  String path,
  Locale locale,
  Brightness brightness,
) async {
  phone(t, const Size(320, 568));
  final router = buildAppRouter(
    nehirEnabled: true,
    cashflowForecastEnabled: true,
    mcpEnabled: true,
    unlinkedScreens: true,
  );
  addTearDown(router.dispose);
  router.go(path);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
      ],
      child: layoutApp(locale: locale, brightness: brightness, router: router),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  return [...thrown(t), ...cutText(t), ...offScreenButtons(t)];
}

/// Texts that are on the screen but not whole: ended early with "…" or clipped
/// by a box that is too small. Also a text with nothing in it.
List<String> cutText(WidgetTester t) {
  final out = <String>[];
  // A hint in an empty field is a placeholder, one line by design.
  final hints = find
      .byType(TextField)
      .evaluate()
      .map((e) => (e.widget as TextField).decoration?.hintText)
      .toSet();
  for (final element in find.byType(Text).evaluate()) {
    final widget = element.widget as Text;
    final data = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    final paragraph = _paragraphOf(element);
    if (paragraph == null || !paragraph.hasSize) continue;
    if (data.trim().isEmpty || hints.contains(data)) continue;
    if (paragraph.didExceedMaxLines) {
      out.add('cut with ellipsis or line limit: "$data"');
      continue;
    }
    final size = paragraph.size;
    final tooTall =
        paragraph.getMinIntrinsicHeight(size.width) > size.height + 1;
    final tooWide =
        !paragraph.softWrap &&
        paragraph.getMaxIntrinsicWidth(double.infinity) > size.width + 1;
    if (tooTall || tooWide) out.add('clipped: "$data"');
  }
  return out;
}

RenderParagraph? _paragraphOf(Element element) {
  RenderParagraph? found;
  void visit(Element e) {
    if (found != null) return;
    final r = e.renderObject;
    if (r is RenderParagraph) {
      found = r;
      return;
    }
    e.visitChildren(visit);
  }

  visit(element);
  return found;
}

/// Buttons that stick out of the screen at a side. A button inside a row that
/// scrolls sideways can be brought into view and is left alone.
List<String> offScreenButtons(WidgetTester t) {
  final out = <String>[];
  final width = t.view.physicalSize.width / t.view.devicePixelRatio;
  final buttons = find.byWidgetPredicate(
    (w) => w is ButtonStyleButton || w is IconButton,
  );
  for (final element in buttons.evaluate()) {
    final sideways = element
        .findAncestorStateOfType<ScrollableState>()
        ?.axisDirection;
    if (sideways == AxisDirection.left || sideways == AxisDirection.right) {
      continue;
    }
    final box = element.renderObject! as RenderBox;
    final left = box.localToGlobal(Offset.zero).dx;
    if (left < -1 || left + box.size.width > width + 1) {
      out.add('button off the side: ${element.widget.runtimeType} at $left');
    }
  }
  return out;
}
