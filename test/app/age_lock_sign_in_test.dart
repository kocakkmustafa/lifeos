// Age lock: a signed-out person can sign in there, only to delete the account.
// The app's own route table, the real sign-in screen and real storage in a
// temporary folder; the accounts and records are invented.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthClientOptions, Session, SupabaseClient, User;

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/app_messenger.dart';

const _account = 'synthetic-lock-account';

class _Auth extends Fake implements AuthService {
  final _changes = StreamController<AuthUser?>.broadcast();
  AuthUser? _user;
  int signIns = 0;
  int signOuts = 0;

  void _set(AuthUser? user) {
    _user = user;
    ScopeService.setCurrentUserId(user?.id);
    _changes.add(user);
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Stream<AuthUser?> get onAuthStateChange => _changes.stream;

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async {
    signIns++;
    _set(AuthUser(id: _account, email: email));
    return _user;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    _set(null);
  }
}

class _Deletion extends Fake implements AccountDeletionService {
  _Deletion(this.auth);

  final _Auth auth;
  int calls = 0;

  /// Null: the account is deleted and signed out.
  Object? failure;

  /// Left by a deletion whose outcome is not known.
  String? marker;

  @override
  Future<AccountDeletionReceipt> deleteAccountAndWipe({
    bool afterFreshSignIn = false,
    String? idempotencyKeyOverride,
    Directory? documentsDir,
  }) async {
    calls++;
    if (marker case final state?) await FailureJournal.setWipeState(state);
    if (failure case final error?) throw error;
    auth._set(null);
    return const AccountDeletionReceipt(
      idempotencyKey: 'synthetic-receipt',
      remoteSucceeded: true,
      localWipe: LocalWipeReceipt(
        databaseFilesDeleted: 0,
        secureKeysCleared: false,
        providerCredentials: [],
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 7 + 3) % 256));

  Future<void> open() async {
    SharedPreferences.setMockInitialValues({});
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    dir = Directory.systemTemp.createTempSync('age_lock_sign_in_');
    await HiveService.initForTesting(dir.path, cipher: cipher);
  }

  Future<void> close() async {
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }

  group('on the lock', () {
    late _Auth auth;
    late _Deletion deletion;
    late GoRouter router;
    late AppLocalizations l10n;
    final messenger = GlobalKey<AppMessengerState>();

    final locked = find.byKey(const Key('ageGateLocked'));
    final signInToDelete = find.byKey(const Key('ageGateSignInToDelete'));

    String place() =>
        router.routerDelegate.currentConfiguration.last.matchedLocation;

    Future<void> pump(WidgetTester t, {String declared = 'under18'}) async {
      await t.runAsync(() async {
        await open();
        await HiveService.writeMedicalDisclaimerAccepted(true);
        await HiveService.writeOnboardingCompleted(true);
        await HiveService.writeAgeDeclaration(declared);
      });
      addTearDown(() => t.runAsync(close));
      t.view.physicalSize = const Size(800, 2000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      auth = _Auth();
      deletion = _Deletion(auth);
      router = buildAppRouter(nehirEnabled: false);
      addTearDown(router.dispose);
      if (declared != 'under18') router.go('/auth');
      String? owner;
      final changes = auth.onAuthStateChange.listen((user) {
        if (user?.id == owner) return;
        owner = user?.id;
        messenger.currentState?.dropStaying(signedOut: user == null);
      });
      addTearDown(changes.cancel);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authServiceProvider.overrideWithValue(auth),
            accountDeletionServiceProvider.overrideWithValue(deletion),
            sessionReadProvider.overrideWithValue(() async => true),
          ],
          child: MaterialApp.router(
            // The app's messenger and its rule for a change of account.
            builder: (_, child) => AppMessenger(key: messenger, child: child!),
            routerConfig: router,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
          ),
        ),
      );
      await t.pumpAndSettle();
      l10n = AppLocalizations.of(t.element(find.byType(Scaffold).first))!;
    }

    Future<void> openSignIn(WidgetTester t) async {
      await t.tap(signInToDelete);
      await t.pumpAndSettle();
      expect(find.byType(AuthScreen), findsOneWidget);
    }

    Future<void> signIn(WidgetTester t) async {
      await t.enterText(
        find.byKey(const Key('auth_email')),
        'fixture@example.test',
      );
      await t.enterText(
        find.byKey(const Key('auth_password')),
        'Synthetic-word-1!',
      );
      await t.tap(find.byKey(const Key('auth_submit')));
      await t.pumpAndSettle();
      expect(auth.signIns, 1);
    }

