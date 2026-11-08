// LIFE-P0-06 PR-A: yedek/dışa aktarma ve geri yükleme başka sahibin verisini
// taşımaz ve değiştirmez. Gerçek şifreli Hive + bellek-içi Drift; her kayıt
// sentetiktir. Mevcut davranışı sabitler (kod değişmez).
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/data/repositories/hive_today_focus_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final class _Paths extends PathProviderPlatform {
  _Paths(this.documents);
  final Directory documents;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  late AppDatabase db;
  late DriftCaptureCandidateStore candidates;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const focus = HiveTodayFocusStore();
  const a = 'synthetic-owner-a';
  const b = 'synthetic-owner-b';
  final refB = FinanceOwnerRefs.forScope(b);
  final t0 = DateTime(2026, 11, 8, 10);

  CaptureCandidate candidate(String raw, double amount) => CaptureCandidate(
    kind: CandidateKind.receipt,
    raw: raw,
    amount: amount,
    unit: 'tl',
    date: DateTime(2026, 11, 3),
    provenance: SourceProvenance(
      source: CaptureSource.photoOcr,
      createdAt: t0,
      confidence: 1,
    ),
  ).confirm(t0);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_p006a_backup_');
    documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = root.path;
    await HiveService.writeSchemaVersion(4);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    candidates = DriftCaptureCandidateStore(db);

    ScopeService.setCurrentUserId(b);
    await HiveService.writeTracker('b-tracker', {
      'id': 'b-tracker',
      'name': 'B-PRIVATE-TRACKER',
    });
    await focus.write({TodayFocusArea.bills, TodayFocusArea.warranties});
    await HiveService.writeEntitlement({'tier': 'b-private-tier'});
    await candidates.write(candidate('B-PRIVATE-DEKONT', 777), ownerRef: refB);

    ScopeService.setCurrentUserId(a);
    await HiveService.writeTracker('a-tracker', {
      'id': 'a-tracker',
      'name': 'A-OWN-TRACKER',
    });
    await focus.write({TodayFocusArea.appointments});
    await candidates.write(
      candidate('A-OWN-DEKONT', 555),
      ownerRef: FinanceOwnerRefs.forScope(a),
    );
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    DeviceIdService.debugResetCacheForTesting();
    PathProviderPlatform.instance = previousPaths;
    await db.close();
    await Hive.close();
    await root.delete(recursive: true);
  });

  void expectNoOtherOwnerTrace(String text) {
    for (final marker in [
      'B-PRIVATE-TRACKER',
      'B-PRIVATE-DEKONT',
      'b-private-tier',
      'synthetic-owner-b',
      'todayFocusAreas',
      'entitlement',
      'capture_candidates',
    ]) {
      expect(text, isNot(contains(marker)), reason: marker);
    }
  }

  test('A export (map, JSON and file) carries none of B candidates, focus '
      'or meta', () async {
    // Ön koşul: B'nin verisi gerçekten var; A'nın verisi dışa aktarılıyor.
    expect(await candidates.confirmedFor(refB), hasLength(1));
    ScopeService.setCurrentUserId(b);
    expect(await focus.read(), hasLength(2));
    expect(HiveService.readEntitlement(), isNotNull);
    ScopeService.setCurrentUserId(a);
    expect(await focus.read(), {TodayFocusArea.appointments});

    final map = await HiveService.exportBackupMap();
    final json = await HiveService.exportBackupJson();
    final path = await HiveService.exportBackupToFile();
    final fileText = await File(path).readAsString();

    expect(jsonEncode(map['data']), contains('A-OWN-TRACKER'));
    expect(json, contains('A-OWN-TRACKER'));
    expect(fileText, contains('A-OWN-TRACKER'));
    for (final text in [jsonEncode(map), json, fileText]) {
      expectNoOtherOwnerTrace(text);
    }
    // Sabitlenen sınır (ADR-0002): A'nın kendi adayı da yedekte yoktur.
    expect(json, isNot(contains('A-OWN-DEKONT')));
    expect(
      (map['data'] as Map).keys,
      unorderedEquals([
        'categories',
        'entries',
        'plans',
        'journal',
        'tombstones',
      ]),
    );
  });

  test('restore as A leaves B meta slice, entitlement and candidates '
      'untouched, even when the file carries meta of its own', () async {
    ScopeService.setCurrentUserId(b);
    final bMetaBefore = jsonEncode(HiveService.readScopedMeta());
    expect(bMetaBefore, contains('todayFocusAreas'));
    expect(bMetaBefore, contains('b-private-tier'));
    final bFocusBefore = await focus.read();
    ScopeService.setCurrentUserId(a);
    final aMetaBefore = jsonEncode(HiveService.readScopedMeta());
    final deviceMetaBefore = HiveService.readAppMeta()!['deviceId'];

    // Yedek dosyası kendi meta/odak/yetki içeriğini taşımaya çalışıyor.
    final json = jsonEncode({
      'meta': {
        'schemaVersion': 4,
        'todayFocusAreas': ['bills'],
        'entitlement': {'tier': 'injected'},
        'scopes': {
          b: {
            'todayFocusAreas': ['appointments'],
            'entitlement': {'tier': 'injected'},
          },
        },
      },
      'data': {
        'categories': [
          {'id': 'imported-tracker', 'name': 'Synthetic imported tracker'},
        ],
        'entries': <Object?>[],
        'plans': <Object?>[],
        'journal': <Object?>[],
        'tombstones': <Object?>[],
        'scopes': {
          b: {
            'todayFocusAreas': ['appointments'],
          },
        },
      },
    });
    await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);

    // Geri yükleme gerçekten çalıştı (A'nın tracker'ı yedekten geldi).
    expect(HiveService.readTrackers().map((t) => t['id']), [
      'imported-tracker',
    ]);
    expect(jsonEncode(HiveService.readScopedMeta()), aMetaBefore);
    expect(await focus.read(), {TodayFocusArea.appointments});
    expect(HiveService.readAppMeta()!['deviceId'], deviceMetaBefore);

    ScopeService.setCurrentUserId(b);
    expect(jsonEncode(HiveService.readScopedMeta()), bMetaBefore);
    expect(await focus.read(), bFocusBefore);
    expect(HiveService.readEntitlement(), {'tier': 'b-private-tier'});
    expect(HiveService.readTrackers().map((t) => t['id']), ['b-tracker']);
    expect((await candidates.confirmedFor(refB)).map((c) => c.raw), [
      'B-PRIVATE-DEKONT',
    ]);
    expect(jsonEncode(HiveService.readAppMeta()), isNot(contains('injected')));
  });
}
