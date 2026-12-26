import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/app.dart';
import 'package:lifeos/app/router.dart' as app_router;
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/system/recovery/boot_screen.dart';
import 'package:lifeos/features/transfer/transfer_boot_gate.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../support/auth_sdk_fixture.dart';

class _PendingBootPath extends PathProviderPlatform {
  final read = Completer<String?>();
  int calls = 0;
  _PendingBootPath() {
    // Teardown may complete the held path after an earlier test assertion.
    // Keep that synthetic error handled even if boot did not request it.
    read.future.ignore();
  }
  @override
  Future<String?> getApplicationSupportPath() {
    calls++;
    return read.future;
  }
}

class _IdleSubscription extends Fake implements SubscriptionService {
  @override
  Future<void> initialize() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final language in ['en', 'tr']) {
    for (final scenario in [
      'expired-link',
      'replayed-code',
      'rate-limit',
      'offline',
    ]) {
      testWidgets('$language root consumes SDK $scenario errors with redacted feedback', (
        tester,
      ) async {
        final fixture = AuthSdkFixture();
        final previousPaths = PathProviderPlatform.instance;
        final paths = _PendingBootPath();
        PathProviderPlatform.instance = paths;
        tester.binding.platformDispatcher.localeTestValue = Locale(language);
        tester.view.physicalSize = const Size(900, 1400);
        tester.view.devicePixelRatio = 1;
        var sdkReady = false;
        void phase(String name) =>
            debugPrintSynchronously('AUTH_CALLBACK[$language/$scenario] $name');
        Future<void> drainRealEvents(String name) async {
          phase('$name:start');
          await tester.runAsync(
            () => Future<void>.delayed(
              Duration.zero,
            ).timeout(const Duration(seconds: 3)),
          );
          phase('$name:complete');
        }

        try {
          phase('sdk-initialize:start');
          // SDK cancellation/isolate/HTTP completions use the real event loop.
          // Creating them in the widget fake zone can strand teardown futures.
          final initialized = await tester.runAsync<bool>(() async {
            await fixture.initialize().timeout(const Duration(seconds: 6));
            return true;
          });
          expect(
            initialized,
            isTrue,
            reason: 'SDK initialization must complete on the real event loop.',
          );
          sdkReady = true;
          phase('sdk-initialize:complete');
          final before = fixture.client.auth.currentSession;
          app_router.router.go('/auth');
          phase('mount:start');
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(
                size: Size(900, 1400),
                disableAnimations: true,
              ),
              child: ProviderScope(
                overrides: [
                  transferBootGateProvider.overrideWithValue(
                    () async => TransferGateOutcome.proceed,
                  ),
                  authServiceProvider.overrideWithValue(fixture.service),
                  subscriptionServiceProvider.overrideWithValue(
                    _IdleSubscription(),
                  ),
                ],
                child: const LifeOSApp(),
              ),
            ),
          );
          phase('mount:complete');
          await drainRealEvents('mount-real-events');
          phase('first-frame:start');
          await tester.pump();
          phase('first-frame:complete boot-path-calls=${paths.calls}');
          expect(find.byType(BootScreen), findsOneWidget);
          expect(
            paths.calls,
            1,
            reason: 'Boot must be held at its path read, without storage IO.',
          );
          final loc = AppLocalizations.of(
            tester.element(find.byType(BootScreen)),
          )!;
          Object? callbackError;
          if (scenario == 'expired-link' || scenario == 'replayed-code') {
            final uri = scenario == 'expired-link'
                ? Uri.parse(
                    'io.supabase.lifeos://reset-password#error=access_denied&error_description=Email%20link%20is%20invalid%20or%20has%20expired&error_code=otp_expired',
                  )
                : Uri.parse(
                    'io.supabase.lifeos://reset-password?code=fixture-replayed-code',
                  );
            phase('sdk-callback-parse:start');
            callbackError = await tester.runAsync<Object?>(() async {
              try {
                await fixture.client.auth
                    .getSessionFromUrl(uri)
                    .timeout(const Duration(seconds: 3));
                return null;
              } catch (error) {
                return error;
              }
            });
            phase('sdk-callback-parse:complete');
            expect(callbackError, isA<AuthException>());
          } else {
            callbackError = scenario == 'rate-limit'
                ? const AuthException(
                    'fixture-secret https://callback.invalid/?code=fixture-code',
                    statusCode: '429',
                    code: 'over_request_rate_limit',
                  )
                : AuthRetryableFetchException(
                    message:
                        'fixture-secret https://callback.invalid/?code=fixture-code',
                  );
          }
          // This is precisely how Supabase Flutter's deep-link handler forwards
          // getSessionFromUrl failures into the real SDK BehaviorSubject.
          phase('sdk-stream-error:start');
          // Only the SDK's own call sends the error into the real stream.
          // ignore: invalid_use_of_internal_member
          fixture.client.auth.notifyException(callbackError!);
          await drainRealEvents('sdk-stream-real-events');
          phase('feedback-frame:start');
          await tester.pump();
          phase('feedback-frame:complete');
          await tester.pump(const Duration(milliseconds: 300));
          phase('feedback-animation:complete');

          final expected = scenario == 'rate-limit'
              ? loc.authErrorRateLimited
              : scenario == 'offline'
              ? loc.authErrorOffline
              : loc.authErrorRecoveryExpired;
          expect(find.text(expected), findsOneWidget);
          expect(
            find.byType(SnackBar),
            findsOneWidget,
            reason: 'The two root auth listeners must not duplicate feedback.',
          );
          expect(find.textContaining('fixture-secret'), findsNothing);
          expect(find.textContaining('fixture-code'), findsNothing);
          expect(identical(fixture.client.auth.currentSession, before), isTrue);
          expect(
            tester.takeException(),
            isNull,
            reason: 'Every SDK stream subscription needs an onError handler.',
          );
          expect(HiveService.isInitialized, isFalse);
          phase('assertions:complete');
        } finally {
          phase('unmount:start');
          try {
            await tester.pumpWidget(const SizedBox.shrink());
            phase('unmount:complete');
            if (!paths.read.isCompleted) {
              paths.read.completeError(StateError('fixture complete'));
            }
            await drainRealEvents('boot-teardown-real-events');
            await tester.pump();
            phase('boot-teardown:complete');
          } finally {
            PathProviderPlatform.instance = previousPaths;
            tester.binding.platformDispatcher.clearLocaleTestValue();
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
            if (sdkReady) {
              phase('sdk-dispose:start');
              await tester.runAsync(
                () => fixture.dispose().timeout(const Duration(seconds: 6)),
              );
              phase('sdk-dispose:complete');
            }
          }
        }
      });
    }
  }
}
