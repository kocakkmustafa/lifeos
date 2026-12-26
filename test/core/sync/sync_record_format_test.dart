// L2-127: envelope formats. Old is read, wrong is refused, unknown is kept.
//
// The fixed examples in test/fixtures/sync_envelopes/v1.json were written by
// this file (WRITE_SYNC_ENVELOPES=1) with the envelope code and the record
// models as they stand; neither changed since the first encrypted sync code.
// Rust reads the same file (rust/crate/src/sync_format.rs).
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';

typedef Row = Map<String, dynamic>;

const _fixture = 'test/fixtures/sync_envelopes/v1.json';
const _owner = 'user-fixture-a';
const _device = 'device-fixture-a';

/// Made from a counter, not a secret: byte i is (3 * i + 1) % 256.
final _keyBytes = List<int>.generate(32, (i) => (3 * i + 1) % 256);
SecretKey get _key => SecretKey(_keyBytes);

Future<SecretKey> _resolver(String _, int _) async => _key;

final _at = DateTime.utc(2026, 9, 13, 8, 30);
int get _ms => _at.millisecondsSinceEpoch;

Row _entryPayload({String id = 'entry-fixture-1'}) => TrackerEntry.fromMap({
  'id': id,
  'trackerId': 'tracker-fixture-1',
  'occurredAtEpochMs': _ms - 3600000,
  'entryDateEpochMs': _ms - 3600000,
  'valueNum': 4.5,
  'valueBool': true,
  'valueText': 'Grün, ılık',
  'note': 'Migraine after lunch | "quoted"',
  'meta': {
    'source': 'manual',
    'tags': ['head', 'lunch'],
  },
  'createdAtEpochMs': _ms - 3600000,
  'updatedAtEpochMs': _ms,
  'deviceId': _device,
  'isDeleted': false,
}).toMap();

Row _trackerPayload() => SyncRecordFormat.wireOf('tracker', {
  'id': 'tracker-fixture-1',
  'title': 'Migraine',
  'icon': '58223',
  'colorHex': '#AA3355',
  'sortOrder': 2,
  'isArchived': false,
  'pinnedRank': 1,
  'targetValue': 3.0,
  'valueType': 'scale',
  'unit': 'pain',
  'scaleMin': 0.0,
  'scaleMax': 10.0,
  'deviceId': _device,
  'createdAtEpochMs': _ms - 7200000,
  'updatedAtEpochMs': _ms,
});

Row _planPayload() => TrackerPlan.fromMap({
  'id': 'plan-fixture-1',
  'trackerId': 'tracker-fixture-1',
  'cadence': 'weekly',
  'title': 'Walk',
  'body': 'Twice, 20 minutes',
  'deviceId': _device,
  'createdAtEpochMs': _ms - 7200000,
  'updatedAtEpochMs': _ms,
}).toMap();

Row _tombstonePayload() => {
  'id': 'entry-fixture-9',
  'entityType': 'entry',
  'deletedAtEpochMs': _ms,
  'deviceId': _device,
};

/// The examples as written: name, kind, version, payload, deleted.
List<(String, String, int, Row, bool)> _written() => [
  ('tracker', 'tracker', 1, _trackerPayload(), false),
  ('entry', 'entry', 1, _entryPayload(), false),
  (
    'entry with a field this app does not know',
    'entry',
    1,
    {
      ..._entryPayload(id: 'entry-fixture-2'),
      'mood': {'word': 'calm', 'scale': 2},
      'zz_later': null,
    },
    false,
  ),
  ('plan', 'plan', 1, _planPayload(), false),
  ('tombstone', 'tombstone', 1, _tombstonePayload(), true),
  (
    'tombstone of a plan, at a time with milliseconds',
    'tombstone',
    1,
    {
      'id': 'plan-fixture-2',
      'entityType': 'tracker_plan',
      'deletedAtEpochMs': _ms + 123,
      'deviceId': _device,
    },
    true,
  ),
  (
    'deleted entry with empty fields',
    'entry',
    1,
    TrackerEntry.fromMap({
      'id': 'entry-fixture-4',
      'trackerId': 'tracker-fixture-1',
      'occurredAtEpochMs': _ms,
      'entryDateEpochMs': _ms,
      'createdAtEpochMs': _ms,
      'updatedAtEpochMs': _ms,
      'isDeleted': true,
    }).toMap(),
    false,
  ),
  (
    'entry of a newer format',
    'entry',
    2,
    _entryPayload(id: 'entry-fixture-3'),
    false,
  ),
  (
    'kind this app does not know',
    'journal',
    1,
    {'id': 'journal-fixture-1', 'text': 'Later kind'},
    false,
  ),
];

