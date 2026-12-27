// K6-A ekranı. L2-167: burada anahtar üretilmez; istemciye verilecek adres,
// yalnız bu hesabın bağlantıları, iptal.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/crypto/mcp_envelope.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';
import 'package:lifeos/features/settings/domain/mcp_authorize_request.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';
import 'package:lifeos/features/settings/mcp_authorize_screen.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class _Remote implements McpRemote {
  final revoked = <String>[];
  @override
  bool get available => true;
  @override
  Future<McpClientFacts?> clientFacts({
    required String clientId,
    required String redirectUri,
  }) async => null;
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

class _Vault implements McpKeyVault {
  @override
  Future<List<int>?> read(String tokenId) async => null;
  @override
  Future<void> write(String tokenId, List<int> key) async {}
  @override
  Future<void> delete(String tokenId) async {}
}

McpTokenRecord _record(String id, String owner, String label) => McpTokenRecord(
  tokenId: id,
  label: label,
  categories: {McpCategory.life},
  createdAt: DateTime.now(),
  expiresAt: DateTime.now().add(kMcpGrantLifetime),
  ownerId: owner,
);

void main() {
  _l2177();
  testWidgets('adres görünür, anahtar üretimi yok; yalnız bu hesabın '
      'bağlantısı listelenir ve iptal edilir', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await const McpTokenStore().saveAll([
      _record('a' * 32, 'owner-a', 'Mine'),
      _record('b' * 32, 'owner-b', 'Theirs'),
    ]);
    tester.view.physicalSize = const Size(402, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final remote = _Remote();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mcpResourceProvider.overrideWithValue(
            'https://fixture.invalid/functions/v1/mcp',
          ),
          mcpConnectServiceProvider.overrideWith(
            (ref) => McpConnectService(
              remote: remote,
              vault: _Vault(),
              consentGranted: () => true,
              isAdult: () => true,
              accountId: () => 'owner-a',
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: McpConnectScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('mcp-server-address')), findsOneWidget);
    expect(
      find.text('https://fixture.invalid/functions/v1/mcp'),
      findsOneWidget,
    );
    // The old way of a key made here is gone.
    expect(find.byKey(const ValueKey('mcp-connect')), findsNothing);
    expect(find.byKey(const ValueKey('mcp-token-once')), findsNothing);
    expect(find.byType(TextField), findsNothing);

    expect(find.text('Mine'), findsOneWidget);
    expect(find.text('Theirs'), findsNothing);
    await tester.tap(find.text('Revoke'));
    await tester.pumpAndSettle();
    expect(remote.revoked, ['a' * 32]);
  });
}

void _l2177() {
  testWidgets('L2-177: the screen says where the summary goes from the one '
      'table, also before an address is known', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final l = lookupAppLocalizations(const Locale('tr'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mcpResourceProvider.overrideWithValue(null),
          mcpConnectServiceProvider.overrideWithValue(
            McpConnectService(
              remote: const DisabledMcpRemote(),
              vault: const SecureMcpKeyVault(),
              consentGranted: () => false,
              isAdult: () => true,
              accountId: () => null,
            ),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: McpConnectScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('mcp-destination'))).data,
      dataFlowLine(l, DataFlow.externalAccess),
    );
  });
}
