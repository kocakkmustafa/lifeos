// L2-053 — the working set of the repair round
// (`test/fixtures/routing/route_set_work.json`): messages written by a helper
// that had not seen the code, for the weakest languages of the one
// measurement (ar, ko, hi) and for a foreign app language. This set is SEEN:
// the router was repaired with it, so it proves only that the repaired cases
// stay repaired. The honest number is the second unseen set
// (`route_set_measure_test.dart`).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/routing/message_router.dart';

void main() {
  final raw =
      jsonDecode(
            File(
              'test/fixtures/routing/route_set_work.json',
            ).readAsStringSync(),
          )
          as List;
  final items = raw.cast<Map<String, dynamic>>();

  for (final (name, app) in [
    ('app language = message language', (String l) => l),
    ('foreign app language', (String l) => l == 'tr' ? 'en' : 'tr'),
  ]) {
    test('working set, $name: every record decision is right', () {
      final misses = <String>[];
      for (final e in items) {
        final lang = e['lang'] as String;
        final want = {
          for (final l in (e['labels'] as List).cast<String>())
            MessageRoute.values.byName(l),
        };
        final got = routeMessage(
          e['text'] as String,
          appLanguage: app(lang),
        ).routes.toSet();
        final same = got.length == want.length && got.containsAll(want);
        if (same) continue;
        final recordRight =
            got.contains(MessageRoute.record) ==
            want.contains(MessageRoute.record);
        misses.add(
          '${recordRight ? 'asked' : 'wrong'} ${e['id']} '
          'want=${want.map((r) => r.name)} got=${got.map((r) => r.name)} '
          ':: ${e['text']}',
        );
      }
      // Shows the missed sentences of a run.
      // ignore: avoid_print
      misses.forEach(print);
      expect(misses.where((m) => m.startsWith('wrong')), isEmpty);
    });
  }
}
