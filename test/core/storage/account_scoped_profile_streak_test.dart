// LIFE-245: profil ve seri verisi HESABA bağlıdır (`<scope>::` anahtar);
// güncelleme öncesi kapsamsız kayıt ilk giren hesaba bir kez taşınır.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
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
    // LIFE-247: misafirin sahiplendiği kayıt cihazın ilk hesabına geçer.
    expect(HiveService.readAppMeta()!['profileStreakAdoptedBy'], 'guest');
    expect(keys.single, 'hesap-x::profile');
    expect(dayKeys.single, 'hesap-x::2026-01-01');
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

  // LIFE-247 (Üst kararı 2026-12-12): misafir verisi o cihazda İLK giriş
  // yapan hesaba bir kez geçer; eski "yalnız aynı oturumda geri yüklenen
  // hesap" kuralının yerine.
  Map<String, dynamic>? claimState() {
    final raw = HiveService.readAppMeta()?[GuestDataClaim.metaKey];
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  Iterable<String> keysOf(String box, String scope) =>
      (box == 'user_profile' ? Hive.box<dynamic>(box) : Hive.box<Map>(box)).keys
          .map((k) => k.toString())
          .where((k) => k.startsWith('$scope::'));

  Future<void> writeGuestData() async {
    ScopeService.setCurrentUserId(null);
    await HiveService.writeUserProfile(profileA);
    await HiveService.writeStreakDayStatus('2026-04-04', 'UserStatus.sick');
    await HiveService.writeCurrentUserStatus('UserStatus.resting');
  }

  test('LIFE-247 (a) güncellemeden sonra misafir açılış: eski profil/seri '
      'sonradan ELLE giriş yapan ilk hesaba geçer, sonraki açılışta da '
      'durur', () async {
    await seedLegacy();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope(); // misafir
    ScopeService.setCurrentUserId('hesap-a'); // elle giriş, geri yükleme yok
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-01-01': 'sick'});
    expect(HiveService.readCurrentUserStatus(), 'resting');
    for (final b in [
      'user_profile',
      'streak_day_statuses',
      'streak_user_status',
    ]) {
      expect(keysOf(b, 'guest'), isEmpty, reason: b);
    }
    expect(claimState(), {
      'owner': 'hesap-a',
      'decision': 'move',
      'profile': true,
      'streak': true,
      'health': true,
      'journal': true,
      'bloodwork': true,
      'healthRecords': true,
      'personalMeta': true,
      for (final b in [...OwnedRecordStores.all, ...OwnedArchiveStores.all])
        b.claimUnit: true,
    });
    await boot(); // sonraki açılış
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
  });

  test('LIFE-247 (b) misafirken yazılan profil/seri ilk girişte hesaba '
      'taşınır, guest:: boşalır', () async {
    await writeGuestData();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
    expect(HiveService.readCurrentUserStatus(), 'resting');
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
  });

  test('LIFE-247 (c) hesabın kendi profili varsa hiçbir şey taşınmaz: '
      'profili ezilmez, misafir serisi de karışmaz; misafir verisi silinmez, '
      'misafirde kalır', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeUserProfile(profileB); // A'nın kendi profili
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileB);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    expect(HiveService.readCurrentUserStatus(), isNull);
    expect(claimState()!['decision'], 'keep');
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), profileA); // silinmedi
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
    // Karar verildi: A sonra da misafir verisini almaz.
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileB);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    expect(keysOf('user_profile', 'guest'), ['guest::profile']);
  });

  test('LIFE-247 (c2) hesabın kendi serisi varsa misafirin günleri ve '
      'profili karışmaz, misafirde kalır', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeStreakDayStatus('2026-04-01', 'UserStatus.injured');
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readStreakDayStatuses(), {'2026-04-01': 'injured'});
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
    expect(HiveService.readUserProfile(), profileA);
  });

  test('LIFE-247 (c3) hesabın yalnız sağlık kaydı olsa da misafir '
      'profili/serisi karışmaz', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.writeHealthEntry('2026-04-02', {'dateKey': '2026-04-02'});
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), profileA);
  });

  test('LIFE-247 (d) A çıkıp B girerse B misafir verisi almaz; A da sonraki '
      'misafir verisini almaz (tek seferlik)', () async {
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    // A çıktı; cihazı misafir kullanıyor.
    ScopeService.setCurrentUserId(null);
    await HiveService.writeUserProfile(profileB);
    await HiveService.writeStreakDayStatus('2026-05-05', 'UserStatus.injured');
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    expect(keysOf('user_profile', 'hesap-b'), isEmpty);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), profileB); // silinmedi
  });

  test('LIFE-247 (e) eski kayıtları gerçek bir hesap sahiplendiyse o cihazın '
      'ilk hesabıdır; misafir verisi başka hesaba geçmez', () async {
    await HiveService.writeAppMeta({
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'hesap-a',
    });
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(keysOf('user_profile', 'guest'), ['guest::profile']);
  });

  test('LIFE-247 (f) yarıda kalan taşıma: başka hesap devralamaz; aynı hesap '
      'kaldığı yerden tamamlar, kendi kaydı varmış gibi durmaz', () async {
    final days = Hive.box<Map>('streak_day_statuses');
    await days.put('hesap-a::2026-06-01', {'status': 'sick'}); // taşınmıştı
    await days.put('guest::2026-06-02', {'status': 'resting'}); // kalan
    await HiveService.writeAppMeta({
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'guest',
      GuestDataClaim.metaKey: {
        'owner': 'hesap-a',
        'decision': 'move', // karar taşımadan önce yazılmıştı
        'profile': true,
        'streak': 'moving',
      },
    });
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(keysOf('streak_day_statuses', 'hesap-b'), isEmpty);
    expect(days.containsKey('guest::2026-06-02'), isTrue);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readStreakDayStatuses(), {
      '2026-06-01': 'sick',
      '2026-06-02': 'resting',
    });
    expect(keysOf('streak_day_statuses', 'guest'), isEmpty);
    expect(claimState()!['streak'], isTrue);
  });

  test('LIFE-247 (f2) taşıma sürerken hesap aynı güne kendi kaydını yazdıysa '
      'misafirin kaydı ezilmez, misafirde kalır; birim yine kapanır', () async {
    final days = Hive.box<Map>('streak_day_statuses');
    await days.put('guest::2026-06-03', {'status': 'resting'});
    await days.put('hesap-a::2026-06-03', {'status': 'sick'}); // A'nın kendi
    await days.put('guest::2026-06-04', {'status': 'injured'});
    await HiveService.writeAppMeta({
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'guest',
      GuestDataClaim.metaKey: {
        'owner': 'hesap-a',
        'decision': 'move',
        'profile': true,
        'streak': 'moving',
      },
    });
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readStreakDayStatuses(), {
      '2026-06-03': 'sick',
      '2026-06-04': 'injured',
    });
    expect(days.get('guest::2026-06-03'), {'status': 'resting'});
    expect(claimState()!['streak'], isTrue);
  });

  test('LIFE-247 (f3) iki birimin sahiplenmesi aynı anda app_meta\'ya yazar: '
      'biri ötekinin durumunu ezmez; ikinci hesap araya giremez', () async {
    await writeGuestData();
    final profileBox = await UserProfileStore.open();
    final health = Hive.box<Map>('health_daily_entries');
    await health.put('guest::2026-07-01', {'dateKey': '2026-07-01'});
    final all = <Box<dynamic>>[
      profileBox,
      Hive.box<Map>('streak_day_statuses'),
      Hive.box<Map>('streak_user_status'),
      health,
    ];
    Future<void> claim(
      String scope,
      String unit,
      List<Box<dynamic>> boxes, {
      bool decide = false,
    }) => GuestDataClaim.claim(
      scope: scope,
      unit: unit,
      boxes: boxes,
      readMeta: HiveService.readAppMeta,
      writeMeta: HiveService.writeAppMeta,
      decideWith: decide ? all : null,
    );
    await Future.wait([
      claim('hesap-a', GuestDataClaim.profileUnit, [profileBox], decide: true),
      claim('hesap-a', GuestDataClaim.healthUnit, [health]),
      claim('hesap-b', GuestDataClaim.streakUnit, [
        Hive.box<Map>('streak_day_statuses'),
      ]),
      claim('hesap-a', GuestDataClaim.streakUnit, [
        Hive.box<Map>('streak_day_statuses'),
        Hive.box<Map>('streak_user_status'),
      ]),
    ]);
    expect(claimState(), {
      'owner': 'hesap-a',
      'decision': 'move',
      'profile': true,
      'health': true,
      'streak': true,
    });
    expect(keysOf('streak_day_statuses', 'hesap-b'), isEmpty);
    expect(health.containsKey('hesap-a::2026-07-01'), isTrue);
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
  });

  test('LIFE-247 (d2) ilk hesap misafir verisi yokken girdiyse, sonradan '
      'oluşan misafir verisi kimseye geçmez (silinmez)', () async {
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(claimState()!['owner'], 'hesap-a');
    await writeGuestData();
    for (final s in ['hesap-b', 'hesap-a']) {
      ScopeService.setCurrentUserId(s);
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(HiveService.readUserProfile(), isNull, reason: s);
    }
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), profileA);
  });

  test('LIFE-247 (g) şifreli kutu açılamazsa profil/seri taşınmaz, işaret '
      'konmaz; kutu açılınca ilk hesap alır', () async {
    await writeGuestData();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await Hive.box<dynamic>('user_profile').close();
    EncryptedBoxOpener.debugCipherProvider = () async => null;
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(claimState()?['profile'], isNull);
    expect(claimState()?['owner'], 'hesap-a'); // sahiplik yine A'da
    expect(keysOf('streak_day_statuses', 'guest'), isNotEmpty);
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    // A çıktı, B girdi, kutu artık açılıyor: B ilk hesap sayılmaz.
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
  });

  test('LIFE-247 (h) eşzamanlı giriş: A\'nın taşıması kutu açılışını '
      'beklerken hesap B\'ye geçer; her şey A\'ya gider, B\'ye hiçbir şey, '
      'kopya yok', () async {
    await writeGuestData();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await Hive.box<dynamic>('user_profile').close();
    final gate = Completer<void>();
    EncryptedBoxOpener.debugCipherProvider = () async {
      await gate.future;
      return HiveAesCipher(key);
    };
    ScopeService.setCurrentUserId('hesap-a');
    final first = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    ScopeService.setCurrentUserId('hesap-b'); // çıkış + başka hesapla giriş
    final second = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    gate.complete();
    await Future.wait([first, second]);
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    for (final b in [
      'user_profile',
      'streak_day_statuses',
      'streak_user_status',
    ]) {
      expect(keysOf(b, 'hesap-b'), isEmpty, reason: b);
      expect(keysOf(b, 'guest'), isEmpty, reason: b);
      expect(keysOf(b, 'hesap-a'), hasLength(1), reason: b);
    }
    expect(claimState()!['owner'], 'hesap-a');
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readUserProfile(), profileA);
  });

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
