// L2-126: iki cihazın değiştirdiği girdi, gerçek şifreli çekiş üzerinden.
// Daha yeni sürüm bütünüyle geçerlidir; kısaltılan, boşaltılan ya da etiketi
// kaldırılan kayıt geri gelmez, kaybeden sürüm çakışma kayıtlarında durur.
import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';
import 'package:lifeos/core/sync/erasure_read_place.dart';
import 'package:lifeos/core/sync/sync_offline_guard.dart';
import 'package:lifeos/core/sync/sync_record_format.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../support/encrypted_sync_server.dart';

typedef Row = Map<String, dynamic>;

const _here = 'device-m';
const _content = [
  'valueNum',
  'valueText',
  'note',
  'meta',
  'isDeleted',
  'updatedAtEpochMs',
  'deviceId',
  'createdAtEpochMs',
];

void main() {
  setUpAll(() => SyncService.debugCloudSyncAvailableOverride = true);
  tearDownAll(() => SyncService.debugCloudSyncAvailableOverride = null);
  TestWidgetsFlutterBinding.ensureInitialized();

  final keyBytes = List<int>.generate(32, (i) => (i * 7 + 1) % 256);
  late Directory fixture;
  late SupabaseClient client;
  late List<Row> uploads;

  /// Sunucunun şu an döndürdüğü şifreli satırlar.
  late List<Row> served;

  /// Gönderim anında sunucuda duran satır; yoksa null.
  Row? atPush;

  /// Sunucunun onayladığı kalıcı silmeler.
  late List<Row> erased;

  /// Satırların henüz görünmediği okuma sayısı: silme denetimi iki kez okur.
  late int hiddenReads;

  /// Eşitleme başarılı olunca imleç buraya, yani bütün sürümlerin ötesine gider.
  late int now;

  setUp(() async {
    now = DateTime.now().millisecondsSinceEpoch;
    uploads = [];
    served = [];
    erased = [];
    atPush = null;
    hiddenReads = 0;
    fixture = await Directory.systemTemp.createTemp('lifeos_entry_conflict_');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': _here,
      'lifeos_sync_key_active_version_user-a': '1',
      'lifeos_sync_key_v1_user-a': base64Encode(keyBytes),
    });
    SyncKeyService.setStorage(const FlutterSecureStorage());
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 19 + 5) % 256)),
    );
    ScopeService.setCurrentUserId('user-a');
    client = SupabaseClient(
      'https://lifeos-conflict-fixture.invalid',
      'fixture-publishable-key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        final id = request.url.queryParameters['id'];
        Object? body = const <Object>[];
        if (request.url.pathSegments.last == 'erase_tracker_records') {
          body = true;
        } else if (request.url.pathSegments.last == 'tracker_erasure_markers') {
          body = id == null ? erased : const <Object>[];
        } else if (request.method == 'POST' &&
            request.url.pathSegments.last == kEncryptedSyncTable) {
          final sent = jsonDecode(request.body);
          uploads.addAll([
            for (final row in sent is List ? sent : [sent])
              Row.from(row as Map),
          ]);
        } else if (request.method == 'PATCH') {
          uploads.add(Row.from(jsonDecode(request.body) as Map));
          body = [
            {'id': atPush!['id']},
          ];
        } else if (id != null && id.startsWith('eq.')) {
          // Only the row of the asked id (L2-127: two records in one push).
          body = atPush == null || id != 'eq.${atPush!['id']}'
              ? const <Object>[]
              : numbered([atPush!]);
        } else if (request.method == 'GET' &&
            id == null &&
            request.url.pathSegments.last == kEncryptedSyncTable) {
          // Çekim sunucu sırasıyla, silme denetimi kimlikle okur.
          final after = request.url.queryParameters['change_seq'];
          // Which number is the highest is asked between those two reads.
          final hidden = request.url.queryParameters['select'] == 'change_seq'
              ? hiddenReads > 0
              : after == null
              ? hiddenReads-- > 0
              : after != 'gt.0';
          body = hidden ? const <Object>[] : numbered(served);
        }
        return http.Response(
          jsonEncode(body),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }),
    );
    String encode(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    await client.auth.recoverSession(
      jsonEncode(
        Session(
          accessToken:
              '${encode({'alg': 'HS256'})}.'
              '${encode({'sub': 'user-a', 'exp': now ~/ 1000 + 7200})}.'
              'fixture-signature',
          refreshToken: 'fixture-refresh',
          tokenType: 'bearer',
          user: const User(
            id: 'user-a',
            appMetadata: {},
            userMetadata: {},
            aud: 'authenticated',
            createdAt: '2026-09-13T00:00:00Z',
          ),
        ).toJson(),
      ),
    );
    SyncService.clientForTesting = client;
  });

  tearDown(() async {
    SyncService.stopBackground();
    SyncService.clientForTesting = null;
    await client.dispose();
    ScopeService.setCurrentUserId(null);
    DeviceIdService.debugResetCacheForTesting();
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  /// [at]: [now]'a göre, ms.
  Row version(
    int at, {
    String id = 'e1',
    String device = 'device-z',
    double? value = 4,
    String? note = 'Migraine after lunch',
    List<String>? tags = const ['head', 'lunch'],
    bool deleted = false,
  }) => {
    'id': id,
    'trackerId': 't1',
    'occurredAtEpochMs': now - 9000000,
    'entryDateEpochMs': now - 9000000,
    'valueNum': value,
    'valueBool': null,
    'valueText': null,
    'note': note,
    'meta': {'source': 'manual', 'tags': ?tags},
    'createdAtEpochMs': now - 9000000,
    'updatedAtEpochMs': now + at,
    'deviceId': device,
    'isDeleted': deleted,
  };

  Future<void> have(Row row, {bool unsent = false}) =>
      HiveService.writeTrackerEntry(
        row['id'] as String,
        row,
        pendingSync: unsent,
        locallyCreated: false,
      );

  Future<void> cursor(int at) => HiveService.updateScopedMeta({
    'syncEnabled': true,
    'syncStatus': 'idle',
    'encryptedSyncEnabled': true,
    'lastSyncUserId': 'user-a',
    'lastSyncAtEpochMs': now + at,
    // An encrypted run ended here: no copies of an older app are left (L2-133).
    kSyncRunAtMetaKey: now + at,
  });

  Future<Row> sealed(
    Row row, {
    String? by,
    String type = 'entry',
    int format = 1,
  }) => EncryptedSyncRowCodec.toRow(
    payload: row,
    key: SecretKey(keyBytes),
    context: SyncRecordContext(
      userId: 'user-a',
      recordType: type,
      id: row['id'] as String,
      schemaVersion: format,
      keyVersion: 1,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row['updatedAtEpochMs'] as int,
        isUtc: true,
      ),
    ),
    deviceId: by ?? row['deviceId'] as String,
  );

  /// [by]: satırı gönderen cihaz; kaydın kendisinde yazılı olmayabilir.
  Future<void> pull(Row row, {String? by}) async {
    served = [await sealed(row, by: by)];
    await SyncService.syncNow();
    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
  }

  Row stored([String id = 'e1']) {
    final row = HiveService.readEntry(id)!;
    return {for (final key in _content) key: row[key]};
  }

  Row content(Row row) => {for (final key in _content) key: row[key]};

  Future<Row> lastUpload() async => (await EncryptedSyncRowCodec.fromRow(
    row: uploads.last,
    keyResolver: SyncKeyService.getKeyForVersion,
  )).payload;

  final edits = <String, Row Function(int at, String device)>{
    'kısaltılan not': (at, d) => version(at, device: d, note: 'Migraine'),
    'silinen not': (at, d) => version(at, device: d, note: null),
    'silinen değer': (at, d) => version(at, device: d, value: null),
    'kaldırılan etiket': (at, d) => version(at, device: d, tags: ['head']),
    'bütün etiketler': (at, d) => version(at, device: d, tags: null),
  };
  for (final MapEntry(key: name, value: edit) in edits.entries) {
    test('$name: burada düzenlendi, sunucudaki eski kopya geri '
        'getirmez', () async {
      await cursor(-5000);
      await have(edit(-1000, _here), unsent: true);
      await pull(version(-60000));
      expect(stored(), content(edit(-1000, _here)));
      expect(await lastUpload(), edit(-1000, _here));
    });

    test('$name: öbür cihazda düzenlendi, buradaki eski kopya geri '
        'getirmez', () async {
      await cursor(-5000);
      await have(version(-60000));
      await pull(edit(-1000, 'device-z'));
      expect(stored(), content(edit(-1000, 'device-z')));
      expect(uploads, isEmpty, reason: 'the pulled version is not sent back');
    });
  }

  test('iki taraf da değiştirdi: yenisi kalır, kaybeden metin çakışma '
      'kaydında durur', () async {
    await cursor(-50000);
    final mine = version(-3000, device: _here, note: 'Took the blue pill');
    await have(mine, unsent: true);
    final theirs = version(-1000, note: 'Migraine', tags: null);
    await pull(theirs);
    expect(stored(), content(theirs));
    final audit = HiveService.readConflictAudits().single;
    expect(audit['needsReview'], isTrue);
    expect((audit['localSnapshot'] as Map)['note'], 'Took the blue pill');
    expect((audit['remoteSnapshot'] as Map)['note'], 'Migraine');
  });

  test('yalnız öbür taraf değiştirdi: incelemeye düşmez', () async {
    await cursor(-5000);
    await have(version(-60000));
    await pull(version(-1000, note: 'Migraine'));
    expect(HiveService.readConflictAudits().single['needsReview'], isFalse);
  });

  for (final device in ['device-a', 'device-z']) {
    test('burada silinen kayıt daha yeni canlı sürümle karşılaşır: sonuç '
        'imleç ilerleyince değişmez, öbür cihaz=$device', () async {
      await cursor(-50000);
      await have(version(-3000, device: _here, deleted: true), unsent: true);
      final live = version(-1000, device: device, note: 'Migraine');
      await pull(live);
      final first = stored();
      expect(first, content(live));
      for (var i = 0; i < 3; i++) {
        await pull(live);
      }
      expect(stored(), first);
      expect(HiveService.readConflictAudits().single['needsReview'], isTrue);
    });
  }

  test(
    'geri alınan silme: sunucudaki eski silme kaydı yeniden silmez',
    () async {
      await cursor(-50000);
      final restored = version(-1000, device: _here);
      await have(restored, unsent: true);
      await pull(version(-3000, deleted: true));
      expect(stored(), content(restored));
      expect((await lastUpload())['isDeleted'], isFalse);
    },
  );

  test(
    'silmeden önceki düzenleme sonradan gelince kayıt geri gelmez',
    () async {
      await cursor(-50000);
      final deleted = version(-1000, device: _here, deleted: true);
      await have(deleted, unsent: true);
      await pull(version(-3000, note: 'Older edit'));
      expect(stored(), content(deleted));
    },
  );

  test('kalıcı silinen kayda düzenleme, eski kopya ya da geri alma '
      'gelir: kayıt yok kalır', () async {
    const gone = '11000000-0000-4000-8000-000000000001';
    await have(version(-3000, id: gone));
    await HiveService.writePermanentErasures({gone: 'entry'});
    await HiveService.deleteTrackerEntry(gone);
    erased = [
      {
        'user_id': 'user-a',
        'id': gone,
        'entity_type': 'entry',
        'deleted_at': '2026-09-13T00:00:00Z',
      },
    ];
    for (final (i, row) in [
      version(-1000, id: gone, note: 'Edit'),
      version(-60000, id: gone),
      version(3600000, id: gone, note: 'Undo'),
    ].indexed) {
      await cursor(-70000);
      // Yanındaki kayıt yazılır: çekiş gerçekten bu satırlara ulaştı.
      final beside = version(-1000, id: 'beside$i');
      served = [await sealed(row), await sealed(beside)];
      hiddenReads = 2;
      // The numbers of this server begin again in each round.
      await HiveService.updateScopedMeta({kErasureReadPlaceMetaKey: null});
      await SyncService.syncNow();
      expect(stored('beside$i'), content(beside));
      expect(HiveService.readEntry(gone), isNull);
      expect(uploads.where((row) => row['id'] == gone), isEmpty);
    }
  });

  test('yazarı yazılmamış eski kayıtlar, eşit zaman: sunucudaki satırın '
      'cihazı sayılır, iki cihaz ayrı kalmaz', () async {
    await cursor(-50000);
    await have({...version(-3000, note: 'Yours'), 'deviceId': null});
    await pull({
      ...version(-3000, note: 'Mine'),
      'deviceId': null,
    }, by: 'device-z');
    expect(stored(), content(version(-3000, note: 'Mine')));
    final audit = HiveService.readConflictAudits().single;
    expect((audit['localSnapshot'] as Map)['note'], 'Yours');
  });

  test('yazarı yazılmamış plan: sunucudaki satırın cihazı sayılır, '
      'plan alınır', () async {
    await cursor(-50000);
    final plan = {
      'id': 'p1',
      'trackerId': 't1',
      'cadence': 'daily',
      'title': 'Morning pill',
      'body': null,
      'deviceId': null,
      'createdAtEpochMs': now - 9000,
      'updatedAtEpochMs': now - 3000,
    };
    served = [atPush = await sealed(plan, by: 'device-z', type: 'plan')];
    await SyncService.syncNow();
    expect(HiveService.readTrackerPlans(), [
      {...plan, 'deviceId': 'device-z'},
    ]);
    expect(HiveService.readScopedMeta()['syncStatus'], 'success');
    expect(uploads, isEmpty);
  });

  for (final device in ['device-a', 'device-z']) {
    test('yazarı yazılmamış takip iki cihazda: eşitleme takılmaz, '
        'öbür cihaz=$device', () async {
      final tracker = Tracker.fromMap({
        'id': 't1',
        'title': 'Migraine',
        'valueType': 'number',
        'createdAtEpochMs': now - 9000,
        'updatedAtEpochMs': now - 3000,
      }).toMap();
      await HiveService.writeTracker('t1', tracker);
      // Yerel hedef ve sabitleme gönderilmez.
      final sent = Row.from(tracker)
        ..remove('pinnedRank')
        ..remove('targetValue')
        ..remove('targetDirection')
        ..remove('aggregation');
      served = [atPush = await sealed(sent, by: device, type: 'tracker')];
      for (var i = 0; i < 2; i++) {
        await cursor(-50000);
        await SyncService.syncNow();
        expect(HiveService.readScopedMeta()['syncStatus'], 'success');
      }
      expect(HiveService.readTracker('t1')!['deviceId'], device);
      expect(uploads, isEmpty);
    });
  }

  test('gönderim anında sunucuda daha yeni sürüm var: üstüne yazılmaz, '
      'sonraki çekişte alınır', () async {
    await cursor(-50000);
    final mine = version(-2000, device: _here, note: 'Took the blue pill');
    final theirs = version(-1000, note: 'Migraine');
    await have(mine, unsent: true);
    served = [await sealed(version(-3000))];
    atPush = await sealed(theirs);
    await SyncService.syncNow();
    expect(uploads, isEmpty);
    expect(stored(), content(mine));
    expect(HiveService.readScopedMeta()['syncStatus'], isNot('success'));
    await pull(theirs);
    expect(stored(), content(theirs));
    expect(uploads, isEmpty);
    expect(
      HiveService.readConflictAudits().map(
        (audit) => (audit['localSnapshot'] as Map)['note'],
      ),
      contains('Took the blue pill'),
    );
  });

  test(
    'gönderim anında sunucuda eski sürüm var: yenisi yerine geçer',
    () async {
      await cursor(-50000);
      final mine = version(-1000, device: _here, note: 'Migraine');
      await have(mine, unsent: true);
      atPush = await sealed(version(-3000));
      await pull(version(-3000));
      expect(await lastUpload(), mine);
    },
  );

  test('eşit zaman, imleç ileride: kaybeden metin yine çakışma '
      'kaydında durur', () async {
    await cursor(-1000);
    await have(version(-3000, device: _here, note: 'Took the blue pill'));
    await pull(version(-3000, note: 'Migraine'));
    expect(stored()['note'], 'Migraine');
    final audit = HiveService.readConflictAudits().single;
    expect((audit['localSnapshot'] as Map)['note'], 'Took the blue pill');
  });

  test('aynı eski kopya yine gelir: ikinci çakışma kaydı açılmaz', () async {
    await have(version(-1000, device: _here));
    for (var i = 0; i < 3; i++) {
      await cursor(-50000);
      await pull(version(-3000, note: 'Older'));
      expect(HiveService.readConflictAudits(), hasLength(1));
    }
    await cursor(-50000);
    await pull(version(-2000, note: 'Another'));
    final audits = HiveService.readConflictAudits();
    expect(audits, hasLength(2));
    // L2-132: the log names only the ones to look at, each once.
    expect(
      HiveService.getRecentLogs(
        200,
      ).where((log) => log['message'] == 'Conflict detected'),
      hasLength(audits.where((a) => a['needsReview'] == true).length),
    );
    expect(audits.any((a) => a['needsReview'] == true), isTrue);
  });

  for (final (name, times) in [
    ('eşit zaman', [-3000, -3000, -3000]),
    ('yanlış saat', [-3000, 86400000, -86400000]),
  ]) {
    test('üç yazar, her sıra, $name: aynı kayıt', () async {
      await cursor(-50000);
      List<Row> versions(String id) => [
        version(times[0], id: id, device: 'device-a', note: 'Long first text'),
        version(times[1], id: id, device: _here, note: 'Long', tags: ['x']),
        version(times[2], id: id, note: null, value: null, tags: ['y']),
      ];
      final results = <String, Row>{};
      for (final order in const [
        [0, 1, 2], [0, 2, 1], [1, 0, 2], //
        [1, 2, 0], [2, 0, 1], [2, 1, 0],
      ]) {
        final id = 'e${order.join()}';
        final all = versions(id);
        for (final i in [...order, ...order, order.first]) {
          await cursor(-50000);
          await pull(all[i]);
        }
        results[id] = stored(id);
      }
      final winner = name == 'eşit zaman' ? 2 : 1;
      for (final MapEntry(:key, :value) in results.entries) {
        expect(value, content(versions(key)[winner]), reason: key);
      }
      // 42 gerçek çekiş: yüklü makinede olağan süreyi aşar.
    }, timeout: const Timeout.factor(4));
  }

  // L2-127: fields of a newer app and records of a newer format.
  group('unknown is kept', () {
    const mood = {'word': 'calm', 'scale': 2};

    Future<Row> opened(Row upload) async =>
        (await EncryptedSyncRowCodec.fromRow(
          row: {...upload, 'deleted_at': upload['deleted_at']},
          keyResolver: (_, _) async => SecretKey(keyBytes),
        )).payload;

    test('pull, local save, edit and send keep a field this app does not '
        'know', () async {
      await cursor(-50000);
      final theirs = {...version(-3000), 'mood': mood};
      await pull(theirs);
      expect(HiveService.readEntry('e1')![SyncRecordFormat.unknownKey], {
        'mood': mood,
      });
      expect(stored(), content(theirs));

      // The person edits the entry here: the model's map, no kept part.
      final edit = {...version(-1000, device: _here, note: 'Edited here')};
      await TrackerEntryGateWriter.write(
        'e1',
        edit,
        op: WriteOp.update,
        pendingSync: true,
      );
      expect(HiveService.readEntry('e1')!['note'], 'Edited here');
      expect(HiveService.readEntry('e1')![SyncRecordFormat.unknownKey], {
        'mood': mood,
      });

      served = [];
      uploads.clear();
      atPush = await sealed(theirs);
      await cursor(-2000);
      await SyncService.syncNow();
      final sent = uploads.where((row) => row['id'] == 'e1').toList();
      expect(sent, hasLength(1));
      final payload = await opened(sent.single);
      expect(payload['mood'], mood);
      expect(payload['note'], 'Edited here');
      expect(payload.containsKey(SyncRecordFormat.unknownKey), isFalse);
    });

    test('an older copy at equal time and author never removes the field on '
        'the server, and takes it back', () async {
      await cursor(-50000);
      final full = {...version(-3000), 'mood': mood};
      // What an app that dropped the field holds: same time, same author.
      await have(version(-3000), unsent: true);
      served = [await sealed(full)];
      atPush = served.single;
      await SyncService.syncNow();
      expect(uploads.where((row) => row['id'] == 'e1'), isEmpty);
      expect(HiveService.readEntry('e1')![SyncRecordFormat.unknownKey], {
        'mood': mood,
      });
    });

    test('the same at equal time and author, the field kept here: it stays '
        'and goes to the server', () async {
      await cursor(-50000);
      await have({
        ...version(-3000),
        SyncRecordFormat.unknownKey: {'mood': mood},
      }, unsent: true);
      served = [await sealed(version(-3000))];
      atPush = served.single;
      await SyncService.syncNow();
      expect(HiveService.readEntry('e1')![SyncRecordFormat.unknownKey], {
        'mood': mood,
      });
      final sent = uploads.where((row) => row['id'] == 'e1').toList();
      expect(sent, isNotEmpty);
      expect((await opened(sent.last))['mood'], mood);
    });

    test('a newer format is neither applied nor written over', () async {
      await cursor(-50000);
      final mine = version(-1000, device: _here, note: 'Mine, unsent');
      await have(mine, unsent: true);
      // Sent after it: the refusal stops this record only.
      await have(version(-900, id: 'e2', device: _here), unsent: true);
      final newer = await sealed(version(-500, note: 'Newer app'), format: 2);
      served = [newer];
      atPush = newer;
      await SyncService.syncNow();
      expect(stored(), content(mine));
      expect(uploads.where((row) => row['id'] == 'e1'), isEmpty);
      expect(uploads.where((row) => row['id'] == 'e2'), isNotEmpty);
      expect(HiveService.readScopedMeta()['syncStatus'], isNot('success'));
    });

    test('a kind this app does not know is not applied and stops nothing '
        'else', () async {
      await cursor(-50000);
      final beside = version(-1000, id: 'beside');
      served = [
        await sealed({
          'id': 'j1',
          'text': 'Later kind',
          'updatedAtEpochMs': now - 1000,
          'deviceId': 'device-z',
        }, type: 'journal'),
        await sealed(beside),
      ];
      await SyncService.syncNow();
      expect(stored('beside'), content(beside));
      expect(HiveService.readEntry('j1'), isNull);
      expect(uploads.where((row) => row['id'] == 'j1'), isEmpty);
    });
  });
}
