// LIFE-P0-06 PR-B — yedek sınırları: capture_candidates kapsam dışı (ADR-0002)
// ve aynı saniyede alınan iki yedek. Yalnız MEVCUT davranışı sabitler.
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
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

final class _FixturePaths extends PathProviderPlatform {
  _FixturePaths(this.documents);
  final Directory documents;

  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
}

const _secretRaw = 'KAPSAM-DISI-ADAY-METNI-42';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory documents;
  late PathProviderPlatform previousPaths;
  late AppDatabase db;
  late DriftCaptureCandidateStore store;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));
  const ownerA = 'synthetic-owner-a';
  const ownerB = 'synthetic-owner-b';

  Future<int> candidateRows() async =>
      (await db
              .customSelect('SELECT COUNT(*) AS n FROM capture_candidates')
              .getSingle())
          .read<int>('n');

  Future<List<File>> backupFiles() async =>
      (await Directory(
            '${documents.path}/lifeos_backups',
          ).list(recursive: true, followLinks: false).toList())
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList();

  setUp(() async {
    root = await Directory.systemTemp.createTemp('lifeos_p006b_scope_');
    documents = await Directory('${root.path}/documents').create();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FixturePaths(documents);
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'synthetic-p006b-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${root.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(ownerA);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = root.path;
    await HiveService.writeSchemaVersion(4);
    await HiveService.writeTracker('a-tracker', {
      'id': 'a-tracker',
      'name': 'Synthetic A tracker',
    });
    db = AppDatabase.forTesting(NativeDatabase.memory());
    store = DriftCaptureCandidateStore(db);
  });

  tearDown(() async {
    await db.close();
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    DeviceIdService.debugResetCacheForTesting();
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await root.delete(recursive: true);
  });

  test(
    'bilinen sınır: ADR-0002 — adaylar yedeğe dahil değil (yedek '
    "haritası/JSON'u/dosyası aday içermez; B'ye restore aday getirmez)",
    () async {
      final t0 = DateTime(2026, 11, 8, 10);
      final candidate = CaptureCandidate(
        kind: CandidateKind.receipt,
        raw: _secretRaw,
        amount: 450,
        unit: 'tl',
        date: DateTime(2026, 11, 3),
        provenance: SourceProvenance(
          source: CaptureSource.photoOcr,
          sourceRef: 'sha:p006b',
          createdAt: t0,
          confidence: 1,
        ),
      ).confirm(t0);
      final written = await store.write(candidate, ownerRef: ownerA);
      // Ön koşul: aday gerçekten Drift'te ve A'ya ait.
      expect(written.outcome, CandidateWriteOutcome.written);
      expect(await candidateRows(), 1);
      expect((await store.confirmedFor(ownerA)).single.raw, _secretRaw);

      // (a) Yedek haritası/JSON'u/dosyası aday içeriğini taşımaz.
      final map = await HiveService.exportBackupMap();
      final data = map['data'] as Map;
      expect(
        data.keys.toSet(),
        {'categories', 'entries', 'plans', 'journal', 'tombstones'},
        reason:
            'ADR-0002: adaylar yedeğe dahil değil; yedek bölümü eklendiyse '
            'ADR-0002/0006 güncelle',
      );
      expect(data['categories'], hasLength(1), reason: 'yedek boş değil');
      final json = await HiveService.exportBackupJson();
      expect(json.contains(_secretRaw), isFalse);
      final path = await HiveService.exportBackupToFile();
      expect((await File(path).readAsString()).contains(_secretRaw), isFalse);

      // (b) YALNIZ YAPISAL: HiveService bu AppDatabase'e bağlı değil; restore
      // Drift'e dokunamaz. Gerçek doğrulama (a) bölümündeki assert'lerdir. Bu
      // kısım yalnız restore'un B'ye tracker getirdiğini ve B'nin aday
      // deposunun boş kaldığını sabitler.
      ScopeService.setCurrentUserId(ownerB);
      expect(HiveService.readTrackers(), isEmpty);
      await HiveService.restoreBackupFromJson(json, mode: RestoreMode.replace);
      expect(HiveService.readTrackers().single['id'], 'a-tracker');
      expect(await store.confirmedFor(ownerB), isEmpty);
    },
  );

  test('ardışık iki yedek ayrı dosya olur, ilki ezilmez (mobil yol: her '
      'dışa aktarım kendi export_ dizinine yazar)', () async {
    final first = await HiveService.exportBackupToFile();
    final second = await HiveService.exportBackupToFile();
    expect(first, isNot(second));
    final files = await backupFiles();
    expect(files.map((f) => f.path).toSet(), {first, second});
    // Dosya adı saniye çözünürlüklüdür (_backupFileName, DateTime.now());
    // çakışmayı yalnız dizin ayrımı önler. Saat enjeksiyonu yok, bu yüzden
    // ad çakışması override/macOS yolunda deterministik sınanamaz.
    expect(await File(first).readAsString(), contains('a-tracker'));
    expect(await File(second).readAsString(), contains('a-tracker'));
  });
}
