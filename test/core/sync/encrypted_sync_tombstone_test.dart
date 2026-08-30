import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;
  final testKey = List<int>.generate(32, (i) => (i * 11 + 3) % 256);

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_sync_tombstone_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
    await HiveService.initForTesting(tempDir.path);
    ScopeService.setCurrentUserId('user-1');
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  DecryptedSyncRecord record({
    required String recordType,
    required String id,
    required int updatedAtMs,
    required String deviceId,
    required Map<String, dynamic> payload,
    int? deletedAtMs,
  }) {
    return DecryptedSyncRecord(
      meta: EncryptedSyncRecordMeta(
        id: id,
        userId: 'user-1',
        recordType: recordType,
        schemaVersion: 1,
        keyVersion: 1,
        deviceId: deviceId,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          updatedAtMs,
          isUtc: true,
        ),
        deletedAt: deletedAtMs == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(deletedAtMs, isUtc: true),
      ),
      payload: payload,
    );
  }

  Map<String, dynamic> plan({
    required String id,
    required int updatedAtMs,
    required String deviceId,
    String title = 'Plan',
  }) => <String, dynamic>{
    'id': id,
    'trackerId': 'tracker-1',
    'cadence': 'daily',
    'title': title,
    'body': null,
    'deviceId': deviceId,
    'createdAtEpochMs': 1,
    'updatedAtEpochMs': updatedAtMs,
  };

  Map<String, dynamic> tombstone({
    required String id,
    required String entityType,
    required int deletedAtMs,
    required String deviceId,
  }) => <String, dynamic>{
    'id': id,
    'entityType': entityType,
    'deletedAtEpochMs': deletedAtMs,
    'deviceId': deviceId,
  };

  group('Hive tombstone timestamp primitive', () {
    test(
      'stores only validated fields and preserves the original timestamp',
      () async {
        final accepted = await HiveService.writeTombstoneRaw(<String, dynamic>{
          ...tombstone(
            id: 'entry-1',
            entityType: 'tracker_entry',
            deletedAtMs: 123,
            deviceId: 'device-a',
          ),
          'untrusted': 'must-not-survive',
        });

        expect(accepted, isTrue);
        expect(HiveService.readTombstone('entry-1'), <String, dynamic>{
          'id': 'entry-1',
          'entityType': 'tracker_entry',
          'deletedAtEpochMs': 123,
          'deviceId': 'device-a',
        });
      },
    );
  });

  group('encrypted plan/tombstone apply', () {
    test(
      'production delete authors a tombstone before stale encrypted replay',
      () async {
        const planId = 'production-plan';
        final stalePlan = plan(
          id: planId,
          updatedAtMs: 100,
          deviceId: 'device-old',
        );
        await HiveService.writeTrackerPlan(planId, stalePlan);

        final beforeDelete = DateTime.now().millisecondsSinceEpoch;
        await TrackerPlanWriter.deletePlan(planId);
        final afterDelete = DateTime.now().millisecondsSinceEpoch;

        final authoredTombstone = HiveService.readTombstone(planId);
        expect(HiveService.readTrackerPlan(planId), isNull);
        expect(authoredTombstone, isNotNull);
        expect(authoredTombstone!['id'], planId);
        expect(authoredTombstone['entityType'], 'tracker_plan');
        expect(authoredTombstone['deviceId'], isNotEmpty);
        expect(
          authoredTombstone['deletedAtEpochMs'] as int,
          inInclusiveRange(beforeDelete, afterDelete),
        );

        await SyncService.applyRemoteEncryptedPlanForTesting(
          record(
            recordType: 'plan',
            id: planId,
            updatedAtMs: 100,
            deviceId: 'device-old',
            payload: stalePlan,
          ),
        );

        expect(HiveService.readTrackerPlan(planId), isNull);
        expect(HiveService.readTombstone(planId), authoredTombstone);
      },
    );

    test(
      'production delete tombstone dominates a future-dated live plan',
      () async {
        const planId = 'future-dated-production-plan';
        final futureUpdatedAt =
            DateTime.now().toUtc().millisecondsSinceEpoch + 60000;
        final futurePlan = plan(
          id: planId,
          updatedAtMs: futureUpdatedAt,
          deviceId: 'device-with-clock-skew',
        );
        await HiveService.writeTrackerPlan(planId, futurePlan);

        await TrackerPlanWriter.deletePlan(planId);

        final authoredTombstone = HiveService.readTombstone(planId)!;
        expect(
          authoredTombstone['deletedAtEpochMs'] as int,
          greaterThan(futureUpdatedAt),
        );

        await SyncService.applyRemoteEncryptedPlanForTesting(
          record(
            recordType: 'plan',
            id: planId,
            updatedAtMs: futureUpdatedAt,
            deviceId: 'device-with-clock-skew',
            payload: futurePlan,
          ),
        );

        expect(HiveService.readTrackerPlan(planId), isNull);
        expect(HiveService.readTombstone(planId), authoredTombstone);
      },
    );

    test('tombstone persistence failure preserves the live plan', () async {
      const planId = 'plan-write-failure';
      final livePlan = plan(id: planId, updatedAtMs: 100, deviceId: 'device-a');
      await HiveService.writeTrackerPlan(planId, livePlan);
      await Hive.box<Map>('lifeos_tombstones').close();

      await expectLater(
        TrackerPlanWriter.deletePlan(planId),
        throwsA(isA<HiveError>()),
      );

      expect(HiveService.readTrackerPlan(planId), livePlan);
    });

    test('plan keeps its stable identity and timestamp', () async {
      final payload = plan(
        id: 'plan-1',
        updatedAtMs: 200,
        deviceId: 'device-a',
      );

      await SyncService.applyRemoteEncryptedPlanForTesting(
        record(
          recordType: 'plan',
          id: 'plan-1',
          updatedAtMs: 200,
          deviceId: 'device-a',
          payload: payload,
        ),
      );

      expect(HiveService.readTrackerPlan('plan-1'), payload);
    });

    test('stale plan cannot resurrect through a newer tombstone', () async {
      await HiveService.writeTombstoneRaw(
        tombstone(
          id: 'plan-1',
          entityType: 'tracker_plan',
          deletedAtMs: 300,
          deviceId: 'device-b',
        ),
      );

      await SyncService.applyRemoteEncryptedPlanForTesting(
        record(
          recordType: 'plan',
          id: 'plan-1',
          updatedAtMs: 200,
          deviceId: 'device-a',
          payload: plan(id: 'plan-1', updatedAtMs: 200, deviceId: 'device-a'),
        ),
      );

      expect(HiveService.readTrackerPlan('plan-1'), isNull);
      expect(HiveService.readTombstone('plan-1'), isNotNull);
    });

    test('only a genuinely newer plan supersedes a tombstone', () async {
      await HiveService.writeTombstoneRaw(
        tombstone(
          id: 'plan-1',
          entityType: 'tracker_plan',
          deletedAtMs: 200,
          deviceId: 'device-a',
        ),
      );
      final resurrected = plan(
        id: 'plan-1',
        updatedAtMs: 300,
        deviceId: 'device-b',
        title: 'New plan',
      );

      await SyncService.applyRemoteEncryptedPlanForTesting(
        record(
          recordType: 'plan',
          id: 'plan-1',
          updatedAtMs: 300,
          deviceId: 'device-b',
          payload: resurrected,
        ),
      );

      expect(HiveService.readTrackerPlan('plan-1'), resurrected);
      expect(HiveService.readTombstone('plan-1'), isNull);
    });

    test(
      'remote tombstone keeps its original timestamp/device without restamp',
      () async {
        await HiveService.writeTrackerPlan(
          'plan-1',
          plan(id: 'plan-1', updatedAtMs: 100, deviceId: 'device-a'),
        );
        final deleted = tombstone(
          id: 'plan-1',
          entityType: 'tracker_plan',
          deletedAtMs: 123,
          deviceId: 'remote-device',
        );

        await SyncService.applyRemoteEncryptedTombstoneForTesting(
          record(
            recordType: 'tombstone',
            id: 'plan-1',
            updatedAtMs: 123,
            deletedAtMs: 123,
            deviceId: 'remote-device',
            payload: deleted,
          ),
        );

        expect(HiveService.readTrackerPlan('plan-1'), isNull);
        expect(HiveService.readTombstone('plan-1'), deleted);
      },
    );

    test('stale tombstone cannot delete a newer entry', () async {
      await HiveService.writeTrackerEntry('entry-1', <String, dynamic>{
        'id': 'entry-1',
        'trackerId': 'tracker-1',
        'updatedAtEpochMs': 300,
        'deviceId': 'device-b',
      });
      final stale = tombstone(
        id: 'entry-1',
        entityType: 'tracker_entry',
        deletedAtMs: 200,
        deviceId: 'device-a',
      );

      await SyncService.applyRemoteEncryptedTombstoneForTesting(
        record(
          recordType: 'tombstone',
          id: 'entry-1',
          updatedAtMs: 200,
          deletedAtMs: 200,
          deviceId: 'device-a',
          payload: stale,
        ),
      );

      expect(HiveService.readEntry('entry-1'), isNotNull);
      expect(HiveService.readTombstone('entry-1'), isNull);
    });

    test('tombstone dispatch deletes tracker and entry records', () async {
      await HiveService.writeTracker('tracker-1', <String, dynamic>{
        'id': 'tracker-1',
        'updatedAtEpochMs': 100,
        'deviceId': 'device-a',
      });
      await HiveService.writeTrackerEntry('entry-1', <String, dynamic>{
        'id': 'entry-1',
        'trackerId': 'tracker-1',
        'updatedAtEpochMs': 100,
        'deviceId': 'device-a',
      });

      for (final item in <(String, String)>[
        ('tracker-1', 'tracker'),
        ('entry-1', 'tracker_entry'),
      ]) {
        final payload = tombstone(
          id: item.$1,
          entityType: item.$2,
          deletedAtMs: 200,
          deviceId: 'device-b',
        );
        await SyncService.applyRemoteEncryptedTombstoneForTesting(
          record(
            recordType: 'tombstone',
            id: item.$1,
            updatedAtMs: 200,
            deletedAtMs: 200,
            deviceId: 'device-b',
            payload: payload,
          ),
        );
      }

      expect(HiveService.readTracker('tracker-1'), isNull);
      expect(HiveService.readEntry('entry-1'), isNull);
    });
  });
}
