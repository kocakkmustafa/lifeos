// L2-056 — raw drafts: a sent text, the text being written (also dictated)
// and a chosen photo survive a cut and are worked off once, in the account
// they were given in; a draft a card of which began to write is never
// worked off again by itself.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/today_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/brain/integrations/capture_services.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/features/chat/chat_pending_store.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/chat/chat_raw_drafts.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/today/domain/ai_answer_sources.dart';
import 'package:lifeos/features/today/domain/ai_entry_apply_service.dart';
import 'package:lifeos/features/today/domain/ai_parse_service.dart';
import 'package:lifeos/features/today/domain/ai_providers.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/today/domain/models/ai_entry_models.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Parse implements AiParseService {
  final texts = <String>[];
  @override
  bool get requiresSharing => false;
  @override
  void checkApproved(AiInput input, grant) {}
  @override
  Future<AiParseResult> parseApproved(AiInput input, grant) =>
      throw UnimplementedError();
  @override
  Future<AiParseResult> parse(AiInput input) async {
    texts.add(input.rawText);
    final c = input.createdAt;
    final day =
        '${c.year}-${'${c.month}'.padLeft(2, '0')}-${'${c.day}'.padLeft(2, '0')}';
    return AiParseResult(
      confidence: .9,
      actions: [
        AiAction(
          type: 'health_log',
          date: day,
          data: {'type': 'health_log', 'water_ml': 500},
        ),
      ],
    );
  }
}

class _Apply implements AiEntryApplyService {
  _Apply({this.onApply});
  void Function()? onApply;
  int applied = 0;
  @override
  Future<int> apply(
    AiParseResult result, {
    required AiAnswerSource source,
    void Function()? checkCurrent,
    String? photoText,
    void Function()? onPhotoTextNotKept,
  }) async {
    onApply?.call();
    applied++;
    return 1;
  }
}

/// One device: both stores in memory, read by key; [scope] is the account
/// of now.
class _Device {
  final values = <String, Object?>{};

  /// Every stored state of the raw drafts, in order.
  final history = <RawDraftState>[];
  String scope = 'guest';
  void Function()? duringWrite;

  /// Holds the next write until it completes.
  Completer<void>? hold;
  late final ChatRawDraftStore drafts = ChatRawDraftStore(
    read: (k) => values[k],
    write: (k, v) async {
      final w = duringWrite;
      duringWrite = null;
      w?.call();
      await hold?.future;
      v == null ? values.remove(k) : values[k] = v;
      history.add(drafts.load());
    },
    scope: () => scope,
  );
  late final notes = ChatPendingStore(
    read: (k) => values[k],
    write: (k, v) async => v == null ? values.remove(k) : values[k] = v,
    scope: () => scope,
  );
  RawDraftState get state => drafts.load();
}

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _Paths(this.dir);
  final Directory dir;

  /// Holds every path question until it completes.
  Completer<void>? hold;
  @override
  Future<String?> getTemporaryPath() async {
    await hold?.future;
    return dir.path;
  }
}

class _Photos implements PhotoCaptureService {
  _Photos(this.path);
  final String path;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<String?> takePhoto() async => path;
  @override
  Future<String?> pickFromGallery() async => path;
}

/// The first write throws after it began (some records may be written); the
/// later ones write nothing.
class _Commit extends Fake implements CaptureCommitService {
  int calls = 0;
  @override
  Future<CaptureCommitResult> commit(
    List<CaptureCandidate> candidates, {
    required DateTime day,
    required String ownerRef,
    String? currencyCode,
    Set<int> allowTwinAt = const {},
    bool replaceMood = false,
    List<String?>? draftIds,
  }) async {
    if (calls++ == 0) throw StateError('cut in the middle');
    return CaptureCommitResult(
      outcomes: [for (final _ in candidates) null],
      written: 0,
    );
  }
}

/// A draft once marked is never stored unmarked again while it is kept.
void _neverUnmarked(_Device d, String why) {
  final marked = <String>{};
  for (final st in d.history) {
    for (final x in st.drafts) {
      if (x.startedAt != null) marked.add(x.id);
      expect(
        x.startedAt == null && marked.contains(x.id),
        isFalse,
        reason: why,
      );
    }
  }
}

