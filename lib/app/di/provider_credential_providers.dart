import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/features/brain/integrations/http_public_data_gateway.dart';
import 'package:lifeos/features/brain/integrations/public_data_gateway.dart';

ProviderHttpSend providerHttpSend(http.Client client) => (request) async {
  final response = await client.get(request.uri, headers: request.headers);
  return ProviderHttpResponse(response.statusCode);
};

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final providerSecureStorageDriverProvider =
    Provider<ProviderSecureStorageDriver>(
      (ref) => FlutterSecureStorageDriver.platform(),
    );

final providerSecureStorageProvider = Provider<ProviderSecureStorage>(
  (ref) => NamespacedProviderSecureStorage(
    ref.watch(providerSecureStorageDriverProvider),
  ),
);

final providerCredentialStoreProvider = Provider<SecureProviderCredentialStore>(
  (ref) => SecureProviderCredentialStore(
    storage: ref.watch(providerSecureStorageProvider),
  ),
);

final providerBindingLedgerProvider = Provider<ProviderBindingLedger>(
  (ref) => const HiveProviderBindingLedger(),
);

final providerCredentialVerifierProvider = Provider<ProviderCredentialVerifier>(
  (ref) => HttpProviderCredentialVerifier(
    send: providerHttpSend(ref.watch(httpClientProvider)),
  ),
);

final providerCredentialServiceProvider = Provider<ProviderCredentialService>(
  (ref) => ProviderCredentialService(
    store: ref.read(providerCredentialStoreProvider),
    ledger: ref.read(providerBindingLedgerProvider),
    verifier: ref.read(providerCredentialVerifierProvider),
  ),
);

typedef ProviderCredentialResolver =
    Future<ProviderSecret> Function(ProviderId provider);

final providerCredentialResolverProvider = Provider<ProviderCredentialResolver>(
  (ref) => ref.read(providerCredentialServiceProvider).resolve,
);

HttpPublicDataGateway buildPublicDataGateway({
  required ProviderCredentialResolver credentialResolver,
  required Future<String?> Function(Uri uri, {Map<String, String>? headers})
  get,
}) => HttpPublicDataGateway(
  get: get,
  credentialResolver: credentialResolver,
  finnhubHeaderAuthenticationVerified: false,
);

final byokPublicDataGatewayProvider = Provider<PublicDataGateway>((ref) {
  final client = ref.watch(httpClientProvider);
  return buildPublicDataGateway(
    credentialResolver: ref.watch(providerCredentialResolverProvider),
    get: (uri, {headers}) async {
      final response = await client.get(uri, headers: headers);
      return response.statusCode == 200 ? response.body : null;
    },
  );
});
