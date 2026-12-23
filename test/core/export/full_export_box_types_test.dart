import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';

/// Dışa aktarım açık bıraktığı kutuyu UYGULAMANIN değer tipiyle açar; aksi
/// hâlde sonraki `Hive.box<Map>(ad)` tip uyuşmazlığıyla HiveError verir.
Map<String, String> _unzip(List<int> bytes) => {
  for (final f in ZipDecoder().decodeBytes(bytes).files)
    if (f.isFile) f.name: utf8.decode(f.content as List<int>),
};

void main() {
  late Directory tmp;

  setUpAll(() async {
    tmp = await Directory.systemTemp.createTemp('full_export_box_types');
    Hive.init(tmp.path);
    final habits = await Hive.openBox<Map>('life_habits');
    await habits.put('guest::h1', {'name': 'su-ic'});
    await habits.close();
    final summaries = await Hive.openBox<DailySummary>('daily_summaries');
    await summaries.close();
    final prefs = await Hive.openBox<dynamic>('finance_prefs');
    await prefs.put('currency', 'TRY');
    await prefs.close();
    final events = await Hive.openBox<String>('lifeos_events');
    await events.put('guest::e1', 'olay-metni');
    await events.close();
    final plans = await Hive.openBox<Map>('education_plans');
    await plans.put('guest::p1', {'ders': 'mat'});
    await plans.close();
  });

  // Anahtar VAR: dışa aktarım düz okur; açıcı sonradan kutuyu şifreliye göçürür.
  final testKey = List<int>.generate(32, (i) => i + 11);
  setUp(() {
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(testKey);
  });

  tearDownAll(() async {
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    await tmp.delete(recursive: true);
  });

  FullExportService service() =>
      FullExportService(databases: const {}, appVersion: '9.9.9');

  test(
    '(a) kapalı Map kutusu: dışa aktarımdan sonra tipli erişim çalışır',
    () async {
      expect(Hive.isBoxOpen('life_habits'), isFalse);
      final zip = _unzip(await service().buildZip());
      expect(zip['boxes/life_habits.json'], contains('su-ic'));
      // LIFE-257: kendi düz açtığı kutuyu kapatır.
      expect(Hive.isBoxOpen('life_habits'), isFalse);
      final again = await EncryptedBoxOpener.open<Map>('life_habits');
      expect(again.get('guest::h1'), {'name': 'su-ic'});
      expect(Hive.box<Map>('life_habits').get('guest::h1'), {'name': 'su-ic'});
    },
  );

  test('(b) istisna tipli kutular: DailySummary, dynamic, String', () async {
    final zip = _unzip(await service().buildZip());
    // Finans kutusu sahip süzgecinden geçer: süzgeç yok → boş; kutu tipi
    // (dynamic) yine de doğru açılır (aşağıdaki Hive.box<dynamic> denetimi).
    expect(zip['boxes/finance_prefs.json'], '[]');
    expect(zip['boxes/lifeos_events.json'], contains('olay-metni'));
    final manifest = jsonDecode(zip['manifest.json']!) as Map;
    expect(manifest['errors'], isEmpty);
    // LIFE-257: düz açılanlar kapandı; sonraki tipli açılış tip hatası vermez.
    expect(Hive.isBoxOpen('finance_prefs'), isFalse);
    expect(Hive.isBoxOpen('lifeos_events'), isFalse);
    expect(
      (await EncryptedBoxOpener.open<dynamic>('finance_prefs')).get('currency'),
      'TRY',
    );
    expect(
      (await EncryptedBoxOpener.open<String>('lifeos_events')).get('guest::e1'),
      'olay-metni',
    );
    expect(
      (await EncryptedBoxOpener.open<DailySummary>('daily_summaries')).isOpen,
      isTrue,
    );
  });

  test(
    '(d) anahtar YOK: dışa aktarım yine düz okur (errors boş); açıcı düz '
    'metne düşmez, EncryptedBoxKeyUnavailableException atar, veri korunur',
    () async {
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      final zip = _unzip(await service().buildZip());
      expect(zip['boxes/education_plans.json'], contains('mat'));
      final manifest = jsonDecode(zip['manifest.json']!) as Map;
      expect(manifest['errors'], isEmpty);
      // LIFE-257: dışa aktarım kendi düz açtığı kutuyu kapattı.
      expect(Hive.isBoxOpen('education_plans'), isFalse);
      await expectLater(
        EncryptedBoxOpener.open<Map>('education_plans'),
        throwsA(isA<EncryptedBoxKeyUnavailableException>()),
      );
      // Düz oturum açılmadı ve kutu şifreli işlenmedi: defterde kayıtlı
      // değil, düz dosya diskte duruyor.
      expect(Hive.isBoxOpen('education_plans'), isFalse);
      expect(await EncryptedBoxOpener.isCommitted('education_plans'), isFalse);
      expect(await Hive.boxExists('education_plans'), isTrue);
      // Anahtar dönünce kutu göçer ve veri korunur.
      EncryptedBoxOpener.debugCipherProvider = () async =>
          HiveAesCipher(testKey);
      final back = await EncryptedBoxOpener.open<Map>('education_plans');
      expect(back.get('guest::p1'), {'ders': 'mat'});
    },
  );

  test('(c) sözleşme: istisna tablosu ve örnek Map adları', () {
    const expected = <String, String>{
      'daily_summaries': 'DailySummary',
      'lifeos_events': 'String',
      'lifeos_snapshots': 'String',
      'lifeos': 'dynamic',
      'health_baselines_rolling': 'dynamic',
      'finance_prefs': 'dynamic',
      'ai_feedback': 'dynamic',
      'brain_hidden_insights': 'dynamic',
      'l3_capture_events': 'dynamic',
      // UserProfileStore `EncryptedBoxOpener.open<dynamic>` ile açar.
      'user_profile': 'dynamic',
      // ResyncBackupStore `EncryptedBoxOpener.open<dynamic>` ile açar.
      'resync_backups': 'dynamic',
      // TodayFocusBox `EncryptedBoxOpener.open<dynamic>` ile açar.
      'today_focus': 'dynamic',
      // PersonalMetaBox `EncryptedBoxOpener.open<dynamic>` ile açar.
      'app_meta_personal': 'dynamic',
      // Örnek Map adları (HiveService._openMapBox / repo `open<Map>`).
      'life_habits': 'Map',
      'education_plans': 'Map',
      'bloodwork_entries': 'Map',
      'finance_bridge_journal': 'Map',
    };
    for (final e in expected.entries) {
      expect(FullExportService.boxValueType(e.key), e.value, reason: e.key);
      expect(FullExportService.userBoxes, contains(e.key));
    }
    // Tabloda olmayan her kullanıcı kutusu varsayılan olarak Map'tir.
    for (final n in FullExportService.userBoxes) {
      if (!expected.containsKey(n)) {
        expect(FullExportService.boxValueType(n), 'Map', reason: n);
      }
    }
  });
}
