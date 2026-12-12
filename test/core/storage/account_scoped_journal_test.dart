// LIFE-249: günlük listesi (`journal_entries`) HESABA bağlıdır
// (`<scope>::journal_entries`); kapsamsız eski liste ilk giren hesaba taşınır.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final key = List<int>.generate(32, (i) => (i * 11 + 3) % 256);

  Map<String, dynamic> entry(String id, String text) => {
    'id': id,
    'date': '2026-01-05T00:00:00.000',
    'title': '',
    'content': text,
  };

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(key));

  Box<dynamic> main0() => Hive.box<dynamic>('lifeos');

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_249_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    await boot();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('(1) A hesabının günlüğü B hesabında okunmaz ve dışa aktarımda yok; '
      'A\'ya dönünce durur', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeJournalEntries([entry('a1', 'a-gizli-gunluk')]);
    expect(HiveService.readJournalEntriesRaw().single['id'], 'a1');

    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
    expect(HiveService.readJournalEntryDateKeys(), isEmpty);
    await HiveService.writeJournalEntries([entry('b1', 'b-benzersiz-gunluk')]);

    final svc = FullExportService(
      databases: const {},
      appVersion: '9.9.9',
      clock: () => DateTime.utc(2026, 12, 11),
    );
    final zip = {
      for (final f in ZipDecoder().decodeBytes(await svc.buildZip()).files)
        if (f.isFile) f.name: utf8.decode(f.content as List<int>),
    };
    final json = zip['boxes/lifeos.json']!;
    expect(json, contains('b-benzersiz-gunluk'));
    expect(json, isNot(contains('a-gizli-gunluk')));

    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readJournalEntriesRaw().single['id'], 'a1');
  });

  test('(2) JournalProvider hesap değişince yeni hesabın listesini yükler; '
      'A\'nın girdisi B\'nin durumunda yok', () async {
    ScopeService.setCurrentUserId('hesap-a');
    final p = JournalProvider();
    expect(
      await p.addEntry(
        JournalEntry.create(
          date: DateTime(2026, 1, 5),
          title: '',
          content: 'a-provider',
        ),
      ),
      isTrue,
    );
    expect(p.state.entries, hasLength(1));
    ScopeService.setCurrentUserId('hesap-b');
    p.reloadIfStale();
    expect(p.state.entries, isEmpty);
  });

  test('(3) kapsamsız eski günlük ilk giren hesaba taşınır, SİLİNMEZ; ikinci '
      'hesap göremez', () async {
    await main0().put('journal_entries', [entry('eski', 'eski-kayit')]);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw().single['id'], 'eski');
    // Taşındı: veri hesabın anahtarında, kayıp yok.
    expect(main0().get(JournalStore.key('hesap-a')), isNotNull);
    expect(HiveService.readAppMeta()?[JournalStore.flagKey], isTrue);

    await boot();
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
  });

  test(
    '(3b) hedefte farklı liste varsa eski liste silinmez, okunmaz',
    () async {
      await main0().put('journal_entries', [entry('eski', 'eski-kayit')]);
      ScopeService.setCurrentUserId('hesap-a');
      await HiveService.writeJournalEntries([entry('a-kendi', 'kendi')]);
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readJournalEntriesRaw().single['id'], 'a-kendi');
      expect(main0().get('journal_entries'), isNotNull); // silinmedi
    },
  );

  test('(3c) LIFE-249: misafirin günlüğü o cihazda ilk ELLE giriş yapan '
      'hesaba geçer; ikinci hesap almaz', () async {
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);
    expect(main0().containsKey(JournalStore.key('guest')), isTrue);

    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw().single['id'], 'm1');
    expect(main0().containsKey(JournalStore.key('guest')), isFalse);

    // A çıktı, misafir yeni günlük yazdı, B girdi: B almaz, kayıt silinmez.
    ScopeService.setCurrentUserId(null);
    await HiveService.writeJournalEntries([entry('m2', 'misafir-2')]);
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
    expect(main0().containsKey(JournalStore.key('guest')), isTrue);
  });

  test('(3h) LIFE-249: liste hesap değişiminde yüklendikten SONRA biten '
      'misafir taşıması ekrana gelir (appRefresh); değişiklik yokken '
      'yeniden yükleme süzgeci bozmaz', () async {
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);
    final p = JournalProvider();
    expect(p.state.entries.single.id, 'm1');

    // Hesap değişir, liste A'nın (henüz boş) kaydından yüklenir.
    ScopeService.setCurrentUserId('hesap-a');
    p.reloadIfStale();
    expect(p.state.entries, isEmpty);

    // Taşıma sonra biter; aynı kapsamda appRefresh listeyi tazeler.
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    p.reloadIfStale();
    expect(p.state.entries.single.id, 'm1');

    // Değişiklik yokken yükleme yapılmaz: süzgeçli görünüm korunur.
    p.searchEntries('bulunmayan-metin');
    expect(p.state.filteredEntries, isEmpty);
    p.reloadIfStale();
    expect(p.state.filteredEntries, isEmpty);
  });

  test('(3d) LIFE-249: hesabın kendi sağlık kaydı varsa misafir günlüğü '
      'taşınmaz, misafirde kalır, silinmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry('2026-02-01', {'tag': 'a-kendi'});
    ScopeService.setCurrentUserId(null);
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
    expect(main0().containsKey(JournalStore.key('hesap-a')), isFalse);
    expect((main0().get(JournalStore.key('guest')) as List).single['id'], 'm1');
  });

  test(
    '(3i) LIFE-249: A\'nın kapsamlı kaydı varken önyükleme göçü misafir '
    'kapsamında koşsa da eski kapsamsız günlük A\'ya gelir (kaybolmaz)',
    () async {
      ScopeService.setCurrentUserId('hesap-a');
      await HiveService.writeHealthEntry('2026-02-01', {'tag': 'a-kendi'});
      ScopeService.setCurrentUserId(null);
      await main0().put('journal_entries', [entry('eski', 'eski-kayit')]);

      // Oturum geri yüklenmeden önce önyükleme göçü: misafir kapsamı.
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(main0().containsKey(JournalStore.key('guest')), isTrue);

      ScopeService.setCurrentUserId('hesap-a');
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readJournalEntriesRaw().single['id'], 'eski');
      expect(main0().containsKey(JournalStore.key('guest')), isFalse);

      // Taşıma bir kez: A için yeniden çalışmak bir şey değiştirmez.
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readJournalEntriesRaw().single['id'], 'eski');

      // İkinci hesap (B) eski günlüğü alamaz; A'nınki yerinde kalır.
      ScopeService.setCurrentUserId('hesap-b');
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readJournalEntriesRaw(), isEmpty);
      expect(
        (main0().get(JournalStore.key('hesap-a')) as List).single['id'],
        'eski',
      );
    },
  );

  test('(3j) LIFE-249: gerçekten misafirken yazılan günlük, kaydı olan '
      'hesaba karışmaz (eski günlük yokken)', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry('2026-02-01', {'tag': 'a-kendi'});
    ScopeService.setCurrentUserId(null);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);

    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
    expect((main0().get(JournalStore.key('guest')) as List).single['id'], 'm1');
  });

  test('(3k) LIFE-249: eski günlük geçici misafirde, A\'nın kendi günlüğü '
      'varsa A\'nınki korunur, hiçbiri silinmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry('2026-02-01', {'tag': 'a-kendi'});
    await HiveService.writeJournalEntries([entry('a-kendi', 'kendi')]);
    ScopeService.setCurrentUserId(null);
    await main0().put('journal_entries', [entry('eski', 'eski-kayit')]);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();

    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw().single['id'], 'a-kendi');
    expect(
      (main0().get(JournalStore.key('guest')) as List).single['id'],
      'eski',
    );
  });

  test('(3e) LIFE-249: ana kutudaki günlük dışı `guest::` anahtarı '
      'taşınmaz', () async {
    await main0().put('guest::baska_anahtar', 'x');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw().single['id'], 'm1');
    expect(main0().get('guest::baska_anahtar'), 'x');
    expect(main0().containsKey('hesap-a::baska_anahtar'), isFalse);
  });

  test('(3f) LIFE-249: taşıma yalnız bir kez; ikinci çağrı ve ikinci hesap '
      'etkisiz', () async {
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    // Misafir yeniden yazar; A'ya ikinci çağrı bir şey taşımaz.
    ScopeService.setCurrentUserId(null);
    await HiveService.writeJournalEntries([entry('m2', 'misafir-2')]);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw().single['id'], 'm1');
    expect(main0().containsKey(JournalStore.key('guest')), isTrue);

    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
    expect(main0().containsKey(JournalStore.key('guest')), isTrue);
  });

  test('(3g) LIFE-249: hedefte farklı günlük varsa hedef ezilmez, misafir '
      'silinmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeJournalEntries([entry('a-kendi', 'kendi')]);
    ScopeService.setCurrentUserId(null);
    await HiveService.writeJournalEntries([entry('m1', 'misafir-gunluk')]);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readJournalEntriesRaw().single['id'], 'a-kendi');
    expect((main0().get(JournalStore.key('guest')) as List).single['id'], 'm1');
  });

  test(
    '(4) yazma sürerken hesap değişse de veri çağıranın hesabına gider',
    () async {
      ScopeService.setCurrentUserId('hesap-a');
      final pending = HiveService.writeJournalEntries([entry('a1', 'a-yazi')]);
      ScopeService.setCurrentUserId('hesap-b');
      await pending;
      expect(main0().containsKey(JournalStore.key('hesap-a')), isTrue);
      expect(main0().containsKey(JournalStore.key('hesap-b')), isFalse);
      expect(HiveService.readJournalEntriesRaw(), isEmpty);
    },
  );

  test('(5) hesap silinince yalnız o hesabın günlüğü gider; gizlilik silmesi '
      'işaretleri korur', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeJournalEntries([entry('a1', 'a')]);
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.writeJournalEntries([entry('b1', 'b')]);
    await HiveService.clearScopeData('hesap-a');
    expect(main0().containsKey(JournalStore.key('hesap-a')), isFalse);
    expect(HiveService.readJournalEntriesRaw().single['id'], 'b1');

    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await HiveService.clearAllUserData();
    expect(HiveService.readAppMeta()?[JournalStore.flagKey], isTrue);
    expect(HiveService.readJournalEntriesRaw(), isEmpty);
  });
}
