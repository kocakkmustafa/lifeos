// LIFE-DEL-02 (c): after account deletion the next boot starts from
// onboarding. Real HiveService + real device wipe on a temp folder; the router
// redirect is evaluated with the production route table.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../helpers/account_deletion_safety_fakes.dart';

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

  testWidgets('a completed user lands on /onboarding after account deletion', (
    t,
  ) async {
    late AccountSafetyFixture fixture;
    final router = buildAppRouter(nehirEnabled: false);
    addTearDown(router.dispose);
    await t.runAsync(() async {
      AccountErasureUi.resetForTesting();
      ScopeService.setCurrentUserId('synthetic-safety-A');
      fixture = await AccountSafetyFixture.create();
      EncryptedBoxOpener.debugCipherProvider = null;
      await HiveService.initForTesting(fixture.directory.path);
      await HiveService.writeAgeDeclaration('adult');
      await HiveService.writeMedicalDisclaimerAccepted(true);
      await HiveService.writeOnboardingCompleted(true);
    });
    expect(HiveService.readOnboardingCompleted(), isTrue);
    // Control: a finished user is NOT redirected.
    expect(await t.runAsync(() => _resolve(t, router, '/today')), '/today');

    final container = fixture.container();
    addTearDown(container.dispose);
    await t.runAsync(() async {
      final receipt = await container
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(documentsDir: fixture.directory);
      expect(receipt.remoteSucceeded, isTrue);
      // Next boot (BootScreen): Hive initialises from empty storage.
      await HiveService.initForTesting(fixture.directory.path);
    });
    expect(HiveService.readOnboardingCompleted(), isFalse);
    expect(HiveService.readMedicalDisclaimerAccepted(), isFalse);
    expect(ScopeService.currentUserId(), isNull);
    // LIFE-036: the age declaration is gone with the wipe, so the first stop is
    // the age gate; once declared the flow continues to onboarding.
    expect(HiveService.readAgeDeclaration(), isNull);
    expect(await t.runAsync(() => _resolve(t, router, '/home')), '/age-gate');
    await t.runAsync(() => HiveService.writeAgeDeclaration('adult'));
    final landed = await t.runAsync(() => _resolve(t, router, '/home'));
    expect(landed, '/onboarding');
    final today = await t.runAsync(() => _resolve(t, router, '/today'));
    expect(today, '/onboarding');

    await t.runAsync(() async {
      // Resets HiveService's static flag for other tests in the process.
      await HiveService.wipeAllDeviceBoxes(supportDir: fixture.directory);
      await fixture.dispose();
    });
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId(null);
  });
}