Future<void> _pump(
  WidgetTester t,
  _Device d, {
  _Parse? parse,
  _Apply? apply,
  List<Override> extra = const [],
  bool ai = true,
}) async {
  final container = ProviderContainer(
    overrides: [
      aiAvailableProvider.overrideWith((ref) async => ai),
      chatPendingStoreProvider.overrideWithValue(d.notes),
      chatRawDraftStoreProvider.overrideWithValue(d.drafts),
      currencySymbolProvider.overrideWith((ref) async => '₺'),
      aiParseServiceProvider.overrideWithValue(parse ?? _Parse()),
      aiEntryApplyServiceProvider.overrideWithValue(apply ?? _Apply()),
      ...extra,
    ],
  );
  addTearDown(container.dispose);
  await t.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChatPage(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

/// The app is cut: the page goes without a word to the store.
Future<void> _cut(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pumpAndSettle();
}

RawDraft _sent(
  String id, {
  String owner = 'guest',
  DateTime? started,
  String text = '500 ml su içtim',
}) => RawDraft(
  id: id,
  origin: RawDraftOrigin.typed,
  ownerRef: owner,
  at: DateTime(2026, 11, 18, 9),
  text: text,
  startedAt: started,
);

void main() {
  group('store', () {
    test('a mark is refused twice unless again; another scope is apart; an '
        'unreadable mark counts as set', () async {
      final d = _Device();
      expect(await d.drafts.add(_sent('a')), isTrue);
      expect(await d.drafts.markStarted('a'), isTrue);
      expect(await d.drafts.markStarted('a'), isFalse);
      expect(await d.drafts.markStarted('a', again: true), isTrue);
      expect(await d.drafts.markStarted('gone'), isFalse);
      d.scope = 'acct-b';
      expect(d.state.drafts, isEmpty);
      d.scope = 'guest';
      final raw = d.state.drafts.single.toJson()..['s'] = 'x';
      expect(RawDraft.fromJson(raw)!.startedAt, isNotNull);
      expect(await d.drafts.markStarted('a', on: false), isTrue);
      expect(d.state.drafts.single.startedAt, isNull);
      expect(await d.drafts.remove('a'), isTrue);
      expect(d.values, isEmpty, reason: 'an empty state leaves no key');
    });

    test('a write that does not read back is reported', () async {
      final drafts = ChatRawDraftStore(
        read: (_) => null,
        write: (_, _) async {},
        scope: () => 'guest',
      );
      expect(await drafts.add(_sent('a')), isFalse);
    });

    test('nothing is written while data is being erased', () async {
      final d = _Device();
      addTearDown(BackupLifecycle.debugResetForTesting);
      final ok = await BackupLifecycle.wipe(() => d.drafts.add(_sent('a')));
      expect(ok, isFalse);
      expect(d.values, isEmpty);
    });

    test('two changes at once both stay', () async {
      final d = _Device();
      await Future.wait([d.drafts.add(_sent('a')), d.drafts.add(_sent('b'))]);
      expect(d.state.drafts.map((x) => x.id), ['a', 'b']);
      expect(d.values.keys.single, HiveService.chatRawDraftsKeyFor('guest'));
    });
  });

  testWidgets('a sent text is kept before it is worked off and goes when its '
      'card wrote', (t) async {
    final d = _Device();
    RawDraftState? atParse;
    final parse = _Parse();
    final apply = _Apply(onApply: () => atParse = d.state);
    await _pump(t, d, parse: parse, apply: apply);
    await t.enterText(find.byType(TextField), '500 ml su içtim');
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pumpAndSettle();
    expect(parse.texts, ['500 ml su içtim']);
    expect(d.state.drafts.single.origin, RawDraftOrigin.typed);
    expect(d.state.composer, '');
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1);
    expect(
      atParse!.drafts.single.startedAt,
      isNotNull,
      reason: 'marked BEFORE the write',
    );
    expect(d.state.drafts, isEmpty);
  });

  testWidgets('a card that wrote: its draft is never stored unmarked before '
      'it goes', (t) async {
    final d = _Device();
    await _pump(t, d);
    await t.enterText(find.byType(TextField), '500 ml su içtim');
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pumpAndSettle();
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(d.state.drafts, isEmpty);
    _neverUnmarked(d, 'a cut there would write it a second time');
  });

  testWidgets('R1-4: a card whose write may have begun keeps the draft mark '
      'when another card of it writes nothing', (t) async {
    final d = _Device();
    final commit = _Commit();
    await _pump(
      t,
      d,
      ai: false,
      extra: [captureCommitProvider.overrideWithValue(commit)],
    );
    await t.enterText(find.byType(TextField), '500 ml su içtim, 7 saat uyudum');
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pumpAndSettle();
    expect(find.text('Onayla'), findsNWidgets(2));
    await t.tap(find.text('Onayla').first);
    await t.pumpAndSettle();
    expect(commit.calls, 1);
    await t.tap(find.text('Onayla').first);
    await t.pumpAndSettle();
    expect(commit.calls, 2);
    expect(d.state.drafts.single.startedAt, isNotNull);
    _neverUnmarked(d, 'the first card may have written');
  });

  testWidgets('a text cut before its card was approved is worked off once '
      'after the start; nothing is written before approve', (t) async {
    final d = _Device();
    await d.drafts.add(_sent('a'));
    final parse = _Parse();
    final apply = _Apply();
    await _pump(t, d, parse: parse, apply: apply);
    expect(parse.texts, ['500 ml su içtim']);
    expect(find.text('Onayla'), findsOneWidget);
    expect(apply.applied, 0);
    expect(d.state.drafts, hasLength(1), reason: 'kept until its card');
    // Cut again before approve: worked off once more, still nothing written.
    await _cut(t);
    await _pump(t, d, parse: parse, apply: apply);
    expect(parse.texts, hasLength(2));
    expect(find.text('Onayla'), findsOneWidget);
    await t.tap(find.text('Onayla'));
    await t.pumpAndSettle();
    expect(apply.applied, 1);
    expect(d.state.drafts, isEmpty);
    await _cut(t);
    await _pump(t, d, parse: parse, apply: apply);
    expect(parse.texts, hasLength(2), reason: 'never a third time');
    expect(apply.applied, 1);
  });

  testWidgets('a draft whose card began to write before the cut is not '
      'worked off again: it may already be saved', (t) async {
    final d = _Device();
    await d.drafts.add(_sent('a', started: DateTime(2026, 11, 18, 9, 1)));
    final parse = _Parse();
    final apply = _Apply();
    await _pump(t, d, parse: parse, apply: apply);
    expect(parse.texts, isEmpty);
    expect(apply.applied, 0);
    expect(find.text('Onayla'), findsNothing);
    expect(find.textContaining('kaydedilmiş olabilir'), findsOneWidget);
    expect(d.state.drafts, isEmpty);
    final note = d.notes.load().single;
    expect(note.id, 'a');
    expect(note.startedAt, isNotNull);
    // A second start says it no more than the pending note does.
    await _cut(t);
    await _pump(t, d, parse: parse, apply: apply);
    expect(parse.texts, isEmpty);
  });

  testWidgets('an account switch while the draft is stored: the text stays '
      'with its account and is not worked off in the new one', (t) async {
    final d = _Device();
    final parse = _Parse();
    await _pump(t, d, parse: parse);
    await t.enterText(find.byType(TextField), '500 ml su içtim');
    await t.pump(const Duration(milliseconds: 400));
    d.duringWrite = () => d.scope = 'acct-b';
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pumpAndSettle();
    expect(parse.texts, isEmpty);
    expect(find.text('Onayla'), findsNothing);
    d.scope = 'guest';
    expect(d.state.drafts.single.text, '500 ml su içtim');
  });

  testWidgets('R1-3: AI off, a draft cut after its pending note was kept '
      'leaves that one note, never a second', (t) async {
    final d = _Device();
    const text = 'bugün hava çok güzeldi';
    await _pump(t, d, ai: false);
    await t.enterText(find.byType(TextField), text);
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pumpAndSettle();
    final note = d.notes.load().single;
    expect(note.text, text);
    expect(d.state.drafts, isEmpty);
    // A cut came after the note and before the draft let go.
    await _cut(t);
    await d.drafts.add(_sent(note.id.replaceAll('~note', ''), text: text));
    await _pump(t, d, ai: false);
    expect(d.notes.load(), hasLength(1));
    expect(d.state.drafts, isEmpty);
  });

  testWidgets('AI off, a draft of another day is not read as today: it '
      'waits as a note of its own day', (t) async {
    final d = _Device();
    final at = DateTime.now().subtract(const Duration(days: 2));
    await d.drafts.add(
      RawDraft(
        id: 'old',
        origin: RawDraftOrigin.typed,
        ownerRef: 'guest',
        at: at,
        text: '500 ml su içtim',
      ),
    );
    await _pump(t, d, ai: false);
    expect(find.text('Onayla'), findsNothing);
    final note = d.notes.load().single;
    expect(note.text, '500 ml su içtim');
    expect(note.createdAt, at);
    expect(d.state.drafts, isEmpty);
  });

  testWidgets('drafts of another account stay where they are', (t) async {
    final d = _Device();
    d.scope = 'acct-b';
    await d.drafts.add(_sent('b', owner: 'acct:acct-b'));
    await d.drafts.setComposer('B yazıyordu');
    d.scope = 'guest';
    // A row of another owner under this scope is not worked off either.
    await d.drafts.add(_sent('x', owner: 'acct:other'));
    final parse = _Parse();
    await _pump(t, d, parse: parse);
    expect(parse.texts, isEmpty);
    expect(find.text('B yazıyordu'), findsNothing);
    expect(d.state.drafts.single.id, 'x');
    d.scope = 'acct-b';
    expect(d.state.drafts.single.id, 'b');
  });

  testWidgets('the text being written comes back after a cut; dictated words '
      'are sent as voice', (t) async {
    final d = _Device();
    await d.drafts.setComposer('dün 2 litre', voice: true);
    final parse = _Parse();
    await _pump(t, d, parse: parse);
    expect(find.text('dün 2 litre'), findsOneWidget);
    expect(parse.texts, isEmpty, reason: 'a text not sent is not worked off');
    await t.enterText(find.byType(TextField), 'dün 2 litre su');
    await t.pump(const Duration(milliseconds: 400));
    expect(d.state.composer, 'dün 2 litre su');
    await t.testTextInput.receiveAction(TextInputAction.send);
    await t.pump();
    expect(d.state.drafts.single.origin, RawDraftOrigin.voice);
    await t.pumpAndSettle();
  });

  testWidgets('a crisis text is never kept', (t) async {
    final d = _Device();
    await _pump(t, d);
    await t.enterText(find.byType(TextField), 'kendimi öldürmek istiyorum');
    await t.pump(const Duration(milliseconds: 400));
    expect(d.state.composer, '');
    expect(d.values, isEmpty);
  });

  group('photo', () {
    late Directory tmp;
    late PathProviderPlatform before;
    late _Paths paths;
    setUp(() {
      tmp = Directory.systemTemp.createTempSync('l2056');
      before = PathProviderPlatform.instance;
      PathProviderPlatform.instance = paths = _Paths(tmp);
    });
    tearDown(() {
      PathProviderPlatform.instance = before;
      tmp.deleteSync(recursive: true);
    });

    RawDraft photo(String file) => RawDraft(
      id: 'p',
      origin: RawDraftOrigin.photo,
      ownerRef: 'guest',
      at: DateTime(2026, 11, 18),
      file: file,
    );

    testWidgets('a chosen photo kept before the cut is shown once again; '
        'closing the chat lets it go', (t) async {
      final d = _Device();
      late File f;
      await t.runAsync(() async {
        final dir = await AppTempFiles.chatDraftDir();
        f = File('${dir.path}/p.jpg')..writeAsBytesSync([1, 2, 3]);
      });
      await d.drafts.add(photo('p.jpg'));
      await _pump(t, d);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await t.pumpAndSettle();
      expect(find.textContaining('Fotoğrafı aldım'), findsOneWidget);
      expect(d.state.drafts, hasLength(1));
      await t.pumpWidget(const SizedBox());
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await t.pumpAndSettle();
      expect(d.state.drafts, isEmpty);
      expect(f.existsSync(), isFalse);
    });

    Future<void> pickFromGallery(WidgetTester t, _Device d, String path) async {
      await _pump(
        t,
        d,
        extra: [photoCaptureServiceProvider.overrideWithValue(_Photos(path))],
      );
      await t.tap(find.byKey(const ValueKey('chat-plus')));
      await t.pumpAndSettle();
      await t.tap(find.byIcon(Icons.photo_library_outlined));
      for (var i = 0; i < 5; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await t.pump();
      }
      await t.pumpAndSettle();
    }

    /// Real file work, then frames; [until] first waits for one step of it.
    Future<void> settle(WidgetTester t, {bool Function()? until}) async {
      for (var i = 0; until != null && !until() && i < 100; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await t.pump();
      }
      for (var i = 0; i < 4; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await t.pump();
      }
      await t.pumpAndSettle();
    }

    /// The account of now changes while the chat is open (null: guest).
    Future<void> account(WidgetTester t, _Device d, String? id) async {
      d.scope = id ?? 'guest';
      ScopeService.setCurrentUserId(id);
      await settle(t);
    }

    File held(String? name) => File('${tmp.path}/lifeos_sohbet_taslak/$name');
    File picked() =>
        File('${tmp.path}/image_picker_s.jpg')..writeAsBytesSync([1, 2]);
    final shown = find.textContaining('Fotoğrafı aldım');

    testWidgets('a chosen photo stays with its account over a switch, is not '
        'shown in the other one and comes back once', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final d = _Device();
      await account(t, d, 'acct-a');
      await pickFromGallery(t, d, picked().path);
      expect(shown, findsOneWidget);
      final draft = d.state.drafts.single;
      await account(t, d, 'acct-b');
      expect(shown, findsNothing);
      expect(d.state.drafts, isEmpty);
      expect(held(draft.file).existsSync(), isTrue);
      await account(t, d, 'acct-a');
      expect(shown, findsOneWidget);
      expect(d.state.drafts.map((x) => x.id), [draft.id]);
      expect(held(draft.file).existsSync(), isTrue);
      // Closing the chat still lets it go.
      await t.pumpWidget(const SizedBox());
      await settle(t);
      expect(d.state.drafts, isEmpty);
      expect(held(draft.file).existsSync(), isFalse);
    });

    testWidgets('a chosen photo stays over a sign-out, also when the chat is '
        'closed meanwhile, and is shown once after signing in', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final d = _Device();
      await account(t, d, 'acct-a');
      await pickFromGallery(t, d, picked().path);
      final draft = d.state.drafts.single;
      await account(t, d, null);
      expect(shown, findsNothing);
      await t.pumpWidget(const SizedBox());
      await settle(t);
      expect(held(draft.file).existsSync(), isTrue);
      d.scope = 'acct-a';
      ScopeService.setCurrentUserId('acct-a');
      await _pump(t, d);
      await settle(t);
      expect(shown, findsOneWidget);
      expect(d.state.drafts.map((x) => x.id), [draft.id]);
    });

    testWidgets('a photo still being kept at the switch stays a draft of its '
        'account', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final d = _Device();
      await account(t, d, 'acct-a');
      final f = picked();
      d.hold = Completer<void>();
      await pickFromGallery(t, d, f.path);
      expect(shown, findsNothing, reason: 'the draft is being written');
      await account(t, d, 'acct-b');
      d.hold!.complete();
      d.hold = null;
      await settle(t, until: () => !f.existsSync());
      expect(shown, findsNothing);
      await account(t, d, 'acct-a');
      expect(shown, findsOneWidget);
      expect(held(d.state.drafts.single.file).existsSync(), isTrue);
    });

    testWidgets('a photo still being kept over a switch and back is shown '
        'once, never told as gone', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final d = _Device();
      await account(t, d, 'acct-a');
      final f = picked();
      d.hold = Completer<void>();
      await pickFromGallery(t, d, f.path);
      await account(t, d, 'acct-b');
      await account(t, d, 'acct-a');
      d.hold!.complete();
      d.hold = null;
      await settle(t, until: () => !f.existsSync());
      expect(shown, findsOneWidget);
      expect(find.textContaining('saklanamadı'), findsNothing);
      expect(held(d.state.drafts.single.file).existsSync(), isTrue);
    });

    testWidgets('a photo whose file is on its way at a switch and back is '
        'shown once, never told as gone', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      final d = _Device();
      await account(t, d, 'acct-a');
      final f = picked();
      paths.hold = Completer<void>();
      await pickFromGallery(t, d, f.path);
      expect(d.state.drafts, hasLength(1), reason: 'the draft comes first');
      await account(t, d, 'acct-b');
      await account(t, d, 'acct-a');
      paths.hold!.complete();
      paths.hold = null;
      await settle(t, until: () => !f.existsSync());
      expect(find.textContaining('saklanamadı'), findsNothing);
      expect(shown, findsOneWidget);
      expect(held(d.state.drafts.single.file).existsSync(), isTrue);
    });

    testWidgets('a photo being kept while its account is erased leaves no '
        'file and no draft', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      addTearDown(BackupLifecycle.debugResetForTesting);
      final d = _Device();
      final f = picked();
      paths.hold = Completer<void>();
      await pickFromGallery(t, d, f.path);
      final name = d.state.drafts.single.file;
      final erased = BackupLifecycle.wipe(() async => d.values.clear());
      await settle(t);
      await erased;
      paths.hold!.complete();
      paths.hold = null;
      await settle(t, until: () => !f.existsSync());
      expect(held(name).existsSync(), isFalse);
      expect(d.values, isEmpty);
      expect(shown, findsNothing);
    });

    testWidgets('closing the chat while a photo is being kept lets both the '
        'file and the draft go', (t) async {
      final d = _Device();
      final f = picked();
      paths.hold = Completer<void>();
      await pickFromGallery(t, d, f.path);
      final name = d.state.drafts.single.file;
      await t.pumpWidget(const SizedBox());
      paths.hold!.complete();
      paths.hold = null;
      await settle(t, until: () => !f.existsSync());
      expect(held(name).existsSync(), isFalse);
      expect(d.state.drafts, isEmpty);
    });

    testWidgets('an erase deletes the shown photo and its draft', (t) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      addTearDown(BackupLifecycle.debugResetForTesting);
      final d = _Device();
      await account(t, d, 'acct-a');
      await pickFromGallery(t, d, picked().path);
      final draft = d.state.drafts.single;
      // Only the chat's own part of the file work: the erase itself removes
      // the stored rows of the account.
      final erased = BackupLifecycle.wipe(() async => d.values.clear());
      await settle(t, until: () => !held(draft.file).existsSync());
      await erased;
      expect(held(draft.file).existsSync(), isFalse);
      expect(shown, findsNothing);
      await account(t, d, null);
      await account(t, d, 'acct-a');
      expect(shown, findsNothing);
      expect(d.values, isEmpty);
    });

    testWidgets('another account is erased while the guest shows a photo: it '
        'stays and is shown once again', (t) async {
      addTearDown(BackupLifecycle.debugResetForTesting);
      final d = _Device();
      await pickFromGallery(t, d, picked().path);
      final draft = d.state.drafts.single;
      final end = Completer<void>();
      final erased = BackupLifecycle.wipe(() => end.future, scope: 'acct-a');
      await settle(t);
      expect(held(draft.file).existsSync(), isTrue);
      end.complete();
      await erased;
      await settle(t);
      expect(held(draft.file).existsSync(), isTrue);
      expect(d.state.drafts.map((x) => x.id), [draft.id]);
      expect(shown, findsOneWidget);
      expect(find.textContaining('saklanamadı'), findsNothing);
    });

    for (final closes in ['before', 'during']) {
      testWidgets('the erase of another account closes the chat $closes its '
          'work: the photo shown stays and is shown once when the chat is '
          'opened again', (t) async {
        addTearDown(BackupLifecycle.debugResetForTesting);
        addTearDown(AccountErasureUi.resetForTesting);
        final d = _Device();
        await pickFromGallery(t, d, picked().path);
        final draft = d.state.drafts.single;
        final end = Completer<void>();
        Future<void> erase() =>
            BackupLifecycle.wipe(() => end.future, scope: 'acct-a');
        AccountErasureUi.begin(() async {});
        final Future<void> erased;
        if (closes == 'before') {
          await t.pumpWidget(const SizedBox());
          await settle(t);
          erased = erase();
        } else {
          erased = erase();
          await t.pumpWidget(const SizedBox());
        }
        await settle(t);
        end.complete();
        await erased;
        AccountErasureUi.finish(true);
        await settle(t);
        expect(held(draft.file).existsSync(), isTrue);
        expect(d.state.drafts.map((x) => x.id), [draft.id]);
        await _pump(t, d);
        await settle(t);
        expect(shown, findsOneWidget);
        expect(find.textContaining('saklanamadı'), findsNothing);
      });
    }

    testWidgets('a photo being kept while another account is erased stays and '
        'is shown once', (t) async {
      addTearDown(BackupLifecycle.debugResetForTesting);
      final d = _Device();
      final f = picked();
      paths.hold = Completer<void>();
      await pickFromGallery(t, d, f.path);
      final end = Completer<void>();
      final erased = BackupLifecycle.wipe(() => end.future, scope: 'acct-a');
      await settle(t);
      paths.hold!.complete();
      paths.hold = null;
      await settle(t, until: () => !f.existsSync());
      end.complete();
      await erased;
      await settle(t);
      expect(held(d.state.drafts.single.file).existsSync(), isTrue);
      expect(shown, findsOneWidget);
      expect(find.textContaining('saklanamadı'), findsNothing);
    });

    testWidgets('the erase of the account that shows a photo takes it', (
      t,
    ) async {
      addTearDown(() => ScopeService.setCurrentUserId(null));
      addTearDown(BackupLifecycle.debugResetForTesting);
      final d = _Device();
      await account(t, d, 'acct-a');
      await pickFromGallery(t, d, picked().path);
      final draft = d.state.drafts.single;
      final erased = BackupLifecycle.wipe(
        () async => d.values.clear(),
        scope: 'acct-a',
      );
      await settle(t, until: () => !held(draft.file).existsSync());
      await erased;
      expect(held(draft.file).existsSync(), isFalse);
      expect(shown, findsNothing);
      expect(d.values, isEmpty);
    });

    testWidgets('R1-2: a file of the person (macOS gives the original) is '
        'copied, never moved or deleted', (t) async {
      final d = _Device();
      final own = Directory.systemTemp.createTempSync('l2056own');
      addTearDown(() => own.deleteSync(recursive: true));
      final f = File('${own.path}/IMG_1.jpg')..writeAsBytesSync([1, 2, 3]);
      await pickFromGallery(t, d, f.path);
      expect(find.textContaining('Fotoğrafı aldım'), findsOneWidget);
      expect(f.existsSync(), isTrue, reason: 'the original stays');
      final kept = d.state.drafts.single.file!;
      expect(
        File('${tmp.path}/lifeos_sohbet_taslak/$kept').existsSync(),
        isTrue,
      );
      await t.pumpWidget(const SizedBox());
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      expect(f.existsSync(), isTrue, reason: 'closing deletes only the copy');
      expect(
        File('${tmp.path}/lifeos_sohbet_taslak/$kept').existsSync(),
        isFalse,
      );
    });

    testWidgets('R1-2: a copy of the picker in the temporary root is moved', (
      t,
    ) async {
      final d = _Device();
      final f = File('${tmp.path}/image_picker_x.jpg')..writeAsBytesSync([1]);
      await pickFromGallery(t, d, f.path);
      expect(f.existsSync(), isFalse);
      final kept = d.state.drafts.single.file!;
      expect(
        File('${tmp.path}/lifeos_sohbet_taslak/$kept').existsSync(),
        isTrue,
      );
    });

    testWidgets('a kept photo the system let go is said once and the draft '
        'goes', (t) async {
      final d = _Device();
      await t.runAsync(AppTempFiles.chatDraftDir);
      await d.drafts.add(photo('gone.jpg'));
      await _pump(t, d);
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await t.pumpAndSettle();
      expect(d.state.drafts, isEmpty);
      expect(find.textContaining('saklanamadı'), findsOneWidget);
    });
  });
}
