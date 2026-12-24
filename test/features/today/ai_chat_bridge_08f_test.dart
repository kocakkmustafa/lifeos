// LIFE-UI-08f — köprü: sohbet (AI) su/uyku yazınca ekranın okuduğu depoda
// (Today-Hive `DailyEntry`) GÖRÜNÜR; çift sayım yok.
import '../../helpers/ai_answer_confirmed.dart';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateStr =
      '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
  late Directory fixture;
  late DailyEntryRepository legacy;
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_08f_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async =>
        HiveAesCipher(List.generate(32, (i) => (i * 5 + 3) % 256));
    legacy = DailyEntryRepository();
    await legacy.ensureBoxOpen();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        dailyEntryRepositoryProvider.overrideWithValue(legacy),
        appDatabaseProvider.overrideWithValue(db),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });

  AiParseResult log(Map<String, Object?> d) => AiParseResult(
    confidence: 1,
    actions: [
      AiAction(
        type: 'health_log',
        date: dateStr,
        data: {'type': 'health_log', 'date': dateStr, ...d},
      ),
    ],
  );

  test('AI uyku: Sağlık uyku özeti (sleepEntriesProvider) görür', () async {
    expect(container.read(sleepEntriesProvider), isEmpty);
    final n = await container
        .read(aiEntryApplyServiceProvider)
        .applyConfirmed(log({'sleep_hours': 7.5}));
    expect(n, 1);
    final e = container.read(sleepEntriesProvider);
    expect(e, hasLength(1));
    expect(e.single.value, 450);
    expect(
      container.read(healthAggregatesProvider(today)).sleepTstMinutes,
      450,
    );
  });

  test('AI su: günlük hydration toplamı görür, tek kez sayılır', () async {
    await container
        .read(aiEntryApplyServiceProvider)
        .applyConfirmed(log({'water_ml': 500}));
    container.invalidate(healthEntriesProvider(today));
    expect(container.read(healthAggregatesProvider(today)).hydrationMl, 500);
    // Drift'te de kalıcı kayıt var ama ekran toplamı Hive'dan: 500, 1000 değil.
    final row = await db.select(db.healthDailyLogs).getSingle();
    expect(row.waterMl, 500);
    expect(container.read(healthAggregatesProvider(today)).hydrationMl, 500);
  });

  test(
    'eylem su/uyku taşımıyorsa ekran deposuna HİÇBİR şey yazılmaz',
    () async {
      await container
          .read(aiEntryApplyServiceProvider)
          .applyConfirmed(log({'calories': 300}));
      expect(legacy.listEntriesByDate(today), isEmpty);
    },
  );
}
