// L2-167: a client's request reaches the approval screen only through our own
// link and only with the release switch on; the request waits in memory, never
// in the route.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

Future<RouteMatchList> _resolve(WidgetTester t, GoRouter r, String uri) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  return r.routeInformationParser.parseRouteInformationWithDependencies(
    RouteInformation(uri: Uri.parse(uri)),
    ctx,
  );
}

const _query = '?response_type=code&client_id=known-client&state=PRIVATE';

void main() {
  for (final link in const [
    'https://links.yulalab.com/lifeos/auth/mcp/authorize$_query',
    '/lifeos/auth/mcp/authorize$_query',
  ]) {
    testWidgets('$link: approval screen, the request only in the inbox', (
      t,
    ) async {
      final inbox = McpAuthorizeInbox();
      final r = buildAppRouter(mcpEnabled: true, mcpInbox: inbox);
      addTearDown(r.dispose);
      final m = await _resolve(t, r, link);
      expect(m.isError, isFalse);
      expect(m.uri.toString(), kMcpAuthorizePath);
      expect(inbox.take().toString(), endsWith(_query));
      expect(inbox.take(), isNull, reason: 'handed over once');
    });

    testWidgets('$link with the switch off: refused, nothing kept', (t) async {
      final inbox = McpAuthorizeInbox();
      final r = buildAppRouter(mcpEnabled: false, mcpInbox: inbox);
      addTearDown(r.dispose);
      final m = await _resolve(t, r, link);
      expect(m.uri.toString(), kAuthLinkRefusedPath);
      expect(inbox.take(), isNull);
    });
  }

  for (final foreign in const [
    'https://evil.example/lifeos/auth/mcp/authorize$_query',
    'http://links.yulalab.com/lifeos/auth/mcp/authorize$_query',
    'https://links.yulalab.com/lifeos/auth/mcp/authorize/x$_query',
  ]) {
    testWidgets('$foreign: refused, nothing kept', (t) async {
      final inbox = McpAuthorizeInbox();
      final r = buildAppRouter(mcpEnabled: true, mcpInbox: inbox);
      addTearDown(r.dispose);
      final m = await _resolve(t, r, foreign);
      // Refused, or the ordinary link screen for an unknown path of ours.
      expect(m.uri.toString(), isIn([kAuthLinkRefusedPath, kAuthLinkOpenPath]));
      expect(inbox.take(), isNull);
    });
  }

  testWidgets('the approval screen is no route with the switch off', (t) async {
    final r = buildAppRouter(mcpEnabled: false);
    addTearDown(r.dispose);
    final m = await _resolve(t, r, kMcpAuthorizePath);
    expect(m.isError, isTrue);
  });
}
