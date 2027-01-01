// LIFE-UX-04 (a)+(b-açılış): bayrak kapalı = mevcut davranış; açık = /nehir.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/storage/hive_service.dart';

Future<RouteMatchList> _coz(WidgetTester t, GoRouter r, String yol) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  return r.routeInformationParser.parseRouteInformationWithDependencies(
    RouteInformation(uri: Uri.parse(yol)),
    ctx,
  );
}

List<String> _ustYollar(GoRouter r) => [
  for (final x in r.configuration.routes)
    if (x is GoRoute) x.path else '<${x.runtimeType}>',
];

void main() {
  test('bayrak varsayılanı KAPALI', () {
    expect(kNehirPrototype, isFalse);
  });

  test('Hive başlamamış: yönlendirme kapısı geçilir (test ön koşulu)', () {
    expect(HiveService.isInitialized, isFalse);
  });

  group('bayrak KAPALI', () {
    testWidgets('/nehir erişilemez: eşleşme hata, rota tablosunda yok', (
      t,
    ) async {
      final r = buildAppRouter(nehirEnabled: false);
      addTearDown(r.dispose);
      final m = await _coz(t, r, '/nehir');
      expect(m.isError, isTrue);
      expect(_ustYollar(r), isNot(contains('/nehir')));
    });

    testWidgets('açılış /home; "/" hâlâ /home\'a gider', (t) async {
      final r = buildAppRouter(nehirEnabled: false);
      addTearDown(r.dispose);
      expect(r.routeInformationProvider.value.uri.path, '/home');
      final m = await _coz(t, r, '/');
      expect(m.uri.path, '/home');
      expect(m.isError, isFalse);
    });

    testWidgets('varsayılan parametre = kapalı = global router tablosu', (
      t,
    ) async {
      final varsayilan = buildAppRouter();
      final kapali = buildAppRouter(nehirEnabled: false);
      addTearDown(varsayilan.dispose);
      addTearDown(kapali.dispose);
      expect(_ustYollar(varsayilan), _ustYollar(kapali));
      expect(router.routeInformationProvider.value.uri.path, '/home');
    });
  });

  group('bayrak AÇIK', () {
    testWidgets('yalnız /nehir eklenir; diğer üst düzey rotalar aynı', (
      t,
    ) async {
      final acik = buildAppRouter(nehirEnabled: true);
      final kapali = buildAppRouter(nehirEnabled: false);
      addTearDown(acik.dispose);
      addTearDown(kapali.dispose);
      final fark = _ustYollar(
        acik,
      ).where((p) => !_ustYollar(kapali).contains(p));
      expect(fark.toList(), ['/nehir']);
      expect(_ustYollar(acik).length, _ustYollar(kapali).length + 1);
    });

    testWidgets('açılış /nehir; "/" /nehir\'e gider; /home Keşfet kalır', (
      t,
    ) async {
      final r = buildAppRouter(nehirEnabled: true, startChoice: false);
      addTearDown(r.dispose);
      expect(r.routeInformationProvider.value.uri.path, '/nehir');
      expect((await _coz(t, r, '/')).uri.path, '/nehir');
      final home = await _coz(t, r, '/home');
      expect(home.uri.path, '/home');
      expect(home.isError, isFalse);
      final nehir = await _coz(t, r, '/nehir');
      expect(nehir.uri.path, '/nehir');
      expect(nehir.isError, isFalse);
    });

    testWidgets('with the start screen choice the app opens at /home, which '
        'shows what was chosen (L2-224 c)', (t) async {
      final r = buildAppRouter(nehirEnabled: true, startChoice: true);
      addTearDown(r.dispose);
      expect(r.routeInformationProvider.value.uri.path, '/home');
      expect((await _coz(t, r, '/')).uri.path, '/home');
      expect((await _coz(t, r, '/nehir')).isError, isFalse);
    });

    testWidgets(
      'Alanlar girişlerinin 5 rotası + Keşfet gerçek router\'da var',
      (t) async {
        final r = buildAppRouter(nehirEnabled: true);
        addTearDown(r.dispose);
        for (final yol in [
          '/finance',
          '/health',
          '/education',
          '/life-dashboard',
          '/assets',
          '/home',
        ]) {
          final m = await _coz(t, r, yol);
          expect(m.isError, isFalse, reason: yol);
          expect(m.uri.path, yol);
        }
      },
    );
  });
}
