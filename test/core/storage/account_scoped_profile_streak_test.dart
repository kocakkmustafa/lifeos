// LIFE-245 (1.6.x): profil ve seri verisi HESABA bağlıdır. Profil
// `app_meta.scopes.<kapsam>.userProfile`, seri kutuları `<scope>::` anahtarlı;
// güncelleme öncesi kapsamsız kayıt ilk giren hesaba bir kez taşınır, silinmez.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/profile_streak_adoption.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tempDir;
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  final profileA = <String, dynamic>{
    'bloodType': 'A-benzersiz',
    'heightCm': 170,
  };
  final profileB = <String, dynamic>{
    'bloodType': 'B-benzersiz',
    'heightCm': 180,
  };

  Future<void> boot() =>
      HiveService.initForTesting(tempDir.path, cipher: HiveAesCipher(key));

  Future<void> seedLegacy() async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({...meta, 'userProfile': profileA});
    await Hive.box<Map>(
      'streak_day_statuses',
    ).put('2026-01-01', {'status': 'sick'});
    await Hive.box<Map>(
      'streak_user_status',
    ).put('current', {'status': 'resting'});
  }

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('lifeos_245_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    ProfileStreakAdoption.debugReset();
    await boot();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('(a) A hesabının profili B hesabında okunmaz', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeUserProfile(profileA);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readUserProfile(), isNull);
    await HiveService.writeUserProfile(profileB);
    expect(HiveService.readUserProfile(), profileB);
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), isNull);
  });

  test('(b) A hesabının seri durumu B hesabında görünmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeStreakDayStatus('2026-02-02', 'UserStatus.sick');
    await HiveService.writeCurrentUserStatus('UserStatus.injured');
    expect(HiveService.readStreakDayStatuses(), {'2026-02-02': 'sick'});
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    expect(HiveService.readCurrentUserStatus(), isNull);
    await HiveService.writeStreakDayStatus('2026-02-03', 'UserStatus.resting');
    expect(HiveService.readStreakDayStatuses(), {'2026-02-03': 'resting'});
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readStreakDayStatuses(), {'2026-02-02': 'sick'});
    expect(HiveService.readCurrentUserStatus(), 'injured');
  });

  test('(c) kapsamsız profil/seri ilk giren hesaba taşınır ve SİLİNMEZ '
      '(kopya yok); ikinci hesap sonraki açılışta sahiplenemez', () async {
    await seedLegacy();
    // Giriş yapılmadan önce kapsamsız kayıt kimseye görünmez.
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-01-01': 'sick'});
    expect(HiveService.readCurrentUserStatus(), 'resting');
    // Taşındı: eski anahtarlar kalkmış, yeni anahtarlarda veri var (kayıp yok).
    expect(HiveService.readAppMeta()!.containsKey('userProfile'), isFalse);
    expect(Hive.box<Map>('streak_day_statuses').keys.toList(), [
      'hesap-a::2026-01-01',
    ]);
    // Sonraki açılış: eski kayıt yeniden belirse bile B sahiplenemez.
    await boot();
    final meta = HiveService.readAppMeta()!;
    await HiveService.writeAppMeta({...meta, 'userProfile': profileB});
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    expect(HiveService.readAppMeta()!['userProfile'], profileB); // silinmedi
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
  });

  test('(c) hesabın kendi profili farklıysa taşıma üzerine yazmaz, eski kopya '
      'silinmeden kalır', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeUserProfile(profileB);
    await seedLegacy();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileB);
    expect(HiveService.readAppMeta()!['userProfile'], profileA);
  });

  test('çıkışta yerel veri kalır ama B okuyamaz', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeUserProfile(profileA);
    await HiveService.writeStreakDayStatus('2026-02-02', 'UserStatus.sick');
    ScopeService.setCurrentUserId(null); // çıkış
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    // Yerel veri duruyor: diskte A'nın kayıtları var.
    expect(
      Hive.box<Map>('streak_day_statuses').containsKey('hesap-a::2026-02-02'),
      isTrue,
    );
    expect(
      (HiveService.readAppMeta()!['scopes'] as Map)['hesap-a']['userProfile'],
      profileA,
    );
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
  });

  test(
    'üst üste binen iki sahiplenme çağrısı: kayıt tek yerde, kopya yok',
    () async {
      await seedLegacy();
      final first = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      await Future<void>.delayed(Duration.zero);
      ScopeService.setCurrentUserId('hesap-x');
      final second = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      await Future.wait([first, second]);
      final dayKeys = Hive.box<Map>('streak_day_statuses').keys.toList();
      expect(dayKeys, hasLength(1), reason: '$dayKeys');
      final meta = HiveService.readAppMeta()!;
      final owner = meta['profileStreakAdoptedBy'];
      expect(dayKeys.single, '$owner::2026-01-01');
      final holders = (meta['scopes'] as Map).entries
          .where((e) => (e.value as Map).containsKey('userProfile'))
          .map((e) => e.key)
          .toList();
      expect(holders, [owner]);
      expect(meta.containsKey('userProfile'), isFalse);
    },
  );

  test('Hive hazır değilken çağrı işaret koymaz, sonra çalışır', () async {
    await seedLegacy();
    ScopeService.setCurrentUserId('hesap-a');
    HiveService.debugResetInitializedForTesting();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readAppMeta()?['profileStreakScopeAdopted'], isNull);
    expect(
      Hive.box<Map>('streak_day_statuses').containsKey('2026-01-01'),
      isTrue,
    );
    await boot();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readAppMeta()?['profileStreakScopeAdopted'], isTrue);
  });

  test('misafir sahiplenmesi yalnız aynı oturumda geçici; geri yüklenen '
      'oturum devralır, yabancı devralamaz', () async {
    await seedLegacy();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    expect(HiveService.readUserProfile(), profileA);
    ScopeService.setCurrentUserId('yabanci');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setSessionRestoredOnly(true);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readCurrentUserStatus(), 'resting');
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), isNull);
  });

  test(
    'misafir sahiplenmesi sonraki açılışta (yeni oturum) devralınmaz',
    () async {
      await seedLegacy();
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
      ProfileStreakAdoption.debugReset(); // yeni açılış
      ScopeService.setSessionRestoredOnly(true);
      ScopeService.setCurrentUserId('hesap-b');
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readUserProfile(), isNull);
      ScopeService.setCurrentUserId(null);
      expect(HiveService.readUserProfile(), profileA); // silinmedi, misafirde
    },
  );

  test('(e) hesap silme yalnız o hesabın profil/serisini siler', () async {
    await seedLegacy(); // kapsamsız kayıt da var: silinmemeli
    for (final s in ['hesap-a', 'hesap-b']) {
      ScopeService.setCurrentUserId(s);
      await HiveService.writeUserProfile(s == 'hesap-a' ? profileA : profileB);
      await HiveService.writeStreakDayStatus('2026-03-03', 'UserStatus.sick');
      await HiveService.writeCurrentUserStatus('UserStatus.resting');
    }
    await HiveService.clearScopeData('hesap-a');
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    expect(HiveService.readCurrentUserStatus(), isNull);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readUserProfile(), profileB);
    expect(HiveService.readStreakDayStatuses(), {'2026-03-03': 'sick'});
    expect(HiveService.readCurrentUserStatus(), 'resting');
    // Kapsamsız eski kayıtlara dokunulmadı.
    expect(HiveService.readAppMeta()!['userProfile'], profileA);
    expect(
      Hive.box<Map>('streak_day_statuses').containsKey('2026-01-01'),
      isTrue,
    );
  });

  test('gizlilik silmesi profil/seri sahiplenme işaretlerini korur ve '
      'geçerli hesabın profilini/serisini siler', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await HiveService.writeUserProfile(profileA);
    await HiveService.writeStreakDayStatus('2026-03-03', 'UserStatus.sick');
    await HiveService.clearAllUserData();
    final meta = HiveService.readAppMeta();
    expect(meta?['profileStreakScopeAdopted'], isTrue);
    expect(meta?['profileStreakAdoptedBy'], 'hesap-a');
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
  });
}
