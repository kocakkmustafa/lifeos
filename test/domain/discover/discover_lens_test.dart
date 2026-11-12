import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/router.dart' as app;
import 'package:lifeos/domain/discover/discover_lens.dart';

void _collect(List<RouteBase> routes, String parent, Set<String> out) {
  for (final r in routes) {
    if (r is GoRoute) {
      final full = r.path.startsWith('/')
          ? r.path
          : (parent == '/' ? '/${r.path}' : '$parent/${r.path}');
      out.add(full);
      _collect(r.routes, full, out);
    } else {
      _collect(r.routes, parent, out);
    }
  }
}

void main() {
  test('five lenses map to the existing area routes, in order', () {
    expect(discoverLenses.map((l) => l.id), [
      DiscoverLensId.life,
      DiscoverLensId.finance,
      DiscoverLensId.health,
      DiscoverLensId.educationWork,
      DiscoverLensId.assets,
    ]);
    expect(discoverLenses.map((l) => l.route), [
      '/life-dashboard',
      '/finance',
      '/health',
      '/education',
      '/assets',
    ]);
  });

  test('lens ids, routes and l10n keys are unique', () {
    expect(discoverLenses.map((l) => l.id).toSet().length, 5);
    expect(discoverLenses.map((l) => l.route).toSet().length, 5);
    expect(discoverLenses.map((l) => l.titleKey).toSet().length, 5);
    expect(discoverLenses.map((l) => l.questionKey).toSet().length, 5);
  });

  test('every lens route is registered in the real router table', () {
    final registered = <String>{};
    _collect(app.router.configuration.routes, '/', registered);
    for (final lens in discoverLenses) {
      expect(
        registered,
        contains(lens.route),
        reason: '${lens.id} -> ${lens.route}',
      );
    }
    // Existing routes must stay: /home remains the Discover tab's route.
    expect(registered, containsAll(['/home', '/today']));
  });

  test('every l10n key exists in all 17 ARB files', () {
    final files = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    expect(files.length, 17);
    for (final f in files) {
      final json = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final lens in discoverLenses) {
        for (final key in [lens.titleKey, lens.questionKey]) {
          expect(json.containsKey(key), isTrue, reason: '$key in ${f.path}');
        }
      }
      expect(json.containsKey('discoverLensesTitle'), isTrue);
    }
  });

  test('pt and pt_BR share the same discover copy', () {
    Map<String, dynamic> load(String n) =>
        jsonDecode(File('lib/l10n/app_$n.arb').readAsStringSync())
            as Map<String, dynamic>;
    final pt = load('pt');
    final br = load('pt_BR');
    for (final lens in discoverLenses) {
      expect(br[lens.questionKey], pt[lens.questionKey]);
      expect(br[lens.titleKey], pt[lens.titleKey]);
    }
    expect(br['todayTabAreas'], pt['todayTabAreas']);
  });
}
