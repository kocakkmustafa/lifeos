// LIFE-246: sağlık günlüğü (`health_daily_entries`) HESABA bağlıdır
// (`<scope>::<dateKey>`); kapsamsız eski kayıt ilk giren hesaba bir kez taşınır.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';

String _today() => DateTime.now().toIso8601String().split('T')[0];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);

  Map<String, dynamic> entry(String tag) => {
    'dateKey': _today(),
    'sleepHours': 7.5,
    'tag': tag,
  };

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(key));

  Box<Map> box() => Hive.box<Map>('health_daily_entries');

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_246_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    HealthEntryStore.debugReset();
    await boot();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('(1) A hesabının sağlık kaydı B hesabında okunmaz; A\'ya dönünce '
      'durur', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a'));
    expect(HiveService.readHealthEntry(_today())!['tag'], 'a');
    expect(HiveService.readRecentHealthEntries(7), hasLength(1));

    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readHealthEntry(_today()), isNull);
    // Doktor raporu, analiz/seri ve ikiz bu yoldan okur.
    expect(HiveService.readRecentHealthEntries(7), isEmpty);
    await HiveService.writeHealthEntry(_today(), entry('b'));
    expect(HiveService.readHealthEntry(_today())!['tag'], 'b');

    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readHealthEntry(_today())!['tag'], 'a');
    final recent = HiveService.readRecentHealthEntries(7);
    expect(recent.map((e) => e['tag']), ['a']);
  });

  test('(1b) DailyEntryRepository kayıtları da hesaba bağlı', () async {
    final repo = DailyEntryRepository();
    await repo.ensureBoxOpen();
    final day = DateTime.now();
    ScopeService.setCurrentUserId('hesap-a');
    final e = DailyEntry(
      id: 'e1',
      date: day,
      module: 'health',
      trackerType: 'water',
      value: 250,
      unit: 'ml',
      source: 'manual',
      createdAt: day,
    );
    await repo.addEntry(e);
    expect(repo.listEntriesByDate(day), hasLength(1));
    ScopeService.setCurrentUserId('hesap-b');
    expect(repo.listEntriesByDate(day), isEmpty);
    expect(repo.sumByDateAndType(day, 'water'), 0);
    await expectLater(repo.deleteEntry('e1'), completes);
    ScopeService.setCurrentUserId('hesap-a');
    expect(repo.listEntriesByDate(day), hasLength(1)); // B silemedi
  });

  test('(2) kapsamsız eski kayıt ilk giren hesaba taşınır, silinmez; '
      'hedefte aynı tarih varsa hedef ezilmez', () async {
    await box().put('2026-01-01', entry('eski-1'));
    await box().put(_today(), entry('eski-bugun'));
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a-kendi'));
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();

    expect(box().get('hesap-a::2026-01-01')!['tag'], 'eski-1');
    expect(box().containsKey('2026-01-01'), isFalse); // taşındı, kopya yok
    // Çakışan tarih: hesabın kendi kaydı korunur, eski kayıt kaybolmaz.
    expect(HiveService.readHealthEntry(_today())!['tag'], 'a-kendi');
    expect(box().get(_today())!['tag'], 'eski-bugun');

    // İkinci hesap sonraki açılışta sahiplenemez, eski kayıtları göremez.
    await boot();
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readHealthEntry('2026-01-01'), isNull);
    expect(box().get(_today())!['tag'], 'eski-bugun');
  });

  test('(3) hesap silinince yalnız o hesabın sağlık kayıtları gider', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry(_today(), entry('a'));
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.writeHealthEntry(_today(), entry('b'));
    await HiveService.clearScopeData('hesap-a');
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readHealthEntry(_today()), isNull);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readHealthEntry(_today())!['tag'], 'b');
  });

  test('(4) tam dışa aktarım süzgeci bu kutuyu hesap kapsamlı sayar', () {
    expect(
      HiveService.allAccountScopedBoxNames,
      contains('health_daily_entries'),
    );
  });
}
