// L2-230: a record, its open choice and its deletion as encrypted rows of
// format 2, and what an app does with a row of format 3.
//
// WRITE_SYNC_ENVELOPES=1 flutter test <this file>   writes the fixed examples
// of format 2 and 3; those of format 1 stay in v1.json. Rust reads both.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/record_seal.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:lifeos/domain/write_gate/write_rules.dart';

import '../../domain/write_gate/record_examples.dart';
import '../../domain/write_gate/record_phones.dart';

const _fixture = 'test/fixtures/sync_envelopes/v2.json';
const _owner = 'user-fixture-a';

/// Made from a counter, not a secret: byte i is (3 * i + 1) % 256.
final _key = SecretKey(List<int>.generate(32, (i) => (3 * i + 1) % 256));

/// The row [state] travels as; [format] as an app of that format writes it.
Future<Json> _row(RecordState state, {int format = 2, Json more = const {}}) =>
    _sealed(state is DeletedRecord ? 'tombstone' : 'record', format, {
      ...RecordSeal.write(state),
      ...more,
    }, state.at);

Future<Json> _sealed(String type, int format, Json content, int at) async {
  final time = DateTime.fromMillisecondsSinceEpoch(at, isUtc: true);
  final row = await EncryptedSyncRowCodec.toRow(
    payload: content,
    key: _key,
    context: SyncRecordContext(
      userId: _owner,
      recordType: type,
      id: content['id']! as String,
      schemaVersion: format,
      keyVersion: 1,
      updatedAt: time,
    ),
    deviceId: content['deviceId']! as String,
  );
  return {
    ...row,
    if (type == 'tombstone') 'deleted_at': time.toIso8601String(),
  };
}

int _ms(Object? time) => DateTime.parse(time! as String).millisecondsSinceEpoch;

/// Opens [row] and reads it as a caller of the record store does.
Future<RecordRead> _read(Json row) async {
  final type = row['record_type']! as String;
  final refusal = SyncRecordFormat.classify(
    recordType: type,
    schemaVersion: row['schema_version']! as int,
    records: true,
  );
  if (refusal != null) return (state: null, refusal: refusal);
  final opened = await EncryptedSyncRowCodec.fromRow(
    row: row,
    keyResolver: (_, _) async => _key,
  );
  return RecordSeal.read(
    recordType: type,
    id: row['id']! as String,
    updatedAtMs: _ms(row['updated_at']),
    deletedAtMs: row['deleted_at'] == null ? null : _ms(row['deleted_at']),
    deviceId: row['device_id']! as String,
    sealed: opened.payload,
  );
}

RecordVersion _entry(Object amount, {int at = 0, String by = 'phone-0'}) =>
    version(
      'finance_entry',
      {'amount': amount, 'currency': 'TRY', 'note': 'Grün, ılık "x"'},
      at: kStartMs + at,
      by: by,
    );

RecordVersion _open(RecordVersion base, RecordVersion a, RecordVersion b) =>
    decideRecord(
          local: Lookup.found(over([base], a)),
          unsent: true,
          base: base,
          sent: const [],
          remote: Lookup.found(over([base], b)),
          remoteMoved: true,
          stamp: const RecordStamp(nowMs: kStartMs + 9000, deviceId: 'phone-0'),
        ).result!
        as RecordVersion;

RecordVersion _sheet(Json payload, {int at = 0, String by = 'phone-0'}) =>
    version('health_day', payload, at: kStartMs + at, by: by);

/// The examples: name, state, format, fields a newer app adds.
List<(String, RecordState, int, Json)> _written() {
  final unknown = RecordVersion.fromMap({
    ..._entry(5).toMap(),
    'payload': {
      ..._entry(5).payload,
      'laterInside': {'n': 1, 'none': null},
    },
    'laterOutside': [1, 2.5, null],
  });
  return [
    ('money entry', _entry(45.5), 2, const {}),
    ('money entry with fields nobody knows yet', unknown, 2, const {}),
    (
      'money entry with two amounts that wait',
      _open(_entry(100), _entry(120, at: 1), _entry(150, at: 2, by: 'phone-1')),
      2,
      const {},
    ),
    (
      'day sheet with two parts that wait',
      _open(
        _sheet({'waterMl': 1000, 'sleepHours': 7}),
        _sheet({'waterMl': 1200, 'sleepHours': 6}, at: 1),
        _sheet({'waterMl': 1500, 'sleepHours': 8.5}, at: 2, by: 'phone-1'),
      ),
      2,
      const {},
    ),
    (
      'deletion of a money entry',
      deletionOf(_entry(45.5), nowMs: kStartMs + 123, deviceId: 'phone-1'),
      2,
      const {},
    ),
    ('money entry of format 3', _entry(7), 3, const {'laterRule': true}),
    (
      'deletion of format 3',
      deletionOf(_entry(7), nowMs: kStartMs + 5, deviceId: 'phone-1'),
      3,
      const {'laterRule': true},
    ),
  ];
}

