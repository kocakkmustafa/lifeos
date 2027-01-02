// L2-132: many random days of two and three phones over the engine and real
// database files: changes, deletions, returns, clocks up to two days wrong,
// connections that end before or after the server had the request, and phones
// whose file is set back. At the end all phones show the same, and no value
// that nobody wrote over after seeing it is gone. Invented data.
import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';

import '../../support/record_phones_fixture.dart';

/// Every value written is a number of its own, so it is found again anywhere.
final _value = RegExp(r'\b7\d{5}\b');
Set<int> _in(String text) => {
  for (final m in _value.allMatches(text)) int.parse(m[0]!),
};

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  const seeds = int.fromEnvironment('RECORD_SYNC_SEEDS', defaultValue: 24);
  const from = int.fromEnvironment('RECORD_SYNC_FROM');

  for (var seed = from; seed < from + seeds; seed++) {
    test('seed $seed', () async {
      final r = Random(seed);
      final home = RecordPhones();
      await home.start();
      addTearDown(home.stop);
      final phones = [
        for (var i = 0; i < 2 + seed % 2; i++) home.phone('phone-$i'),
      ];
      var next = 700000;

      /// Value → the values the person had in view when they wrote it.
      final saw = <int, Set<int>>{};
      // What a person deleted or wrote over.
      final settled = <int>{};
      final log = <String>[];

      Future<Set<int>> view(RecordPhone p, String id) async =>
          _in('${(await p.row(id))?.payload} ${(await p.line(id))?.state}');
      Map<String, Object?> words(String form, int v) => form == 'task'
          ? {'title': 'w $v'}
          : {'title': 'w', 'currentAmount': v, 'currency': 'TRY'};

      // Two old records each phone has a copy of, and some of its own.
      final ids = <String>[];
      String id(int n) =>
          '${(r.nextInt(200) + 16).toRadixString(16)}000000-0000-4000-8000-'
          '${'$n'.padLeft(12, '0')}';
      for (final (i, p) in phones.indexed) {
        for (final (n, form) in ['task', 'finance_goal'].indexed) {
          await p.add(
            id(100 * i + n),
            form,
            words(form, 700000 - 1 - n),
            source: 'drift/old/["$n"]',
          );
        }
      }
      final copies = <RecordPhone, List<int>>{};

      for (var step = 0; step < 26; step++) {
        home.now += 1000 + r.nextInt(20 * 60000);
        final p = phones[r.nextInt(phones.length)];
        switch (r.nextInt(12)) {
          case 0:
            final form = r.nextBool() ? 'task' : 'finance_goal';
            final v = next++, at = id(1000 + step);
            ids.add(at);
            saw[v] = {};
            await p.add(at, form, words(form, v));
            log.add('${p.name} adds $v');
          case 1:
            p.clock = (r.nextInt(5) - 2) * 86400000;
          case 2 when r.nextInt(3) == 0:
            copies[p] = await p.copy();
          case 3 when copies[p] != null && r.nextInt(2) == 0:
            // What only the lost days of this phone knew is nobody's fault.
            for (final row in await p.rows()) {
              settled.addAll(await view(p, row.id));
            }
            await p.goBackTo(copies.remove(p)!);
            log.add('${p.name} is set back');
          case < 8:
            final rows = await p.rows();
            if (rows.isEmpty) continue;
            final row = rows[r.nextInt(rows.length)];
            final before = await view(p, row.id);
            if (row.deleted) {
              if (r.nextInt(3) > 0) continue;
              await p.restore(row.id);
              log.add('${p.name} brings back $before');
            } else if (r.nextInt(5) == 0) {
              settled.addAll(before);
              await p.delete(row.id);
              log.add('${p.name} deletes $before');
            } else {
              final v = next++;
              saw[v] = before;
              settled.addAll(before);
              await p.edit(row.id, words(row.form!, v));
              log.add('${p.name} writes $v over $before');
            }
          default:
            final at = r.nextInt(8), how = Cut.values[r.nextInt(2)];
            var n = 0;
            home.server.cut = r.nextBool()
                ? null
                : (_) => n++ == at ? how : null;
            final done = await p.trySync(manual: r.nextBool());
            log.add('${p.name} syncs${done ? '' : ', cut at $at $how'}');
        }
      }
      await home.settle();

      final shown = [for (final p in phones) await p.shown()];
      for (final s in shown.skip(1)) {
        expect(s, shown.first, reason: log.join('\n'));
      }
      final everything = StringBuffer(jsonEncode(home.kept));
      for (final p in phones) {
        for (final line in await p.lines()) {
          everything.write(line.state);
          expect(line.unsent, isFalse, reason: log.join('\n'));
        }
      }
      final there = _in('$everything');
      expect(
        saw.keys.where((v) => !settled.contains(v) && !there.contains(v)),
        isEmpty,
        reason: 'lost without a word\n${log.join('\n')}',
      );
    });
  }
}
