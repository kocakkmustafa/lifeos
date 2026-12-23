// LIFE-208: the shared examples of two versions through the bridge. Runs with
// `dart test` inside `rust/`; `cargo test` and `flutter test` read the same file.
import 'dart:convert';
import 'dart:io';

import 'package:lifeos_rust/lifeos_rust.dart';
import 'package:test/test.dart';

typedef Json = Map<String, Object?>;

void main() {
  final doc =
      jsonDecode(
            File(
              '../test/fixtures/conflict_rules/vectors.json',
            ).readAsStringSync(),
          )
          as Json;

  setUpAll(
    () async => RustLib.init(
      externalLibrary: ExternalLibrary.open(
        '.dart_tool/lib/liblifeos_rust.dylib',
      ),
    ),
  );

  for (final v in (doc['decisions']! as List).cast<Json>()) {
    test('decision: ${v['name']}', () {
      final got = conflictDecide(
        owner: v['owner']! as String,
        stored: _lookup(v['stored']),
        incoming: _lookup(v['incoming']),
      );
      expect({
        'action': got.action.name,
        'reason': got.reason.name,
        'keepOther': got.keepOther,
        'review': got.review,
      }, v['expected']);
    });
  }
}

VersionLookup _lookup(Object? v) => VersionLookup(
  readable: v != 'unreadable',
  found: v is Json
      ? VersionFact(
          owner: v['owner']! as String,
          recordId: v['recordId']! as String,
          state: VersionState.values.byName(v['state']! as String),
          updatedAtMs: v['updatedAtMs']! as int,
          deviceId: v['deviceId']! as String,
          contentKey: v['contentKey']! as String,
          changed: v['changed']! as bool,
        )
      : null,
);
