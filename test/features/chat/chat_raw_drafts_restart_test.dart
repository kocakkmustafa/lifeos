// L2-056 — raw drafts on the real encrypted store: the box is closed and
// opened again between the steps, as after a cut of the app. An account
// switch and an erase touch only the drafts of the account they are about.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/features/chat/chat_raw_drafts.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _Paths(this.dir);
  final Directory dir;
  @override
  Future<String?> getTemporaryPath() async => dir.path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late PathProviderPlatform paths;
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);

  Future<void> boot() =>
      HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

  /// The app is cut and started again: new store objects, the same files.
  Future<(ChatRawDraftStore, ChatPendingStore)> restart() async {
    await Hive.close();
    await boot();
    return (ChatRawDraftStore(), ChatPendingStore());
  }

  RawDraft draft(String id, RawDraftOrigin origin, {String owner = 'guest'}) =>
      RawDraft(
        id: id,
        origin: origin,
        ownerRef: owner,
        at: DateTime(2026, 11, 18, 9),
        text: origin == RawDraftOrigin.photo ? '' : '500 ml su içtim',
        file: origin == RawDraftOrigin.photo ? '$id.jpg' : null,
      );

  Future<void> keepOneOfEach(String owner) async {
    final store = ChatRawDraftStore();
    final p = ScopeService.currentScope();
    for (final o in RawDraftOrigin.values) {
      expect(await store.add(draft('$p-${o.name}', o, owner: owner)), isTrue);
    }
    expect(await store.setComposer('dün 2 litre', voice: true), isTrue);
    final notes = ChatPendingStore();
    expect(
      await notes.save([
        ChatPendingNote(
          id: '$p-note',
          text: 'yarın bak',
          createdAt: DateTime(2026, 11, 18),
        ),
      ]),
      isTrue,
    );
  }

  setUp(() async {
    dir = Directory.systemTemp.createTempSync('l2056r');
    paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(dir);
    SharedPreferences.setMockInitialValues({});
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    await boot();
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    ScopeService.debugResetInteractiveAuthForTesting();
    BackupLifecycle.debugResetForTesting();
    EncryptedBoxOpener.debugCipherProvider = null;
    PathProviderPlatform.instance = paths;
    await Hive.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  test(
    'kept, marked, freed and gone: each step is there after a restart',
    () async {
      await keepOneOfEach('guest');

      var (drafts, notes) = await restart();
      var st = drafts.load();
      expect(st.drafts.map((d) => d.origin), RawDraftOrigin.values);
      expect(st.drafts.map((d) => d.startedAt), everyElement(isNull));
      expect(st.drafts.last.file, 'guest-photo.jpg');
      expect(st.composer, 'dün 2 litre');
      expect(st.composerVoice, isTrue);
      expect(notes.load().single.id, 'guest-note');

      expect(await drafts.markStarted('guest-typed'), isTrue);
      (drafts, _) = await restart();
      expect(drafts.load().drafts.first.startedAt, isNotNull);
      expect(
        await drafts.markStarted('guest-typed'),
        isFalse,
        reason: 'never a second write after a cut',
      );

      expect(await drafts.markStarted('guest-typed', on: false), isTrue);
      (drafts, _) = await restart();
      expect(drafts.load().drafts.first.startedAt, isNull);

      for (final o in RawDraftOrigin.values) {
        expect(await drafts.remove('guest-${o.name}'), isTrue);
      }
      expect(await drafts.setComposer(''), isTrue);
      (drafts, _) = await restart();
      expect(drafts.load().isEmpty, isTrue);
    },
  );

  test('a kept photo is still there after the start sweep', () async {
    final file = File('${(await AppTempFiles.chatDraftDir()).path}/p.jpg')
      ..writeAsBytesSync([1, 2, 3]);
    await ChatRawDraftStore().add(draft('p', RawDraftOrigin.photo));
    final (drafts, _) = await restart();
    await AppTempFiles.sweepAtStart(
      now: DateTime.now().add(const Duration(days: 9)),
    );
    expect(file.readAsBytesSync(), [1, 2, 3]);
    expect(drafts.load().drafts.single.file, 'p.jpg');
  });

  test('another account and the guest never see the drafts, also after a '
      'restart', () async {
    ScopeService.setCurrentUserId('acct-a');
    await keepOneOfEach('acct:acct-a');

    for (final other in ['acct-b', null]) {
      ScopeService.setCurrentUserId(other);
      final (drafts, notes) = await restart();
      expect(drafts.load().isEmpty, isTrue, reason: '$other');
      expect(notes.load(), isEmpty, reason: '$other');
    }

    ScopeService.setCurrentUserId('acct-a');
    final (drafts, notes) = await restart();
    expect(drafts.load().drafts, hasLength(3));
    expect(drafts.load().composer, 'dün 2 litre');
    expect(notes.load().single.id, 'acct-a-note');
  });

  test('an erase takes the drafts and notes of its owner only', () async {
    ScopeService.setCurrentUserId('acct-a');
    await keepOneOfEach('acct:acct-a');
    ScopeService.setCurrentUserId('acct-b');
    await keepOneOfEach('acct:acct-b');

    await HiveService.clearScopeData('acct-a');

    var (drafts, notes) = await restart();
    expect(drafts.load().drafts, hasLength(3));
    expect(notes.load(), hasLength(1));
    ScopeService.setCurrentUserId('acct-a');
    expect(drafts.load().isEmpty, isTrue);
    expect(notes.load(), isEmpty);
  });

  test(
    'no draft and no pending note is written while data is being erased',
    () async {
      final drafts = ChatRawDraftStore();
      final notes = ChatPendingStore();
      final (draftKept, noteKept) = await BackupLifecycle.wipe(
        () async => (
          await drafts.add(draft('a', RawDraftOrigin.typed)),
          await notes.save([
            ChatPendingNote(
              id: 'n',
              text: 'yarın bak',
              createdAt: DateTime(2026, 11, 18),
            ),
          ]),
        ),
      );
      expect(draftKept, isFalse);
      expect(noteKept, isFalse);
      final (after, later) = await restart();
      expect(after.load().isEmpty, isTrue);
      expect(later.load(), isEmpty);
    },
  );
}