void main() {
  if (Platform.environment['WRITE_SYNC_ENVELOPES'] == '1') {
    test('write the fixed examples', () async {
      final examples = [
        for (final (name, state, format, more) in _written())
          () async {
            final row = await _row(state, format: format, more: more);
            return {
              'name': name,
              'row': row,
              'aad': [
                for (final c in [
                  'user_id',
                  'record_type',
                  'id',
                  'schema_version',
                  'key_version',
                  'updated_at',
                ])
                  row[c],
              ].join('|'),
              'sealed': {...RecordSeal.write(state), ...more},
              'refusal': format > 2 ? 'updateApp' : null,
            };
          }(),
      ];
      final rows = await Future.wait(examples);
      File(_fixture).writeAsStringSync(
        '${const JsonEncoder.withIndent('  ').convert({'about': 'Encrypted rows of records (L2-230), format 2 and 3, '
            'invented content. Key bytes: (3 * i + 1) % 256 for i in 0..31, a '
            'counter, not a secret. Read by Dart and Rust.', 'examples': rows})}\n',
      );
    });
    return;
  }

  final examples = [
    ...((jsonDecode(File(_fixture).readAsStringSync()) as Json)['examples']!
            as List)
        .cast<Json>(),
  ];

  group('fixed examples', () {
    for (final (name, state, format, more) in _written()) {
      test(name, () async {
        final example = examples.singleWhere((e) => e['name'] == name);
        final row = example['row']! as Json;
        expect(row['schema_version'], format);
        final opened = await EncryptedSyncRowCodec.fromRow(
          row: row,
          keyResolver: (_, _) async => _key,
        );
        // The content stands there as it is written today, 5 as 5.0.
        expect(exactText(opened.payload), exactText(example['sealed']));
        expect(
          exactText(opened.payload),
          exactText({...RecordSeal.write(state), ...more}),
        );
        final read = await _read(row);
        expect(read.refusal?.name, example['refusal']);
        if (format == 2) {
          expect(
            exactText(RecordSeal.write(read.state!)),
            exactText(opened.payload),
          );
          expect(stateJson(read.state), stateJson(state));
        }
      });
    }
  });

  test('unknown fields are kept on both levels, through an edit, a merge and '
      'a choice', () async {
    final RecordVersion v =
        (await _read(await _row(_written()[1].$2))).state! as RecordVersion;
    expect(v.unknown, {
      'laterOutside': [1, 2.5, null],
    });
    const stamp = RecordStamp(nowMs: kStartMs + 50, deviceId: 'phone-0');
    final edited = editedVersion(
      v,
      v.copyWith(payload: {...v.payload, 'amount': 6.0}),
      stamp,
    );
    final other = editedVersion(
      v,
      v.copyWith(payload: {...v.payload, 'amount': 7.0}),
      const RecordStamp(nowMs: kStartMs + 60, deviceId: 'phone-1'),
    );
    final merged = _open(v, edited, other);
    final chosen = chooseSide(
      merged,
      kWholeRecord,
      merged.open[kWholeRecord]!.sides.first,
      stamp,
    );
    for (final x in [edited, merged, ...merged.candidates, chosen]) {
      final back = (await _read(await _row(x))).state! as RecordVersion;
      expect(back.unknown, v.unknown);
      expect(back.payload['laterInside'], {'n': 1, 'none': null});
    }
  });

  test('(4) the deletion of a record is a tombstone of format 2, and only '
      'the seal says that it was a record', () async {
    final base = _entry(45.5);
    final gone = deletionOf(base, nowMs: kStartMs + 1, deviceId: 'phone-0');
    final row = await _row(
      gone,
      format: SyncRecordFormat.deletionFormat('record', 2)!,
    );
    expect(row['record_type'], 'tombstone');
    expect(row['schema_version'], 2);
    expect(jsonEncode(row), isNot(contains('finance')));
    expect(row.values, isNot(contains('record')));
    final read = (await _read(row)).state! as DeletedRecord;
    expect(read.gone, writingsOf(base));
    expect(RecordSeal.write(read)['entityType'], 'record');
    // The tag stands only inside the seal.
    expect(jsonEncode(row), isNot(contains(writingsOf(base).keys.single)));
    // A deletion is written as the row it deletes, never above it.
    expect(SyncRecordFormat.deletionFormat('tracker', 1), 1);
    expect(SyncRecordFormat.deletionFormat('entry', 1), 1);
  });

  test('an older app meets format 3 and keeps the row: it reads nothing, '
      'writes nothing over it and keeps its own version', () async {
    for (final name in ['money entry of format 3', 'deletion of format 3']) {
      final row =
          examples.singleWhere((e) => e['name'] == name)['row']! as Json;
      final before = jsonEncode(row);
      final read = await _read(row);
      expect(read.state, isNull);
      expect(read.refusal, SyncRefusal.updateApp);
      for (final unsent in [true, false]) {
        final d = decideRecord(
          local: Lookup.found(_entry(9)),
          unsent: unsent,
          base: _entry(5),
          sent: const [],
          remote: const Lookup.unreadable(),
          remoteMoved: true,
          stamp: const RecordStamp(nowMs: kStartMs, deviceId: 'phone-0'),
        );
        expect(d.action, RecordAction.hold);
        expect(d.result, isNull);
      }
      expect(jsonEncode(row), before);
    }
    expect(
      SyncRecordFormat.writeFormat('finance_entry', 3, onServer: 3),
      isNull,
    );
    expect(SyncRecordFormat.deletionFormat('record', 3), isNull);
    expect(SyncRecordFormat.deletionFormat('tombstone', 3), isNull);
  });

  test('the sync of today refuses both new rows without an error', () async {
    for (final e in examples) {
      final row = e['row']! as Json;
      expect(
        SyncRecordFormat.classify(
          recordType: row['record_type']! as String,
          schemaVersion: row['schema_version']! as int,
        ),
        SyncRefusal.updateApp,
      );
      await expectLater(
        EncryptedSyncRowCodec.read(row: row, keyResolver: (_, _) async => _key),
        throwsA(
          isA<EncryptedSyncRowException>().having(
            (x) => x.refusal,
            'refusal',
            SyncRefusal.updateApp,
          ),
        ),
      );
    }
    expect(SyncRecordFormat.knownVersions, {
      'tracker': 1,
      'entry': 1,
      'plan': 1,
      'tombstone': 1,
    });
  });

  test('5 and 5.0 are one content, and what stays on the phone is not in the '
      'row', () async {
    final whole = await _row(_entry(5)), point = await _row(_entry(5.0));
    expect(whole['content_hash'], point['content_hash']);
    final document = version('health_document', {
      'title': 'scan',
      'encryptedFilePath': 'files/scan',
    });
    final read = (await _read(await _row(document))).state! as RecordVersion;
    expect(read.payload, {'title': 'scan'});
    expect(contentTextOf(read), contentTextOf(document));
  });

  test('a row put under another id, account, type, format or time is not '
      'read', () async {
    final row = await _row(_entry(5));
    for (final change in <Json>[
      {'id': 'r-2'},
      {'user_id': 'user-fixture-b'},
      {'record_type': 'tombstone'},
      {'schema_version': 1},
      {'updated_at': '2026-09-13T08:30:01.000Z'},
      {'device_id': 'phone-9'},
      {'deleted_at': '2026-09-13T08:30:00.000Z'},
    ]) {
      RecordRead? read;
      try {
        read = await _read({...row, ...change});
      } on EncryptedSyncRowException {
        continue;
      }
      expect(read.state, isNull, reason: '$change');
      expect(read.refusal, SyncRefusal.tryAgain, reason: '$change');
    }
  });
}
