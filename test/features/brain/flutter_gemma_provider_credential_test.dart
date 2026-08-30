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
      );
      await service.ensureReady();
      expect(await service.isAvailable(), isTrue);
      expect(resolverCalls, 0);
      expect(downloadCalls, 0);
    },
  );
}
