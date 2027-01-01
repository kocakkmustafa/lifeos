// LIFE-036 · 18+ erişim kapısı: yönlendirme kuralları. Gerçek HiveService
// (geçici klasör) + üretim rota tablosu; redirect çözümlenmiş yol üzerinden
// sınanır.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/settings/domain/mcp_connect_service.dart';

Future<String> _resolve(WidgetTester t, GoRouter r, String path) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  final match = await r.routeInformationParser
      .parseRouteInformationWithDependencies(
        RouteInformation(uri: Uri.parse(path)),
        ctx,
      );
  return match.uri.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late GoRouter router;

  Future<void> boot(
    WidgetTester t, {
    bool existing = false,
    bool nehir = false,
    McpAuthorizeInbox? mcp,
  }) async {
    await t.runAsync(() async {
      dir = Directory.systemTemp.createTempSync('age_gate_router_');
      await HiveService.initForTesting(dir.path);
      if (existing) {
        await HiveService.writeMedicalDisclaimerAccepted(true);
        await HiveService.writeOnboardingCompleted(true);
      }
    });
    router = buildAppRouter(
      nehirEnabled: nehir,
      // The river as the only start screen; with the choice it is '/home'.
      startChoice: !nehir,
      mcpEnabled: mcp != null,
      mcpInbox: mcp,
    );
    addTearDown(router.dispose);
    addTearDown(() async {
      await Hive.close();
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    });
  }

  Future<String> go(WidgetTester t, String p) async =>
      (await t.runAsync(() => _resolve(t, router, p)))!;

  testWidgets('(a) yeni kullanıcı: beyansız her yol /age-gate', (t) async {
    await boot(t);
    expect(HiveService.readAgeDeclaration(), isNull);
    for (final p in ['/', '/home', '/today', '/settings', '/onboarding']) {
      expect(await go(t, p), '/age-gate', reason: p);
    }
    expect(await go(t, '/age-gate'), '/age-gate');
  });

  testWidgets('(b) mevcut kullanıcı: beyan yoksa bir defa ekran, sonra akış', (
    t,
  ) async {
    await boot(t, existing: true);
    expect(await go(t, '/today'), '/age-gate');
    await t.runAsync(() => HiveService.writeAgeDeclaration('adult'));
    expect(await go(t, '/today'), '/today');
  });

  testWidgets('(c) under18: yalnız /age-gate ve dışa aktarma serbest', (
    t,
  ) async {
    await boot(t, existing: true);
    await t.runAsync(() => HiveService.writeAgeDeclaration('under18'));
    for (final p in ['/today', '/settings', '/onboarding', '/home']) {
      expect(await go(t, p), '/age-gate', reason: p);
    }
    expect(await go(t, '/age-gate'), '/age-gate');
    expect(await go(t, '/settings/export-all'), '/settings/export-all');
  });

  testWidgets('(d) /auth ve /reset-password her durumda serbest', (t) async {
    await boot(t);
    for (final decl in <String?>[null, 'under18', 'adult']) {
      if (decl != null) {
        await t.runAsync(() => HiveService.writeAgeDeclaration(decl));
      }
      expect(await go(t, '/auth'), '/auth', reason: '$decl');
      // L2-118: e-posta bağlantısının sonucu da kapıların önündedir.
      for (final link in ['/auth-link', '/lifeos/link-refused']) {
        expect(await go(t, link), link, reason: '$decl');
      }
      expect(
        await go(t, '/reset-password'),
        '/reset-password',
        reason: '$decl',
      );
    }
  });

  testWidgets('(e) adult iken /age-gate köke gider; eski akış aynen', (
    t,
  ) async {
    await boot(t, existing: true);
    await t.runAsync(() => HiveService.writeAgeDeclaration('adult'));
    expect(await go(t, '/age-gate'), '/home');
    expect(await go(t, '/today'), '/today');
    // Onboarding bitmiş: kök /onboarding eski kuralla yine köke döner.
    expect(await go(t, '/onboarding'), '/home');
  });

  testWidgets('nehir açık: adult /age-gate → /nehir; under18 /nehir → kapı', (
    t,
  ) async {
    await boot(t, existing: true, nehir: true);
    expect(await go(t, '/nehir'), '/age-gate');
    await t.runAsync(() => HiveService.writeAgeDeclaration('adult'));
    expect(await go(t, '/age-gate'), '/nehir');
    await t.runAsync(() => HiveService.writeAgeDeclaration('under18'));
    expect(await go(t, '/nehir'), '/age-gate');
    expect(await go(t, '/onboarding/transfer'), '/age-gate');
  });

  testWidgets('L2-175: a request for external access reaches the approval '
      'only past the adult gate', (t) async {
    final inbox = McpAuthorizeInbox();
    await boot(t, existing: true, mcp: inbox);
    const link =
        'https://links.yulalab.com/lifeos/auth/mcp/authorize?client_id=c';
    expect(await go(t, link), '/age-gate');
    expect(await go(t, kMcpAuthorizePath), '/age-gate');
    expect(await go(t, '/settings/mcp'), '/age-gate');
    await t.runAsync(() => HiveService.writeAgeDeclaration('under18'));
    expect(await go(t, link), '/age-gate');
    expect(await go(t, kMcpAuthorizePath), '/age-gate');
    expect(await go(t, '/settings/mcp'), '/age-gate');
    await t.runAsync(() => HiveService.writeAgeDeclaration('adult'));
    expect(await go(t, link), kMcpAuthorizePath);
  });

  testWidgets('beyansız /onboarding/transfer da kapıya gider', (t) async {
    await boot(t);
    expect(await go(t, '/onboarding/transfer'), '/age-gate');
  });

  testWidgets('adult + disclaimer yok: eski akış onboarding\'e yollar', (
    t,
  ) async {
    await boot(t);
    await t.runAsync(() => HiveService.writeAgeDeclaration('adult'));
    expect(await go(t, '/today'), '/onboarding');
  });

  testWidgets('beyan yalnız sonucu saklar, başka anahtara dokunmaz', (t) async {
    await boot(t, existing: true);
    await t.runAsync(() => HiveService.writeAgeDeclaration('under18'));
    expect(HiveService.readAgeDeclaration(), 'under18');
    expect(HiveService.readMedicalDisclaimerAccepted(), isTrue);
    expect(HiveService.readOnboardingCompleted(), isTrue);
  });
}
