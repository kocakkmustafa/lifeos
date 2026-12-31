// LIFE-155 · üretim kablolaması: rıza kapısının uygulamaya takıldığı yerler.
// Birim testleri servis ve kapıyı tek tek sınar; burada `lib/app/di` bağları
// (yapay zekâ kapısının kararı, izin sonuçları, MCP sağlayıcısı) gerçek
// sağlayıcılarla sınanır.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/consent_providers.dart' as di;
import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/app/di/health_integration_providers.dart';
import 'package:lifeos/features/health/integrations/consent_gated_health_service.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

import '../helpers/consent_fixtures.dart';

class _NoServer implements ConsentRemote {
  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async {}

  @override
  Future<void> delete({required String account}) async {}
}

class _Health extends HealthPlatformServiceStub {
  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async => {for (final t in types) t: HealthPermissionStatus.authorized};

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async => {for (final t in types) t: HealthPermissionStatus.authorized};
}

class _McpRemote implements McpRemote {
  final revoked = <String>[];
  @override
  bool get available => true;
  @override
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) async => McpClientFacts(
    name: 'Known',
    country: 'US',
    terms: Uri.parse('https://client.example/terms'),
    training: McpTraining.choice,
  );
  @override
  Future<void> authorize({
    required McpAuthorizeRequest request,
    required McpTokenRecord record,
    required String codeSha256,
    required String keySha256,
    required String wrappedKey,
    required McpEnvelope envelope,
  }) async {}
  @override
  Future<void> refresh({
    required String tokenId,
    required Set<McpCategory> categories,
    required McpEnvelope envelope,
  }) async {}
  @override
  Future<void> revoke(String tokenId) async => revoked.add(tokenId);
  @override
  Future<List<McpAccessEntry>> accessLog(String tokenId) async => const [];
}

McpAuthorizeRequest _request() => parseMcpAuthorizeRequest(
  Uri.parse(
    '/lifeos/auth/mcp/authorize?response_type=code&client_id=known-client'
    '&redirect_uri=https%3A%2F%2Fclient.example%2Fcb'
    '&code_challenge=${'A' * 43}&code_challenge_method=S256'
    '&resource=https%3A%2F%2Ffixture.invalid%2Ffunctions%2Fv1%2Fmcp',
  ),
  resource: 'https://fixture.invalid/functions/v1/mcp',
).$1!;

class _Vault implements McpKeyVault {
  final keys = <String, List<int>>{};
  @override
  Future<List<int>?> read(String tokenId) async => keys[tokenId];
  @override
  Future<void> write(String tokenId, List<int> key) async =>
      keys[tokenId] = key;
  @override
  Future<void> delete(String tokenId) async => keys.remove(tokenId);
}

class _Record implements ConsentDecisions {
  bool refuses = false;
  @override
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  }) async {
    if (refuses) throw const ConsentRemoteFailure('refused');
  }
}

