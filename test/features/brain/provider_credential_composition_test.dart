import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';

void main() {
  test('BYOK-RED-17 composition keeps keyless providers independent', () async {
    final requested = <ProviderId>[];
    final gateway = buildPublicDataGateway(
      credentialResolver: (provider) async {
        requested.add(provider);
        return ProviderSecret.parse(provider, 'cg_value_123456');
      },
      get: (uri, {headers}) async {
        if (uri.host == 'api.frankfurter.dev') {
          return '{"base":"USD","date":"2026-08-31","rates":{"EUR":0.9}}';
        }
        return '{"bitcoin":{"usd":1,"usd_24h_change":0,"last_updated_at":1}}';
      },
    );
    await gateway.quote('BTC');
    expect(requested, [ProviderId.coinGecko]);
    requested.clear();
    await gateway.fx('USD', 'EUR');
    expect(requested, isEmpty);
  });
}
