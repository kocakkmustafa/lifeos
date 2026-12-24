// v2 L-089 — legacy `lifeos_daily_notes` hattının sökümü.
//
// Kanıt zinciri: legacy kutuya yazan tek UI v3.3'te (2026-02) kalktı, ilk
// mağaza build'i Haziran 2026 → hiçbir gerçek kullanıcıda legacy not yok.
// `migrateLegacyNotes()` 0 çağıranlıydı, idempotent değildi ve bağlansaydı
// SmartMemory'nin birleşik okumasıyla aynı günü AI istemine ÇİFT sokacaktı.
//
// Söküm üç şeyi birden düzeltti; bu testler onları kilitler:
//   1. Streak'in 'journal' kaynağı artık GERÇEK günlük (`journal_entries`) —
//      eskiden hiç dolmayan legacy kutuyu okuyordu, günlük streak'i yapısal
//      olarak hep 0'dı.
//   2. Yedek artık gerçek günlüğü taşıyor (data['journal']).
//   3. ESKİ bir yedeğin 'notes' bölümü restore sınırında deterministik
//      id'yle journal girdisine çevriliyor — veri kaybı yolu yok ve aynı
//      yedeği iki kez geri yüklemek çift kayıt üretmiyor.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_l089_');
    await HiveService.initForTesting(tempDir.path);
    HiveService.debugBackupExportDirectory = tempDir.path;
  });

  tearDown(() async {
    HiveService.debugBackupExportDirectory = null;
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test(
    'streak kaynağı: günlük girişi yazılınca dateKey listesinde görünür',
    () async {
      final provider = JournalProvider();
      addTearDown(provider.dispose);

      final saved = await provider.addEntry(
        JournalEntry.create(
          date: DateTime(2026, 7, 29, 14, 30),
          title: 'Streak testi',
          content: 'Bugünün günlük girişi',
        ),
      );
      expect(saved, isTrue);

      expect(
        HiveService.readJournalEntryDateKeys(),
        contains('2026-07-29'),
        reason:
            'streak servisi bu listeden okuyor — legacy kutu döneminde '
            'günlük streak\'i yapısal olarak hep 0\'dı',
      );
    },
  );

  test('yedek gerçek günlüğü taşır ve geri getirir (roundtrip)', () async {
    final provider = JournalProvider();
    addTearDown(provider.dispose);
    // Dönüş ayrı testte sınanıyor.
    // ignore: unused_result
    await provider.addEntry(
      JournalEntry.create(
        date: DateTime(2026, 7, 28),
        title: 'Yedeklenecek giriş',
        content: 'Bu metin yedekte yaşamalı',
      ),
    );

    final map = await HiveService.exportBackupMap();
    final data = map['data'] as Map;
    expect(data.containsKey('journal'), isTrue);
    expect(
      data.containsKey('notes'),
      isFalse,
      reason: 'yeni yedek legacy bölüm üretmez',
    );
    final journal = data['journal'] as List;
    expect(journal, hasLength(1));

    // Geri yükleme: günlük aynen döner.
    await HiveService.restoreBackupFromJson(
      jsonEncode(map),
      mode: RestoreMode.replace,
    );
    final restored = HiveService.readJournalEntriesRaw();
    expect(restored, hasLength(1));
    expect(restored.single['content'], 'Bu metin yedekte yaşamalı');
  });

  test('ESKİ yedeğin notes bölümü journal girdisine çevrilir; '
      'iki kez restore çift kayıt üretmez', () async {
    final legacyBackup = jsonEncode({
      'meta': {'schemaVersion': 1, 'exportedAt': '2026-01-20T10:00:00Z'},
      'data': {
        'categories': const [],
        'entries': const [],
        'plans': const [],
        'notes': [
          {
            'dateKey': '2026-01-15',
            'note': 'Eski not ilk satır\nikinci satır',
            'updatedAtEpochMs': 1736899200000,
          },
          // Bozuk kayıt: tarihsiz — sessizce atlanmalı, çökmemeli.
          {'note': 'tarihsiz not'},
        ],
      },
    });

    await HiveService.restoreBackupFromJson(
      legacyBackup,
      mode: RestoreMode.replace,
    );

    var entries = HiveService.readJournalEntriesRaw();
    expect(entries, hasLength(1));
    expect(entries.single['content'], 'Eski not ilk satır\nikinci satır');
    expect(entries.single['title'], 'Eski not ilk satır');
    expect(
      entries.single['id'],
      'legacy-note-2026-01-15',
      reason: 'deterministik id — tekrar restore çift kayıt üretmesin',
    );

    // Aynı yedeği ikinci kez geri yükle → hâlâ tek kayıt.
    await HiveService.restoreBackupFromJson(
      legacyBackup,
      mode: RestoreMode.replace,
    );
    entries = HiveService.readJournalEntriesRaw();
    expect(entries, hasLength(1));

    // Çevrilen girdi JournalProvider'ın gerçek modeline de yüklenebilmeli.
    final provider = JournalProvider();
    addTearDown(provider.dispose);
    // Provider init'i senkron _loadEntries koşturuyor.
    expect(
      provider.state.entries.map((e) => e.title),
      contains('Eski not ilk satır'),
    );
  });

  test('önizleme eski yedeğin notlarını journal sayısına katar', () async {
    final preview = await HiveService.previewBackupFromJson(
      jsonEncode({
        'meta': {'schemaVersion': 1, 'exportedAt': '2026-01-20T10:00:00Z'},
        'data': {
          'categories': const [],
          'entries': const [],
          'plans': const [],
          'notes': [
            {'dateKey': '2026-01-15', 'note': 'not'},
          ],
        },
      }),
    );
    expect(preview.journalCount, 1);
  });
}
