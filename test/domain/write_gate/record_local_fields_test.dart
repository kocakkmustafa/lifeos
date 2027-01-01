// What means something on one phone only (a file path, a handle) stays there
// and stays whole, whatever happens to the record on the others: every form,
// every field the registry declares (L2-230).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/sync/record_seal.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_rules.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

import 'record_phones.dart';

/// Words of a field name that say it may belong to one phone.
const _deviceWords = {
  'path', 'paths', 'file', 'files', 'folder', 'directory', 'dir', 'uri', //
  'url', 'handle', 'bookmark', 'token', 'device', 'notification', 'push',
  'alarm', 'cache', 'local', 'installation', 'android', 'ios', 'attachment',
  'photo', 'image', 'audio', 'video', 'thumbnail',
};

/// Names with such a word that mean the same on every phone, and why.
const _sameEverywhere = {
  'fileSizeBytes': 'the size of the document, no place',
  'certificateUrl': 'a web address; nothing else is opened',
};

bool _looksLikeDevice(String name) => name
    .replaceAllMapped(RegExp('[A-Z]+'), (m) => ' ${m[0]}')
    .toLowerCase()
    .split(RegExp('[^a-z]+'))
    .any(_deviceWords.contains);

/// The [n]th content of a record of [s]: a text, and a value if it has one.
Map<String, Object?> _content(RecordSyncForm s, int n) {
  final spec = lookupKind(
    anyRecordFormNamed(s.form)!.kind,
    s.formats.keys.last,
  );
  return {
    'said': 'text $n',
    for (final f in s.fields)
      if (f != 'localDay')
        f: switch (spec?.field(f)?.type) {
          PayloadFieldType.integer || PayloadFieldType.number => 100 + n,
          PayloadFieldType.boolean => n.isEven,
          _ => s.rule == RecordRule.set ? '[$n]' : 'value $n',
        },
    if (s.form == 'choice') 'key': 'finance_rules',
  };
}

