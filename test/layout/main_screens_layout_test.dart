// L2-194: the main screens in all of the app's languages at 200 % text on a
// small phone (320 x 568), light and dark: no overflow, no text cut or
// clipped, no button off the screen. Screens show their state without records.
// Contrast of the theme's text colours is measured in test/shared/design.
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/data/database/app_database.dart';

import 'layout_harness.dart';

const _screens = [
  '/onboarding',
  '/auth',
  '/today',
  '/home',
  '/insights/cross-domain',
  '/brain/insights',
  '/weekly',
  '/chat',
  '/health',
  '/finance',
  '/education',
  '/life-dashboard',
  '/assets',
  '/settings',
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  for (final path in _screens) {
    for (final locale in AppLocale.supported) {
      for (final brightness in Brightness.values) {
        testWidgets(
          '$path ${locale.toLanguageTag()} ${brightness.name}',
          timeout: const Timeout(Duration(minutes: 2)),
          (t) async {
            expect(await checkRoute(t, db, path, locale, brightness), isEmpty);
          },
        );
      }
    }
  }
}
