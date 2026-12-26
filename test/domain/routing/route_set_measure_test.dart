// L2-053 — the one measurement of the router on the frozen unseen set
// (`test/fixtures/routing/route_set_unseen.json`, frozen in its own commit
// before the router was measured; see the README there).
//
// Per message, three outcomes:
//  * right: the router gives the same results as the labels (as a set);
//  * asked: the record decision is right (a record part goes on exactly when
//    the labels have one), but a non-record part got another non-saving
//    answer, e.g. a plan answered as a question: nothing is written wrongly
//    and no record is lost;
//  * wrong: the record decision is wrong: a record card for a message
//    without a record, or a record lost.
//
// Run twice: app language = message language, and a foreign app language
// (tr for every other language, en for tr). The floors below are the
// numbers of that one measurement; a change to the router may not make them
// worse. A repair FOR this set is not allowed: it needs a new unseen set.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/routing/message_router.dart';

typedef Score = ({int right, int asked, int wrong});

/// Measured 2026-12-23 in the one run (see README). Right may not fall, wrong
/// may not rise.
const Score _floorOwn = (right: 467, asked: 32, wrong: 61);
const Score _floorForeign = (right: 430, asked: 36, wrong: 94);

class _Item {
  _Item(this.id, this.lang, this.text, this.labels);
  final String id;
  final String lang;
  final String text;
  final Set<MessageRoute> labels;
}

List<_Item> _load(String file) {
  final raw =
      jsonDecode(File('test/fixtures/routing/$file').readAsStringSync())
          as List;
  return [
    for (final e in raw.cast<Map<String, dynamic>>())
      _Item(e['id'] as String, e['lang'] as String, e['text'] as String, {
        for (final l in (e['labels'] as List).cast<String>())
          MessageRoute.values.byName(l),
      }),
  ];
}

String _outcome(_Item it, Set<MessageRoute> got) {
  if (got.length == it.labels.length && got.containsAll(it.labels)) {
    return 'right';
  }
  final rec = MessageRoute.record;
  return got.contains(rec) == it.labels.contains(rec) ? 'asked' : 'wrong';
}

(Score, Map<String, Score>, List<String>) _measure(
  List<_Item> items,
  String Function(String lang) app,
) {
  final per = <String, List<int>>{};
  final wrong = <String>[];
  for (final it in items) {
    final got = routeMessage(it.text, appLanguage: app(it.lang)).routes.toSet();
    final o = _outcome(it, got);
    final c = per.putIfAbsent(it.lang, () => [0, 0, 0]);
    c[['right', 'asked', 'wrong'].indexOf(o)]++;
    if (o != 'right') {
      wrong.add(
        '$o ${it.id} [${it.lang}] want=${it.labels.map((r) => r.name)} '
        'got=${got.map((r) => r.name)} :: ${it.text}',
      );
    }
  }
  Score sum(Iterable<List<int>> cs) => (
    right: cs.fold(0, (a, c) => a + c[0]),
    asked: cs.fold(0, (a, c) => a + c[1]),
    wrong: cs.fold(0, (a, c) => a + c[2]),
  );
  return (
    sum(per.values),
    {
      for (final e in per.entries) e.key: sum([e.value]),
    },
    wrong,
  );
}

void _report(String name, Score total, Map<String, Score> per) {
  // The measured numbers are the output of this test.
  // ignore: avoid_print
  print(
    '$name: right ${total.right} · asked ${total.asked} · '
    'wrong ${total.wrong} of ${total.right + total.asked + total.wrong}',
  );
  for (final e in per.entries) {
    // The measured numbers are the output of this test.
    // ignore: avoid_print
    print(
      '  ${e.key}: right ${e.value.right} · asked ${e.value.asked} · '
      'wrong ${e.value.wrong}',
    );
  }
}

/// The second unseen set (280, 20 per language), frozen in its own commit
/// after the repair round and measured once with the repaired router
/// (2026-12-23); these are the numbers of that one run.
const Score? _floorOwn2 = (right: 247, asked: 8, wrong: 25);
const Score? _floorForeign2 = (right: 239, asked: 8, wrong: 33);

void main() {
  for (final (file, size, perLang, own, foreign) in [
    ('route_set_unseen.json', 560, 40, _floorOwn, _floorForeign),
    ('route_set_unseen2.json', 280, 20, _floorOwn2, _floorForeign2),
  ]) {
    group(file, () {
      final items = _load(file);

      test(
        'the frozen set is whole: $size messages, $perLang per language',
        () {
          expect(items, hasLength(size));
          final per = <String, int>{};
          for (final it in items) {
            per[it.lang] = (per[it.lang] ?? 0) + 1;
          }
          expect(per.values.toSet(), {perLang});
          expect(per.keys, hasLength(14));
        },
      );

      for (final (name, floor, app) in [
        ('app language = message language', own, (String l) => l),
        (
          'foreign app language',
          foreign,
          (String l) => l == 'tr' ? 'en' : 'tr',
        ),
      ]) {
        test(name, () {
          final (total, per, misses) = _measure(items, app);
          _report('$file · $name', total, per);
          if (Platform.environment['ROUTE_SET_DETAILS'] == '1') {
            // Shows the missed sentences of a run.
            // ignore: avoid_print
            misses.forEach(print);
          }
          expect(floor, isNotNull, reason: 'the one run gives the floor');
          expect(total.right, greaterThanOrEqualTo(floor!.right));
          expect(total.wrong, lessThanOrEqualTo(floor.wrong));
        });
      }
    });
  }
}