    Future<void> confirm(WidgetTester t) async {
      final dialog = find.byType(AlertDialog);
      await t.enterText(
        find.descendant(of: dialog, matching: find.byType(TextField)),
        l10n.settingsDeleteConfirmWord,
      );
      await t.pump();
      await t.tap(
        find.widgetWithText(ElevatedButton, l10n.settingsDeleteAccountButton),
      );
      await t.pumpAndSettle();
    }

    testWidgets('a signed-out person signs in, deletes the account and is '
        'back on the lock', (t) async {
      await pump(t);
      expect(locked, findsOneWidget);
      expect(
        find.descendant(
          of: signInToDelete,
          matching: find.text(l10n.settingsRowDeleteAccountTitle),
        ),
        findsOneWidget,
      );
      await openSignIn(t);
      await signIn(t);
      expect(find.byType(AuthScreen), findsNothing);
      expect(find.text(l10n.settingsDeleteDialogTitle), findsOneWidget);
      expect(deletion.calls, 0, reason: 'nothing before the typed word');
      await confirm(t);
      expect(deletion.calls, 1);
      expect(auth.currentUser, isNull);
      // The message stays for a second, then the start of the app follows.
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
      expect(auth.signOuts, 0, reason: 'the deletion signed out');
      expect(place(), '/age-gate');
      expect(locked, findsOneWidget);
      expect(signInToDelete, findsOneWidget);
      expect(HiveService.readAgeDeclaration(), 'under18');
      expect(t.takeException(), isNull);
    });

    testWidgets('the sign-in opened from the lock makes no new account', (
      t,
    ) async {
      await pump(t);
      await openSignIn(t);
      expect(find.text(l10n.authSignUpTab), findsNothing);
      expect(find.text(l10n.authCreateAccount), findsNothing);
      expect(find.byKey(const Key('auth_submit')), findsOneWidget);
    });

    testWidgets('an adult still finds both, sign in and sign up', (t) async {
      await pump(t, declared: 'adult');
      expect(find.byType(AuthScreen), findsOneWidget);
      expect(find.text(l10n.authSignUpTab), findsOneWidget);
    });

    testWidgets('back from the sign-in: the lock as before', (t) async {
      await pump(t);
      await openSignIn(t);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(place(), '/age-gate');
      expect(locked, findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(auth.signIns, 0);
      expect(deletion.calls, 0);
    });

    testWidgets('who keeps the account is signed out again', (t) async {
      await pump(t);
      await openSignIn(t);
      await signIn(t);
      await t.tap(find.text(l10n.settingsCancelButton));
      await t.pumpAndSettle();
      expect(deletion.calls, 0);
      expect(auth.currentUser, isNull);
      expect(auth.signOuts, 1);
      expect(place(), '/age-gate');
      // Both ways are there again: this phone, or the account.
      expect(find.byKey(const Key('ageGateEraseGuestData')), findsOneWidget);
      expect(signInToDelete, findsOneWidget);
      expect(find.byKey(const Key('ageGateDeleteAccount')), findsNothing);
    });

    for (final (what, failure, answer)
        in <(String, Object, String Function(AppLocalizations))>[
          (
            'is not available',
            const AccountOwnerPurgeUnavailable(),
            (l) => l.settingsAccountOwnerDeletionUnavailable,
          ),
          (
            'fails',
            StateError('synthetic'),
            (l) => l.settingsAccountDeleteFailedSnack(l.genericError),
          ),
          (
            'wants a sign-in that is cancelled',
            const AccountReauthenticationRequired(),
            (l) => l.settingsReauthCancelled,
          ),
        ]) {
      testWidgets('a deletion that $what: the lock signs out and the reason '
          'is still readable, gone with the next sign-in', (t) async {
        await pump(t);
        deletion.failure = failure;
        await openSignIn(t);
        await signIn(t);
        await confirm(t);
        if (failure is AccountReauthenticationRequired) {
          await t.tap(find.text(l10n.settingsCancelButton).last);
          await t.pumpAndSettle();
        }
        expect(auth.signOuts, 1);
        expect(auth.currentUser, isNull);
        final message = find.text(answer(l10n));
        expect(message, findsOneWidget);
        await t.pump(const Duration(seconds: 2));
        expect(message, findsOneWidget);
        auth._set(
          const AuthUser(id: 'synthetic-next', email: 'n@example.test'),
        );
        await t.pump(const Duration(seconds: 8));
        await t.pumpAndSettle();
        expect(message, findsNothing);
      });
    }

    testWidgets('a deletion that is not settled keeps the sign-in: the app '
        'asks the server with it', (t) async {
      await pump(t);
      deletion
        ..marker = '$accountDeletionAskedPrefix$_account'
        ..failure = const AccountRemoteDeletionUnclear();
      await openSignIn(t);
      await signIn(t);
      await confirm(t);
      expect(deletion.calls, 1);
      expect(find.text(l10n.settingsDeleteUnconfirmedSnack), findsOneWidget);
      expect(auth.signOuts, 0);
      expect(auth.currentUser?.id, _account);
      expect(place(), '/age-gate');
      expect(find.byKey(const Key('ageGateDeleteAccount')), findsOneWidget);
    });

    testWidgets('no address leaves the lock, signed out, signing in or '
        'signed in', (t) async {
      await pump(t);
      Future<void> tryAll(String when) async {
        for (final to in [
          '/',
          '/home',
          '/today',
          '/settings',
          '/chat',
          '/onboarding',
          '/onboarding/transfer',
          '/routines',
          '/no-such-page',
        ]) {
          router.go(to);
          await t.pumpAndSettle();
          expect(place(), '/age-gate', reason: '$when: $to');
          expect(locked, findsOneWidget, reason: '$when: $to');
        }
      }

      await tryAll('signed out');
      await openSignIn(t);
      await tryAll('signing in');
      auth._set(const AuthUser(id: _account, email: 'fixture@example.test'));
      await t.pumpAndSettle();
      await tryAll('signed in');
    });

    testWidgets('a sign-in opened as the only page ends on the lock', (
      t,
    ) async {
      await pump(t);
      router.go('/auth');
      await t.pumpAndSettle();
      expect(find.text(l10n.authSignUpTab), findsNothing);
      await signIn(t);
      expect(t.takeException(), isNull);
      expect(place(), '/age-gate');
      expect(locked, findsOneWidget);
      expect(find.byKey(const Key('ageGateDeleteAccount')), findsOneWidget);
    });
  });