void main() {
  group('the registry', () {
    test('a field that looks like a path, a handle or an id of the device is '
        'declared, or it is said why not', () {
      final undeclared = {
        for (final versions in kKindRegistry.values)
          for (final spec in versions.values)
            for (final f in spec.fields)
              if (_looksLikeDevice(f.name) &&
                  !f.local &&
                  !_sameEverywhere.containsKey(f.name))
                '${spec.kind} ${spec.version}: ${f.name}',
      };
      expect(
        undeclared,
        isEmpty,
        reason:
            'declare it with local: true in kind_registry.dart, in the '
            'schema (x-local) and in kinds.rs',
      );
    });

    test('the names it looks for', () {
      for (final name in [
        'encryptedFilePath',
        'photoURL',
        'deviceId',
        'reminderNotificationId',
        'local_uri',
        'pushToken',
      ]) {
        expect(_looksLikeDevice(name), isTrue, reason: name);
      }
      for (final name in ['profile', 'locality', 'title', 'studiosCount']) {
        expect(_looksLikeDevice(name), isFalse, reason: name);
      }
    });

    test('a declared name is declared wherever it stands, and no rule '
        'weighs it', () {
      expect(kLocalFields, isNotEmpty);
      for (final versions in kKindRegistry.values) {
        for (final spec in versions.values) {
          for (final f in spec.fields) {
            expect(f.local, kLocalFields.contains(f.name), reason: f.name);
            expect(f.local && f.required, isFalse, reason: f.name);
          }
        }
      }
      for (final s in kRecordSyncForms) {
        final form = anyRecordFormNamed(s.form)!;
        expect(
          {
            ...s.fields,
            ...s.references,
            ?s.beats,
            ...form.naturalKey,
            for (final k in form.otherKeys) ...k.fields,
          }.intersection(kLocalFields),
          isEmpty,
          reason: s.form,
        );
      }
    });
  });

  for (final field in kLocalFields) {
    for (final s in kRecordSyncForms) {
      group('${s.form}.$field', () {
        late Server server;
        late Phone a, b;

        RecordVersion made(
          int n, {
          String id = 'r-1',
          String? file,
          String by = 'phone-a',
          int at = 0,
        }) => version(
          s.form,
          {..._content(s, n), field: ?file},
          id: id,
          by: by,
          at: kStartMs + at,
          source: 'old/1',
        );

        String? fileOf(Phone p) => p.allLiving.single.payload[field] as String?;

        /// Each phone has what it had; the server and the other phone saw
        /// nothing of it.
        void check({String? onA = 'files/a', String? onB}) {
          expect(fileOf(a), onA, reason: 'phone a');
          expect(fileOf(b), onB, reason: 'phone b');
          expect(
            contentTextOf(a.allLiving.single),
            contentTextOf(b.allLiving.single),
          );
          for (final (_, state) in server.rows.values) {
            expect('${RecordSeal.write(state)}', isNot(contains('files/')));
          }
          expect(
            a.kept.map((k) => '${k.version}').join(),
            isNot(contains('files/b')),
          );
          expect(
            b.kept.map((k) => '${k.version}').join(),
            isNot(contains('files/a')),
          );
        }

        setUp(() {
          server = Server();
          a = Phone('phone-a', server);
          b = Phone('phone-b', server);
        });

        /// One record on both, its file on phone a.
        void shared() {
          a.write(made(0, file: 'files/a'));
          settle([a, b]);
          check();
        }

        test('changed on the other phone', () {
          shared();
          b.edit('r-1', _content(s, 1));
          settle([b, a]);
          check();
        });

        for (final first in ['a', 'b']) {
          test('changed on both, the later one on ${first == 'a' ? 'b' : 'a'}, '
              'and an open choice settled there and here', () {
            for (final chooser in ['a', 'b']) {
              setUpPhones() {
                server = Server();
                a = Phone('phone-a', server);
                b = Phone('phone-b', server);
              }

              setUpPhones();
              shared();
              (first == 'a' ? b : a).now += 5000;
              a.edit('r-1', _content(s, 2));
              b.edit('r-1', _content(s, 3));
              settle([a, b]);
              check();
              final p = chooser == 'a' ? a : b;
              for (final part in [...p.living('r-1')!.open.keys]) {
                for (final side in [1, 0]) {
                  if (p.living('r-1')!.open[part] == null) break;
                  p.choose('r-1', part, side);
                }
              }
              settle([a, b]);
              expect(a.allLiving.single.open, isEmpty);
              check();
            }
          });
        }

        test('each phone has a file of its own', () {
          shared();
          b.edit('r-1', {field: 'files/b'});
          check(onB: 'files/b');
          a.edit('r-1', _content(s, 2));
          b.edit('r-1', _content(s, 3));
          settle([a, b]);
          check(onB: 'files/b');
        });

        test('deleted and brought back on the other phone', () {
          shared();
          final was = b.living('r-1')!;
          b.delete('r-1');
          settle([b, a]);
          expect(a.allLiving, isEmpty);
          b.restore('r-1', was);
          settle([b, a]);
          check();
        });

        test('deleted here and brought back there, and the other way', () {
          shared();
          final was = b.living('r-1')!;
          a.delete('r-1');
          settle([a, b]);
          b.restore('r-1', was);
          settle([a, b]);
          check();
          b.delete('r-1');
          settle([a, b]);
          a.restore('r-1', was);
          settle([a, b]);
          check();
        });

        test('changed here while it was deleted and brought back there', () {
          shared();
          final was = b.living('r-1')!;
          a.edit('r-1', _content(s, 4));
          b.delete('r-1');
          b.syncAll();
          a.syncAll();
          b.restore('r-1', was);
          settle([b, a]);
          check();
        });

        for (final joiner in ['a', 'b']) {
          for (final (mine, other) in [('r-1', 'r-2'), ('r-2', 'r-1')]) {
            test('two ids of one record, the file under $mine, joined by '
                'phone $joiner', () {
              a.write(made(0, id: mine, file: 'files/a'));
              b.write(made(1, id: other, by: 'phone-b', at: 5));
              settle(joiner == 'a' ? [b, a] : [a, b]);
              for (final p in [a, b]) {
                for (final part in [...p.allLiving.single.open.keys]) {
                  p.choose(p.allLiving.single.id, part, 0);
                }
                settle([a, b]);
              }
              check();
            });
          }
        }

        test('three ids that became one in two steps', () {
          final c = Phone('phone-c', server);
          a.write(made(0, id: 'r-3', file: 'files/a'));
          a.syncAll();
          b.write(made(0, id: 'r-2', by: 'phone-b'));
          b.syncAll();
          a.edit('r-3', _content(s, 5));
          c.write(made(0, id: 'r-1', by: 'phone-c'));
          c.syncAll();
          settle([b, c, a]);
          expect(a.allLiving.single.id, 'r-1');
          check();
        });

        test('a path that came from another phone counts for nothing', () {
          const stamp = RecordStamp(nowMs: kStartMs, deviceId: 'phone-a');
          for (final unsent in [true, false]) {
            for (final here in [
              null,
              made(0),
              made(0, file: 'files/a'),
              // The later one, so the other phone's version is kept.
              made(0, file: 'files/a', at: 20),
            ]) {
              final d = decideRecord(
                local: here == null
                    ? const Lookup.absent()
                    : Lookup.found(here),
                unsent: unsent,
                base: null,
                sent: const [],
                remote: Lookup.found(made(1, file: 'files/b', at: 9)),
                remoteMoved: true,
                stamp: stamp,
              );
              expect(
                localFieldsOf(d.result),
                here == null ? isEmpty : localFieldsOf(here),
              );
              expect(stateText(d), isNot(contains('files/b')));
            }
          }
        });
      });
    }
  }
}

/// Everything [d] hands back.
String stateText(RecordDecision d) =>
    '${(d.result as RecordVersion?)?.toMap()} ${d.kept.map((k) => k.version)}';