void main() {
  group('aiConsentAllows: yapay zekâ kapısının üretim kararı', () {
    test('kayıt boşken (varsayılan) HER görev kapalı', () {
      for (final task in AiTextTask.values) {
        expect(
          aiConsentAllows(ConsentSnapshot.empty, task, 'user-a'),
          isFalse,
          reason: task.wire,
        );
      }
    });

    test('L2-173: a health consent the server does not have yet holds every '
        'request that may hold health data, and only those', () async {
      ConsentService.debugResetQueues();
      addTearDown(ConsentService.debugResetQueues);
      Future<bool> waits(Set<ConsentPurpose> granted, _Record record) async {
        final container = ProviderContainer(
          overrides: [
            ...consentOverrides(granted: granted, accountId: 'user-a'),
            consentDecisionsProvider.overrideWithValue(record),
          ],
        );
        addTearDown(container.dispose);
        final asked = Provider((ref) => aiHealthReportWaits(ref, 'user-a'));
        final first = container.read(asked);
        await container.read(consentServiceProvider).sendDecisions();
        expect(container.refresh(asked), first && record.refuses);
        ConsentService.debugResetQueues();
        return first;
      }

      const ai = ConsentPurpose.aiTransfer, aiHealth = ConsentPurpose.aiHealth;
      const health = ConsentPurpose.health;
      expect(await waits({ai}, _Record()), isFalse);
      expect(await waits({ai, health}, _Record()), isFalse, reason: 'no R6');
      expect(await waits({ai, aiHealth}, _Record()), isFalse);
      expect(await waits({ai, aiHealth, health}, _Record()), isTrue);
      final refusing = _Record()..refuses = true;
      expect(await waits({ai, aiHealth, health}, refusing), isTrue);
    });

    test('yalnız R1: ask açık, çıkarım görevleri kapalı', () {
      final snap = consentFixture(
        granted: {ConsentPurpose.aiTransfer},
        accountId: 'user-a',
      );
      expect(aiConsentAllows(snap, AiTextTask.ask, 'user-a'), isTrue);
      for (final t in [
        AiTextTask.journalExtract,
        AiTextTask.metricsExtract,
        AiTextTask.narrativeExtract,
      ]) {
        expect(aiConsentAllows(snap, t, 'user-a'), isFalse, reason: t.wire);
      }
    });

    test('R1 + R6 + finans seçimi: çıkarım görevleri açılır (LIFE-194)', () {
      final snap = consentFixture(
        granted: {ConsentPurpose.aiTransfer, ConsentPurpose.aiHealth},
        accountId: 'user-a',
        aiScope: {AiDataClass.finance},
      );
      for (final t in [
        AiTextTask.journalExtract,
        AiTextTask.metricsExtract,
        AiTextTask.narrativeExtract,
      ]) {
        expect(aiConsentAllows(snap, t, 'user-a'), isTrue, reason: t.wire);
      }
    });

    test('rıza başka hesaba aitse kapalı', () {
      final snap = consentFixture(
        granted: {ConsentPurpose.aiTransfer},
        accountId: 'user-a',
      );
      expect(aiConsentAllows(snap, AiTextTask.ask, 'user-b'), isFalse);
    });
  });

  group('consentOverrides: izin sonuçları gerçek sağlayıcılarla', () {
    late Directory tempDir;

    setUp(() async {
      ConsentService.debugResetQueues();
      SharedPreferences.setMockInitialValues({});
      tempDir = await Directory.systemTemp.createTemp('lifeos_consent_wire_');
      await HiveService.initForTesting(tempDir.path);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await tempDir.delete(recursive: true);
    });

    test(
      'R2 geri çekilince gerçek sağlık bildiricisi bağlantıyı keser ve bayrağı kapatır',
      () async {
        final store = InMemoryConsentStore(
          initial: consentFixture(
            granted: {ConsentPurpose.aiTransfer, ConsentPurpose.health},
            accountId: 'user-a',
          ),
        );
        final container = ProviderContainer(
          overrides: [
            ...consentOverrides(store: store, accountId: 'user-a'),
            di.consentEffectsOverride,
            consentRemoteProvider.overrideWithValue(_NoServer()),
            healthPlatformServiceProvider.overrideWithValue(_Health()),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(healthSyncProvider.notifier);
        expect(await notifier.connect(), isTrue);
        expect(container.read(healthSyncProvider).connected, isTrue);
        expect(HiveService.readSecureSetting('health_connected'), isTrue);

        final r = await container
            .read(consentServiceProvider)
            .withdraw(ConsentPurpose.health, source: 'test');
        expect(r.outcome, ConsentOutcome.done);
        expect(container.read(healthSyncProvider).connected, isFalse);
        expect(HiveService.readSecureSetting('health_connected'), isFalse);
        expect(
          container
              .read(consentSnapshotProvider)
              .isGranted(ConsentPurpose.health),
          isFalse,
        );
      },
    );

    test(
      'R4 geri çekilince açık MCP belirteçleri iptal edilir ve liste tazelenir',
      () async {
        final remote = _McpRemote();
        final vault = _Vault();
        final now = DateTime.now();
        final record = McpTokenRecord(
          tokenId: 'tok-1',
          label: 'test',
          categories: {McpCategory.education},
          createdAt: now,
          expiresAt: now.add(const Duration(minutes: 20)),
          ownerId: 'user-a',
        );
        await const McpTokenStore().saveAll([record]);
        vault.keys['tok-1'] = [1, 2, 3];

        final store = InMemoryConsentStore(
          initial: consentFixture(
            granted: {ConsentPurpose.externalAccess},
            accountId: 'user-a',
          ),
        );
        late final ProviderContainer container;
        container = ProviderContainer(
          overrides: [
            ...consentOverrides(store: store, accountId: 'user-a'),
            di.consentEffectsOverride,
            consentRemoteProvider.overrideWithValue(_NoServer()),
            mcpConnectServiceProvider.overrideWith(
              (ref) => McpConnectService(
                isAdult: () => true,
                remote: remote,
                vault: vault,
                consentGranted: () => true,
                accountId: () => 'user-a',
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        expect(
          (await container.read(mcpTokensProvider.future)).single.revokedAt,
          isNull,
        );
        await container
            .read(consentServiceProvider)
            .withdraw(ConsentPurpose.externalAccess, source: 'test');
        expect(remote.revoked, ['tok-1']);
        expect(vault.keys, isEmpty, reason: 'anahtar cihazdan silindi');
        final after = await container.read(mcpTokensProvider.future);
        expect(after.single.revokedAt, isNotNull, reason: 'liste tazelendi');
      },
    );
  });

  group('healthIntegrationOverrides: üretim bağı R2 kapısını takar', () {
    final from = DateTime(2026, 12, 3);
    final to = from.add(const Duration(days: 1));

    test('R2 yokken gerçek platform servisine HİÇ gidilmez', () async {
      final container = ProviderContainer(
        overrides: [
          ...consentOverrides(accountId: 'user-a'),
          ...healthIntegrationOverrides,
        ],
      );
      addTearDown(container.dispose);
      final service = container.read(healthPlatformServiceProvider);
      expect(service, isA<ConsentGatedHealthPlatformService>());
      // Gerçek eklenti cihaz kanalı ister; kapı çalışmasaydı bu çağrılar
      // platform kanalına giderdi (test ortamında MissingPluginException).
      expect(await service.isAvailable(), isFalse);
      expect(await service.fetchSteps(from, to), 0);
      expect(await service.fetchMenstruationDays(from, to), isEmpty);
      expect(await service.requestMenstruationPermission(), isFalse);
    });
  });

  group('LIFE-225: yazılamayan R2 geri çekmesi, üretim sağlık bağı', () {
    test(
      'kayıt yazılamadı: sağlayıcı yenilense de platforma HİÇ gidilmez',
      () async {
        final store = InMemoryConsentStore(
          initial: consentFixture(
            granted: {ConsentPurpose.health},
            accountId: 'user-a',
          ),
        );
        final container = ProviderContainer(
          overrides: [
            ...consentOverrides(store: store, accountId: 'user-a'),
            consentRemoteProvider.overrideWithValue(_NoServer()),
            ...healthIntegrationOverrides,
          ],
        );
        addTearDown(container.dispose);
        final service = container.read(healthPlatformServiceProvider);
        expect(service, isA<ConsentGatedHealthPlatformService>());
        store.failWrites = true;
        final r = await container
            .read(consentServiceProvider)
            .withdraw(ConsentPurpose.health, source: 'test');
        expect(r.outcome, ConsentOutcome.withdrawnUnsaved);
        container.invalidate(consentSnapshotProvider);
        expect(
          container
              .read(consentSnapshotProvider)
              .isGranted(ConsentPurpose.health, accountId: 'user-a'),
          isFalse,
          reason: 'yenilenen durum örtüyü görür',
        );
        // Kapı çalışmasaydı bu çağrılar platform kanalına giderdi.
        expect(await service.isAvailable(), isFalse);
        expect(
          await service.fetchSteps(
            DateTime(2026, 12, 3),
            DateTime(2026, 12, 4),
          ),
          0,
        );
      },
    );
  });

  group('sahip değişimi (c127c4d): üretim sağlık bağı', () {
    test(
      'R2 başka hesaba aitken (yeni sahip) platforma HİÇ gidilmez',
      () async {
        final container = ProviderContainer(
          overrides: [
            ...consentOverrides(
              accountId: 'yeni-sahip',
              store: InMemoryConsentStore(
                initial: consentFixture(
                  granted: {ConsentPurpose.health},
                  accountId: 'fixture-user',
                ),
              ),
            ),
            ...healthIntegrationOverrides,
          ],
        );
        addTearDown(container.dispose);
        final service = container.read(healthPlatformServiceProvider);
        expect(await service.isAvailable(), isFalse);
        expect(
          await service.fetchSteps(
            DateTime(2026, 12, 3),
            DateTime(2026, 12, 4),
          ),
          0,
        );
      },
    );
  });

  group('mcpConnectServiceProvider: R4 kapısı gerçek sağlayıcıdan', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('R4 yokken onay MCP rıza istisnası atar; istisna ekranın yakaladığı '
        'McpUnavailable ailesindendir', () async {
      final container = ProviderContainer(
        overrides: [
          ...consentOverrides(accountId: 'user-a'),
          mcpRemoteProvider.overrideWithValue(_McpRemote()),
          mcpIsAdultProvider.overrideWithValue(() => true),
        ],
      );
      addTearDown(container.dispose);
      await expectLater(
        container
            .read(mcpConnectServiceProvider)
            .approve(
              request: _request(),
              clientName: 'Known',
              categories: {McpCategory.education},
              periodDays: 30,
              enabledSensitive: const {},
              snapshot: (_, _) async => fail('özet kurulmamalı'),
            ),
        throwsA(allOf(isA<McpConsentRequired>(), isA<McpUnavailable>())),
      );
    });

    test('R4 başka hesaba aitken de onay reddedilir', () async {
      final container = ProviderContainer(
        overrides: [
          // Kayıt user-a'nın; oturumdaki hesap user-b.
          ...consentOverrides(
            accountId: 'user-b',
            store: InMemoryConsentStore(
              initial: consentFixture(
                granted: {ConsentPurpose.externalAccess},
                accountId: 'user-a',
              ),
            ),
          ),
          mcpRemoteProvider.overrideWithValue(_McpRemote()),
          mcpIsAdultProvider.overrideWithValue(() => true),
        ],
      );
      addTearDown(container.dispose);
      await expectLater(
        container
            .read(mcpConnectServiceProvider)
            .approve(
              request: _request(),
              clientName: 'Known',
              categories: {McpCategory.education},
              periodDays: 30,
              enabledSensitive: const {},
              snapshot: (_, _) async => fail('özet kurulmamalı'),
            ),
        throwsA(isA<McpConsentRequired>()),
      );
    });
  });
}
