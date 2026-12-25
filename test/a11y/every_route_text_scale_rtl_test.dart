// L2-194 point 4: EVERY route of the real router (read from the router, so a
// new route is in the run without anyone listing it) at 200 % text on a small
// screen (320 x 568), in Turkish and in Arabic (right to left): no exception
// at all, so no overflow and no cut button. The two screens that need a real
// Hive are in every_route_hive_text_scale_rtl_test.dart.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/data/database/app_database.dart';

import 'route_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });
  tearDown(() async => db.close());

  final paths = allRoutePaths();

  test('the route list is read from the router and is not small', () {
    expect(paths.length, greaterThan(100));
    expect(paths, containsAll(['/weekly', '/chat', '/nehir', '/settings']));
    expect(paths, containsAll(needsHive));
  });

  for (final locale in const ['tr', 'ar']) {
    for (final path in paths) {
      if (needsHive.contains(path)) continue;
      testWidgets(
        '$locale $path at 200 % on 320 x 568',
        timeout: const Timeout(Duration(minutes: 2)),
        (t) async {
          expect(
            await openRouteAt200(t, db, path, locale),
            isEmpty,
            reason: '$locale $path',
          );
        },
      );
    }
  }
}