  group('behind the lock', () {
    setUp(open);
    tearDown(close);

    Future<void> guestJournal() => HiveService.writeJournalEntries([
      {
        'id': 'guest-1',
        'date': '2026-01-05T00:00:00.000',
        'title': '',
        'content': 'invented',
      },
    ]);

    for (final (declared, moves) in [('under18', false), ('adult', true)]) {
      test('$declared: the guest\'s records '
          '${moves ? 'follow' : 'do not follow'} a sign-in', () async {
        // The start of the app, before anybody signs in.
        await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
        await guestJournal();
        await HiveService.writeAgeDeclaration(declared);
        ScopeService.setCurrentUserId(_account);
        await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
        expect(
          HiveService.readJournalEntriesRaw(),
          moves ? hasLength(1) : isEmpty,
        );
        expect(
          GuestDataClaim.ownerOf(HiveService.readAppMeta()!),
          moves ? _account : isNull,
        );
        ScopeService.setCurrentUserId(null);
        expect(
          HiveService.readJournalEntriesRaw(),
          moves ? isEmpty : hasLength(1),
        );
      });
    }

    test('nothing is synchronised', () async {
      String part(Object value) =>
          base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
      final exp =
          DateTime.now().add(const Duration(hours: 2)).millisecondsSinceEpoch ~/
          1000;
      final client = SupabaseClient(
        'https://synthetic.invalid',
        'synthetic-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      SyncService.debugCloudSyncAvailableOverride = true;
      SyncService.clientForTesting = client;
      addTearDown(() async {
        SyncService.debugCloudSyncAvailableOverride = null;
        SyncService.clientForTesting = null;
        await client.dispose();
      });
      await client.auth.recoverSession(
        jsonEncode(
          Session(
            accessToken:
                '${part({'alg': 'HS256'})}.'
                '${part({'sub': _account, 'exp': exp})}.synthetic',
            refreshToken: 'synthetic-refresh',
            tokenType: 'bearer',
            user: const User(
              id: _account,
              appMetadata: {},
              userMetadata: {},
              aud: 'authenticated',
              createdAt: '2026-01-01T00:00:00Z',
            ),
          ).toJson(),
        ),
      );
      ScopeService.setCurrentUserId(_account);
      await SyncService.setEnabled(true);
      await HiveService.writeAgeDeclaration('adult');
      expect(SyncService.isEnabled, isTrue);
      await HiveService.writeAgeDeclaration('under18');
      expect(SyncService.isEnabled, isFalse);
    });
  });
}
