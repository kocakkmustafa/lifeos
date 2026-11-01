import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/features/brain/integrations/flutter_gemma_local_ai_service.dart';

void main() {
  test(
    'BYOK-RED-15 download requires consent and active verified HF BYOK',
    () async {
      final requested = <ProviderId>[];
      var downloadCalls = 0;
      final service = FlutterGemmaLocalAiService(
        credentialResolver: (provider) async {
          requested.add(provider);
          throw const ProviderCredentialUnavailable('missing');
        },
        isModelInstalled: () async => false,
        initializeForDownload: (_) async => downloadCalls++,
        downloadConsent: () => true,
      );
      await service.ensureReady();
      expect(downloadCalls, 0);
      expect(requested, [ProviderId.huggingFace]);
    },
  );

  test(
    'BYOK-RED-16 revoked BYOK does not disable boot or installed model',
    () async {
      var resolverCalls = 0;
      var downloadCalls = 0;
      final service = FlutterGemmaLocalAiService(
        credentialResolver: (_) async {
          resolverCalls++;
          throw const ProviderCredentialUnavailable('revoked');
        },
        isModelInstalled: () async => true,
        initializeForDownload: (_) async => downloadCalls++,
        downloadConsent: () => true,
        loadActiveModel: (_) async => true,
        embeddingEnabled: false,
      );
      await service.ensureReady();
      expect(await service.isAvailable(), isTrue);
      expect(resolverCalls, 0);
      expect(downloadCalls, 0);
    },
  );

  test(
    'deferred consent and transient credential failure remain retryable',
    () async {
      var consent = false;
      var credentialCalls = 0;
      var downloadCalls = 0;
      final service = FlutterGemmaLocalAiService(
        credentialResolver: (_) async {
          credentialCalls++;
          if (credentialCalls == 1) {
            throw const ProviderCredentialUnavailable('temporarilyMissing');
          }
          return ProviderSecret.parse(
            ProviderId.huggingFace,
            'hf_retryable_user_value_123',
          );
        },
        isModelInstalled: () async => false,
        initializeForDownload: (_) async => downloadCalls++,
        downloadConsent: () => consent,
        embeddingEnabled: false,
        loadActiveModel: (_) async => true,
      );

      await service.ensureReady();
      expect(credentialCalls, 0);
      consent = true;
      await service.ensureReady();
      expect(credentialCalls, 1);
      expect(downloadCalls, 0);
      await service.ensureReady();
      expect(credentialCalls, 2);
      expect(downloadCalls, 1);
      expect(await service.isAvailable(), isTrue);
    },
  );

  test('valid concurrent initialization remains single-flight', () async {
    final release = Completer<void>();
    var downloadCalls = 0;
    final service = FlutterGemmaLocalAiService(
      credentialResolver: (_) async => ProviderSecret.parse(
        ProviderId.huggingFace,
        'hf_single_flight_user_value_123',
      ),
      isModelInstalled: () async => false,
      initializeForDownload: (_) async {
        downloadCalls++;
        await release.future;
      },
      downloadConsent: () => true,
      embeddingEnabled: false,
      loadActiveModel: (_) async => true,
    );

    final first = service.ensureReady();
    final second = service.ensureReady();
    expect(identical(first, second), isTrue);
    await Future<void>.delayed(Duration.zero);
    expect(downloadCalls, 1);
    release.complete();
    await Future.wait([first, second]);
    expect(downloadCalls, 1);
  });

  test(
    'verified BYOK reaches main fallback and embedder gated downloads',
    () async {
      final observed = <String, String>{};
      final service = FlutterGemmaLocalAiService(
        credentialResolver: (_) async => ProviderSecret.parse(
          ProviderId.huggingFace,
          'hf_all_gated_downloads_123',
        ),
        isModelInstalled: () async => false,
        initializeForDownload: (token) async => observed['main'] = token,
        downloadConsent: () => true,
        loadActiveModel: (_) async => false,
        installModelForDownload: (spec, token) async {
          expect(spec, GemmaModelSpec.forProfile(GemmaModelProfile.basic));
          observed['fallback'] = token;
          return true;
        },
        installEmbedderForDownload: (token) async {
          observed['embedder'] = token;
        },
      );

      await service.ensureReady();
      expect(observed.keys, containsAll(['main', 'fallback', 'embedder']));
      expect(observed.values.toSet(), {'hf_all_gated_downloads_123'});
      expect(service.toString(), isNot(contains('hf_all_gated_downloads_123')));
    },
  );
}
