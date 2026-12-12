// LIFE-245: profil ve seri verisi HESABA bağlıdır (`<scope>::` anahtar);
// güncelleme öncesi kapsamsız kayıt ilk giren hesaba bir kez taşınır.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/profile_streak_adoption.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';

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
    final p = await UserProfileStore.open();
    await p.put(UserProfileStore.legacyKey, profileA);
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

  test('(c) kapsamsız profil/seri ilk giren hesaba taşınır; ikinci hesap '
      'sonraki açılışta sahiplenemez', () async {
    await seedLegacy();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-01-01': 'sick'});
    expect(HiveService.readCurrentUserStatus(), 'resting');
    // Eski anahtarlar kaldırıldı (taşındı, kopya yok).
    expect(Hive.box<dynamic>('user_profile').containsKey('profile'), isFalse);
    expect(
      Hive.box<Map>('streak_day_statuses').containsKey('2026-01-01'),
      isFalse,
    );
    // Sonraki açılış: B eski kayıt yeniden belirse bile sahiplenemez.
    await boot();
    await Hive.box<dynamic>('user_profile').put('profile', profileB);
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
  });

  test('LIFE-245 #1 üst üste binen iki sahiplenme çağrısı: kayıt tek yerde, '
      'kopya yok', () async {
    await seedLegacy();
    final first = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await Future<void>.delayed(Duration.zero); // ilk çağrı yarıda
    ScopeService.setCurrentUserId('hesap-x');
    final second = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await Future.wait([first, second]);
    final keys = Hive.box<dynamic>('user_profile').keys
        .map((k) => k.toString())
        .where((k) => k.endsWith('profile'))
        .toList();
    expect(keys, hasLength(1), reason: '$keys');
    final dayKeys = Hive.box<Map>('streak_day_statuses').keys.toList();
    expect(dayKeys, hasLength(1), reason: '$dayKeys');
    final owner = HiveService.readAppMeta()!['profileStreakAdoptedBy'];
    expect(keys.single, '$owner::profile');
    expect(dayKeys.single, '$owner::2026-01-01');
  });

  test('LIFE-245 #2 app_meta eski kopyası yalnız sahiplenen kapsama '
      'salt-okur döner', () async {
    await HiveService.writeAppMeta({
      'userProfile': profileA,
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'hesap-a',
    });
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
    // Veri silinmedi, yalnız gizli.
    expect(HiveService.readAppMeta()!['userProfile'], profileA);
  });

  test('LIFE-245 #3 işaret konduktan sonra çalışan ertelenmiş göç profili '
      'sahibinin kapsamına yazar', () async {
    await HiveService.writeAppMeta({
      'userProfile': profileA,
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'hesap-a',
    });
    await boot(); // göç
    expect(HiveService.readAppMeta()!.containsKey('userProfile'), isFalse);
    final box = Hive.box<dynamic>('user_profile');
    expect(box.containsKey('profile'), isFalse);
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readUserProfile(), isNull);
  });

  test('LIFE-245 #3b sahibin kapsamında farklı kayıt varsa göç üzerine '
      'yazmaz, app_meta kopyası kalır', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeUserProfile(profileB);
    await HiveService.writeAppMeta({
      'userProfile': profileA,
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'hesap-a',
    });
    await boot();
    expect(HiveService.readUserProfile(), profileB);
    expect(HiveService.readAppMeta()!['userProfile'], profileA);
  });

  test('LIFE-245 #4 kutu kapalıyken hesap silme yine o hesabın profilini '
      'siler', () async {
    for (final s in ['hesap-a', 'hesap-b']) {
      ScopeService.setCurrentUserId(s);
      await HiveService.writeUserProfile(s == 'hesap-a' ? profileA : profileB);
    }
    await Hive.box<dynamic>('user_profile').close();
    await HiveService.clearScopeData('hesap-a');
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readUserProfile(), profileB);
  });

  test('LIFE-245 #4b kutu kapalı ve açılamıyorsa hesap silme eksik raporlar, '
      'veri silinmez', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeUserProfile(profileA);
    await Hive.box<dynamic>('user_profile').close();
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    await expectLater(
      HiveService.clearScopeData('hesap-a'),
      throwsA(isA<HiveWipeIncomplete>()),
    );
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    expect(HiveService.readUserProfile(), isNull); // kutu kapalı: okunmaz
    await HiveService.clearScopeData('hesap-b'); // başka hesap: dokunmaz
    final box = await UserProfileStore.open();
    expect(box.get('hesap-a::profile'), profileA);
  });

  test('LIFE-245 #5 kutu açılırken hesap değişirse profil başlatan hesaba '
      'yazılır, yeni hesaba yazılmaz', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await Hive.box<dynamic>('user_profile').close();
    final gate = Completer<void>();
    EncryptedBoxOpener.debugCipherProvider = () async {
      await gate.future;
      return HiveAesCipher(key);
    };
    final pending = HiveService.writeUserProfile(profileA);
    // Kutu açılışı beklerken hesap değişir (çıkış + başka hesapla giriş).
    ScopeService.setCurrentUserId('hesap-b');
    gate.complete();
    await pending;
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    expect(HiveService.readUserProfile(), isNull, reason: 'B görmemeli');
    final box = await UserProfileStore.open();
    expect(box.get('hesap-b::profile'), isNull);
    expect(box.get('hesap-a::profile'), profileA);
  });

  test('LIFE-245 yarıda kalıp hiç dönmeyen çağrı, depo yeniden açılınca '
      'yeni çağrıları bekletmez', () async {
    await seedLegacy();
    // Hiç tamamlanmayacak bir çağrı (kutular kapanırken yarıda kalan).
    unawaited(
      ProfileStreakAdoption.run(
        ready: true,
        readMeta: () => HiveService.readAppMeta(),
        writeMeta: (_) => Completer<void>().future,
        streakBoxes: () => const [],
        notify: () {},
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await boot(); // yeniden açılış kuyruğu sıfırlar
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope().timeout(
      const Duration(seconds: 10),
    );
    // Yarım kalan çağrı kayıtları misafire taşımıştı (işaret yazılamadan);
    // yeni çağrı beklemeden tamamlanır ve işareti koyar.
    expect(HiveService.readAppMeta()!['profileStreakScopeAdopted'], isTrue);
  });

  test('(c) Hive hazır değilken çağrı işaret koymaz, sonra çalışır', () async {
    await seedLegacy();
    ScopeService.setCurrentUserId('hesap-a');
    HiveService.debugResetInitializedForTesting();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readAppMeta()?['profileStreakScopeAdopted'], isNull);
    expect(Hive.box<dynamic>('user_profile').containsKey('profile'), isTrue);
    await boot();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readAppMeta()?['profileStreakScopeAdopted'], isTrue);
  });

  test(
    '(c) şifreli kutu açılamıyorsa hiçbir şey silinmez, işaret yok',
    () async {
      await seedLegacy();
      await Hive.box<dynamic>('user_profile').close();
      EncryptedBoxOpener.debugCipherProvider = () async => null;
      ScopeService.setCurrentUserId('hesap-a');
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readAppMeta()?['profileStreakScopeAdopted'], isNull);
      expect(
        Hive.box<Map>('streak_day_statuses').containsKey('2026-01-01'),
        isTrue,
      );
      EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readUserProfile(), profileA);
    },
  );

  test('(c) misafir sahiplenmesi yalnız aynı oturumda geçici; geri yüklenen '
      'oturum devralır, sonraki açılışta başkası devralamaz', () async {
    await seedLegacy();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    expect(HiveService.readUserProfile(), profileA);
    // Aynı oturumda elle giriş yapan yabancı devralamaz.
    ScopeService.setCurrentUserId('yabanci');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    // Geri yüklenen oturum (aynı kişi) devralır.
    ScopeService.setSessionRestoredOnly(true);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readCurrentUserStatus(), 'resting');
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), isNull);
  });

  test(
    '(c) misafir sahiplenmesi sonraki açılışta (yeni oturum) devralınmaz',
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
  });

  test('(e) yerel sıfırlama profil/seriyi tümüyle siler', () async {
    for (final s in ['hesap-a', 'hesap-b']) {
      ScopeService.setCurrentUserId(s);
      await HiveService.writeUserProfile(profileA);
      await HiveService.writeStreakDayStatus('2026-03-03', 'UserStatus.sick');
    }
    await HiveService.clearAllUserData();
    for (final s in ['hesap-a', 'hesap-b']) {
      ScopeService.setCurrentUserId(s);
      expect(HiveService.readUserProfile(), isNull);
      expect(HiveService.readStreakDayStatuses(), isEmpty);
    }
  });
}
