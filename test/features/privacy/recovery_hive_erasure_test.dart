import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/domain/cell.dart';

import '../../helpers/consent_fixtures.dart' show resetConsentProcessState;

Session _syntheticSession() {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final jwt =
      '${encode({'alg': 'HS256', 'typ': 'JWT'})}.${encode({'sub': 'synthetic-user', 'exp': DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/ 1000})}.synthetic-signature';
  return Session(
    accessToken: jwt,
    refreshToken: 'synthetic-refresh',
    tokenType: 'bearer',
    user: const User(
      id: 'synthetic-user',
      appMetadata: {},
      userMetadata: {},
      aud: 'authenticated',
      createdAt: '2026-09-13T00:00:00Z',
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory support;
  late Directory documents;
  late Directory cache;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 13 + 5) % 256));

  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_recovery_hive_');
    support = await Directory('${fixture.path}/support').create();
    documents = await Directory('${fixture.path}/documents').create();
    cache = await Directory('${fixture.path}/cache').create();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'synthetic-key': 'synthetic-value',
    });
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(support.path, cipher: cipher);
    for (final scope in ['owner', 'other-owner']) {
      ScopeService.setCurrentUserId(scope);
      await HiveService.writeTracker('private', {
        'id': 'private',
        'title': 'private-$scope',
      });
    }
    await Hive.box<Map>(
      'vehicles_data',
    ).put('private', {'plate': 'private-plate'});
    final legacy = await Hive.openBox<Map>('legacy_private_unknown');
    await legacy.put('private', {'note': 'private-legacy'});
    await legacy.flush();
    await File(
      '${support.path}/legacy_private_unknown.hive',
    ).copy('${support.path}/legacy_private_unknown.hivec');
    await File('${documents.path}/user-export.json').writeAsString('preserve');
    await File('${support.path}/model.bin').writeAsString('preserve-model');
  });

  tearDown(() async {
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });

  test(
    'same-process recovery reopens the real boot-owned Brain database',
    () async {
      // Plain SQLite proves lifecycle/file ownership, not native encryption.
      final file = File('${documents.path}/brain.sqlite');
      BrainDatabase open() => BrainDatabase(NativeDatabase(file));
      final container = ProviderContainer(
        overrides: persistentBrainOverrides(
          open(),
          reopen: () async =>
              BrainOpenResult(open(), BrainStorageMode.inMemoryFallback),
        ),
      );
      final owner = container.read(brainPersistenceOwnerProvider)!;
      addTearDown(() async {
        container.dispose();
        await owner.close();
      });
      container.read(privateDataErasureProvider);
      final old = container.read(brainRepositoryProvider);
      final now = DateTime(2026, 9, 13);
      Cell cell(String id) => Cell(
        id: id,
        family: CellFamily.entity,
        domain: LifeDomain.health,
        kind: 'allergy',
        label: '$id-allergy',
        provenance: Provenance.userStated,
        occurredAt: now,
        recordedAt: now,
      );
      await old.upsertCell(cell('private'));
      expect(await old.cellCount(), 1);
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: support,
      );
      await container.pump();
      final fresh = container.read(brainRepositoryProvider);
      expect(await fresh.cellCount(), 0);
      await expectLater(
        old.upsertCell(cell('late')),
        throwsA(isA<BrainOperationCancelled>()),
      );
      await fresh.upsertCell(cell('new'));
      expect(await fresh.cellCount(), 1);
      container.dispose();
      await owner.close();
      final reopened = open();
      try {
        expect((await reopened.select(reopened.cells).get()).map((c) => c.id), [
          'new',
        ]);
      } finally {
        await reopened.close();
      }
    },
  );

  test(
    'an in-flight SDK refresh cannot restore the erased runtime session',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final events = <AuthChangeEvent>[];
      var logoutCalls = 0;
      final client = SupabaseClient(
        'https://recovery-fixture.invalid',
        'synthetic-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
        httpClient: MockClient((request) async {
          if (request.url.path == '/auth/v1/token') {
            entered.complete();
            await release.future;
            return http.Response(
              jsonEncode(_syntheticSession().toJson()),
              200,
              request: request,
            );
          }
          expect(request.url.path, '/auth/v1/logout');
          expect(request.url.queryParameters['scope'], 'local');
          logoutCalls++;
          return http.Response('', 204, request: request);
        }),
      );
      addTearDown(client.dispose);
      final subscription = client.auth.onAuthStateChange.listen(
        (event) => events.add(event.event),
      );
      addTearDown(subscription.cancel);
      await client.auth.recoverSession(
        jsonEncode(_syntheticSession().toJson()),
      );
      // recoverSession itself emits tokenRefreshed; only later events belong
      // to the deliberately delayed request under test.
      await Future<void>.delayed(Duration.zero);
      events.clear();
      final pending = client.auth.refreshSession();
      await entered.future;
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: support,
        authClient: client,
      );
      expect(client.auth.currentSession, isNull);
      release.complete();
      await pending;
      await Future<void>.delayed(Duration.zero);
      expect(logoutCalls, 1);
      expect(client.auth.currentSession, isNull);
      expect(events, contains(AuthChangeEvent.signedOut));
      expect(events, isNot(contains(AuthChangeEvent.tokenRefreshed)));
    },
  );

  test(
    'recovery forgets a pending consent withdrawal (account identity) held in '
    'memory and the flag cache (LIFE-225)',
    () async {
      addTearDown(resetConsentProcessState);
      const store = SecureSettingsConsentStore();
      await store.holdPendingWithdrawal(
        ConsentSnapshot.empty.withWithdrawal(
          ConsentPurpose.crashReport,
          at: DateTime.utc(2026, 12, 3),
          source: 'test',
          accountId: 'synthetic-user',
        ),
      );
      expect(store.read().accountIds(ConsentPurpose.values.toSet()), {
        'synthetic-user',
      });
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: support,
      );
      expect(
        store.read(),
        ConsentSnapshot.empty,
        reason: 'silinen hesabın bekleyen geri çekmesi bellekte kalmadı',
      );
    },
  );

  test(
    'recovery removes legacy preference data but preserves its resume marker',
    () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user.persona', 'parent');
      await prefs.setString('old-private-extension', 'private-legacy');
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: support,
      );
      await prefs.reload();
      expect(prefs.getKeys(), {'integrity_wipe_state'});
      expect(await FailureJournal.getWipeState(), 'completed');
    },
  );

  test(
    'failed on-disk recovery keeps a durable resume marker and can retry',
    () async {
      // Close before denying directory writes: isolate unlink failure from close.
      await Hive.close();
      expect((await Process.run('chmod', ['0555', support.path])).exitCode, 0);
      try {
        await expectLater(
          SecureWipeService.wipeAllData(
            documentsDir: documents,
            tempDir: cache,
            supportDir: support,
          ),
          throwsA(isA<HiveWipeIncomplete>()),
        );
        expect(await FailureJournal.getWipeState(), 'started');
        expect(
          (await const FlutterSecureStorage().readAll())['synthetic-key'],
          'synthetic-value',
        );
      } finally {
        expect(
          (await Process.run('chmod', ['0755', support.path])).exitCode,
          0,
        );
      }
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: support,
      );
      expect(await FailureJournal.getWipeState(), 'completed');
      expect(
        (await support.list().toList()).map((e) => e.uri.pathSegments.last),
        ['model.bin'],
      );
    },
  );

  for (final serverFails in [false, true]) {
    test(
      'recovery removes runtime auth even when logout server fails=$serverFails',
      () async {
        final requests = <http.Request>[];
        final client = SupabaseClient(
          'https://recovery-fixture.invalid',
          'synthetic-key',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient((request) async {
            requests.add(request);
            expect(request.url.path, '/auth/v1/logout');
            expect(request.url.queryParameters['scope'], 'local');
            return http.Response(
              serverFails ? '{"msg":"fixture-revocation-unavailable"}' : '',
              serverFails ? 400 : 204,
              request: request,
            );
          }),
        );
        addTearDown(client.dispose);
        await client.auth.recoverSession(
          jsonEncode(_syntheticSession().toJson()),
        );
        expect(client.auth.currentUser?.id, 'synthetic-user');
        await SecureWipeService.wipeAllData(
          documentsDir: documents,
          tempDir: cache,
          supportDir: support,
          authClient: client,
        );
        expect(client.auth.currentSession, isNull);
        expect(requests.length, 1);
        expect(await FailureJournal.getWipeState(), 'completed');
      },
    );
  }

  for (final cold in [false, true]) {
    test(
      'recovery erases actual Hive files, including unknown boxes (cold=$cold)',
      () async {
        final before = await support.list().toList();
        final owned = before
            .where(
              (file) => RegExp(r'\.(hive|hivec|lock)$').hasMatch(file.path),
            )
            .toList();
        expect(owned.length, greaterThan(20));
        if (cold) {
          await Hive.close();
          HiveService.debugResetInitializedForTesting();
        }
        await SecureWipeService.wipeAllData(
          documentsDir: documents,
          tempDir: cache,
          supportDir: support,
        );
        expect(owned.where((file) => file.existsSync()), isEmpty);
        expect(Hive.isBoxOpen('vehicles_data'), isFalse);
        expect(HiveService.isInitialized, isFalse);
        expect(await FailureJournal.getWipeState(), 'completed');
        expect(
          await File('${documents.path}/user-export.json').readAsString(),
          'preserve',
        );
        expect(
          await File('${support.path}/model.bin').readAsString(),
          'preserve-model',
        );
        await HiveService.initForTesting(support.path, cipher: cipher);
        expect(HiveService.readTrackers(), isEmpty);
        expect(Hive.box<Map>('vehicles_data').isEmpty, isTrue);
        final fresh = await EncryptedBoxOpener.open<Map>(
          'legacy_private_unknown',
        );
        expect(fresh.isEmpty, isTrue);
        await fresh.put('new', {'note': 'fresh'});
        await Hive.close();
        await HiveService.initForTesting(support.path, cipher: cipher);
        final reopened = await EncryptedBoxOpener.open<Map>(
          'legacy_private_unknown',
        );
        expect(reopened.keys.toList(), ['new']);
      },
    );
  }
}
