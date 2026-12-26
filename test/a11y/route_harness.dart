// Shared by the two route tests. L2-194 point 4: EVERY route of the real router, at 200 % text on a small
// screen (320 x 568), in Turkish and in Arabic (right to left): no overflow,
// no cut button. The route list is read from the router itself, so a new route
// is in the run without anyone listing it.
//
// A screen that cannot be built here without its own fakes (database rows,
// platform channels) is NOT counted as proven: it must be named in
// [_ownHarness] with the test file that proves it, and a guard test checks the
// file exists and mentions the screen's route.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

/// Sample values for path parameters.
const _sample = <String, String>{'domain': 'health'};

/// Every full path of the router, with a sample for each `:param`.
List<String> routePaths(GoRouter r) {
  final out = <String>[];
  void walk(List<RouteBase> rs, String prefix) {
    for (final route in rs) {
      if (route is GoRoute) {
        final full = route.path.startsWith('/')
            ? route.path
            : '${prefix.endsWith('/') ? prefix : '$prefix/'}${route.path}';
        final isScreen = route.builder != null || route.pageBuilder != null;
        if (isScreen) {
          out.add(
            full.replaceAllMapped(
              RegExp(r':(\w+)'),
              (m) => _sample[m.group(1)] ?? 'x',
            ),
          );
        }
        walk(route.routes, full);
      } else {
        walk(route.routes, prefix);
      }
    }
  }

  walk(r.configuration.routes, '');
  return out;
}

GoRouter _router() => buildAppRouter(
  nehirEnabled: true,
  cashflowForecastEnabled: true,
  mcpEnabled: true,
  unlinkedScreens: true,
);

/// Screens that read the encrypted boxes. They run in their own test file with
/// a real temporary Hive (a run after many other screens hung, so they stand
/// apart).
const needsHive = {'/life/lifestyle', '/life/lifestyle-journal'};

List<String> allRoutePaths() {
  final probe = _router();
  final paths = routePaths(probe)..sort();
  probe.dispose();
  return paths;
}

/// Opens [path] of the real router at 200 % text, 320 x 568, in [locale];
/// returns every exception the screen threw (overflow, missing provider, box
/// not open). Empty means the screen is proven here.
Future<List<String>> openRouteAt200(
  WidgetTester t,
  AppDatabase db,
  String path,
  String locale,
) async {
  t.view.physicalSize = const Size(320, 568);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = _router();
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
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  final errors = <String>[];
  Object? e;
  while ((e = t.takeException()) != null) {
    final text = e is FlutterError
        ? e.diagnostics.map((d) => d.toDescription()).join(' ')
        : e.toString();
    errors.add(text.replaceAll('\n', ' '));
  }
  return errors;
}