Future<Row> _seal(
  String kind,
  int version,
  Row payload, {
  bool deleted = false,
  String owner = _owner,
  DateTime? at,
}) async {
  final row = await EncryptedSyncRowCodec.toRow(
    payload: payload,
    key: _key,
    context: SyncRecordContext(
      userId: owner,
      recordType: kind,
      id: payload['id'] as String,
      schemaVersion: version,
      keyVersion: 1,
      updatedAt: at ?? _at,
    ),
    deviceId: _device,
  );
  if (deleted) row['deleted_at'] = (at ?? _at).toIso8601String();
  return row;
}

DateTime? _timeOf(Row payload) {
  final ms = payload['deletedAtEpochMs'];
  return ms is int
      ? DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true)
      : null;
}

String _aad(Row row) => [
  row['user_id'],
  row['record_type'],
  row['id'],
  '${row['schema_version']}',
  '${row['key_version']}',
  DateTime.parse(row['updated_at'] as String).toUtc().toIso8601String(),
].join('|');

Future<SyncRefusal?> _refusalOf(Row row) async {
  try {
    await EncryptedSyncRowCodec.read(row: row, keyResolver: _resolver);
    return null;
  } on EncryptedSyncRowException catch (e) {
    return e.refusal;
  }
}

void main() {
  if (Platform.environment['WRITE_SYNC_ENVELOPES'] == '1') {
    test('write the fixed examples', () async {
      final examples = <Row>[];
      for (final (name, kind, version, payload, deleted) in _written()) {
        final row = await _seal(
          kind,
          version,
          payload,
          deleted: deleted,
          at: _timeOf(payload),
        );
        final refusal = SyncRecordFormat.classify(
          recordType: kind,
          schemaVersion: version,
        );
        examples.add({
          'name': name,
          'row': row,
          'aad': _aad(row),
          'payload': payload,
          'refusal': refusal?.name,
          'unknown': refusal == null
              ? SyncRecordFormat.unknownFields(kind, payload)
              : null,
        });
      }
      File(_fixture)
        ..createSync(recursive: true)
        ..writeAsStringSync(
          '${const JsonEncoder.withIndent('  ').convert({'about': 'Encrypted sync rows as the app writes them (L2-127). Key '
              'bytes: (3 * i + 1) % 256 for i in 0..31, a counter, not a '
              'secret. Read by Dart and Rust.', 'examples': examples})}\n',
        );
    });
    return;
  }

  final fixture =
      jsonDecode(File(_fixture).readAsStringSync()) as Map<String, dynamic>;
  final examples = [
    for (final e in fixture['examples'] as List) Row.from(e as Map),
  ];
  Row rowOf(String name) =>
      Row.from(examples.firstWhere((e) => e['name'] == name)['row'] as Map);

  test('a deletion is never of a lower version than what it deletes '
      '(the server refuses a lower one)', () {
    final mark = SyncRecordFormat.knownVersions['tombstone']!;
    for (final MapEntry(key: kind, value: version)
        in SyncRecordFormat.knownVersions.entries) {
      expect(mark, greaterThanOrEqualTo(version), reason: kind);
    }
  });

  group('old is read: every fixed example opens to its record', () {
    for (final example in examples) {
      test(example['name'], () async {
        final row = Row.from(example['row'] as Map);
        expect(_aad(row), example['aad']);
        expect(
          utf8.decode(
            SyncRecordContext(
              userId: row['user_id'] as String,
              recordType: row['record_type'] as String,
              id: row['id'] as String,
              schemaVersion: row['schema_version'] as int,
              keyVersion: row['key_version'] as int,
              updatedAt: DateTime.parse(row['updated_at'] as String),
            ).toAadBytes(),
          ),
          example['aad'],
        );
        final refusal = example['refusal'];
        if (refusal != null) {
          expect((await _refusalOf(row))?.name, refusal);
          return;
        }
        final record = await EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: _resolver,
        );
        expect(record.payload, example['payload']);
        expect(
          SyncRecordFormat.unknownFields(
            row['record_type'] as String,
            record.payload,
          ),
          example['unknown'],
        );
        expect(SyncEnvelope.hashPayload(record.payload), row['content_hash']);
        expect(
          record.meta.deletedAt,
          row['deleted_at'] == null ? isNull : record.meta.updatedAt,
        );
      });
    }

    test('the examples were written by the app as it writes today', () async {
      for (final (name, kind, version, payload, deleted) in _written()) {
        final example = examples.firstWhere((e) => e['name'] == name);
        expect(
          example['payload'],
          jsonDecode(jsonEncode(payload)),
          reason: name,
        );
        final fresh = await _seal(
          kind,
          version,
          payload,
          deleted: deleted,
          at: _timeOf(payload),
        );
        final kept = Row.from(example['row'] as Map);
        // content_hash is keyed since L2-131; the examples keep the older value,
        // and a row that carries it opens as before (the test above).
        for (final column in fresh.keys.where(
          (c) => !const {
            'nonce_b64',
            'ciphertext_b64',
            'content_hash',
          }.contains(c),
        )) {
          expect(kept[column], fresh[column], reason: '$name $column');
        }
      }
    });
  });

  group('wrong is refused, each in its class, nothing applied', () {
    late Row good;
    setUp(() => good = rowOf('entry'));

    Future<void> refused(Row row, SyncRefusal expected) async =>
        expect(await _refusalOf(row), expected);

    String flip(String b64, int at) {
      final bytes = base64Decode(b64);
      bytes[at] ^= 0x01;
      return base64Encode(bytes);
    }

    test(
      'other owner',
      () => refused({...good, 'user_id': 'user-b'}, SyncRefusal.tryAgain),
    );
    test(
      'other record',
      () => refused({...good, 'id': 'entry-fixture-2'}, SyncRefusal.tryAgain),
    );
    test(
      'other type',
      () => refused({...good, 'record_type': 'plan'}, SyncRefusal.tryAgain),
    );
    test(
      'changed version, lower',
      () => refused({...good, 'schema_version': 0}, SyncRefusal.tryAgain),
    );
    test(
      'changed version, higher (the seal no longer fits)',
      () => refused({...good, 'schema_version': 2}, SyncRefusal.tryAgain),
    );
    test(
      'unknown newer version',
      () => refused(rowOf('entry of a newer format'), SyncRefusal.updateApp),
    );
    test(
      'unknown kind',
      () =>
          refused(rowOf('kind this app does not know'), SyncRefusal.updateApp),
    );
    test(
      'changed time',
      () => refused({
        ...good,
        'updated_at': _at
            .add(const Duration(milliseconds: 1))
            .toIso8601String(),
      }, SyncRefusal.tryAgain),
    );
    test(
      'changed key version',
      () => refused({...good, 'key_version': 2}, SyncRefusal.tryAgain),
    );
    test(
      'changed field inside the envelope',
      () => refused({
        ...good,
        'ciphertext_b64': flip(good['ciphertext_b64'] as String, 3),
      }, SyncRefusal.tryAgain),
    );
    test(
      'changed nonce',
      () => refused({
        ...good,
        'nonce_b64': flip(good['nonce_b64'] as String, 0),
      }, SyncRefusal.tryAgain),
    );
    test('cut field', () {
      final bytes = base64Decode(good['ciphertext_b64'] as String);
      return refused({
        ...good,
        'ciphertext_b64': base64Encode(bytes.sublist(0, bytes.length - 1)),
      }, SyncRefusal.tryAgain);
    });
    test(
      'cut below the tag',
      () => refused({
        ...good,
        'ciphertext_b64': base64Encode([1, 2, 3]),
      }, SyncRefusal.tryAgain),
    );
    test(
      'missing column',
      () => refused(Row.from(good)..remove('device_id'), SyncRefusal.tryAgain),
    );
    test('envelope swapped between two records', () {
      final other = rowOf('entry with a field this app does not know');
      return Future.wait([
        refused({
          ...good,
          'nonce_b64': other['nonce_b64'],
          'ciphertext_b64': other['ciphertext_b64'],
          'content_hash': other['content_hash'],
        }, SyncRefusal.tryAgain),
        refused({
          ...other,
          'nonce_b64': good['nonce_b64'],
          'ciphertext_b64': good['ciphertext_b64'],
          'content_hash': good['content_hash'],
        }, SyncRefusal.tryAgain),
      ]);
    });
    test('a sealed payload that names another record', () async {
      final row = await _seal('entry', 1, _entryPayload(id: 'entry-other'));
      final moved = await EncryptedSyncRowCodec.toRow(
        payload: _entryPayload(id: 'entry-other'),
        key: _key,
        context: SyncRecordContext(
          userId: _owner,
          recordType: 'entry',
          id: 'entry-fixture-1',
          schemaVersion: 1,
          keyVersion: 1,
          updatedAt: _at,
        ),
        deviceId: _device,
      );
      expect(await _refusalOf(row), isNull);
      await refused(moved, SyncRefusal.tryAgain);
    });
    test(
      'a newer format still opens with its key, and is not applied',
      () async {
        // The key check of the root gate and the erasure finder open records
        // of every format: a record a newer app wrote proves the key as well.
        for (final name in [
          'entry of a newer format',
          'kind this app does not know',
        ]) {
          final opened = await EncryptedSyncRowCodec.fromRow(
            row: rowOf(name),
            keyResolver: _resolver,
          );
          expect(opened.refusal, SyncRefusal.updateApp, reason: name);
          expect(opened.payload['id'], rowOf(name)['id'], reason: name);
        }
        final good = await EncryptedSyncRowCodec.fromRow(
          row: rowOf('entry'),
          keyResolver: _resolver,
        );
        expect(good.refusal, isNull);
      },
    );
    test('a version below 1, even when sealed so', () async {
      final row = await _seal('entry', 0, _entryPayload());
      await refused(row, SyncRefusal.tryAgain);
    });
  });

  group('unknown is kept', () {
    test('every field a model writes is a known field of its kind', () {
      final tracker = Tracker.fromMap({
        'id': 't',
        'title': 'x',
        'createdAtEpochMs': 1,
        'updatedAtEpochMs': 1,
      }).toMap();
      final entry = TrackerEntry.fromMap(_entryPayload());
      final plan = TrackerPlan.fromMap(_planPayload());
      for (final (kind, keys) in [
        ('tracker', tracker.keys),
        ('entry', entry.toMap().keys),
        ('plan', plan.toMap().keys),
        ('tombstone', _tombstonePayload().keys),
      ]) {
        expect(
          SyncRecordFormat.knownFields[kind],
          containsAll(keys),
          reason: kind,
        );
        expect(SyncRecordFormat.knownVersions[kind], 1, reason: kind);
      }
    });

    test('pull, local save, edit and send keep the unknown fields', () {
      final payload = {
        ..._entryPayload(),
        'mood': {'word': 'calm'},
      };
      final pulled = SyncRecordFormat.stored(
        'entry',
        TrackerEntry.fromMap(payload).toMap(),
        payload,
      );
      expect(pulled[SyncRecordFormat.unknownKey], {
        'mood': {'word': 'calm'},
      });
      expect(pulled.containsKey('mood'), isFalse);
      // A person's edit: the model's map without the kept part.
      final edit = {
        ...TrackerEntry.fromMap(pulled).toMap(),
        'note': 'Edited',
        'updatedAtEpochMs': _ms + 5,
      };
      final saved = SyncRecordFormat.carryUnknown(pulled, edit);
      final sent = SyncRecordFormat.wireOf('entry', saved);
      expect(sent['mood'], {'word': 'calm'});
      expect(sent['note'], 'Edited');
      expect(sent.containsKey(SyncRecordFormat.unknownKey), isFalse);
    });

    test('a pulled version replaces the kept fields whole', () {
      final before = SyncRecordFormat.stored(
        'entry',
        TrackerEntry.fromMap(_entryPayload()).toMap(),
        {..._entryPayload(), 'mood': 'calm'},
      );
      final after = SyncRecordFormat.stored(
        'entry',
        TrackerEntry.fromMap(_entryPayload()).toMap(),
        _entryPayload(),
      );
      expect(before.containsKey(SyncRecordFormat.unknownKey), isTrue);
      expect(after.containsKey(SyncRecordFormat.unknownKey), isFalse);
    });

    test('a known field never comes from the kept part; a later app that '
        'learns a kept field reads it', () {
      final raw = {
        ...TrackerEntry.fromMap(_entryPayload()).toMap(),
        'note': 'Mine',
        SyncRecordFormat.unknownKey: {'note': 'Stale', 'mood': 'calm'},
      };
      final sent = SyncRecordFormat.wireOf('entry', raw);
      expect(sent['note'], 'Mine');
      expect(sent['mood'], 'calm');
      expect(SyncRecordFormat.lifted(raw)['mood'], 'calm');
      expect(SyncRecordFormat.lifted(raw)['note'], 'Mine');
    });

    test('local tracker fields never leave the device', () {
      final sent = _trackerPayload();
      for (final field in SyncRecordFormat.trackerLocalFields) {
        expect(sent.containsKey(field), isFalse, reason: field);
      }
    });
  });

  group('who wins at equal time and author', () {
    EncryptedSyncVersion v(Row payload) => EncryptedSyncVersion(
      updatedAt: _at,
      deviceId: _device,
      payload: payload,
    );

    test('a version that lacks a field never wins over one that has it', () {
      final full = {..._entryPayload(), 'mood': 'calm'};
      final older = _entryPayload();
      // Without the count, "note" sorts after "mood" and the older wins.
      expect(compareEncryptedSyncVersions(v(older), v(full)), lessThan(0));
      expect(compareEncryptedSyncVersions(v(full), v(older)), greaterThan(0));
      expect(compareEncryptedSyncVersions(v(full), v(full)), 0);
    });

    test(
      'a null field counts as no field; equal counts keep the text order',
      () {
        final withNull = {..._entryPayload(), 'mood': null};
        expect(
          syncContentKeyFromMap(withNull).substring(0, 5),
          syncContentKeyFromMap(_entryPayload()).substring(0, 5),
        );
        final a = {..._entryPayload(), 'note': 'a'};
        final b = {..._entryPayload(), 'note': 'b'};
        expect(compareEncryptedSyncVersions(v(b), v(a)), greaterThan(0));
      },
    );
  });

  group('a newer format on the server is never written over', () {
    test('the writer skips, whatever the times say', () async {
      final port = _Port();
      final newer = rowOf('entry of a newer format');
      port.current = EncryptedSyncCandidate(
        row: newer,
        version: v0,
        newerFormat: true,
      );
      final mine = await _seal('entry', 1, {
        ..._entryPayload(id: 'entry-fixture-3'),
        'updatedAtEpochMs': _ms + 1000,
      });
      final outcome = await EncryptedSyncConvergentWriter(port).write(
        EncryptedSyncCandidate(
          row: mine,
          version: EncryptedSyncVersion(
            updatedAt: _at.add(const Duration(days: 1)),
            deviceId: _device,
            payload: const {},
          ),
        ),
      );
      expect(outcome, EncryptedSyncWriteOutcome.skipped);
      expect(port.replaced, 0);

      port.current = EncryptedSyncCandidate(row: newer, version: v0);
      expect(
        encryptedSyncNewerOnServer(
          EncryptedSyncCandidate(row: mine, version: v0),
          port.current!,
        ),
        isTrue,
      );
      expect(
        encryptedSyncNewerOnServer(
          EncryptedSyncCandidate(row: mine, version: v0),
          EncryptedSyncCandidate(row: rowOf('entry'), version: v0),
        ),
        isFalse,
      );
    });
  });
}

final v0 = EncryptedSyncVersion(
  updatedAt: DateTime.utc(2026),
  deviceId: 'device-fixture-0',
  payload: const {},
);

class _Port implements EncryptedSyncCasPort {
  EncryptedSyncCandidate? current;
  int replaced = 0;

  @override
  Future<bool> insertIfAbsent(EncryptedSyncCandidate candidate) async => false;

  @override
  Future<EncryptedSyncCandidate?> readCurrent(
    EncryptedSyncCandidate candidate,
  ) async => current;

  @override
  Future<bool> replaceIfUnchanged({
    required EncryptedSyncCandidate observed,
    required EncryptedSyncCandidate replacement,
  }) async {
    replaced++;
    return true;
  }
}
