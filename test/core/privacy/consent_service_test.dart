import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';

class _Remote implements ConsentRemote {
  final calls = <String>[];
  var active = 0;
  var maxActive = 0;
  bool fail = false;
  Completer<void>? gate;

  Future<void> _run(String call) async {
    calls.add(call);
    active++;
    if (active > maxActive) maxActive = active;
    try {
      await gate?.future;
      if (fail) throw const ConsentRemoteFailure('unavailable');
    } finally {
      active--;
    }
  }

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) => _run('PUT $account $consentVersion ${scope.join(',')}');

  @override
  Future<void> delete({required String account}) => _run('DELETE $account');
}

class _Effects implements ConsentEffects {
  final calls = <String>[];
  @override
  Future<void> setCrashReporting(bool enabled) async =>
      calls.add('crash:$enabled');
  @override
  Future<void> healthWithdrawn() async => calls.add('health_withdrawn');
  @override
  Future<void> externalWithdrawn() async => calls.add('external_withdrawn');
}

void main() {
  late InMemoryConsentStore store;
  late _Remote remote;
  late _Effects effects;
  late ConsentSnapshot ui;
  String? account;
  var now = DateTime.utc(2026, 12, 3, 9);

  ConsentService make() => ConsentService(
    store: store,
    remote: remote,
    effects: effects,
    accountId: () => account,
    onSnapshot: (s) => ui = s,
    clock: () => now,
  );

  setUp(() {
    ConsentService.debugResetQueues();
    store = InMemoryConsentStore();
    remote = _Remote();
    effects = _Effects();
    ui = ConsentSnapshot.empty;
    account = 'user-a';
    now = DateTime.utc(2026, 12, 3, 9);
  });

  group('LIFE-224 hesap başına kayıt (servis)', () {
    test('A→B→A: B verince A\'nın kaydı ve sunucu eşlemesi korunur; A dönünce '
        'sunucuya yeniden gitmez', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 'a');
      expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
      account = 'user-b';
      await s.grant(ConsentPurpose.aiTransfer, source: 'b');
      expect(remote.calls.last, 'PUT user-b ai-text-v3 normal');
      expect(
        store.synced['user-a'],
        'ai-text-v3/normal',
        reason: 'A eşlemesi bozulmadı',
      );
      account = 'user-a';
      remote.calls.clear();
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, isEmpty, reason: 'A zaten eşit: ağ çağrısı yok');
      expect(
        s.snapshot.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-a'),
        isTrue,
      );
      expect(
        s.snapshot.history(ConsentPurpose.aiTransfer, accountId: 'user-a'),
        hasLength(1),
      );
    });

    test('oturumsuz geri çekme: A ve B\'nin kaydını kapatır; sunucuya hesap '
        'oturum açınca DELETE gider', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 'a');
      account = 'user-b';
      await s.grant(ConsentPurpose.aiTransfer, source: 'b');
      remote.calls.clear();
      account = null;
      final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'cikis');
      expect(r.outcome, ConsentOutcome.serverPending);
      for (final a in ['user-a', 'user-b']) {
        expect(
          s.snapshot.status(ConsentPurpose.aiTransfer, accountId: a),
          ConsentStatus.withdrawn,
          reason: a,
        );
      }
      expect(remote.calls, isEmpty, reason: 'oturum yok: ağ yok');
      account = 'user-a';
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, ['DELETE user-a']);
      account = 'user-b';
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, ['DELETE user-a', 'DELETE user-b']);
    });

    test(
      'purgeAccount: yalnız o hesabın olayları ve eşleme kaydı gider',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        account = 'user-b';
        await s.grant(ConsentPurpose.aiTransfer, source: 'b');
        expect(await s.purgeAccount('user-a'), isTrue);
        expect(
          store.read().history(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          isEmpty,
        );
        expect(store.synced.containsKey('user-a'), isFalse);
        expect(store.synced['user-b'], 'ai-text-v3/normal');
        expect(
          ui.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-b'),
          isTrue,
          reason: 'arayüz durumu tazelendi',
        );
      },
    );

    test(
      'yazılamayan geri çekme + başka hesabın purge\'ü: kapı yeniden AÇILMAZ',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.crashReport, source: 'a');
        account = 'user-b';
        await s.grant(ConsentPurpose.crashReport, source: 'b');
        store.failWrites = true;
        final r = await s.withdraw(ConsentPurpose.crashReport, source: 'b-cek');
        expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
        expect(
          s.snapshot.isGranted(ConsentPurpose.crashReport, accountId: 'user-b'),
          isFalse,
        );
        store.failWrites = false;
        expect(await s.purgeAccount('user-a'), isTrue);
        expect(
          s.snapshot.isGranted(ConsentPurpose.crashReport, accountId: 'user-b'),
          isFalse,
          reason: 'B\'nin yazılamayan geri çekmesi purge ile kaybolmadı',
        );
        expect(
          s.snapshot.history(ConsentPurpose.crashReport, accountId: 'user-a'),
          isEmpty,
        );
      },
    );

    test(
      'purgeAccount yazım hatasında false döner ve kayıt bozulmaz',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        store.failWrites = true;
        expect(await s.purgeAccount('user-a'), isFalse);
        store.failWrites = false;
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isTrue,
        );
      },
    );
  });

  group('R1 yapay zekâ aktarımı', () {
    test(
      'ver: yerel kayıt + sunucuya PUT {normal}; kayıt metin/zaman/ekran taşır',
      () async {
        final r = await make().grant(
          ConsentPurpose.aiTransfer,
          source: 'chat.disclosure',
        );
        expect(r.outcome, ConsentOutcome.done);
        expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
        final e = store.read().entry(
          ConsentPurpose.aiTransfer,
          accountId: 'user-a',
        )!;
        expect(e.granted, isTrue);
        expect(e.textVersion, 'ai-text-v3');
        expect(e.source, 'chat.disclosure');
        expect(e.accountId, 'user-a');
        expect(e.decidedAt, now);
        expect(ui, store.read(), reason: 'arayüz durumu depoyla aynı');
        expect(store.synced['user-a'], 'ai-text-v3/normal');
      },
    );

    test('ver + finans seçimi: PUT normal,finance', () async {
      await make().grant(
        ConsentPurpose.aiTransfer,
        source: 's',
        aiScope: {AiDataClass.finance},
      );
      expect(remote.calls, ['PUT user-a ai-text-v3 normal,finance']);
    });

    test('geri çek: yerel kapı hemen kapanır, sunucuya DELETE', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 's');
      remote.calls.clear();
      now = now.add(const Duration(hours: 1));
      final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'settings');
      expect(r.outcome, ConsentOutcome.done);
      expect(remote.calls, ['DELETE user-a']);
      expect(
        store.read().status(ConsentPurpose.aiTransfer, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
      expect(
        store
            .read()
            .entry(ConsentPurpose.aiTransfer, accountId: 'user-a')!
            .decidedAt,
        now,
      );
      expect(store.synced['user-a'], '');
    });

    test(
      'geri çek, sunucu ulaşılamıyor: yerel kapı KAPALI kalır, belirsiz işaretlenir, sonra eşitlenir',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 's');
        remote.calls.clear();
        remote.fail = true;
        final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'x');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(r.changed, isTrue);
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isFalse,
        );
        expect(
          store.synced['user-a'],
          '?',
          reason: 'istek gitmiş olabilir: belirsiz, yeniden eşitlenecek',
        );
        // Sunucu dönünce eşitlenir ve işaret temizlenir.
        remote.fail = false;
        remote.calls.clear();
        expect(await s.retryPending(), isTrue);
        expect(remote.calls, ['DELETE user-a']);
        expect(store.synced['user-a'], '');
      },
    );

    test('eşitken retryPending ağa HİÇ gitmez', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 's');
      remote.calls.clear();
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, isEmpty);
      // Hiç R1 verilmemiş hesap da eşit sayılır.
      account = 'user-z';
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, isEmpty);
    });

    test('oturum yokken retryPending ağa gitmez', () async {
      account = null;
      expect(await make().retryPending(), isTrue);
      expect(remote.calls, isEmpty);
    });

    test(
      'oturum yokken geri çek: yerel kapı kapanır, sunucu eşlemesi o hesap oturum açınca yapılır',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 's');
        remote.calls.clear();
        account = null;
        final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'x');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(remote.calls, isEmpty);
        expect(
          store.synced['user-a'],
          'ai-text-v3/normal',
          reason: 'sunucu hâlâ eski',
        );
        account = 'user-a';
        expect(await s.retryPending(), isTrue);
        expect(remote.calls, ['DELETE user-a']);
        expect(store.synced['user-a'], '');
      },
    );

    test(
      'oturum yokken R6 geri çekme: sunucu kapsamı o hesap oturum açınca daralır',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        await s.grant(ConsentPurpose.aiHealth, source: 'b');
        expect(store.synced['user-a'], 'ai-text-v3/normal,health');
        remote.calls.clear();
        account = null;
        final r = await s.withdraw(ConsentPurpose.aiHealth, source: 'c');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(remote.calls, isEmpty);
        account = 'user-a';
        await s.retryPending();
        expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
      },
    );

    test(
      'R6 metin sürümü artınca sağlık sunucudan da düşer (açılışta)',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        await s.grant(ConsentPurpose.aiHealth, source: 'b');
        remote.calls.clear();
        // Uygulama güncellendi: R6 kaydı eski metin sürümünde kaldı.
        store = InMemoryConsentStore(
          initial: ConsentSnapshot([
            store.read().entry(ConsentPurpose.aiTransfer, accountId: 'user-a')!,
            ConsentEntry(
              purpose: ConsentPurpose.aiHealth,
              granted: true,
              textVersion: 'ai-health-v0',
              scopeVersion: 1,
              decidedAt: DateTime.utc(2026, 1, 1),
              source: 'old',
            ),
          ]),
        )..synced['user-a'] = 'ai-text-v3/normal,health';
        expect(await make().retryPending(), isTrue);
        expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
      },
    );

    test(
      'ağ çağrısı sırasında uygulama ölürse (belirsiz işaret) sonraki açılışta yeniden eşitlenir',
      () async {
        store = InMemoryConsentStore(
          initial: ConsentSnapshot.empty.withGrant(
            ConsentPurpose.aiTransfer,
            at: now,
            source: 's',
            accountId: 'user-a',
          ),
        )..synced['user-a'] = '?';
        expect(await make().retryPending(), isTrue);
        expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
        expect(store.synced['user-a'], 'ai-text-v3/normal');
      },
    );

    test('hesaplar birbirinden bağımsız: A bekliyor, B eşitleniyor', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 's'); // user-a: normal
      remote.calls.clear();
      account = 'user-b';
      // user-b'nin R1'i yok; kayıt user-a'nın: B için eşit ('' == '').
      expect(await s.retryPending(), isTrue);
      expect(remote.calls, isEmpty);
      expect(
        store.synced['user-a'],
        'ai-text-v3/normal',
        reason:
            'A'
            'nın durumu bozulmadı',
      );
    });

    test('oturum yokken VER reddedilir: kayıt yazılmaz, ağ yok', () async {
      account = null;
      final r = await make().grant(ConsentPurpose.aiTransfer, source: 's');
      expect(r.outcome, ConsentOutcome.signedOut);
      expect(r.changed, isFalse);
      expect(store.read(), ConsentSnapshot.empty);
      expect(remote.calls, isEmpty);
    });

    test(
      'ver, sunucu ulaşılamıyor: yerel kayıt var ama sunucu bekliyor',
      () async {
        remote.fail = true;
        final r = await make().grant(ConsentPurpose.aiTransfer, source: 's');
        expect(r.outcome, ConsentOutcome.serverPending);
        expect(store.synced['user-a'], '?');
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isTrue,
        );
      },
    );

    test(
      'yeniden rıza: eski metin sürümlü kayıt kapalı sayılır, ver güncel sürümü yazar ve PUT eder',
      () async {
        store = InMemoryConsentStore(
          initial: ConsentSnapshot([
            ConsentEntry(
              purpose: ConsentPurpose.aiTransfer,
              granted: true,
              textVersion: 'ai-text-v2',
              scopeVersion: 1,
              decidedAt: DateTime.utc(2026, 1, 1),
              source: 'old',
              accountId: 'user-a',
            ),
          ]),
        );
        final s = make();
        expect(
          s.snapshot.status(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          ConsentStatus.needsReconsent,
        );
        await s.grant(ConsentPurpose.aiTransfer, source: 'again');
        expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
        expect(
          store
              .read()
              .entry(ConsentPurpose.aiTransfer, accountId: 'user-a')!
              .textVersion,
          'ai-text-v3',
        );
      },
    );

    for (final confirmed in ['normal', '~1:normal', 'ai-text-v2/normal']) {
      test(
        'a scope the server took for an older text ($confirmed) is sent again '
        'with the new consent',
        () async {
          store = InMemoryConsentStore(
            initial: ConsentSnapshot([
              ConsentEntry(
                purpose: ConsentPurpose.aiTransfer,
                granted: true,
                textVersion: 'ai-text-v2',
                scopeVersion: 1,
                decidedAt: DateTime.utc(2026, 1, 1),
                source: 'old',
                accountId: 'user-a',
              ),
            ]),
          );
          await store.writeSyncedScope('user-a', confirmed);
          final s = make();
          final r = await s.grant(ConsentPurpose.aiTransfer, source: 'again');
          expect(r.outcome, ConsentOutcome.done);
          expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
          // Once taken, nothing is sent again.
          expect(await s.retryPending(), isTrue);
          expect(remote.calls, hasLength(1));
        },
      );
    }

    test(
      'an older consent is taken off the server at the next start',
      () async {
        store = InMemoryConsentStore(
          initial: ConsentSnapshot([
            ConsentEntry(
              purpose: ConsentPurpose.aiTransfer,
              granted: true,
              textVersion: 'ai-text-v2',
              scopeVersion: 1,
              decidedAt: DateTime.utc(2026, 1, 1),
              source: 'old',
              accountId: 'user-a',
            ),
          ]),
        );
        await store.writeSyncedScope('user-a', 'normal');
        expect(await make().retryPending(), isTrue);
        expect(remote.calls, ['DELETE user-a']);
      },
    );

    test(
      'depo yazamıyor (VERME): hiçbir şey değişmez, sunucuya gidilmez',
      () async {
        store.failWrites = true;
        final r = await make().grant(ConsentPurpose.aiTransfer, source: 's');
        expect(r.outcome, ConsentOutcome.storageFailed);
        expect(r.changed, isFalse);
        expect(remote.calls, isEmpty);
        expect(store.read(), ConsentSnapshot.empty);
      },
    );

    test(
      'depo yazamıyor (GERİ ÇEKME): kapı yine kapanır, sunucu DELETE denenir, kullanıcıya söylenir',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 's');
        remote.calls.clear();
        store.failWrites = true;
        final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'x');
        expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
        expect(r.changed, isTrue);
        expect(
          ui.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          isFalse,
          reason: 'bellek kapısı (yapay zekâ kapısının okuduğu durum) kapandı',
        );
        expect(remote.calls, [
          'DELETE user-a',
        ], reason: 'kayıt saklanamasa da sunucuya geri çekilmiş karar gider');
      },
    );

    test(
      'kayıt yazılamayan geri çekmeden SONRA başka karar kapıyı yeniden AÇMAZ; eski kayıt sunucuya PUT edilmez',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        remote.calls.clear();
        store.failWrites = true;
        final w = await s.withdraw(ConsentPurpose.aiTransfer, source: 'b');
        expect(w.outcome, ConsentOutcome.withdrawnUnsaved);
        expect(remote.calls, ['DELETE user-a']);
        remote.calls.clear();

        // Depo düzelir; kullanıcı BAŞKA bir izni (R3) verir.
        store.failWrites = false;
        final r3 = await s.grant(ConsentPurpose.crashReport, source: 'c');
        expect(r3.outcome, ConsentOutcome.done);
        expect(
          ui.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          isFalse,
          reason: 'bellek kapısı kullanıcı eylemi olmadan yeniden açılmadı',
        );
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isFalse,
          reason: 'başarılı yazım geri çekilmiş R1 durumunu da saklar',
        );
        expect(await s.retryPending(), isTrue);
        expect(
          remote.calls.where((c) => c.startsWith('PUT')),
          isEmpty,
          reason:
              'eski "verildi" PUT edilmedi (eşitleme kaydı yazılamadığı için '
              'idempotent DELETE yinelenebilir)',
        );
        expect(store.synced['user-a'], '');
      },
    );

    test(
      'eşitleme kaydı kayıp/okunamazken geri çekme DELETE\'siz "eşit" sayılmaz',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        remote.calls.clear();
        store.synced.remove('user-a'); // harita bozuldu / okunamadı
        final r = await s.withdraw(ConsentPurpose.aiTransfer, source: 'b');
        expect(r.outcome, ConsentOutcome.done);
        expect(remote.calls, ['DELETE user-a']);
        expect(store.synced['user-a'], '');
      },
    );

    test('PUT ve DELETE iç içe geçmez (sunucu sıralamaz)', () async {
      final s = make();
      remote.gate = Completer<void>();
      final a = s.grant(ConsentPurpose.aiTransfer, source: 'a');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final b = s.withdraw(ConsentPurpose.aiTransfer, source: 'b');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(remote.calls, [
        'PUT user-a ai-text-v3 normal',
      ], reason: 'DELETE PUT bitmeden başlamamalı');
      remote.gate!.complete();
      await Future.wait([a, b]);
      expect(remote.calls, ['PUT user-a ai-text-v3 normal', 'DELETE user-a']);
      expect(remote.maxActive, 1);
      expect(
        store.read().status(ConsentPurpose.aiTransfer, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
    });

    test(
      'GERİ ÇEKME sunucuyu BEKLEMEZ: PUT uçuştayken yerel kapı hemen kapanır',
      () async {
        final s = make();
        remote.gate = Completer<void>();
        final grantDone = s.grant(ConsentPurpose.aiTransfer, source: 'a');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(remote.calls, [
          'PUT user-a ai-text-v3 normal',
        ], reason: 'uçuşta');
        // Geri çek: sunucu kuyruğu dolu ama yerel kapı beklememeli.
        final withdrawDone = s.withdraw(ConsentPurpose.aiTransfer, source: 'b');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isFalse,
          reason: 'sunucu PUT\'u bitmeden yerel kayıt geri çekildi',
        );
        expect(
          ui.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          isFalse,
        );
        remote.gate!.complete();
        await Future.wait([grantDone, withdrawDone]);
        expect(remote.calls.last, 'DELETE user-a');
        expect(store.synced['user-a'], '');
      },
    );

    test(
      'R3 geri çekme de bir R1 PUT\'unun arkasında kalmaz (Sentry hemen kapanır)',
      () async {
        final s = make();
        remote.gate = Completer<void>();
        final r1 = s.grant(ConsentPurpose.aiTransfer, source: 'a');
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await s.withdraw(ConsentPurpose.crashReport, source: 'b');
        expect(effects.calls, contains('crash:false'));
        remote.gate!.complete();
        await r1;
      },
    );

    test(
      'sunucuya giden istek hesabı taşır; oturum başka hesaba geçtiyse yapılmaz',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 's');
        remote.calls.clear();
        // Bekleyen iş user-a için; oturum şimdi user-b.
        store.synced['user-a'] = '?';
        account = 'user-b';
        expect(await s.retryPending(), isTrue); // user-b için bir şey yok
        expect(remote.calls, isEmpty);
      },
    );
  });

  group('R6 yapay zekâya giden sağlık bilgisi (L2-173)', () {
    test(
      'ver: R1 açıkken kapsam sağlıkla genişler (PUT normal,health)',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        remote.calls.clear();
        await s.grant(ConsentPurpose.aiHealth, source: 'b');
        expect(remote.calls, ['PUT user-a ai-text-v3 normal,health']);
      },
    );

    test(
      'geri çek: sunucu kapsamı daralır, telefondaki sağlık bağı ve R1 sürer',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.aiTransfer, source: 'a');
        await s.grant(ConsentPurpose.aiHealth, source: 'b');
        remote.calls.clear();
        await s.withdraw(ConsentPurpose.aiHealth, source: 'c');
        expect(effects.calls, isEmpty);
        expect(remote.calls, ['PUT user-a ai-text-v3 normal']);
        expect(
          store.read().isGranted(
            ConsentPurpose.aiTransfer,
            accountId: 'user-a',
          ),
          isTrue,
        );
      },
    );

    test(
      'hesapsız (oturum yok) VERİLEMEZ: kayıt yazılmaz (hesaba bağlı)',
      () async {
        account = null;
        final r = await make().grant(ConsentPurpose.aiHealth, source: 's');
        expect(r.outcome, ConsentOutcome.signedOut);
        expect(store.read(), ConsentSnapshot.empty);
      },
    );
  });

  group('R2 sağlık verisi', () {
    test('ver: R1 kapalıyken sunucuya HİÇ gitmez', () async {
      final r = await make().grant(
        ConsentPurpose.health,
        source: 'health.connect',
      );
      expect(r.outcome, ConsentOutcome.done);
      expect(remote.calls, isEmpty);
      expect(
        store.read().isGranted(ConsentPurpose.health, accountId: 'user-a'),
        isTrue,
      );
      expect(effects.calls, isEmpty);
    });

    test('R1 açıkken de sunucu kapsamına dokunmaz (L2-173)', () async {
      final s = make();
      await s.grant(ConsentPurpose.aiTransfer, source: 'a');
      remote.calls.clear();
      await s.grant(ConsentPurpose.health, source: 'b');
      expect(remote.calls, isEmpty);
      expect(store.synced['user-a'], 'ai-text-v3/normal');
      await s.withdraw(ConsentPurpose.health, source: 'c');
      expect(effects.calls, ['health_withdrawn']);
      expect(remote.calls, isEmpty);
    });

    test('hesapsız verilir: yalnız kişinin kendi kaydı, ağ yok; geri çekme '
        'onu kapatır (L2-173)', () async {
      account = null;
      final s = make();
      final r = await s.grant(ConsentPurpose.health, source: 's');
      expect(r.outcome, ConsentOutcome.done);
      expect(store.read().isGranted(ConsentPurpose.health), isTrue);
      expect(
        store.read().isGranted(ConsentPurpose.health, accountId: 'user-a'),
        isFalse,
      );
      await s.withdraw(ConsentPurpose.health, source: 's');
      expect(store.read().isGranted(ConsentPurpose.health), isFalse);
      expect(remote.calls, isEmpty);
    });

    test(
      'sahip değişimi: A verdi, B oturumda → kapalı; kayıt silinmez; A dönünce geçerli',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.health, source: 'a');
        await s.grant(ConsentPurpose.crashReport, source: 'a');
        account = 'user-b';
        for (final p in [ConsentPurpose.health, ConsentPurpose.crashReport]) {
          expect(
            s.snapshot.status(p, accountId: 'user-b'),
            ConsentStatus.notAsked,
          );
          expect(s.snapshot.isGranted(p, accountId: 'user-b'), isFalse);
          expect(
            s.snapshot.entry(p, accountId: 'user-a')!.granted,
            isTrue,
            reason: 'silinmedi',
          );
        }
        account = null;
        expect(
          s.snapshot.isGranted(ConsentPurpose.health),
          isFalse,
          reason: 'çıkış yapılmış',
        );
        account = 'user-a';
        expect(
          s.snapshot.isGranted(ConsentPurpose.health, accountId: 'user-a'),
          isTrue,
        );
        expect(
          s.snapshot.isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
          isTrue,
        );
      },
    );

    test(
      'yeni sahip rıza verir: kendi kaydı; A\'nınki EZİLMEZ (A→B→A)',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.health, source: 'a');
        account = 'user-b';
        final r = await s.grant(ConsentPurpose.health, source: 'b');
        expect(r.outcome, ConsentOutcome.done);
        expect(
          s.snapshot
              .entry(ConsentPurpose.health, accountId: 'user-b')!
              .accountId,
          'user-b',
        );
        expect(
          s.snapshot.isGranted(ConsentPurpose.health, accountId: 'user-b'),
          isTrue,
        );
        expect(
          s.snapshot.isGranted(ConsentPurpose.health, accountId: 'user-a'),
          isTrue,
          reason: 'A dönünce kendi kaydı geçerli',
        );
        expect(
          store.read().log.where((e) => e.purpose == ConsentPurpose.health),
          hasLength(2),
        );
      },
    );

    test('hesapsız geri çekme (kapatma) yine çalışır: kapı kapanır', () async {
      final s = make();
      await s.grant(ConsentPurpose.health, source: 'a');
      account = null;
      final r = await s.withdraw(ConsentPurpose.health, source: 'x');
      expect(r.changed, isTrue);
      expect(effects.calls, contains('health_withdrawn'));
    });

    test('yeniden rıza: metin değişince kapalı, ver açar', () async {
      store = InMemoryConsentStore(
        initial: ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.health,
            granted: true,
            textVersion: 'health-v0',
            scopeVersion: 1,
            decidedAt: DateTime.utc(2026, 1, 1),
            source: 'old',
            accountId: 'user-a',
          ),
        ]),
      );
      final s = make();
      expect(
        s.snapshot.status(ConsentPurpose.health, accountId: 'user-a'),
        ConsentStatus.needsReconsent,
      );
      await s.grant(ConsentPurpose.health, source: 'again');
      expect(
        s.snapshot.status(ConsentPurpose.health, accountId: 'user-a'),
        ConsentStatus.granted,
      );
    });
  });

  group('R3 çökme raporu', () {
    test('ver: Sentry açılır; geri çek: Sentry kapanır', () async {
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'settings.privacy');
      expect(effects.calls, ['crash:true']);
      expect(remote.calls, isEmpty);
      await s.withdraw(ConsentPurpose.crashReport, source: 'settings.privacy');
      expect(effects.calls, ['crash:true', 'crash:false']);
      expect(
        s.snapshot.status(ConsentPurpose.crashReport, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
    });

    test('depo yazamazsa Sentry AÇILMAZ', () async {
      store.failWrites = true;
      final r = await make().grant(ConsentPurpose.crashReport, source: 's');
      expect(r.outcome, ConsentOutcome.storageFailed);
      expect(effects.calls, isEmpty);
    });

    test('yeniden rıza: eski metinle kapalı, ver açar', () async {
      store = InMemoryConsentStore(
        initial: ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.crashReport,
            granted: true,
            textVersion: 'crash-v0',
            scopeVersion: 1,
            decidedAt: DateTime.utc(2026, 1, 1),
            source: 'old',
            accountId: 'user-a',
          ),
        ]),
      );
      final s = make();
      expect(
        s.snapshot.status(ConsentPurpose.crashReport, accountId: 'user-a'),
        ConsentStatus.needsReconsent,
      );
      await s.grant(ConsentPurpose.crashReport, source: 'again');
      expect(
        s.snapshot.status(ConsentPurpose.crashReport, accountId: 'user-a'),
        ConsentStatus.granted,
      );
      expect(effects.calls, ['crash:true']);
    });
  });

  group('R4 dış yapay zekâ / MCP erişimi', () {
    test('ver hesap ister; geri çek açık belirteçleri iptal ettirir', () async {
      account = null;
      expect(
        (await make().grant(
          ConsentPurpose.externalAccess,
          source: 's',
        )).outcome,
        ConsentOutcome.signedOut,
      );
      account = 'user-a';
      final s = make();
      expect(
        (await s.grant(ConsentPurpose.externalAccess, source: 's')).outcome,
        ConsentOutcome.done,
      );
      expect(remote.calls, isEmpty, reason: 'R4 yapay zekâ kaydına dokunmaz');
      await s.withdraw(ConsentPurpose.externalAccess, source: 's');
      expect(effects.calls, ['external_withdrawn']);
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-a'),
        ConsentStatus.withdrawn,
      );
    });

    test('başka hesapta R4 kapalıdır', () async {
      final s = make();
      await s.grant(ConsentPurpose.externalAccess, source: 's');
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-b'),
        ConsentStatus.notAsked,
      );
    });

    test('yeniden rıza: eski metinle kapalı, ver açar', () async {
      store = InMemoryConsentStore(
        initial: ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.externalAccess,
            granted: true,
            textVersion: 'external-v0',
            scopeVersion: 1,
            decidedAt: DateTime.utc(2026, 1, 1),
            source: 'old',
            accountId: 'user-a',
          ),
        ]),
      );
      final s = make();
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-a'),
        ConsentStatus.needsReconsent,
      );
      await s.grant(ConsentPurpose.externalAccess, source: 'again');
      expect(
        s.snapshot.status(ConsentPurpose.externalAccess, accountId: 'user-a'),
        ConsentStatus.granted,
      );
    });
  });

  test('etki hatası kararı geri almaz', () async {
    final s = ConsentService(
      store: store,
      remote: remote,
      effects: _ThrowingEffects(),
      accountId: () => account,
      onSnapshot: (x) => ui = x,
      clock: () => now,
    );
    final r = await s.grant(ConsentPurpose.crashReport, source: 's');
    expect(r.outcome, ConsentOutcome.done);
    expect(
      store.read().isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
      isTrue,
    );
  });

  group('LIFE-225 yazılamayan geri çekme (servis + depo örtüsü)', () {
    test('depo geri çekmeyi tutar ve bayrağı yazar; servis, depo ve arayüz '
        'aynı kapalı kararı görür', () async {
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'a');
      expect(store.pendingFlagRaised, isFalse);
      store.failWrites = true;
      final r = await s.withdraw(ConsentPurpose.crashReport, source: 'x');
      expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
      expect(store.pendingFlagRaised, isTrue);
      for (final snap in [s.snapshot, store.read(), ui]) {
        expect(
          snap.isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
          isFalse,
        );
      }
    });

    test('sonraki başarılı karar örtüyü ve bayrağı temizler; sonraki verme '
        'normal açar', () async {
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'a');
      store.failWrites = true;
      await s.withdraw(ConsentPurpose.crashReport, source: 'x');
      store.failWrites = false;
      expect(
        (await s.grant(ConsentPurpose.health, source: 'h')).outcome,
        ConsentOutcome.done,
      );
      expect(store.pendingFlagRaised, isFalse, reason: 'bayrak silindi');
      expect(
        store.read().isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
        isFalse,
        reason: 'geri çekme artık diskte',
      );
      expect(
        (await s.grant(ConsentPurpose.crashReport, source: 'again')).outcome,
        ConsentOutcome.done,
      );
      expect(
        s.snapshot.isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
        isTrue,
        reason: 'bayat örtü yeniden verilen izni kapatmaz',
      );
    });

    test('bayrak da yazılamazsa (çift hata) sonuç yine withdrawnUnsaved ve '
        'bu süreçte kapalı', () async {
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'a');
      store
        ..failWrites = true
        ..failFlag = true;
      final r = await s.withdraw(ConsentPurpose.crashReport, source: 'x');
      expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
      expect(store.pendingFlagRaised, isFalse);
      expect(
        s.snapshot.isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
        isFalse,
      );
    });

    test('niyet önce: geri çekmede bayrak yazımdan ÖNCE kurulur ve başarılı '
        'yazım siler; vermede bayrak hiç kurulmaz', () async {
      final probe = _ProbeStore();
      store = probe;
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'a');
      expect(probe.flagAtWrite, [false], reason: 'verme: bayrak yok');
      await s.withdraw(ConsentPurpose.crashReport, source: 'b');
      expect(probe.flagAtWrite, [
        false,
        true,
      ], reason: 'geri çekme: önce bayrak');
      expect(probe.pendingFlagRaised, isFalse, reason: 'başarılı yazım sildi');
    });

    test('yazım ATARSA: geri çekme örtüde kalır (kapalı, bayrak var); verme '
        'storageFailed ve izin açılmaz', () async {
      final probe = _ProbeStore();
      store = probe;
      final s = make();
      await s.grant(ConsentPurpose.crashReport, source: 'a');
      probe.throwOnWrite = true;
      final w = await s.withdraw(ConsentPurpose.crashReport, source: 'x');
      expect(w.outcome, ConsentOutcome.withdrawnUnsaved);
      expect(
        s.snapshot.isGranted(ConsentPurpose.crashReport, accountId: 'user-a'),
        isFalse,
      );
      expect(probe.pendingFlagRaised, isTrue);
      final g = await s.grant(ConsentPurpose.health, source: 'h');
      expect(g.outcome, ConsentOutcome.storageFailed);
      expect(
        s.snapshot.isGranted(ConsentPurpose.health, accountId: 'user-a'),
        isFalse,
      );
    });

    test('yazılamayan VERME örtü ve bayrak üretmez', () async {
      store.failWrites = true;
      final r = await make().grant(ConsentPurpose.crashReport, source: 'a');
      expect(r.outcome, ConsentOutcome.storageFailed);
      expect(store.pendingFlagRaised, isFalse);
      expect(store.read(), ConsentSnapshot.empty);
    });

    test(
      'R2: yazılamayan geri çekmeden sonra başka karar kapıyı açmaz',
      () async {
        final s = make();
        await s.grant(ConsentPurpose.health, source: 'a');
        store.failWrites = true;
        await s.withdraw(ConsentPurpose.health, source: 'x');
        store.failWrites = false;
        await s.grant(ConsentPurpose.crashReport, source: 'c');
        expect(
          s.snapshot.isGranted(ConsentPurpose.health, accountId: 'user-a'),
          isFalse,
        );
      },
    );
  });

  test(
    '"Şimdi değil": hiçbir şey yazılmaz, hiçbir ağ/etki yok (izin kapalı kalır)',
    () {
      // "Şimdi değil" bir servis çağrısı değildir: arayüz hiçbir şey çağırmaz.
      expect(store.read(), ConsentSnapshot.empty);
      for (final p in ConsentPurpose.values) {
        expect(store.read().isGranted(p, accountId: 'user-a'), isFalse);
      }
      expect(remote.calls, isEmpty);
      expect(effects.calls, isEmpty);
    },
  );
}

/// Yazım anında bayrağın durumunu kaydeder; isteğe bağlı yazımı atar.
class _ProbeStore extends InMemoryConsentStore {
  final flagAtWrite = <bool>[];
  bool throwOnWrite = false;

  @override
  Future<bool> write(ConsentSnapshot snapshot) async {
    flagAtWrite.add(pendingFlagRaised);
    if (throwOnWrite) throw StateError('yazım attı');
    return super.write(snapshot);
  }
}

class _ThrowingEffects implements ConsentEffects {
  @override
  Future<void> setCrashReporting(bool enabled) async => throw StateError('x');
  @override
  Future<void> healthWithdrawn() async => throw StateError('x');
  @override
  Future<void> externalWithdrawn() async => throw StateError('x');
}
