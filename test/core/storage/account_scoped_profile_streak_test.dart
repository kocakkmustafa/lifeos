// LIFE-245 (1.6.x): profil ve seri verisi HESABA bağlıdır. Profil
// `app_meta.scopes.<kapsam>.userProfile`, seri kutuları `<scope>::` anahtarlı;
// güncelleme öncesi kapsamsız kayıt ilk giren hesaba bir kez taşınır, silinmez.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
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
      // LIFE-247: eski kayıt önce misafire, oradan cihazın ilk hesabına geçer.
      final owner = (meta[GuestDataClaim.metaKey] as Map)['owner'];
      expect(owner, 'hesap-x');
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

  // LIFE-247 (1.6.x uyarlaması): misafir verisi o cihazda İLK giriş yapan
  // hesaba bir kez geçer; eski "yalnız aynı oturumda geri yüklenen hesap"
  // kuralının yerine. Profil `app_meta.scopes.<kapsam>.userProfile`.
  Map<String, dynamic>? claimState() {
    final raw = HiveService.readAppMeta()?[GuestDataClaim.metaKey];
    return raw is Map ? Map<String, dynamic>.from(raw) : null;
  }

  Object? profileIn(String scope) {
    final scopes = HiveService.readAppMeta()?['scopes'];
    final slice = scopes is Map ? scopes[scope] : null;
    return slice is Map ? slice['userProfile'] : null;
  }

  Iterable<String> keysOf(String box, String scope) => Hive.box<Map>(
    box,
  ).keys.map((k) => k.toString()).where((k) => k.startsWith('$scope::'));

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
    expect(profileIn('guest'), isNull);
    expect(keysOf('streak_day_statuses', 'guest'), isEmpty);
    expect(keysOf('streak_user_status', 'guest'), isEmpty);
    expect(claimState(), {
      'owner': 'hesap-a',
      'decision': 'move',
      'profile': true,
      'streak': true,
      'health': true,
    });
    await boot(); // sonraki açılış
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
  });

  test('LIFE-247 (b) misafirken yazılan profil/seri ilk girişte hesaba '
      'taşınır, guest boşalır', () async {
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

  test(
    'LIFE-247 (c) hesabın kendi profili varsa hiçbir şey taşınmaz: '
    'profili ezilmez, misafir serisi de karışmaz; misafir verisi silinmez',
    () async {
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
      expect(profileIn('guest'), profileA);
    },
  );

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

  test('LIFE-247 (d) ikinci hesap misafir verisini göremez: A çıkıp B '
      'girerse B almaz; A da sonraki misafir verisini almaz', () async {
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
    expect(profileIn('hesap-b'), isNull);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readUserProfile(), profileB); // silinmedi
  });

  test('LIFE-247 taşıma yalnız bir kez: misafir verisi bir hesaba geçtikten '
      'sonra aynı hesap yeni misafir verisini de, başka hesap hiçbirini '
      'almaz', () async {
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(claimState()!['streak'], isTrue);
    ScopeService.setCurrentUserId(null);
    await HiveService.writeStreakDayStatus('2026-08-08', 'UserStatus.sick');
    for (final s in ['hesap-a', 'hesap-b', 'hesap-a']) {
      ScopeService.setCurrentUserId(s);
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    }
    ScopeService.setCurrentUserId('hesap-a');
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
    ScopeService.setCurrentUserId('hesap-b');
    expect(HiveService.readStreakDayStatuses(), isEmpty);
    ScopeService.setCurrentUserId(null);
    expect(HiveService.readStreakDayStatuses(), {'2026-08-08': 'sick'});
  });

  test('LIFE-247 (e) eski kayıtları gerçek bir hesap sahiplendiyse o '
      'cihazın ilk hesabıdır; misafir verisi başka hesaba geçmez', () async {
    await HiveService.writeAppMeta({
      'profileStreakScopeAdopted': true,
      'profileStreakAdoptedBy': 'hesap-a',
    });
    await writeGuestData();
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    expect(profileIn('guest'), profileA);
    expect(keysOf('streak_day_statuses', 'hesap-b'), isEmpty);
  });

  test('LIFE-247 (f) yarıda kalan taşıma: başka hesap devralamaz; aynı hesap '
      'kaldığı yerden tamamlar', () async {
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

  test('LIFE-247 (f2) taşıma sürerken hesap aynı güne kendi kaydını '
      'yazdıysa misafirin kaydı ezilmez, misafirde kalır; birim yine '
      'kapanır', () async {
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

  test(
    'LIFE-247 (f3) birimlerin sahiplenmesi aynı anda app_meta\'ya '
    'yazar: biri ötekinin durumunu ezmez; ikinci hesap araya giremez',
    () async {
      await writeGuestData();
      final health = Hive.box<Map>('health_daily_entries');
      await health.put('guest::2026-07-01', {'dateKey': '2026-07-01'});
      final streak = [
        Hive.box<Map>('streak_day_statuses'),
        Hive.box<Map>('streak_user_status'),
      ];
      final all = <Box<dynamic>>[...streak, health];
      await Future.wait([
        GuestDataClaim.claimProfile(
          scope: 'hesap-a',
          readMeta: HiveService.readAppMeta,
          writeMeta: HiveService.writeAppMeta,
          decideWith: all,
        ),
        GuestDataClaim.claim(
          scope: 'hesap-a',
          unit: GuestDataClaim.healthUnit,
          boxes: [health],
          readMeta: HiveService.readAppMeta,
          writeMeta: HiveService.writeAppMeta,
        ),
        GuestDataClaim.claim(
          scope: 'hesap-b',
          unit: GuestDataClaim.streakUnit,
          boxes: [streak.first],
          readMeta: HiveService.readAppMeta,
          writeMeta: HiveService.writeAppMeta,
        ),
        GuestDataClaim.claim(
          scope: 'hesap-a',
          unit: GuestDataClaim.streakUnit,
          boxes: streak,
          readMeta: HiveService.readAppMeta,
          writeMeta: HiveService.writeAppMeta,
        ),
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
    },
  );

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

  test('LIFE-247 (g) sağlık kutusu kapalıysa karar ertelenir, misafir '
      'verisi taşınmaz; kutu açılınca ilk hesap alır, ikinci almaz', () async {
    await writeGuestData();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await Hive.box<Map>('health_daily_entries').close();
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(claimState()?['decision'], isNull);
    expect(keysOf('streak_day_statuses', 'guest'), isNotEmpty);
    expect(profileIn('guest'), profileA);
    await boot();
    ScopeService.setCurrentUserId('hesap-b');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), isNull);
    ScopeService.setCurrentUserId('hesap-a');
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    expect(HiveService.readUserProfile(), profileA);
    expect(HiveService.readStreakDayStatuses(), {'2026-04-04': 'sick'});
  });

  test('LIFE-247 (h) kapsam çağrı anında yakalanır: A çağrısı sırada '
      'beklerken hesap B\'ye geçse de her şey A\'ya gider', () async {
    await writeGuestData();
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    ScopeService.setCurrentUserId('hesap-a');
    final first = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    ScopeService.setCurrentUserId('hesap-b'); // çıkış + başka hesapla giriş
    final second = HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await Future.wait([first, second]);
    expect(profileIn('hesap-b'), isNull);
    expect(profileIn('guest'), isNull);
    expect(profileIn('hesap-a'), profileA);
    for (final b in ['streak_day_statuses', 'streak_user_status']) {
      expect(keysOf(b, 'hesap-b'), isEmpty, reason: b);
      expect(keysOf(b, 'guest'), isEmpty, reason: b);
      expect(keysOf(b, 'hesap-a'), hasLength(1), reason: b);
    }
    expect(claimState()!['owner'], 'hesap-a');
  });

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
    expect((meta?[GuestDataClaim.metaKey] as Map?)?['owner'], 'hesap-a');
    expect(HiveService.readUserProfile(), isNull);
    expect(HiveService.readStreakDayStatuses(), isEmpty);
  });
}
