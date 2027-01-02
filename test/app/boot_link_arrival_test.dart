// L2-118: a mail link that starts the app. iOS hands it over after the first
// frame, while the start screen still opens the storage and the router is not
// on screen yet. It must be there when the start is over.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../helpers/delete_when_quiet.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  Future<String> _dir(String name) async =>
      (Directory('${root.path}/$name')..createSync()).path;
  @override
  Future<String?> getApplicationDocumentsPath() => _dir('documents');
  @override
  Future<String?> getTemporaryPath() => _dir('cache');
  @override
  Future<String?> getApplicationSupportPath() => _dir('support');
}

/// Holds the last step before the app's own screens appear.
class _HeldRecovery extends Fake implements CaptureEraseRecovery {
  final reached = Completer<void>();
  final release = Completer<void>();

  @override
  Future<void> start() {
    if (!reached.isCompleted) reached.complete();
    return release.future;
  }
}

class _Auth extends Fake implements AuthService, EmailLinkAuthService {
  _Auth(this.currentUser);
  @override
  AuthUser? currentUser;
  final opened = <(String, String?)>[];

  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<bool> prepareEmailLinks() async => true;
  @override
  Future<AuthUser> openEmailLink(
    AuthLink link, {
    required String? replacing,
    bool Function()? stillAgreed,
  }) async {
    opened.add((link.tokenHash, replacing));
    throw const AuthFailure(AuthFailureKind.recoveryExpired);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Directory root;
  late PathProviderPlatform previousPaths;
  late Map<String, String> secure;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    HiveEncryptionService.disableDevFallbackForTesting = true;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    BackupLifecycle.debugResetForTesting();
    DbInstanceGuard.reset();
    root = Directory.systemTemp.createTempSync('lifeos_boot_link_');
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root);
    secure = {};
    messenger.setMockMethodCallHandler(channel, (call) async {
      final args = (call.arguments as Map?) ?? const {};
      final key = args['key'] as String?;
      switch (call.method) {
        case 'read':
          return secure[key];
        case 'write':
          secure[key!] = args['value'] as String;
        case 'delete':
          secure.remove(key);
        case 'readAll':
          return Map.of(secure);
      }
      return null;
    });
  });

  tearDown(() async {
    await Hive.close();
    messenger.setMockMethodCallHandler(channel, null);
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    HiveEncryptionService.disableDevFallbackForTesting = false;
    HiveEncryptionService.forgetCachedCipherAfterErasure();
    HiveService.debugResetInitializedForTesting();
    DbInstanceGuard.reset();
    await deleteWhenQuiet(root);
  });

  /// The start does real file work and runs partly on the test clock: pump and
  /// give real time in turns until [done].
  Future<void> pumpUntil(WidgetTester tester, bool Function() done) async {
    final clock = Stopwatch()..start();
    while (!done() && clock.elapsed < const Duration(seconds: 30)) {
      await tester.pump(const Duration(milliseconds: 16));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(done(), isTrue);
  }

  /// The way the system hands a link to a running engine; the answer says
  /// whether the app took it.
  Future<bool> push(WidgetTester tester, String url) async {
    final answer = Completer<ByteData?>();
    const codec = JSONMethodCodec();
    await messenger.handlePlatformMessage(
      'flutter/navigation',
      codec.encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': url}),
      ),
      answer.complete,
    );
    return codec.decodeEnvelope((await answer.future)!) as bool;
  }

  /// Starts the real start screen over the real router, hands [url] over while
  /// it still works, and waits until the start is over.
  Future<bool> start(WidgetTester tester, _Auth auth, String url) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final held = _HeldRecovery();
    router.go('/auth'); // A screen that needs no records.
    final container = ProviderContainer(
      overrides: [
        transferBootGateProvider.overrideWithValue(
          () async => TransferGateOutcome.proceed,
        ),
        captureEraseRecoveryProvider.overrideWithValue(held),
        authServiceProvider.overrideWithValue(auth),
      ],
    );
    addTearDown(container.dispose);
    await tester.runAsync(
      () => tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (_, child) => BootScreen(child: child!),
          ),
        ),
      ),
    );
    await pumpUntil(tester, () => held.reached.isCompleted);
    expect(find.byType(Router<Object>), findsNothing);
    final taken = await push(tester, url);
    held.release.complete();
    await pumpUntil(
      tester,
      () =>
          !BootScreen.debugBootBusy &&
          router.routerDelegate.currentConfiguration.isNotEmpty,
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    return taken;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  }

  String location() =>
      router.routerDelegate.currentConfiguration.uri.toString();

  const a = AuthUser(id: 'a', email: 'a@example.test');
  // The app's inbox remembers a spent link, so every test has its own.
  String query(String token) => '?token_hash=$token&type=signup';

  for (final (address, token) in const [
    ('io.supabase.lifeos://login-callback', 'SECRET-1'),
    ('https://links.yulalab.com/lifeos/auth/confirm', 'SECRET-2'),
  ]) {
    testWidgets(
      'signed in: $address asks first, then a used link changes nothing',
      (tester) async {
        final auth = _Auth(a);
        expect(await start(tester, auth, '$address${query(token)}'), isTrue);

        expect(location(), kAuthLinkOpenPath);
        expect(find.byKey(const Key('auth_link_switch')), findsOneWidget);
        expect(find.textContaining('a@example.test'), findsOneWidget);
        expect(auth.opened, isEmpty, reason: 'nothing is sent before the yes');

        await tester.tap(find.byKey(const Key('auth_link_switch')));
        await tester.pump();
        await tester.pump();
        expect(auth.opened, [(token, 'a')]);
        expect(find.byKey(const Key('auth_link_home')), findsOneWidget);
        expect(find.byKey(const Key('auth_link_continue')), findsNothing);
        expect(auth.currentUser, a);
        expect(
          router.routeInformationProvider.value.uri.toString(),
          isNot(contains('SECRET')),
        );
        await close(tester);
      },
    );
  }

  testWidgets('a foreign web link is refused, nothing is sent', (tester) async {
    final auth = _Auth(a);
    expect(
      await start(
        tester,
        auth,
        'https://example.com/lifeos/auth/confirm${query('SECRET-3')}',
      ),
      isTrue,
    );
    expect(location(), kAuthLinkRefusedPath);
    expect(find.textContaining('SECRET'), findsNothing);
    expect(auth.opened, isEmpty);
    await close(tester);
  });

  testWidgets('a return of the sign-in package does not move the screen', (
    tester,
  ) async {
    final auth = _Auth(a);
    expect(
      await start(tester, auth, 'io.supabase.lifeos://login-callback?code=X'),
      isFalse,
    );
    expect(location(), '/auth');
    expect(auth.opened, isEmpty);
    await close(tester);
  });

  testWidgets('after the start the router takes the link itself, once', (
    tester,
  ) async {
    final auth = _Auth(a);
    await start(tester, auth, 'io.supabase.lifeos://login-callback?code=X');
    expect(
      await push(
        tester,
        'io.supabase.lifeos://login-callback${query('SECRET-4')}',
      ),
      isTrue,
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(location(), kAuthLinkOpenPath);
    expect(find.byKey(const Key('auth_link_switch')), findsOneWidget);
    await close(tester);
  });
}
