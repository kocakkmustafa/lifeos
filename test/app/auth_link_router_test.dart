// LIFE-239 dilim 1: /lifeos/auth/... yolları hata sayfasına düşmez.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';

Future<RouteMatchList> _coz(WidgetTester t, GoRouter r, String yol) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  return r.routeInformationParser.parseRouteInformationWithDependencies(
    RouteInformation(uri: Uri.parse(yol)),
    ctx,
  );
}

void main() {
  for (final yol in const [
    '/lifeos/auth/confirm?token_hash=x&type=signup',
    '/lifeos/auth/confirm?token_hash=x&type=recovery',
    '/lifeos/auth/bilinmeyen',
    '/lifeos/auth/confirm',
  ]) {
    for (final nehir in [false, true]) {
      testWidgets('$yol (nehir=$nehir) güvenli hedefe gider', (t) async {
        final r = buildAppRouter(nehirEnabled: nehir);
        addTearDown(r.dispose);
        final m = await _coz(t, r, yol);
        expect(m.isError, isFalse);
        expect(m.uri.path, nehir ? '/nehir' : '/home');
        expect(m.uri.hasQuery, isFalse);
        expect(m.uri.toString(), isNot(contains('token_hash')));
      });
    }
  }

  testWidgets('benzer ama farklı yol hâlâ hata (kapsam sızmaz)', (t) async {
    final r = buildAppRouter();
    addTearDown(r.dispose);
    final m = await _coz(t, r, '/lifeos/authx/confirm');
    expect(m.isError, isTrue);
  });
}
